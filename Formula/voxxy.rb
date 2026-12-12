class Voxxy < Formula
  desc "Speak with a Voxxy text-to-speech server; join one with a single-use link"
  homepage "https://github.com/delorenj/voxxy-cli-releases"
  url "https://github.com/delorenj/voxxy-cli-releases/releases/download/v0.2.0/voxxy-cli_0.2.0_macos.tar.gz"
  sha256 "dd360f80ef156794a343aea99db27395c94c73d3941fdcf8be0303e0f86e9a6d"

  depends_on :macos
  depends_on "python@3.13"

  def install
    # Homebrew strips the archive's single root, so arm64/ and x86_64/ sit directly under buildpath.
    arch = Hardware::CPU.arm? ? "arm64" : "x86_64"
    wheels = Dir["#{buildpath}/#{arch}/*.whl"]
    odie "release archive has no #{arch} wheels" if wheels.empty?
    odie "release archive is missing the voxxy wheel" if wheels.none? { |w| File.basename(w).start_with?("voxxy-") }

    python = formula_opt_bin("python@3.13")/"python3.13"
    system python, "-m", "venv", libexec/"venv"
    system libexec/"venv/bin/python", "-m", "pip", "install", "--no-index", "--no-deps", *wheels
    bin.install_symlink libexec/"venv/bin/voxxy"
  end

  def caveats
    <<~EOS
      Join a Voxxy server with the single-use link you were sent, then speak:
        voxxy join 'https://HOST/join#CODE'
        voxxy speak "hello"

      The key lives in your login Keychain (item "voxxy"); config.toml holds only a reference to it.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/voxxy version")
    # A malformed link is refused before the Keychain, the config or any network call.
    refused = shell_output("#{bin}/voxxy join https://example.invalid/nope 2>&1", 2)
    assert_match "not a join link", refused
    refute_path_exists testpath/".config/voxxy/config.toml"
  end
end
