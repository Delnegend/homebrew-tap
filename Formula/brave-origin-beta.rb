require_relative "../lib/brave_origin"

class BraveOriginBeta < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" beta build)"
  homepage "https://brave.com/"
  # Upstream ships the arm64 archive for this channel only intermittently
  # (1.98.47 has one, 1.98.48 does not), so beta stays amd64-only until every
  # release carries it.
  url "https://github.com/brave/brave-browser/releases/download/v1.103.53/brave-origin-beta-1.103.53-linux-amd64.zip"
  sha256 "62f0e0633ceb496ac8783680abbde10534f8854a0bc184b2093305f8f80da628"
  license "MPL-2.0"

  channel "brave-origin-beta", arch: "amd64"

  depends_on arch: :x86_64
  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin-beta --version")
  end
end
