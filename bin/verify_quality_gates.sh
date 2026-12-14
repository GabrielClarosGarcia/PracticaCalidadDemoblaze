#!/usr/bin/env bash
set -euo pipefail

SUITE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SUITE_ROOT"

echo "==> [1/3] RuboCop (CC <= 3, style & complexity gates)"
bundle exec rubocop

echo "==> [2/3] RSpec + SimpleCov (>= 80%) + Architecture Fitness Functions"
bundle exec rspec

echo "==> [3/3] Cucumber headless dry-run (all steps defined)"
bundle exec cucumber -p headless --dry-run --strict-undefined

echo "ALL QUALITY GATES PASSED"
