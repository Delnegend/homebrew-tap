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

    # The archive ships only the binary, so the icon is written here: the shield
    # with a check mark that the app's own header draws, on a dark tile.
    icon_path = prefix/"share/icons/hicolor/scalable/apps/ztna-gui.svg"
    icon_path.dirname.mkpath
    icon_path.write <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">
        <rect width="256" height="256" rx="56" fill="#0f1722"/>
        <g transform="translate(44 44) scale(7)" fill="none" stroke="#34d399" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/>
          <path d="m9 12 2 2 4-4"/>
        </g>
      </svg>
    SVG

    # `opt_bin` survives `brew upgrade`, which the Cellar path does not. The
    # window class matches `StartupWMClass` only once the app sets its window id.
    desktop = prefix/"share/applications/ztna-gui.desktop"
    desktop.dirname.mkpath
    desktop.write <<~DESKTOP
      [Desktop Entry]
      Type=Application
      Name=ZTNA
      GenericName=Zero Trust Network Access client
      Comment=Reach your organization's private apps through Viettel Mobility Suite
      Exec="#{opt_bin}/ztna-gui"
      Icon=ztna-gui
      Terminal=false
      StartupNotify=true
      StartupWMClass=ztna-gui
      Categories=Network;Security;
      Keywords=ZTNA;SDP;VPN;Mobility Suite;
    DESKTOP
  end

  # Homebrew publishes the desktop entry and icon into the prefix's share
  # directory but does not tell the caches desktop environments read about
  # them, so the menu entry shows up with a blank icon or not at all: GNOME
  # needs the icon cache and desktop database refreshed, while KDE Plasma keeps
  # its own menu cache (ksycoca) that only `kbuildsycoca` rebuilds. Homebrew's
  # own `update_gtk_icon_cache` and `update_desktop_database` steps need the
  # `gtk+3` and `desktop-file-utils` formulae installed, so run whichever tools
  # PATH offers and never fail an install over a missing one.
  post_install_steps do
    run "gtk-update-icon-cache", args: ["-qtf", "{{HOMEBREW_PREFIX}}/share/icons/hicolor"], must_succeed: false
    run "update-desktop-database", args: ["{{HOMEBREW_PREFIX}}/share/applications"], must_succeed: false
    run "kbuildsycoca6", must_succeed: false
    run "kbuildsycoca5", must_succeed: false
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

      The menu entry and its icon ship with the app, and Homebrew links them into
      `#{HOMEBREW_PREFIX}/share`. That directory is not on any desktop
      environment's default search path, so the entry stays invisible until it is
      published somewhere that is. Point the links at the prefix rather than at
      the Cellar, because `brew upgrade` repoints the prefix links but leaves a
      Cellar link dangling once it prunes the old version:

        mkdir -p ~/.local/share/applications ~/.local/share/icons/hicolor/scalable/apps
        ln -sfn #{HOMEBREW_PREFIX}/share/applications/ztna-gui.desktop ~/.local/share/applications/ztna-gui.desktop
        ln -sfn #{HOMEBREW_PREFIX}/share/icons/hicolor/scalable/apps/ztna-gui.svg ~/.local/share/icons/hicolor/scalable/apps/ztna-gui.svg

      `~/.local/share` is the default `XDG_DATA_HOME`, which every desktop
      environment already scans, so this needs no logout. Remove the two links
      again when uninstalling. On KDE Plasma, run `kbuildsycoca6 || kbuildsycoca5`
      if the entry is still missing.
    EOS
  end

  test do
    # No `--version`: running the binary opens the window, so check it is installed.
    assert_path_exists bin/"ztna-gui"
    assert_predicate bin/"ztna-gui", :executable?
  end
end
