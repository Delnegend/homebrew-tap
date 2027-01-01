require_relative "../lib/brave_origin"

class BraveOrigin < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" build)"
  homepage "https://brave.com/"
  license "MPL-2.0"

  # Upstream ships every stable release for both architectures.
  on_intel do
    url "https://github.com/brave/brave-browser/releases/download/v1.102.74/brave-origin-1.102.74-linux-amd64.zip"
    sha256 "07016faae6bc90a716c01edef20ecc3a3c1d5a1b99bb9a7ce48c908c31c703b7"
  end

  on_arm do
    url "https://github.com/brave/brave-browser/releases/download/v1.102.74/brave-origin-1.102.74-linux-arm64.zip"
    sha256 "e886b5f9806f0f55c5c66c91406d468ab6450d29956b3d94714ecb06a0beaafa"
  end

  channel "brave-origin"

  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin --version")
  end
end
