# frozen_string_literal: true

require "digest"
require "json"
require "tempfile"

FORMULA = "Formula/anki.rb"
VERSION = /(?:0|[1-9]\d*)(?:\.(?:0|[1-9]\d*)){2}/
TARGETS = {
  macos: { arm: "aarch64-apple-darwin" },
  linux: { arm: "aarch64-unknown-linux-gnu", intel: "x86_64-unknown-linux-gnu" },
}.freeze

class BuildMetadata < Hash
  def []=(name, value)
    abort "Duplicate build.json field" if key?(name)

    super
  end
end

def stable(version, sums)
  lines = ["  stable do", %(    version "#{version}")]
  TARGETS.each do |os, targets|
    lines << "" << "    on_#{os} do"
    targets.each do |cpu, target|
      file = "anki-v#{version}-#{target}.tar.gz"
      sha = sums.fetch(file) { abort "Missing checksum for #{file}" }
      lines << "      on_#{cpu} do"
      lines << %(        url "https://github.com/Primexz/anki/releases/download/v#{version}/#{file}")
      lines << %(        sha256 "#{sha}")
      lines << "      end"
    end
    lines << "    end"
  end
  (lines << "  end").join("\n")
end

tag, directory = ARGV
unless ARGV.size == 2 && /\Av#{VERSION}\z/.match?(tag) && File.directory?(directory)
  abort "Usage: ruby scripts/update-anki.rb vMAJOR.MINOR.PATCH DIRECTORY"
end
version = tag.delete_prefix("v")

# The caller verifies the SHA256SUMS signature before invoking this script.
files = TARGETS.values.flat_map(&:values).map { |target| "anki-#{tag}-#{target}.tar.gz" }
files.concat(%w[build.json dependencies.spdx.json image.txt])
packages = %w[amd64 arm64].map { |arch| "primexz-anki_#{version}_#{arch}.deb" }
files.concat(packages)
sums = {}
File.binread(File.join(directory, "SHA256SUMS")).each_line(chomp: true) do |line|
  entry = /\A([0-9a-fA-F]{64})  (\S+)\z/.match(line)
  abort "Invalid SHA256SUMS entry" unless entry && files.include?(entry[2])
  abort "Duplicate checksum for #{entry[2]}" if sums.key?(entry[2])

  sums[entry[2]] = entry[1].downcase
end
# Older releases have no Debian packages.
abort "Incomplete Debian package pair" if packages.one? { |file| sums.key?(file) }

build = File.binread(File.join(directory, "build.json"))
abort "Invalid build.json checksum" unless Digest::SHA256.hexdigest(build) == sums["build.json"]
begin
  metadata = JSON.parse(build, object_class: BuildMetadata)
rescue JSON::ParserError
  abort "Invalid build.json"
end
abort "Expected a semantic build" unless metadata.is_a?(Hash) && metadata["semantic"] == true

replacement = stable(version, sums)
abort "Expected a regular formula" unless File.lstat("Formula").directory? && File.lstat(FORMULA).file?
formula = File.binread(FORMULA)
slot = formula.match(/^  (?:# Anki release|stable do\n.*?^  end)$(?=\n+  head do$)/m)
unless slot && formula.scan(/^[ \t]*(?:# Anki release|stable\b|head\b)/).size == 2
  abort "Expected one release slot before head"
end

if slot[0] != "  # Anki release"
  current = slot[0][/^    version "(#{VERSION})"$/, 1]
  published = slot[0].scan(%r{^        url ".*/([^/"]+)"\n        sha256 "([0-9a-f]{64})"$}).to_h
  abort "Unrecognized stable block" unless current && slot[0] == stable(current, published)
  order = version.split(".").map(&:to_i) <=> current.split(".").map(&:to_i)
  abort "Refusing to downgrade" if order.negative?
  exit 0 if slot[0] == replacement
  abort "Refusing to replace published checksums" if order.zero?
end

Tempfile.create("anki", "Formula") do |file|
  file.write(slot.pre_match + replacement + slot.post_match)
  file.chmod(File.stat(FORMULA).mode & 0o777)
  file.close
  File.rename(file.path, FORMULA)
end
