class AnkiClient < Formula
  desc "Remote CLI, MCP and hooks for Anki memory servers"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  stable do
    version "1.2.1"

    on_macos do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.2.1/anki-client-v1.2.1-aarch64-apple-darwin.tar.gz"
        sha256 "2f357c77f1274ac8aedb5a9a1c8721e4030211e8c012d7a3a7c88b076d5961f1"
      end
    end

    on_linux do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.2.1/anki-client-v1.2.1-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "f4e2bf682d118e8ea8b96f27aca85dc53f81c63d75b69aa8a2e36547ce4a0372"
      end
      on_intel do
        url "https://github.com/Primexz/anki/releases/download/v1.2.1/anki-client-v1.2.1-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "63876ae8e3a46140eda5a1a3379f6f86a59771ab8a25489bdc6abaf0a6bbd1aa"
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
