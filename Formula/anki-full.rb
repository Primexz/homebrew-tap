class AnkiFull < Formula
  desc "Persistent, searchable memory for coding agents"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  stable do
    version "1.1.0"

    on_macos do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.1.0/anki-full-v1.1.0-aarch64-apple-darwin.tar.gz"
        sha256 "150de469f574cfee64928df089bb8040a6b2f89566c87f7121af5954be6a17cc"
      end
    end

    on_linux do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.1.0/anki-full-v1.1.0-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "48b5ce5d86bb30c9727ef47deaf49d85cf6ed374e7eac37e5cdc4fc301e05148"
      end
      on_intel do
        url "https://github.com/Primexz/anki/releases/download/v1.1.0/anki-full-v1.1.0-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "194c4e2366e9dd5631b2edf6843d8e067d418096344bfc6376e12f6b9400f0e4"
      end
    end
  end

  head do
    url "https://github.com/Primexz/anki.git", branch: "master"

    depends_on "cmake" => :build
    depends_on "node@26" => :build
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
      system "cargo", "build", "--locked", "--release", "--bin", "anki-full", "--features", "semantic"
      bin.install "target/release/anki-full"
      notices = buildpath/"web/dist/THIRD-PARTY-NOTICES.txt"
    else
      bin.install "anki-full"
      notices = buildpath/"THIRD-PARTY-NOTICES.txt"
    end
    doc.install notices if notices.file?

    generate_completions_from_executable(bin/"anki-full", "completions")
  end

  service do
    run [opt_bin/"anki-full", "serve"]
    keep_alive true
  end

  test do
    home = testpath/".anki"
    ENV["ANKI_HOME"] = home.to_s
    system bin/"anki-full", "init"
    assert_path_exists home/"config.toml"
    assert_path_exists home/"owner.token"
  end
end
