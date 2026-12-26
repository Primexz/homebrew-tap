class Anki < Formula
  desc "Persistent, searchable memory for coding agents"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  stable do
    version "1.0.0"

    on_macos do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.0.0/anki-v1.0.0-aarch64-apple-darwin.tar.gz"
        sha256 "2eb35387a90e271842f8ea7d1dd0aaf3e7518fadd84d48629023a9aac3265712"
      end
    end

    on_linux do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.0.0/anki-v1.0.0-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "c70b0ba17e458c42dbbbe512243dacaf97be6fc2146ac6407183a2aeb46c70db"
      end
      on_intel do
        url "https://github.com/Primexz/anki/releases/download/v1.0.0/anki-v1.0.0-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "af66179dee96d698d822b7d81e3a8160dc375a7fadfbaad1019364aeec053819"
      end
    end
  end

  head do
    url "https://github.com/Primexz/anki.git", branch: "master"

    depends_on "cmake" => :build
    depends_on "node@24" => :build
    depends_on "pkgconf" => :build
    depends_on "rust" => :build

    depends_on "openssl@3" => :build if OS.linux?
  end

  on_macos do
    depends_on arch: :arm
  end

  def install
    if build.head?
      cd "web" do
        system "npm", "ci"
        system "npm", "run", "build"
      end
      system "cargo", "build", "--locked", "--release", "--bin", "anki", "--features", "semantic"
      bin.install "target/release/anki"
      notices = buildpath/"web/dist/THIRD-PARTY-NOTICES.txt"
    else
      bin.install "anki"
      notices = buildpath/"THIRD-PARTY-NOTICES.txt"
    end
    doc.install notices if notices.file?

    generate_completions_from_executable(bin/"anki", "completions")
  end

  service do
    run [opt_bin/"anki", "serve"]
    keep_alive true
  end

  test do
    home = testpath/".anki"
    ENV["ANKI_HOME"] = home.to_s
    system bin/"anki", "init"
    assert_path_exists home/"config.toml"
    assert_path_exists home/"owner.token"
  end
end
