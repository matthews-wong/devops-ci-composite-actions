.PHONY: validate lint-actions lint-shell install-tools

# Run all local validation checks.
validate: lint-actions lint-shell
	@echo "✓ All checks passed."

# yamllint on all GitHub Actions YAML.
lint-actions:
	@command -v yamllint >/dev/null 2>&1 || { echo "yamllint not found — pip install yamllint"; exit 1; }
	yamllint -c .yamllint.yml \
	  .github/actions/setup-node/action.yml \
	  .github/actions/lint-check/action.yml \
	  .github/actions/post-summary/action.yml \
	  .github/workflows/ci.yml \
	  .github/workflows/release.yml

# shellcheck on any .sh files.
lint-shell:
	@command -v shellcheck >/dev/null 2>&1 || { echo "shellcheck not found — install via package manager"; exit 1; }
	@find . -name '*.sh' -not -path './.git/*' | xargs -r shellcheck

# actionlint on workflow files.
lint-workflow:
	@command -v actionlint >/dev/null 2>&1 || { echo "actionlint not found — see README"; exit 1; }
	actionlint

# Install actionlint to ~/.local/bin (Linux/macOS).
install-tools:
	pip install yamllint==1.35.1
	curl -sL https://raw.githubusercontent.com/rhysd/actionlint/main/scripts/download-actionlint.bash \
	  | bash -s -- 1.7.7
	mv actionlint ~/.local/bin/
	@echo "Tools installed. Add ~/.local/bin to PATH if needed."
