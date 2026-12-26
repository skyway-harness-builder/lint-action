# Skylence Lint Action

GitHub Action that lints [Skylence](https://skylence.io) `.sky` workflow files and annotates pull requests with any findings. Optionally uploads SARIF to the GitHub Security tab.

The action installs [sky-workflow-lint](https://github.com/skyway-harness-builder/workflow-lint), runs it, and turns each finding into an inline PR annotation. The job fails when lint finds problems, so a broken workflow blocks the merge.

## Quick start

Add a workflow at `.github/workflows/sky-lint.yml`:

```yaml
name: Skylence Lint
on: [push, pull_request]
jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6
      - uses: skyway-harness-builder/lint-action@v2
```

That lints `.sky/workflows/` in the checked-out repo against the latest `sky-workflow-lint` release.

## Inputs

| Input | Default | Description |
|-------|---------|-------------|
| `version` | `latest` | `sky-workflow-lint` release tag to install (e.g. `v1.13.1`). `latest` resolves to the newest published release. |
| `scope` | `repo` | `repo` lints `.sky/workflows/` only. `all` lints every `.sky` file under `.sky/`. `**` matches any depth in `<dir>/**/<file pattern>`, unless the file pattern holds `[` or `\` or the dir holds a glob or `..`; those and other `**` shapes follow bash and match one level when a file exists there. Ignored when `paths` is set. |
| `paths` | `` | Explicit files or globs to lint (e.g. `workflows/*.sky`). `**` matches any depth in `<dir>/**/<file pattern>`, unless the file pattern holds `[` or `\` or the dir holds a glob or `..`; those and other `**` shapes follow bash and match one level when a file exists there. Overrides `scope`. Use for repos whose `.sky` files live outside `.sky/workflows/`. |
| `sarif` | `false` | When `true`, generates SARIF 2.1.0 and uploads it to the Security tab. |

## Pinning a version

Pin the linter for reproducible runs:

```yaml
- uses: skyway-harness-builder/lint-action@v2
  with:
    version: v1.13.1
```

## Linting a non-standard layout

If your `.sky` files live outside `.sky/workflows/` (for example a library repo that keeps them in `workflows/`), set `paths`:

```yaml
- uses: skyway-harness-builder/lint-action@v2
  with:
    paths: workflows/*.sky
```

## SARIF upload

To surface findings under Security → Code scanning, grant the permission and enable the input:

```yaml
jobs:
  lint:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      security-events: write
    steps:
      - uses: actions/checkout@v6
      - uses: skyway-harness-builder/lint-action@v2
        with:
          sarif: true
```

## Exit codes

| Code | Meaning |
|------|---------|
| 0 | Clean. No problems. |
| 1 | Lint found one or more problems. |
| 2 | Tool error (bad input, install failure). |

## Annotations

Each finding becomes a GitHub workflow command, whose level is `::notice` for severity `info`, `::warning` for `warning` and `::error` for everything else:

```
::error file=workflow.sky,line=3,title=SKY-WF-002::workflow: name is required
```

Annotations show inline on the PR diff when the file is in the changed set.
