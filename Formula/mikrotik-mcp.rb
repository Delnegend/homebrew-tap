class MikrotikMcp < Formula
  desc "MCP server for managing MikroTik routers through the RouterOS API"
  homepage "https://github.com/Delnegend/mikrotik-mcp-server"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_releases
  end

  head do
    url "https://github.com/Delnegend/mikrotik-mcp-server.git", branch: "master"
    depends_on "go" => :build
  end

  # Prebuilt binaries ship for Linux x64 and Windows x64 only. Every other
  # platform builds from the source tag, so the formula and the release
  # assets cannot disagree about what exists.
  on_macos do
    url "https://github.com/Delnegend/mikrotik-mcp-server/archive/refs/tags/v0.4.5.tar.gz"
    sha256 "9e89e035b29eee0967d32164ecb9c40aba4d1c1e466c4dd23bbc9386e3b37ca4"
    depends_on "go" => :build
  end

  on_linux do
    on_arm do
      url "https://github.com/Delnegend/mikrotik-mcp-server/archive/refs/tags/v0.4.5.tar.gz"
      sha256 "9e89e035b29eee0967d32164ecb9c40aba4d1c1e466c4dd23bbc9386e3b37ca4"
      depends_on "go" => :build
    end
    on_intel do
      url "https://github.com/Delnegend/mikrotik-mcp-server/releases/download/v0.4.5/mikrotik-mcp-0.4.5-linux-amd64.tar.xz"
      sha256 "2cf74fe1cd38ad48f95dec64eb17860de337873223e574f97c607906cf53d9cd"
    end
  end

  def install
    if build.head? || File.exist?("go.mod")
      ldflags = "-s -w -X main.version=#{version}"
      system "go", "build", *std_go_args(ldflags: ldflags), "."
      if File.directory?("cmd/rosbackup")
        system "go", "build", *std_go_args(output: bin/"rosbackup", ldflags: ldflags), "./cmd/rosbackup"
      end
    else
      bin.install "mikrotik-mcp"
      bin.install "rosbackup" if File.exist?("rosbackup")
    end
  end

  test do
    assert_match "mikrotik-mcp #{version}", shell_output("#{bin}/mikrotik-mcp -version")
  end
end
