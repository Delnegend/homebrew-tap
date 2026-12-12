class Stencil < Formula
  desc "Validate and sync repository facades and configuration"
  homepage "https://github.com/Delnegend/stencil"
  url "https://github.com/Delnegend/stencil/releases/download/v1.5.1/stencil-1.5.1-x86_64-unknown-linux-musl.tar.xz"
  sha256 "1a9f1117e11894bc7aa8428acdde794335a8616ec4749b880772d4460ba1d469"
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
