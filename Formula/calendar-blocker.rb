class CalendarBlocker < Formula
  desc "Mirror busy time from personal calendars onto one calendar as opaque blocks"
  homepage "https://github.com/jslow421/cal-block"
  # The url and sha256 lines below are rewritten by the update-tap workflow in
  # jslow421/cal-block on each release. Keep them at two-space indent, one per line.
  url "https://github.com/jslow421/cal-block/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license :cannot_represent
  head "https://github.com/jslow421/cal-block.git", branch: "main"

  depends_on xcode: ["16.0", :build]
  depends_on :macos

  skip_clean "libexec"

  def install
    system "scripts/bundle.sh", "--disable-sandbox", "--out", libexec, "--version", version.to_s
    bin.install_symlink libexec/"CalendarBlocker.app/Contents/MacOS/calendar-blocker"
  end

  def caveats
    <<~EOS
      Set up the background agent with:
        calendar-blocker install-agent
      and approve the Calendar access prompt. Because the app is ad-hoc signed,
      calendar access is expected to need re-approval after every upgrade.

      After `brew upgrade`, re-run `calendar-blocker install-agent`.
      Before `brew uninstall`, run `calendar-blocker uninstall-agent`.
      Never use `brew services` for this tool.

      See https://github.com/jslow421/cal-block#readme for configuration.
    EOS
  end

  test do
    app = libexec/"CalendarBlocker.app"
    assert_match version.to_s, shell_output("#{bin}/calendar-blocker --version")
    system "codesign", "--verify", "--deep", "--strict", app

    plist = shell_output("#{bin}/calendar-blocker install-agent --print")
    (testpath/"agent.plist").write plist
    system "plutil", "-lint", testpath/"agent.plist"
    assert_match "<string>dev.jslowik.calendar-blocker</string>", plist
    assert_match "<string>#{HOMEBREW_PREFIX}/opt/calendar-blocker/libexec/", plist
    refute_match "/Cellar/", plist
  end
end
