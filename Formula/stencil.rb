class Stencil < Formula
  desc "Validate and sync repository facades and configuration"
  homepage "https://github.com/Delnegend/stencil"
  url "https://github.com/Delnegend/stencil/releases/download/v1.2.0/stencil-1.2.0-x86_64-unknown-linux-musl.tar.xz"
  sha256 "052838f4925b22986e8df9d80382dbaf050f189a2b80f0e58c8200f31dad40b0"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_releases
  end

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "stencil"
  end

  test do
    assert_match "stencil #{version}", shell_output("#{bin}/stencil --version")
  end
end
