require_relative "../lib/brave_origin"

class BraveOriginNightly < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" nightly build)"
  homepage "https://brave.com/"
  # Upstream ships the arm64 archive for this channel only intermittently
  # (1.99.7 has one, 1.99.9 does not), so nightly stays amd64-only until every
  # release carries it.
  url "https://github.com/brave/brave-browser/releases/download/v1.102.48/brave-origin-nightly-1.102.48-linux-amd64.zip"
  sha256 "b6f69ee79015143b48546700f60ca02a10b4b9ad51edc0b6f3250ac0b4533d53"
  license "MPL-2.0"

  channel "brave-origin-nightly", arch: "amd64"

  depends_on arch: :x86_64
  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin-nightly --version")
  end
end
