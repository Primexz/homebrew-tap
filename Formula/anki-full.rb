class AnkiFull < Formula
  desc "Persistent, searchable memory for coding agents"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  stable do
    version "1.2.0"

    on_macos do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.2.0/anki-full-v1.2.0-aarch64-apple-darwin.tar.gz"
        sha256 "6a9a3e722b7af1b56c3824a3b128a527c59974a7e5dcf0fcf92cad0b44d98b10"
      end
    end

    on_linux do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.2.0/anki-full-v1.2.0-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "964b37d1ef0e3827301f984619d0a9319912f1fba4d5376dc3579085ca771485"
      end
      on_intel do
        url "https://github.com/Primexz/anki/releases/download/v1.2.0/anki-full-v1.2.0-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "23301ffaa9524d8a13637ff5548c4f6df46a4bfe7ce6fff307c683d478781ec2"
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
