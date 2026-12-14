class Stencil < Formula
  desc "Validate and sync repository facades and configuration"
  homepage "https://github.com/Delnegend/stencil"
  url "https://github.com/Delnegend/stencil/releases/download/v1.7.1/stencil-1.7.1-x86_64-unknown-linux-musl.tar.xz"
  sha256 "42bae88b12989390adf296cc5ee464caf40ec1593777f8e953d48adae95efb59"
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
