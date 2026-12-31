class ZtnaGui < Formula
  desc "Desktop client for Viettel Mobility Suite (ZTNA/SDP)"
  homepage "https://github.com/Vessel9457/ztna-agent"
  url "https://github.com/Vessel9457/ztna-agent/releases/download/v0.6.0/ztna-gui-0.6.0-x86_64-unknown-linux-gnu.tar.xz"
  sha256 "afe83c8560d7064c3b7c0abcb3147c3ffc645e4620f98eefe68afe547ddfa626"
  license :cannot_represent

  livecheck do
    url :stable
    strategy :github_releases
  end

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "ztna-gui"
  end

  def caveats
    <<~EOS
      ztna-gui links against the system's graphics and input libraries, which
      Homebrew does not provide. On Debian or Ubuntu:

        sudo apt install libxcb1 libxkbcommon0 libxkbcommon-x11-0 libwayland-client0 \\
          libfontconfig1 libvulkan1 mesa-vulkan-drivers

      Turning the connection on starts route mode, which needs the CAP_NET_ADMIN
      capability, not root. Grant it once to the installed binary, and again
      after every upgrade (a new version is a new file):

        sudo setcap cap_net_admin+ep "$(readlink -f #{opt_bin}/ztna-gui)"
    EOS
  end

  test do
    # No `--version`: running the binary opens the window, so check it is installed.
    assert_path_exists bin/"ztna-gui"
    assert_predicate bin/"ztna-gui", :executable?
  end
end
