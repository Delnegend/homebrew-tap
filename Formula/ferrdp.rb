class Ferrdp < Formula
  desc "Pure-Rust Wayland RDP server with H.264 EGFX video and PipeWire audio"
  homepage "https://github.com/Delnegend/ferrdp"
  url "https://github.com/Delnegend/ferrdp/releases/download/v0.1.0/ferrdp-0.1.0-x86_64-unknown-linux-gnu.tar.xz"
  sha256 "25fd806cbf80d2de9da23da2475e2b678af43e9f5f7969022e9b1b52df5b6f30"
  license any_of: ["LGPL-2.1-only", "LGPL-3.0-only"]

  livecheck do
    url :stable
    strategy :github_releases
  end

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "ferrdp"
  end

  test do
    assert_match "ferrdp #{version}", shell_output("#{bin}/ferrdp --version")
  end
end
