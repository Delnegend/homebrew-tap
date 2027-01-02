class RsrpcBridge < Formula
  desc "Wine/Proton IPC bridge connecting Windows games to the host rsRPC socket"
  homepage "https://github.com/Delnegend/rsRPC"
  url "https://github.com/Delnegend/rsRPC/releases/download/v0.30.5/rsrpc-bridge-0.30.5-i686-pc-windows-gnu.zip"
  sha256 "3e364db03f59d5de920a7a7b07c0539254f8cea3fdf849743d7804fadc975de4"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_releases
  end

  depends_on :linux

  def install
    # Locate extracted assets inside the wrapper directory.
    src = File.dirname(Dir["**/bridge.sh"].fetch(0)) + "/"
    # bridge.sh and rsrpc-bridge.exe stay in libexec since the exe runs in Wine.
    libexec.install "#{src}rsrpc-bridge.exe", "#{src}bridge.sh"
    chmod 0755, libexec/"bridge.sh"
  end

  def caveats
    <<~EOS
      Set the Steam launch options of a Proton game to:
        #{opt_prefix}/libexec/bridge.sh %command%
    EOS
  end

  test do
    # Windows binary runs in Wine; assert presence and launcher permissions.
    assert_path_exists libexec/"rsrpc-bridge.exe"
    assert_predicate libexec/"bridge.sh", :executable?
  end
end
