class AnkiFull < Formula
  desc "Persistent, searchable memory for coding agents"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  stable do
    version "1.2.1"

    on_macos do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.2.1/anki-full-v1.2.1-aarch64-apple-darwin.tar.gz"
        sha256 "f4ac7bd007942bf83de2e121eda1807d5e7fb7b0398545317f8f26754518f82b"
      end
    end

    on_linux do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.2.1/anki-full-v1.2.1-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "f69178172bac88c678781de9fe6f030eab2957b85c4e72fe675f4bd52638e6da"
      end
      on_intel do
        url "https://github.com/Primexz/anki/releases/download/v1.2.1/anki-full-v1.2.1-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "ea4a30fafad7d24a4ca1ab0b29f54c81ca624e41c24c65248786931eec660cdd"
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
