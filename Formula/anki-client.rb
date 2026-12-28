class AnkiClient < Formula
  desc "Remote CLI, MCP and hooks for Anki memory servers"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  stable do
    version "1.1.0"

    on_macos do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.1.0/anki-client-v1.1.0-aarch64-apple-darwin.tar.gz"
        sha256 "7f646973502a44ef7a5a52b5067955faedbfddf852f84b7a7e1edc664e3f6012"
      end
    end

    on_linux do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.1.0/anki-client-v1.1.0-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "4341499959be6477bdfa88939c4341b3dd8c72475fe4993b07a590a7dcf3fde1"
      end
      on_intel do
        url "https://github.com/Primexz/anki/releases/download/v1.1.0/anki-client-v1.1.0-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "46cee6b5605af35e4462c2709c5e96d5a8334816b5a9be9ea608d209183e13f7"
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
