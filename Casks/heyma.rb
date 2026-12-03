cask "heyma" do
  version "0.6.0"
  sha256 "50407c1db584565c4ef5937c0d5f9aebba3c0d812654c7dd2abe7ad440557b6a"

  url "https://github.com/delorenj/vinyl-client-releases/releases/download/heyma-v#{version}/HeyMa-#{version}-macos-universal.zip"
  name "HeyMa"
  desc "Menu-bar shell for HeyMa: dictation, Vinyl and Phonograph"
  homepage "https://github.com/delorenj/vinyl-client-releases"

  # Client releases (v<ver>, vinyl-server-v<ver>) share this repo; only the
  # heyma-v<ver> tags are the app, whichever release GitHub marks Latest.
  livecheck do
    url :url
    regex(/^heyma-v(\d+(?:\.\d+)+)$/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"] || release["prerelease"]

        release["tag_name"]&.[](regex, 1)
      end
    end
  end

  depends_on macos: :ventura

  app "HeyMa.app"

  # HeyMa hosts the Vinyl client/server LaunchAgents (HeyMa --host). Hand them back
  # to their bare programs before the bundle goes, so no agent points at a deleted
  # binary. An upgrade releases too; reopening HeyMa re-adopts within seconds.
  uninstall early_script: {
              executable:   "#{appdir}/HeyMa.app/Contents/MacOS/HeyMa",
              args:         ["--release-helpers"],
              must_succeed: false,
            },
            quit:         "sh.delo.heyma"

  # The app's own "open at login" agent lives here; the Vinyl client's
  # sh.delo.vinyl.client agent belongs to the client install and is left alone.
  zap trash: [
    "~/Library/LaunchAgents/sh.delo.heyma.plist",
    "~/Library/Preferences/sh.delo.heyma.plist",
  ]

  caveats <<~EOS
    HeyMa drives an installed Vinyl client, which owns the microphone and text
    injection. HeyMa also hosts the client's (and a local server's) LaunchAgent,
    so macOS asks for Microphone, Accessibility and System Events in HeyMa's
    name and the grants survive Python upgrades. Opt out with:
      defaults write sh.delo.heyma hostHelpers -bool false
    If this Mac has no client yet:
      brew install delorenj/tap/vinyl-client
    then follow that formula's caveats to pair it and start its service.

    A Mac that already runs the direct-installer client works as-is; do not add a
    Brew client next to it. If the direct installer put a copy at
    ~/Applications/HeyMa.app, quit it and remove it so only one HeyMa is
    registered. Its "Open HeyMa at login" agent still points at that old copy:
    open the new app's settings and toggle that option off and on again.
  EOS
end
