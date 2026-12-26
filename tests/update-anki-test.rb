# Run from the tap root with ruby tests/update-anki-test.rb.
require "digest"
require "fileutils"
require "json"
require "open3"
require "rbconfig"
require "tmpdir"

FORMULA = "Formula/anki.rb"
SCRIPT = "scripts/update-anki.rb"
RELEASE = /^  (?:# Anki release|stable do\n.*?^  end)$/m
TARGETS = %w[aarch64-apple-darwin aarch64-unknown-linux-gnu x86_64-unknown-linux-gnu]

def manifest(tag, semantic: true, packages: false)
  build = JSON.generate(commit: "a" * 40, semantic: semantic) + "\n"
  File.write("assets/build.json", build)
  names = TARGETS.map { |target| "anki-#{tag}-#{target}.tar.gz" }
  names.concat(%w[amd64 arm64].map { |arch| "primexz-anki_#{tag.delete_prefix("v")}_#{arch}.deb" }) if packages
  (names + %w[dependencies.spdx.json build.json image.txt]).map do |name|
    digest = Digest::SHA256.hexdigest(name == "build.json" ? build : name)
    "#{digest}  #{name}\n"
  end
end

def update(tag, lines, reject: nil)
  File.write("assets/SHA256SUMS", lines.join)
  before = File.read(FORMULA)
  output, status = Open3.capture2e({ "HOME" => Dir.pwd }, RbConfig.ruby, SCRIPT, tag, "assets")
  after = File.read(FORMULA)
  if reject
    raise "Accepted #{reject}" if status.success?
    raise "Changed formula on #{reject}" unless before == after
  else
    raise "#{tag} failed: #{output}" unless status.success?
  end
  after
end

Dir.mktmpdir do |tmp|
  [FORMULA, SCRIPT].each do |file|
    FileUtils.mkdir_p(File.join(tmp, File.dirname(file)))
    FileUtils.cp(file, File.join(tmp, file))
  end
  Dir.chdir(tmp) do
    Dir.mkdir("assets")
    original = File.read(FORMULA)
    major = original[/^    version "(\d+)\./, 1].to_i + 1
    older, newer = ["v#{major}.9.0", "v#{major}.10.0"]
    [older, newer].each do |tag|
      lines = manifest(tag, packages: tag == newer)
      result = update(tag, lines)
      block = result[RELEASE]
      raise "Missing stable #{tag}" unless block&.include?('stable do') && block.include?(%Q(version "#{tag[1..-1]}"))
      raise "Changed non-release content" unless result.sub(RELEASE, "") == original.sub(RELEASE, "")
      lines.first(TARGETS.size).each do |line|
        digest, name = line.split
        url = "https://github.com/Primexz/anki/releases/download/#{tag}/#{name}"
        raise "Wrong pin for #{name}" unless block.match?(/url "#{Regexp.escape(url)}"\s+sha256 "#{digest}"/)
      end
      raise "Not idempotent" unless update(tag, lines) == result
    end

    lines = manifest(newer)
    first, *rest = lines
    update(newer, [first.sub(/^\w+/, "0" * 64), *rest], reject: "changed same-tag hash")
    update(older, manifest(older), reject: "downgrade")

    # Use an unpublished version so the same-tag guard cannot mask invalid input.
    next_tag = "v#{major}.11.0"
    invalid = "#{next_tag}-rc1"
    update(invalid, manifest(invalid), reject: "prerelease tag")
    lines = manifest(next_tag)
    first, *rest = lines
    update(next_tag, [first.sub(/^\w+/, "bad"), *rest], reject: "malformed hash")
    update(next_tag, rest, reject: "missing target")
    update(next_tag, lines + [first.sub("aarch64-apple-darwin", "x86_64-apple-darwin")], reject: "Intel Mac archive")
    update(next_tag, lines + [first], reject: "duplicate target")
    update(next_tag, [first.sub(next_tag, older), *rest], reject: "wrong archive tag")
    paired = manifest(next_tag, packages: true)
    amd64, arm64 = paired.grep(/\.deb$/)
    update(next_tag, lines + [amd64], reject: "amd64 only")
    update(next_tag, lines + [arm64], reject: "arm64 only")
    update(next_tag, paired + [arm64], reject: "duplicate package")
    update(next_tag, paired + [amd64.sub("amd64", "i386")], reject: "unknown package architecture")
    update(next_tag, paired + [amd64.sub("primexz-anki_", "anki_")], reject: "wrong package name")
    update(next_tag, paired + [arm64.sub("anki_", "anki_v")], reject: "tag prefix in package version")
    update(next_tag, paired + [arm64.sub(next_tag.delete_prefix("v"), "0.1.0")], reject: "wrong package version")
    update(next_tag, manifest(next_tag, semantic: false), reject: "non-semantic build")
    lines = manifest(next_tag)
    File.open("assets/build.json", "a") { |file| file.puts }
    update(next_tag, lines, reject: "tampered build metadata")
    update(next_tag, manifest(next_tag))
  end
end

puts "Anki updater checks passed"
