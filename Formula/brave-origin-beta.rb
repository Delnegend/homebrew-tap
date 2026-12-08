require_relative "../lib/brave_origin"

class BraveOriginBeta < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" beta build)"
  homepage "https://brave.com/"
  # Upstream ships the arm64 archive for this channel only intermittently
  # (1.98.47 has one, 1.98.48 does not), so beta stays amd64-only until every
  # release carries it.
  url "https://github.com/brave/brave-browser/releases/download/v1.102.64/brave-origin-beta-1.102.64-linux-amd64.zip"
  sha256 "f1177032b50c43865c70dd2bd5b98019a8f136e9697ed758fc6b6ddfea94e52d"
  license "MPL-2.0"

  channel "brave-origin-beta", arch: "amd64"

  depends_on arch: :x86_64
  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin-beta --version")
  end
end
