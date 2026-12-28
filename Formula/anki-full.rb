class AnkiFull < Formula
  desc "Persistent, searchable memory for coding agents"
  homepage "https://github.com/Primexz/anki"
  license "MIT"

  # Anki release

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
