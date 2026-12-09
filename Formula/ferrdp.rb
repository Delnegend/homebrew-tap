class Ferrdp < Formula
  desc "Pure-Rust Wayland RDP server with H.264 EGFX video and PipeWire audio"
  homepage "https://github.com/Delnegend/ferrdp"
  url "https://github.com/Delnegend/ferrdp/releases/download/v0.2.1/ferrdp-0.2.1-x86_64-unknown-linux-gnu.tar.xz"
  sha256 "459248df1de9db1dc1a19f02e48c26346060b2a74f576f345867597d82a3c6aa"
  license any_of: ["LGPL-2.1-only", "LGPL-3.0-only"]

  livecheck do
    url :stable
    strategy :github_releases
  end

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "ferrdp"
  end

  service do
    # `opt_bin` survives `brew upgrade`, which `bin` does not.
    run [opt_bin/"ferrdp"]
    keep_alive true
    restart_delay 5
    working_dir HOMEBREW_PREFIX
    log_path var/"log/ferrdp.log"
    error_log_path var/"log/ferrdp.error.log"
  end

  def caveats
    <<~EOS
      Verify your resolved settings (reads ferrdprc or KDE krdpserverrc):

        ferrdp --check-config

      Run it as a managed background service (stop KDE's krdpserver first if
      it is already listening on port 3389):

        brew services start ferrdp

      Follow the logs with:

        tail -f #{var}/log/ferrdp.log
    EOS
  end

  test do
    assert_match "ferrdp #{version}", shell_output("#{bin}/ferrdp --version")
  end
end
