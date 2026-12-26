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

# True for [<dir>/]**/<file pattern>, the one ** shape the linter expands at
# every depth. It takes <dir> literally and matches <file pattern> against base
# names, and it reads [ and \ differently from bash.
linter_expands_fully() {
  case "$1" in
    '**/'* | *'/**/'*) ;;
    *) return 1 ;;
  esac
  local dir="${1%%'**/'*}" file="${1#*'**/'}"
  case "$dir" in *'*'* | *'?'* | *'['* | *'..'*) return 1 ;; esac
  case "$file" in '' | */* | *'**'* | *'['* | *\\*) return 1 ;; esac
}

args=()
# $paths is split on blanks on purpose so several patterns work. It is
# author-supplied input: never wire paths/scope to untrusted content.
set -f
for pattern in $paths; do
  # One spelling per file: the linter drops repeated paths by string. Collapse //
  # first: stripping "$PWD/" from "$PWD//x" would leave /x.
  while [[ "$pattern" == *//* ]]; do pattern="${pattern%%//*}/${pattern#*//}"; done
  while [[ "$pattern" == */./* ]]; do pattern="${pattern%%/./*}/${pattern#*/./}"; done
  pattern="${pattern#"$PWD"/}"
  while [[ "$pattern" == ./* ]]; do pattern="${pattern#./}"; done
  pattern="${pattern:-.}" # "./" or "$PWD/": still the directory, not nothing.

  # bash expansion: ** acts as *, and a pattern without a match stays as is.
  set +f
  for file in $pattern; do args+=("$file"); done
  set -f
  # Add the pattern itself for the deeper files. The bash matches stay because
  # the linter does not follow symlinked directories.
  if linter_expands_fully "$pattern"; then args+=("$pattern"); fi
done

# -- because a file name may start with -.
exec sky-workflow-lint --format "$format" -- ${args[@]+"${args[@]}"}
