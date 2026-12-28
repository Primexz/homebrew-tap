class AnkiClient < Formula
  desc "Remote CLI, MCP and hooks for Anki memory servers"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  # Anki release

  head do
    url "https://github.com/Primexz/anki.git", branch: "master"

    depends_on "rust" => :build
  end

  on_macos do
    depends_on arch: :arm
  end

  def install
    if build.head?
      system "cargo", "build", "--locked", "--release", "-p", "anki-client"
      bin.install "target/release/anki-client"
    else
      bin.install "anki-client"
    end
    generate_completions_from_executable(bin/"anki-client", "completions")
  end

  test do
    ENV["ANKI_HOME"] = (testpath/".anki-client").to_s
    assert_match "--token-stdin", shell_output("#{bin}/anki-client connect --help")
    assert_match "agent.token", shell_output("#{bin}/anki-client project list 2>&1", 1)
    refute_path_exists testpath/".anki-client/owner.token"
  end
end
