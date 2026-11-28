#!/usr/bin/env python3
"""Bumps every formula to the newest upstream release and refreshes its sha256.

Run: python3 .github/scripts/update_formula.py

Standard library only, so the runner needs no setup step: it already ships
Python 3.

Two resolution strategies, because release tags lie. A formula that downloads
a release asset is matched by asset name across recent releases, since a
project's newest tag is often a build (a Brave nightly, say) that never ships
that asset. Anything else falls back to the newest ``vX.Y.Z`` git tag. The
highest version wins either way: projects back-publish patch releases, so a
release published yesterday can carry a lower version than today's.

Formulae are checked concurrently, capped at CONCURRENCY: a bump run downloads
several hundred megabytes of archives to hash, and doing that one formula at a
time is most of the runtime. The cap keeps the GitHub API from seeing a burst
and keeps parallel archive downloads from saturating memory. Results are sorted
before printing, so the log and the commit summary stay identical to a
sequential run.
"""

import concurrent.futures
import hashlib
import json
import os
import re
import subprocess
import sys
import threading
import urllib.error
import urllib.request
from dataclasses import dataclass, field
from pathlib import Path

FORMULA_DIR = "Formula"
CONCURRENCY = 4
# A page of releases is megabytes of JSON and the match is almost always on
# the first page, so ask for a small page and scan further instead. Deep
# scanning only happens when an asset has gone missing upstream.
RELEASES_PER_PAGE = 30
RELEASE_PAGES = 10
SUMMARY_FILE = "/tmp/updated.txt"

GITHUB_SLUG = re.compile(r'https://github\.com/([^/"]+/[^/"]+)')
URL_LINE = re.compile(r'^\s*url "([^"]+)"', re.MULTILINE)
CURRENT_VERSION = re.compile(r'version "(\d+(?:\.\d+)+)"')
TAG_VERSION = re.compile(r"tags/v(\d+(?:\.\d+)+)")
DOWNLOAD_VERSION = re.compile(r"releases/download/v(\d+(?:\.\d+)+)")
VERSION_LINE = re.compile(r"^\s*(url|head) \"")
SHA256_LINE = re.compile(r'sha256 "[a-f0-9]*"')
TAG = re.compile(r"^v\d+(?:\.\d+)+$")

RELEASE_CACHE: dict[tuple[str, int], list] = {}
RELEASE_CACHE_LOCK = threading.Lock()
RELEASE_PAGE_LOCKS: dict[tuple[str, int], threading.Lock] = {}


@dataclass
class Result:
    """What checking one formula produced."""

    path: str
    notices: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    summary: str | None = None


def highest(versions: list[str]) -> str | None:
    """Newest dotted version; numeric, so 1.99.9 beats 1.9.10."""
    return max(versions, key=lambda value: [int(part) for part in value.split(".")], default=None)


def fetch_release_page(repo: str, page: int) -> list:
    """Fetch one page of GitHub releases, shared safely across worker threads."""
    key = (repo, page)
    with RELEASE_CACHE_LOCK:
        cached = RELEASE_CACHE.get(key)
        if cached is not None:
            return cached
        page_lock = RELEASE_PAGE_LOCKS.setdefault(key, threading.Lock())

    with page_lock:
        with RELEASE_CACHE_LOCK:
            cached = RELEASE_CACHE.get(key)
            if cached is not None:
                return cached

        headers = {"Accept": "application/vnd.github+json"}
        token = os.environ.get("GH_TOKEN")
        if token:
            headers["Authorization"] = f"Bearer {token}"

        url = (
            f"https://api.github.com/repos/{repo}/releases"
            f"?per_page={RELEASES_PER_PAGE}&page={page}"
        )
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=headers)) as response:
                releases = json.loads(response.read())
        except (urllib.error.URLError, json.JSONDecodeError) as error:
            raise RuntimeError(f"release lookup for {repo} failed: {error}") from error

        # One page of releases is around ten megabytes of JSON, and the
        # Brave formulae all read the same repository's page.
        with RELEASE_CACHE_LOCK:
            RELEASE_CACHE[key] = releases
        return releases


def newest_release_version(repo: str) -> str | None:
    """Newest published non-prerelease GitHub release version, or None."""
    for page in range(1, RELEASE_PAGES + 1):
        releases = fetch_release_page(repo, page)
        if not releases:
            return None
        versions = []
        for release in releases:
            if release.get("draft") or release.get("prerelease"):
                continue
            tag_version = (release.get("tag_name") or "").lstrip("v")
            if re.fullmatch(r"\d+(?:\.\d+)+", tag_version):
                versions.append(tag_version)
        best = highest(versions)
        if best is not None:
            return best
    return None


def newest_asset_version(repo: str, asset_names: list[str], current: str) -> str | None:
    """Newest version that ships all ``asset_names`` together, or None.

    One page of hits is enough in practice; scanning further only costs quota.
    """
    matchers: list[tuple[re.Pattern[str], bool]] = []
    for asset_name in asset_names:
        if current in asset_name:
            prefix, _, suffix = asset_name.partition(current)
            matchers.append((re.compile(rf"^{re.escape(prefix)}(\d+(?:\.\d+)+){re.escape(suffix)}$"), True))
        else:
            matchers.append((re.compile(rf"^{re.escape(asset_name)}$"), False))

    for page in range(1, RELEASE_PAGES + 1):
        releases = fetch_release_page(repo, page)
        if not releases:
            return None
        versions = []
        for release in releases:
            if release.get("draft"):
                continue
            tag_name = release.get("tag_name") or ""
            tag_version = tag_name.lstrip("v")
            assets = [asset.get("name") or "" for asset in (release.get("assets") or [])]
            matched_versions: list[set[str]] = []
            for pattern, version_from_asset in matchers:
                per_asset: set[str] = set()
                for name in assets:
                    if match := pattern.fullmatch(name):
                        if version_from_asset:
                            per_asset.add(match.group(1))
                        elif re.fullmatch(r"\d+(?:\.\d+)+", tag_version):
                            per_asset.add(tag_version)
                matched_versions.append(per_asset)
            common = set.intersection(*matched_versions) if matched_versions else set()
            versions.extend(common)
        best = highest(versions)
        if best is not None:
            return best
    return None


def newest_tag(repo: str) -> str | None:
    """Newest ``vX.Y.Z`` tag, for formulas that download a source archive."""
    try:
        remote = subprocess.run(
            ["git", "-c", "credential.helper=", "ls-remote", "--tags", f"https://github.com/{repo}.git"],
            capture_output=True,
            text=True,
            check=False,
        )
    except OSError:
        return None
    if remote.returncode != 0:
        return None

    tags = [
        line.rsplit("/", 1)[-1][1:]
        for line in remote.stdout.splitlines()
        if TAG.fullmatch(line.rsplit("/", 1)[-1])
    ]
    return highest(tags)


def sha256(url: str) -> str | None:
    """sha256 of a URL, hashed as it streams; None if it cannot be fetched."""
    try:
        with urllib.request.urlopen(url) as response:
            return hashlib.file_digest(response, "sha256").hexdigest()
    except (urllib.error.URLError, OSError):
        return None


def refresh_checksums(source: str, latest: str, warnings: list[str]) -> str | None:
    """Refetch every versioned url and rewrite the sha256 on the line below it.

    A formula can carry several (one per architecture), so these run together.
    Returns the rewritten source, or None if any fetch failed.
    """
    lines = source.split("\n")
    versioned = re.compile(rf"v{re.escape(latest)}|_{re.escape(latest)}_|/{re.escape(latest)}/")

    targets = []
    for index, line in enumerate(lines):
        url = URL_LINE.match(line)
        if url is None or not versioned.search(url.group(1)):
            continue
        offset = next((i for i, entry in enumerate(lines[index + 1 :]) if SHA256_LINE.search(entry)), None)
        if offset is None:
            warnings.append(f"no sha256 line follows {url.group(1)}")
            return None
        targets.append((url.group(1), index + 1 + offset))

    if not targets:
        warnings.append(f"no versioned URLs found matching v{latest}")
        return None

    unique_urls = list(dict.fromkeys(url for url, _ in targets))
    failed = False

    def fetch(url: str) -> tuple[str, str] | None:
        nonlocal failed
        print(f"Fetching {url} ...")
        checksum = sha256(url)
        if checksum is None:
            warnings.append(f"Failed to fetch {url}")
            failed = True
            return None
        print(f"  sha256 {checksum}")
        return url, checksum

    with concurrent.futures.ThreadPoolExecutor(max_workers=len(unique_urls) or 1) as pool:
        checksum_by_url = dict(check for check in pool.map(fetch, unique_urls) if check is not None)

    if failed or len(checksum_by_url) != len(unique_urls):
        return None

    for url, sha_index in targets:
        lines[sha_index] = SHA256_LINE.sub(f'sha256 "{checksum_by_url[url]}"', lines[sha_index])
    return "\n".join(lines)


def update_formula(path: str) -> Result:
    """Check one formula and rewrite it if upstream moved.

    Never raises: a formula that cannot be checked is reported, not fatal.
    """
    result = Result(path=path)
    original = Path(path).read_text()
    if re.search(r'livecheck\s+do\s+skip\s+"', original):
        result.notices.append(f"{path}: livecheck skipped; update manually")
        return result

    try:
        download_url = URL_LINE.search(original)
        homepage = re.search(r'homepage "([^"]+)"', original)
        repo = None
        for candidate in (homepage.group(1) if homepage else None, download_url.group(1) if download_url else None):
            if candidate and (match := GITHUB_SLUG.search(candidate)):
                repo = match.group(1)
                break

        current = None
        for pattern in (CURRENT_VERSION, TAG_VERSION, DOWNLOAD_VERSION):
            if match := pattern.search(original):
                current = match.group(1)
                break
        if current is None:
            result.warnings.append(f"{path}: could not determine current version")
            return result

        download_urls = [m.group(1) for m in URL_LINE.finditer(original)]
        release_assets = list(
            dict.fromkeys(
                url.rsplit("/", 1)[-1]
                for url in download_urls
                if "/releases/download/" in url
            )
        )
        uses_github_releases = bool(re.search(r"strategy\s+:github_releases", original))
        latest = None
        if repo and release_assets:
            latest = newest_asset_version(repo, release_assets, current)
            if latest is None:
                result.warnings.append(f"{path}: no release ships all assets {', '.join(release_assets)}")
        elif repo and uses_github_releases:
            latest = newest_release_version(repo)
            if latest is None:
                result.warnings.append(f"{path}: no GitHub release found for {repo}")
        elif repo:
            latest = newest_tag(repo)
            if latest is None:
                result.warnings.append(f"{path}: could not determine latest for {repo}")
        else:
            result.warnings.append(f"{path}: could not determine git repository URL")
        if latest is None:
            return result

        result.notices.append(f"{path}: current={current} latest={latest}")
        if latest == current:
            return result

        updated = CURRENT_VERSION.sub(f'version "{latest}"', original)
        carried = re.compile(re.escape(current))
        updated = "\n".join(
            carried.sub(latest, line) if VERSION_LINE.match(line) else line for line in updated.split("\n")
        )
        updated_source = refresh_checksums(updated, latest, result.warnings)
        if updated_source is None:
            result.warnings.append(f"{path}: failed to refresh checksums for v{latest}, leaving unchanged")
            return result
        updated = updated_source

        if updated != original:
            Path(path).write_text(updated)
            result.summary = f"{path}: v{current} -> v{latest}"
    except Exception as error:  # noqa: BLE001 - one bad formula must not stop the rest
        result.warnings.append(f"{path}: {error}")
    return result


def main() -> None:
    formulas = sorted(str(path) for path in Path(FORMULA_DIR).glob("*.rb"))
    with concurrent.futures.ThreadPoolExecutor(max_workers=CONCURRENCY) as pool:
        results = sorted(pool.map(update_formula, formulas), key=lambda result: result.path)

    for result in results:
        for message in result.notices:
            print(f"::notice::{message}")
        for message in result.warnings:
            print(f"::warning::{message}")

    notices = sum(len(result.notices) for result in results)
    warnings = sum(len(result.warnings) for result in results)
    print(f"checked {len(formulas)} formulas, {notices} notices, {warnings} warnings")

    changed = [result.summary for result in results if result.summary is not None]
    if not changed:
        return

    github_output = os.environ.get("GITHUB_OUTPUT")
    if github_output is not None:
        Path(github_output).write_text("updated=true\n")
    Path(SUMMARY_FILE).write_text("\n".join(changed) + "\n")
    print("\n".join(changed))


if __name__ == "__main__":
    sys.exit(main())