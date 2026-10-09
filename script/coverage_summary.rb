# Prints the line coverage from the last SimpleCov run (coverage/coverage.json) as plain text,
# so it can be appended to an RSpec results file for the evidence log. Example:
#
#   bundle exec rspec ... > rspec_results/US-15/run1_us15.txt
#   ruby script/coverage_summary.rb >> rspec_results/US-15/run1_us15.txt
require "json"

path = File.expand_path("../coverage/coverage.json", __dir__)
abort "No coverage report at #{path}. Run RSpec first." unless File.exist?(path)

report = JSON.parse(File.read(path))
percent = ->(value) { ((value * 100).floor / 100.0).to_s } # truncates like SimpleCov: 72.928 -> 72.92
files = report.fetch("coverage")
total = report.dig("total", "lines")
width = files.keys.map(&:length).max.to_i

puts
puts "SimpleCov (#{report.dig('meta', 'timestamp')})"
puts "Line coverage: #{total['covered']} / #{total['total']} (#{percent.call(total['percent'])}%)"
files.sort.each do |name, file|
  missed = file["lines"].each_with_index.filter_map { |hits, index| index + 1 if hits == 0 }
  line = format("  %-#{width}s  %4d / %-4d (%s%%)", name, file["covered_lines"], file["total_lines"],
                percent.call(file["lines_covered_percent"]))
  line += "  missed lines: #{missed.join(', ')}" if missed.any?
  puts line
end
