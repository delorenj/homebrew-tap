class EarshotListener < Formula
  desc "Plays an assistant's voice notes on this Mac from a private Earshot channel"
  homepage "https://github.com/delorenj/earshot-desktop-releases"
  url "https://github.com/delorenj/earshot-desktop-releases/releases/download/v0.2.1/earshot-listener_0.2.1_macos.tar.gz"
  version "0.2.1"
  sha256 "bd7c8083afebb541074ffa684ac79497beb142415548b01510c379e5746a453e"

  depends_on "ffmpeg"
  depends_on :macos
  depends_on "python@3.13"

  def install
    # Homebrew strips the archive's single root, so arm64/ and x86_64/ sit directly under buildpath.
    arch = Hardware::CPU.arm? ? "arm64" : "x86_64"
    wheels = Dir["#{buildpath}/#{arch}/*.whl"]
    odie "release archive has no #{arch} wheels" if wheels.empty?
    listener = wheels.any? { |w| File.basename(w).start_with?("earshot_linux-") }
    odie "release archive is missing the listener wheel" unless listener

    python = formula_opt_bin("python@3.13")/"python3.13"
    system python, "-m", "venv", libexec/"venv"
    system libexec/"venv/bin/python", "-m", "pip", "install", "--no-index", "--no-deps", *wheels
    bin.install_symlink libexec/"venv/bin/earshot-listener"
  end

  service do
    # Same label as `earshot-listener unit`, so a hand-loaded agent and this service can never both run.
    name macos: "io.automaticai.earshot.listener"
    run [opt_bin/"earshot-listener", "run"]
    keep_alive true
    log_path var/"log/earshot-listener.log"
    error_log_path var/"log/earshot-listener.log"
  end

  def caveats
    <<~EOS
      Join your assistant's speaker channel with the single-use link you were sent, then start listening:
        earshot-listener join 'https://HOST/device#CODE'
        brew services start earshot-listener

      The read-only key lives in your login Keychain (item "earshot-listener"); nothing is written in plain text.
      Notes older than 30 minutes are skipped, so a Mac that was asleep does not replay the day.
      Stop:   brew services stop earshot-listener
      Leave:  earshot-listener disconnect --local-only
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/earshot-listener --version")
    doctor = JSON.parse(shell_output("#{bin}/earshot-listener doctor"))
    assert(doctor["commands"].all? { |c| c["available"] }, doctor.to_s)
    # A malformed link is refused before the Keychain or any network call.
    refused = shell_output("#{bin}/earshot-listener join https://example.invalid/device 2>&1", 1)
    assert_match "not a join link", refused
  end
end
