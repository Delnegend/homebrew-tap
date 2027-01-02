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
    url "https://github.com/Delnegend/mikrotik-mcp-server/archive/refs/tags/v0.4.7.tar.gz"
    sha256 "5a4e3cb012aca59d6762a6d5f2941fc9a711376d01a73ee6ebb7d9e383bdec1a"
    depends_on "go" => :build
  end

  on_linux do
    on_arm do
      url "https://github.com/Delnegend/mikrotik-mcp-server/archive/refs/tags/v0.4.7.tar.gz"
      sha256 "5a4e3cb012aca59d6762a6d5f2941fc9a711376d01a73ee6ebb7d9e383bdec1a"
      depends_on "go" => :build
    end
    on_intel do
      url "https://github.com/Delnegend/mikrotik-mcp-server/releases/download/v0.4.7/mikrotik-mcp-0.4.7-linux-amd64.tar.xz"
      sha256 "88bca530c7a81cbf8fd592a897ada722ff1ec8037c4d4c7a4c0077b6d98ac719"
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
