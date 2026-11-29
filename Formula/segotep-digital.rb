class SegotepDigital < Formula
  desc "Driver and daemon for Segotep Ice Moon / Digital series AIO CPU coolers"
  homepage "https://github.com/Delnegend/segotep-digital"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_releases
  end

  head do
    url "https://github.com/Delnegend/segotep-digital.git", branch: "main"
    depends_on "rust" => :build
  end

  on_intel do
    url "https://github.com/Delnegend/segotep-digital/releases/download/v1.1.7/segotep-digital-1.1.7-x86_64-unknown-linux-musl.tar.xz"
    sha256 "0d57e6f33b3a7fcff5f67255a2eda615a59e4eb701f4b1e1b301afc4c6ee2f0b"
  end

  on_arm do
    url "https://github.com/Delnegend/segotep-digital/releases/download/v1.1.7/segotep-digital-1.1.7-aarch64-unknown-linux-musl.tar.xz"
    sha256 "31c329c7bbcd771399f9104c0413d77a22463308c7342c87c9c7394e42dc9bea"
  end

  depends_on :linux

  service do
    # `opt_bin` survives `brew upgrade`, which `bin` does not.
    run [opt_bin/"segotep-digital", "--interval-ms", "1000"]
    # The shipped unit uses Restart=always with a 3s delay: the daemon is
    # expected to outlive cooler sleep and power-cycle events.
    keep_alive true
    restart_delay 3
    working_dir HOMEBREW_PREFIX
    log_path var/"log/segotep-digital.log"
    error_log_path var/"log/segotep-digital.error.log"
  end

  def install
    if build.head? || File.exist?("Cargo.toml")
      system "cargo", "install", *std_cargo_args
      pkgshare.install "udev/99-segotep.rules" if File.exist?("udev/99-segotep.rules")
      pkgshare.install "systemd/segotep-digital.service" if File.exist?("systemd/segotep-digital.service")
    else
      bin.install "segotep-digital"
      pkgshare.install "99-segotep.rules" if File.exist?("99-segotep.rules")
      pkgshare.install "segotep-digital.service" if File.exist?("segotep-digital.service")
    end
  end

  def caveats
    <<~EOS
      Install the udev rule if your user cannot access the cooler's HID device:

        sudo cp #{opt_pkgshare}/99-segotep.rules /etc/udev/rules.d/
        sudo udevadm control --reload-rules && sudo udevadm trigger

      Run in the foreground (Ctrl+C to stop):

        segotep-digital -v

      Or as a managed background service:

        brew services start segotep-digital

      Follow the logs with:

        tail -f #{var}/log/segotep-digital.log

      Only one daemon may drive the display at a time: a second instance opens
      the same HID device without complaining, so stop any existing unit before
      starting this one.
    EOS
  end

  test do
    assert_match "segotep-digital #{version}", shell_output("#{bin}/segotep-digital --version")
  end
end
