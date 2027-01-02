class Stencil < Formula
  desc "Validate and sync repository facades and configuration"
  homepage "https://github.com/Delnegend/stencil"
  url "https://github.com/Delnegend/stencil/releases/download/v1.8.1/stencil-1.8.1-x86_64-unknown-linux-musl.tar.xz"
  sha256 "875188b3c777d45e940a615fc65ebed0f874aaeae2bf3c101d3a5a23cab98f35"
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
