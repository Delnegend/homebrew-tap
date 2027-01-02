class Stencil < Formula
  desc "Validate and sync repository facades and configuration"
  homepage "https://github.com/Delnegend/stencil"
  url "https://github.com/Delnegend/stencil/releases/download/v1.8.2/stencil-1.8.2-x86_64-unknown-linux-musl.tar.xz"
  sha256 "8db0ced1c264456860af286f674fa2cb5316d820ef393d3847ccb608fe976f1f"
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
