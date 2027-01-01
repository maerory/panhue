class Panhue < Formula
  desc "Color and title for every Ghostty pane"
  homepage "https://github.com/maerory/panhue"
  url "https://github.com/maerory/panhue/releases/download/v0.2.1/panhue-0.2.1.zip"
  # Filled in with the release ZIP's checksum before this file goes into the tap
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "MIT"

  depends_on :macos

  def install
    libexec.install "install", "panhue", "core", "ai", "rules", "README.md", "PRIVACY.md"
    bin.install_symlink libexec/"panhue"
  end

  def caveats
    <<~EOS
      Homebrew has only put the panhue command on your PATH. To set up Panhue,
      or to finish an upgrade, run:
        panhue install
      To remove it, run this before brew uninstall:
        panhue uninstall
    EOS
  end

  test do
    assert_match "panhue uninstall", shell_output("#{bin}/panhue help")
  end
end
