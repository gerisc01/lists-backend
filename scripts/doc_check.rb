#!/usr/bin/env ruby
# Flags docs that point at files that aren't there: relative markdown links, and backticked repo
# paths (`src/...`, `test/...`). Git-ignored paths (runtime data) pass, and paths into
# ../games-lists are checked only when it's cloned.
#
#   ruby scripts/doc_check.rb    every tracked .md file; exits 1 on any dead reference

ROOT = File.expand_path('..', __dir__)
FRONTEND = File.expand_path('../games-lists', ROOT)
REPO_PATH = %r{\A(?:\.\./games-lists/)?(?:src|test|scripts|bin|scenarios|\.agents|\.claude)/[\w./-]*\z}

docs = Dir.chdir(ROOT) { `git ls-files '*.md'`.split("\n") }

# A path in a doc is relative to the doc for links, and to the repo root for backticked paths.
def exists?(from, ref)
  target = File.expand_path(ref.split('#').first, from)
  return true if target.start_with?(FRONTEND + '/') && !Dir.exist?(FRONTEND)
  # Keep a trailing slash: an ignore rule like `data/` matches only folders.
  File.exist?(target) || system('git', 'check-ignore', '-q', target + ref[%r{/\z}].to_s, chdir: ROOT)
end

dead = []
docs.each do |doc|
  File.readlines(File.join(ROOT, doc)).each_with_index do |line, i|
    line.scan(/\]\(([^)\s]+)\)/).flatten.each do |ref|
      next if ref.match?(/\A(https?:|mailto:|#)/)
      dead << "#{doc}:#{i + 1}  link → #{ref}" unless exists?(File.dirname(File.join(ROOT, doc)), ref)
    end
    line.scan(/`([^`\s]+)`/).flatten.each do |ref|
      next unless ref.match?(REPO_PATH)
      dead << "#{doc}:#{i + 1}  path → #{ref}" unless exists?(ROOT, ref)
    end
  end
end

puts dead
exit 1 if dead.any?
puts "doc_check: #{docs.length} docs, no dead references"
