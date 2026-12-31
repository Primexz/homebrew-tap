class AnkiClient < Formula
  desc "Remote CLI, MCP and hooks for Anki memory servers"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  stable do
    version "1.2.0"

    on_macos do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.2.0/anki-client-v1.2.0-aarch64-apple-darwin.tar.gz"
        sha256 "ef8f2ee654207598b3e7bc5079e95d583b4dc0680c45f78ef870d4cb60016bca"
      end
    end

    on_linux do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.2.0/anki-client-v1.2.0-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "cae8127604ed7eb496f9df22e4d20e297db56e7cfb8e2c7ee8315c9e8291c01a"
      end
      on_intel do
        url "https://github.com/Primexz/anki/releases/download/v1.2.0/anki-client-v1.2.0-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "97471431f39cc3bb33b137aa81aacb88e0b9142b3f2ebde6807411f31d1b35ab"
      end
    end
  end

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
