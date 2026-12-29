require_relative "../lib/brave_origin"

class BraveOrigin < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" build)"
  homepage "https://brave.com/"
  license "MPL-2.0"

  # Upstream ships every stable release for both architectures.
  on_intel do
    url "https://github.com/brave/brave-browser/releases/download/v1.102.73/brave-origin-1.102.73-linux-amd64.zip"
    sha256 "49971e3e267739d0b509d7a8eedf5427aa04f78d9bc00a52adc8f9cc1b672e1c"
  end

  on_arm do
    url "https://github.com/brave/brave-browser/releases/download/v1.102.73/brave-origin-1.102.73-linux-arm64.zip"
    sha256 "df93f7bfdb30f59256c5b58b69fe0dc908003f08c7de8a296f18c8042f8cdf7e"
  end

  channel "brave-origin"

  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin --version")
  end
end
