class AnkiFull < Formula
  desc "Persistent, searchable memory for coding agents"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  stable do
    version "1.1.1"

    on_macos do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.1.1/anki-full-v1.1.1-aarch64-apple-darwin.tar.gz"
        sha256 "07421e94c2af78fe731916c90ecaf2e2228579b932ac1da8f9420afaadf4f713"
      end
    end

    on_linux do
      on_arm do
        url "https://github.com/Primexz/anki/releases/download/v1.1.1/anki-full-v1.1.1-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "bd99bb9cf63fe448a89196132e052e8c1303e9c966958652509e1c3b91460545"
      end
      on_intel do
        url "https://github.com/Primexz/anki/releases/download/v1.1.1/anki-full-v1.1.1-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "601fccfaca156001a86820d781004b7d43769b725c6241cb525969872a78fd67"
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
