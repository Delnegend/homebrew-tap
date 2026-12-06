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
    url "https://github.com/Delnegend/mikrotik-mcp-server/archive/refs/tags/v0.4.6.tar.gz"
    sha256 "ccfd61d372d09b7aa014a0938ae52f5e27a0dbf11688cd5fe982bde1888642f7"
    depends_on "go" => :build
  end

  on_linux do
    on_arm do
      url "https://github.com/Delnegend/mikrotik-mcp-server/archive/refs/tags/v0.4.6.tar.gz"
      sha256 "ccfd61d372d09b7aa014a0938ae52f5e27a0dbf11688cd5fe982bde1888642f7"
      depends_on "go" => :build
    end
    on_intel do
      url "https://github.com/Delnegend/mikrotik-mcp-server/releases/download/v0.4.6/mikrotik-mcp-0.4.6-linux-amd64.tar.xz"
      sha256 "beb164d669c55bb85c056de3d4169e8d8278dc31568b105796862d17eb3b81b8"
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
