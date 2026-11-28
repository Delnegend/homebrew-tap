# frozen_string_literal: true

# Shared body for the Brave Origin channels. The upstream stable, beta and
# nightly releases differ only in the asset name, so each formula declares its
# channel with `channel "brave-origin-beta"` and inherits the rest: the flat
# Chromium tree, the launcher in bin, and the desktop entry.
class BraveOriginFormula < Formula
  # Shared defaults; every channel formula overrides both.
  desc "Brave browser with every feature enabled"
  homepage "https://brave.com/"

  class << self
    attr_reader :channel_name
  end

  # Declares this formula's channel and its livecheck. The asset name carries
  # the version, which is what makes the check work: nightly and beta builds
  # ship under the same plain semantic tags as the stable release, so the
  # newest tag is usually a build this formula does not track.
  def self.channel(name, arch: nil)
    @channel_name = name
    livecheck do
      url "https://github.com/brave/brave-browser/releases"
      strategy :github_releases do |releases|
        BraveOriginFormula.channel_versions(releases, name, arch: arch)
      end
    end
    # Homebrew publishes the desktop entry and icon into the prefix's share
    # directory but does not tell the caches desktop environments read about
    # them, so the menu entry shows up with a blank icon or not at all: GNOME
    # needs the icon cache and mimeinfo database refreshed, while KDE Plasma
    # keeps its own menu cache (ksycoca) that only `kbuildsycoca` rebuilds.
    # These have to be declared per formula: `post_install_steps` marks the
    # class it is called on, and a subclass does not inherit the flag.
    post_install_steps do
      # Homebrew's own `update_gtk_icon_cache` and `update_desktop_database`
      # steps need the `gtk+3` and `desktop-file-utils` formulae installed and
      # fail without them, so run whichever tools PATH offers. Both Plasma 5
      # and 6 rebuilders are attempted because only one exists per system; the
      # `run` step resolves bare names via PATH and a missing tool is not
      # worth failing an install over. The KDE rebuild only picks up entries in
      # directories already on `XDG_DATA_DIRS`. It also runs inside Homebrew's
      # sandbox with an isolated HOME, so on some systems it cannot reach the
      # live session cache and the caveats' manual command is the real fix.
      run "gtk-update-icon-cache", args: ["-qtf", HOMEBREW_PREFIX/"share/icons/hicolor"], must_succeed: false
      run "update-desktop-database", args: [HOMEBREW_PREFIX/"share/applications"], must_succeed: false
      run "kbuildsycoca6", must_succeed: false
      run "kbuildsycoca5", must_succeed: false
    end
  end

  # Highest version that actually ships this channel's Linux archive for the
  # requested architecture (or any architecture when `arch` is nil). Versions are
  # compared numerically; a plain string sort puts 1.9.10 below 1.99.9.
  def self.channel_versions(releases, name, arch: nil)
    arch_pattern = arch ? Regexp.escape(arch) : "[a-z0-9_]+"
    pattern = /\A#{Regexp.escape(name)}-(\d+\.\d+\.\d+)-linux-#{arch_pattern}\.zip\z/
    versions = releases.flat_map do |release|
      release["assets"].to_a.filter_map { |asset| asset["name"][pattern, 1] }
    end
    versions.max_by { Gem::Version.new(it) }
  end

  def channel = self.class.channel_name

  # "brave-origin-nightly" -> "Brave Origin Nightly"
  def display_name = channel.split("-").map(&:capitalize).join(" ")

  # Upstream names the 256px brand logo `product_logo_256.png` for the stable
  # channel and appends the channel with an underscore for the others, e.g.
  # `product_logo_256_beta.png`.
  def logo_file = "product_logo_256#{channel.delete_prefix("brave-origin").tr("-", "_")}.png"

  def install
    # Desktop entry and icon. Homebrew sandboxes installs to the keg, so these
    # land next to the browser and the caveats give the one-line link into
    # `~/.local/share`, which is where desktop environments actually look. The
    # icon is copied before the tree install, which empties the build path.
    icon_path = prefix/"share/icons/hicolor/256x256/apps/#{channel}.png"
    icon_path.dirname.mkpath
    cp logo_file, icon_path

    desktop = prefix/"share/applications/#{channel}.desktop"
    desktop.dirname.mkpath
    desktop.write <<~DESKTOP
      [Desktop Entry]
      Type=Application
      Name=#{display_name}
      GenericName=Web Browser
      Comment=Brave browser with every feature enabled
      Exec="#{opt_prefix}/bin/#{channel}" %U
      Icon=#{channel}
      Terminal=false
      StartupNotify=true
      StartupWMClass=brave-origin
      Categories=Network;WebBrowser;
      MimeType=text/html;text/xml;application/xhtml+xml;x-scheme-handler/http;x-scheme-handler/https;
    DESKTOP

    # The zip unpacks into the build path as a flat Chromium tree: `brave` is
    # the ELF binary, and everything else (locales, .pak files, resources) is
    # looked up relative to it, so the tree has to stay in one directory.
    libexec.install Dir["*"]
    # Prefer Brave's own wrapper script, which sets CHROME_VERSION_EXTRA,
    # GNOME_DISABLE_CRASH_DIALOG, and ensures mimeapps.list exists.
    if (libexec/channel).exist?
      bin.install_symlink libexec/channel
    else
      extra = channel.delete_prefix("brave-origin").delete_prefix("-")
      (bin/channel).write_env_script libexec/"brave", {
        "CHROME_WRAPPER"       => libexec/channel,
        "CHROME_VERSION_EXTRA" => extra.empty? ? "stable" : extra,
      }
    end
  end

  def caveats
    on_linux do
      <<~EOS
        Brave loads the system's Chromium runtime libraries (X11, GTK/glib, NSS,
        Mesa), so it needs a desktop Linux install; the formula only ships the
        browser itself.

        The sandbox helper needs to be a root-owned binary with the set-user-ID
        bit, which Homebrew cannot create inside its prefix. Enable
        unprivileged user namespaces (`sysctl -w kernel.unprivileged_userns_clone=1`)
        or start the browser with `--no-sandbox`.

        The menu entry and its icon ship with the browser, and Homebrew links
        them into `#{HOMEBREW_PREFIX}/share`. That directory is not on any
        desktop environment's default search path, so the entry stays invisible
        until it is published somewhere that is. Point the links at the prefix
        rather than at the Cellar, because `brew upgrade` repoints the prefix
        links but leaves a Cellar link dangling once it prunes the old version:

          mkdir -p ~/.local/share/applications ~/.local/share/icons/hicolor/256x256/apps
          ln -sfn #{HOMEBREW_PREFIX}/share/applications/#{channel}.desktop ~/.local/share/applications/#{channel}.desktop
          ln -sfn #{HOMEBREW_PREFIX}/share/icons/hicolor/256x256/apps/#{channel}.png ~/.local/share/icons/hicolor/256x256/apps/#{channel}.png

        `~/.local/share` is the default `XDG_DATA_HOME`, which every desktop
        environment already scans, so this needs no environment variable and no
        logout. Remove the two links again when uninstalling.

        On KDE Plasma the menu cache also has to be rebuilt for a newly
        published entry to appear; the install already runs `kbuildsycoca`, but
        run it by hand if the entry is still missing:

          kbuildsycoca6 || kbuildsycoca5

        Adding the prefix to `XDG_DATA_DIRS` publishes the desktop files of every
        other brew formula too, but not on a host with Flatpak installed: the
        `60-flatpak` user environment generator resets `XDG_DATA_DIRS` after
        `environment.d` has been read. Confirm before relying on it with

          systemctl --user show-environment | grep XDG_DATA_DIRS

        All three channels share one profile directory,
        `~/.config/BraveSoftware/Brave-Origin`. Start them with separate
        `--user-data-dir` arguments if you want to keep them apart.
      EOS
    end
  end
end
