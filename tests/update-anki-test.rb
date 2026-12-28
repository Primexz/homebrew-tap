# Run from the tap root with ruby tests/update-anki-test.rb.
require "digest"
require "fileutils"
require "json"
require "open3"
require "rbconfig"
require "tmpdir"

VARIANTS = %w[client full].freeze
FORMULAE = VARIANTS.map { |variant| "Formula/anki-#{variant}.rb" }.freeze
SCRIPT = "scripts/update-anki.rb"
RELEASE = /^  (?:# Anki release|stable do\n.*?^  end)$/m
TARGETS = %w[aarch64-apple-darwin aarch64-unknown-linux-gnu x86_64-unknown-linux-gnu]

def manifest(tag, semantic: true)
  build = JSON.generate(commit: "a" * 40, semantic: semantic) + "\n"
  File.write("assets/build.json", build)
  names = VARIANTS.flat_map do |variant|
    archives = TARGETS.map { |target| "anki-#{variant}-#{tag}-#{target}.tar.gz" }
    archives + %w[amd64 arm64].map { |arch| "primexz-anki-#{variant}_#{tag.delete_prefix("v")}_#{arch}.deb" }
  end
  (names + %w[dependencies.spdx.json build.json image.txt]).map do |name|
    digest = Digest::SHA256.hexdigest(name == "build.json" ? build : name)
    "#{digest}  #{name}\n"
  end
end

def update(tag, lines, reject: nil)
  File.write("assets/SHA256SUMS", lines.join)
  before = FORMULAE.map { |path| File.read(path) }
  output, status = Open3.capture2e({ "HOME" => Dir.pwd }, RbConfig.ruby, SCRIPT, tag, "assets")
  after = FORMULAE.map { |path| File.read(path) }
  if reject
    raise "Accepted #{reject}" if status.success?
    raise "Changed formula on #{reject}" unless before == after
  else
    raise "#{tag} failed: #{output}" unless status.success?
  end
  after
end

Dir.mktmpdir do |tmp|
  [*FORMULAE, SCRIPT].each do |file|
    FileUtils.mkdir_p(File.join(tmp, File.dirname(file)))
    FileUtils.cp(file, File.join(tmp, file))
  end
  Dir.chdir(tmp) do
    Dir.mkdir("assets")
    original = FORMULAE.map { |path| File.read(path) }
    major = original.first[/^    version "(\d+)\./, 1].to_i + 1
    older, newer = ["v#{major}.9.0", "v#{major}.10.0"]
    [older, newer].each do |tag|
      lines = manifest(tag)
      result = update(tag, lines)
      VARIANTS.each_with_index do |variant, i|
        block = result[i][RELEASE]
        raise "Missing stable #{tag}" unless block&.include?('stable do') && block.include?(%Q(version "#{tag[1..-1]}"))
        raise "Changed non-release content" unless result[i].sub(RELEASE, "") == original[i].sub(RELEASE, "")
        lines.grep(/ anki-#{variant}-/).each do |line|
          digest, name = line.split
          url = "https://github.com/Primexz/anki/releases/download/#{tag}/#{name}"
          raise "Wrong pin for #{name}" unless block.match?(/url "#{Regexp.escape(url)}"\s+sha256 "#{digest}"/)
        end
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
    VARIANTS.each do |variant|
      lines.grep(/primexz-anki-#{variant}_/).each do |package|
        update(next_tag, lines - [package], reject: "missing package")
        update(next_tag, lines + [package], reject: "duplicate package")
        update(next_tag, lines + [package.sub(/(amd64|arm64)/, "i386")], reject: "unknown package architecture")
      end
      update(next_tag, lines.reject { |line| line.include?("anki-#{variant}") }, reject: "missing variant")
    end
    update(next_tag, manifest(next_tag, semantic: false), reject: "non-semantic build")
    lines = manifest(next_tag)
    File.open("assets/build.json", "a") { |file| file.puts }
    update(next_tag, lines, reject: "tampered build metadata")
    update(next_tag, manifest(next_tag))
  end
end

puts "Anki updater checks passed"
