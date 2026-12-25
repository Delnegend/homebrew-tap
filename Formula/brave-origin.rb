require_relative "../lib/brave_origin"

class BraveOrigin < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" build)"
  homepage "https://brave.com/"
  license "MPL-2.0"

  # Upstream ships every stable release for both architectures.
  on_intel do
    url "https://github.com/brave/brave-browser/releases/download/v1.101.68/brave-origin-1.101.68-linux-amd64.zip"
    sha256 "32ceec792f30572b810dd1d7976fa3039e01117ec94e25af6a665c211812177f"
  end

  on_arm do
    url "https://github.com/brave/brave-browser/releases/download/v1.101.68/brave-origin-1.101.68-linux-arm64.zip"
    sha256 "6bf9123fa6b429cef6dd0b69594961c9a9e607ee23cc2372ece61305ee01e533"
  end

  channel "brave-origin"

  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin --version")
  end
end
