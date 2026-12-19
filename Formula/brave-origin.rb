require_relative "../lib/brave_origin"

class BraveOrigin < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" build)"
  homepage "https://brave.com/"
  license "MPL-2.0"

  # Upstream ships every stable release for both architectures.
  on_intel do
    url "https://github.com/brave/brave-browser/releases/download/v1.102.72/brave-origin-1.102.72-linux-amd64.zip"
    sha256 "784deed33eb89d1e8779f65c03afd913d064128ea115678a0951cab917d5567c"
  end

  on_arm do
    url "https://github.com/brave/brave-browser/releases/download/v1.102.72/brave-origin-1.102.72-linux-arm64.zip"
    sha256 "ce3784ad5423ee0c383fa14ef7b5e05c956ea1958426363292fa225804e74e52"
  end

  channel "brave-origin"

  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin --version")
  end
end
