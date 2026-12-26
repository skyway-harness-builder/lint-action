#!/usr/bin/env bash
# Usage: run-lint.sh <json|sarif>
# Turns SKY_LINT_PATHS / SKY_LINT_SCOPE into linter arguments and runs
# sky-workflow-lint. stdout is the report, the exit code is the linter's.
# Must run on bash 3.2 (macOS runners): no globstar, no mapfile.
format="${1:?usage: run-lint.sh <json|sarif>}"

if [ -n "${SKY_LINT_PATHS:-}" ]; then
  paths="$SKY_LINT_PATHS"
elif [ "${SKY_LINT_SCOPE:-}" = "all" ]; then
  paths=".sky/**/*.sky"
else
  paths=".sky/workflows/*.sky"
fi

# $paths stays unquoted so several patterns split into separate arguments. It is
# author-supplied input: never wire paths/scope to untrusted content.
set -f
exec sky-workflow-lint --format "$format" $paths
