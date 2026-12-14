# frozen_string_literal: true

module Demoblaze
  module Architecture
    class FitnessChecker
      STEP_DOM_PATTERN =
        /(?:^|[\s;(])(?:find|all|click_button|click_link|fill_in|visit|within)(?:\s*\(|\s+['":])|\bpage\.\w+/
      SLEEP_PATTERN = /(?:^|[\s;(])(?:Kernel\.)?sleep(?:\s*\(|\s+[\d\w]|\s*$)/
      GHERKIN_SELECTOR_PATTERN = %r{(?:^|\s)#[a-zA-Z][\w-]*|//[a-zA-Z]|(?:css|xpath)=}
      SINGLETON_OR_GLOBAL_PATTERN =
        /(?:^|[\s(,=])(?:include\s+Singleton\b|@@instance\b|def\s+self\.instance\b|\$[a-zA-Z_]\w*)/

      RULES = {
        step_dom_boundary: { pattern: STEP_DOM_PATTERN, ignore_prefix: '#' },
        no_sleep: { pattern: SLEEP_PATTERN, ignore_prefix: '#' },
        gherkin_no_selectors: { pattern: GHERKIN_SELECTOR_PATTERN, ignore_prefix: '#' },
        no_singletons_or_globals: { pattern: SINGLETON_OR_GLOBAL_PATTERN, ignore_prefix: '#' }
      }.freeze

      def initialize(root:)
        raise ArgumentError, 'root must not be nil' if root.nil?

        @root = File.expand_path(root)
      end

      def scan_paths(paths:, rule_name:, allowlist: [])
        rule = RULES.fetch(rule_name)
        excluded = allowlist.to_set
        paths.sort.flat_map { |path| inspect_path(path, rule_name, rule, excluded) }
      end

      private

      def inspect_path(path, rule_name, rule, excluded)
        rel = relative_path(path)
        return [] if excluded.include?(rel)

        check_lines(rel, File.readlines(path, chomp: true), rule_name, rule)
      end

      def check_lines(rel_path, lines, rule_name, rule)
        lines.each_with_index.filter_map do |line, index|
          next unless violating_line?(line, rule)

          "#{rule_name}: #{rel_path}:#{index + 1} - #{line.strip}"
        end
      end

      def violating_line?(line, rule)
        stripped = line.strip
        return false if stripped.empty? || stripped.start_with?(rule[:ignore_prefix])

        rule[:pattern].match?(stripped)
      end

      def relative_path(path)
        File.expand_path(path).delete_prefix("#{@root}/")
      end
    end
  end
end
