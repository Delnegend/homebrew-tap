class Rsrpc < Formula
  desc "Discord Rich Presence server for Linux and macOS"
  homepage "https://github.com/Delnegend/rsRPC"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_releases
  end

  # macOS builds from the release tag: only linux x64 ships prebuilt.
  on_macos do
    url "https://github.com/Delnegend/rsRPC/archive/refs/tags/v0.30.3.tar.gz"
    sha256 "dd3f4accca8f91ed349b8a6c4e2973309919cb53b15edc7c7212ecbb5a0a4534"
    depends_on "rust" => :build
  end

  on_linux do
    on_intel do
      url "https://github.com/Delnegend/rsRPC/releases/download/v0.30.3/rsrpc-0.30.3-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "40b174610c44fe2cc02f779df9a786e0ca0ca36c96cd91d2f2265120494c86c6"
    end
    # No prebuilt linux-arm64 artifact yet, so build from the release tag.
    on_arm do
      url "https://github.com/Delnegend/rsRPC/archive/refs/tags/v0.30.3.tar.gz"
      sha256 "dd3f4accca8f91ed349b8a6c4e2973309919cb53b15edc7c7212ecbb5a0a4534"
      depends_on "rust" => :build
    end
  end

  service do
    # `opt_bin` survives `brew upgrade`, which `bin` does not.
    run [opt_bin/"rsrpc"]
    # The daemon runs until SIGINT, so keep it alive across crashes.
    keep_alive true
    # A port-1337 conflict is fatal by design and exits non-zero; the backoff
    # keeps a lost startup race from spinning the unit.
    restart_delay 5
    # The IPC socket resolves under $XDG_RUNTIME_DIR, never the working
    # directory, but pin it so nothing inherits the installer's cwd.
    working_dir HOMEBREW_PREFIX
    log_path var/"log/rsrpc.log"
    error_log_path var/"log/rsrpc.error.log"
  end

  def install
    if File.exist?("Cargo.toml")
      # Install crate without std_cargo_args --locked flag.
      cli = Dir["crates/cli", "crates/rsrpc"].first
      system "cargo", "install", "--path", cli, "--root", prefix
      mv bin/"rsrpc-cli", bin/"rsrpc" if (bin/"rsrpc-cli").exist? && !(bin/"rsrpc").exist?
    else
      # Extract binary from release archive wrapper directory.
      binary = Dir["**/rsrpc", "**/rsrpc-cli"].find { |f| File.file?(f) }
      bin.install binary => "rsrpc"
    end
  end

  def caveats
    <<~EOS
      Run it as a managed background service:
        brew services start rsrpc

      Follow the logs with:
        tail -f #{var}/log/rsrpc.log
    EOS
  end

  test do
    # Assert the version, not the binary's own name: older releases still
    # report `rsrpc-cli` there.
    assert_match version.to_s, shell_output("#{bin}/rsrpc --version")
  end
end
