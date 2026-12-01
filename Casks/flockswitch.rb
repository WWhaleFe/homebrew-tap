cask "flockswitch" do
  version "2.5.2"
  sha256 "d82a2beb54c6eb69ae9ccd32c4903ff7377d39d607a2433fa59dd863d4f9e6b3"

  url "https://github.com/WWhaleFe/flockswitch-mac/releases/download/v#{version}/flockswitch-macos-arm64-#{version}.zip"
  name "flockswitch"
  desc "Share mouse and keyboard across computers, with Logitech Easy-Switch"
  homepage "https://github.com/WWhaleFe/flockswitch-mac"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on :macos

  app "flockswitch/flockswitch.app"
  binary "#{appdir}/flockswitch.app/Contents/MacOS/flockswitch"

  # flockswitch is not notarized: without this macOS stops every new version until
  # "Open Anyway" is chosen again.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/flockswitch.app"], must_succeed: false
  end

  # Only when uninstalling. On an upgrade the running copy notices the new version,
  # starts it and hands over. On SIGTERM it puts the mouse buttons back and quits; a copy
  # started at login runs under its own launchd label, which `signal` cannot find.
  uninstall launchctl: "flockswitch",
            signal:    ["TERM", "io.github.wwhalefe.flockswitch"]

  zap trash: [
    "~/Library/Application Support/flockswitch",
    "~/Library/LaunchAgents/flockswitch.plist",
  ]

  caveats <<~EOS
    A new version shows up after `brew update`:
      brew update && brew upgrade --cask flockswitch

    If flockswitch is not in the menu bar after an upgrade, open it from Applications.
  EOS
end
