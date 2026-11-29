class CommonFacade < Formula
  desc "Validate and generate README.md and LICENSE files from README.yml"
  homepage "https://github.com/Delnegend/common-facade"
  url "https://github.com/Delnegend/common-facade/releases/download/v0.1.4/common-facade-0.1.4-linux-amd64.tar.xz"
  sha256 "065ff1992b25b428a57aced2fc7a982562c04461b8e9b1e969b46f92ae6eedd0"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_releases
  end

  head do
    url "https://github.com/Delnegend/common-facade.git", branch: "main"
    depends_on "go" => :build
  end

  depends_on arch: :x86_64
  depends_on :linux

  def install
    if build.head? || File.exist?("go.mod")
      system "go", "build", *std_go_args(ldflags: "-s -w")
    else
      bin.install "common-facade"
    end
  end

  test do
    assert_match "Usage: common-facade", shell_output("#{bin}/common-facade --help")
  end
end
