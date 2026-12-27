# devops-ci-composite-actions

Reusable [composite actions](https://docs.github.com/en/actions/sharing-automations/creating-actions/creating-a-composite-action)
that eliminate copy-paste across GitHub Actions workflows.

## What it demonstrates

Three shareable composite actions live in `.github/actions/`:

| Action | What it does |
|---|---|
| `setup-node` | Checks out the repo, sets up Node.js with the right version, and restores the npm cache keyed on the lockfile |
| `lint-check` | Runs `yamllint` and `shellcheck` over changed files, posts results to the step summary |
| `post-summary` | Renders a structured Markdown summary table from a JSON input and writes it to `$GITHUB_STEP_SUMMARY` |

Two example workflows consume them:

- **`ci.yml`** — runs on every push and PR: checkout → lint → test placeholder
- **`release.yml`** — runs on `v*` tags: checkout → lint → build placeholder → draft release

## How to validate locally

```bash
make validate        # actionlint + yamllint on all workflows and actions
make lint-actions    # yamllint on .github/**/*.yml only
make lint-shell      # shellcheck on any shell scripts
```

Requirements: `actionlint`, `yamllint`, `shellcheck` on `$PATH`.

```bash
# Install actionlint (Linux/macOS)
curl -sL https://raw.githubusercontent.com/rhysd/actionlint/main/scripts/download-actionlint.bash | bash
mv actionlint ~/.local/bin/
```

## Design notes

- Each composite action is self-contained in its own subdirectory under `.github/actions/`.
- Actions pin every step that calls a third-party action by full commit SHA (supply-chain safety).
- The `setup-node` action caches `~/.npm` keyed on OS + Node version + `package-lock.json` hash — the cache is effective even when the lockfile hasn't changed.
- `post-summary` takes a `json-payload` input so callers can build the data, keeping presentation logic in one place.
- Composite actions can be referenced with a relative path (`uses: ./.github/actions/setup-node`) in the same repo, or via a pinned SHA reference from other repos.

## Repository layout

```
.github/
  actions/
    setup-node/        action.yml
    lint-check/        action.yml
    post-summary/      action.yml
  workflows/
    ci.yml
    release.yml
Makefile
.yamllint.yml
.shellcheckrc
```
