class ZtnaCli < Formula
  desc "Headless client for Viettel Mobility Suite (ZTNA/SDP)"
  homepage "https://github.com/Vessel9457/ztna-agent"
  url "https://github.com/Vessel9457/ztna-agent/releases/download/v0.6.0/ztna-cli-0.6.0-x86_64-unknown-linux-musl.tar.xz"
  sha256 "95bf798c46ae4d17d9826268edd3e5846bbd8c8ab1078dee557ebc2310a889b7"
  license :cannot_represent

  livecheck do
    url :stable
    strategy :github_releases
  end

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "ztna-cli"
  end

  def caveats
    <<~EOS
      Route mode (`ztna-cli connect --route`) needs the CAP_NET_ADMIN capability,
      not root. Grant it once to the installed binary, and again after every
      upgrade (a new version is a new file):

        sudo setcap cap_net_admin+ep "$(readlink -f #{opt_bin}/ztna-cli)"

      Sign in first, then open a tunnel:

        ztna-cli -s <server> auth
        ztna-cli -s <server> connect --socks5
    EOS
  end

  test do
    assert_match "ztna-cli #{version}", shell_output("#{bin}/ztna-cli --version")
  end
end
