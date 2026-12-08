require_relative "../lib/brave_origin"

class BraveOrigin < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" build)"
  homepage "https://brave.com/"
  license "MPL-2.0"

  # Upstream ships every stable release for both architectures.
  on_intel do
    url "https://github.com/brave/brave-browser/releases/download/v1.101.63/brave-origin-1.101.63-linux-amd64.zip"
    sha256 "b7548bab2bc0d191f11d6e5d6623e2005d35d21db791c4c851ae00815331941e"
  end

  on_arm do
    url "https://github.com/brave/brave-browser/releases/download/v1.101.63/brave-origin-1.101.63-linux-arm64.zip"
    sha256 "f266c6fe97365ff9f7da79ffeed2adae09fedef5a74022533367685c7e2c4032"
  end

  channel "brave-origin"

  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin --version")
  end
end
