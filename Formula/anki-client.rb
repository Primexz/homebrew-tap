class AnkiClient < Formula
  desc "Remote CLI, MCP and hooks for Anki memory servers"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  stable do
    version "1.1.1"

    on_macos do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.1.1/anki-client-v1.1.1-aarch64-apple-darwin.tar.gz"
        sha256 "9693aa5f28523d370b83fc36ca40e7dbf893c7a5116691ea4dfd81c6a3070fc2"
      end
    end

    on_linux do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.1.1/anki-client-v1.1.1-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "24d2d9b4dde6153bf23e3c3b88df42407bd1680b3042daf0996d6a2fa184e1ea"
      end
      on_intel do
        url "https://github.com/Primexz/anki/releases/download/v1.1.1/anki-client-v1.1.1-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "b2f5abf2d9853a3f4820c9b785a33df2dd40b363e206c4a1d7abb9ede9cab417"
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
