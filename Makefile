PLUGIN := sellercrowd
PLUGIN_DIR := plugins/$(PLUGIN)
CONFIG := $(PLUGIN_DIR)/aipm.config.ts
MANIFESTS := $(wildcard $(PLUGIN_DIR)/.*-plugin/plugin.json $(PLUGIN_DIR)/.plugin/plugin.json)
# Scratch copy of the plugin that `make package` zips from, after injecting review.json.
STAGE := dist/stage
# Scratch copy of the repo that `make check` validates.
CHECK_DIR := dist/check
# Committed copy of the plugin that the Claude plugin directory is submitted from (see `publish`).
PUBLISH_DIR := publish/$(PLUGIN)
# Scratch regeneration of that copy, which `make check` diffs against the committed one.
PUBLISH_CHECK_DIR := dist/publish-check

# Writes the published copy into $(1). Both `publish` and the freshness guard in `check` go through
# this, so the guard can never disagree with what the generator produces.
COPY_PUBLISH = rm -rf $(1) && mkdir -p $(1) && \
	rsync -a --exclude aipm.config.ts --exclude review.json $(PLUGIN_DIR)/ $(1)/
# Version as stamped into the generated manifest by `aipm build`.
CURRENT_VERSION = $(shell node -p "require('./$(PLUGIN_DIR)/.claude-plugin/plugin.json').version")
NEXT_PATCH = $(shell echo $(CURRENT_VERSION) | awk -F. '{print $$1"."$$2"."$$3+1}')
# Suggested version: the current one if it hasn't been tagged yet (set with `make bump`),
# otherwise the next patch.
SUGGESTED_VERSION = $(shell git rev-parse -q --verify "refs/tags/v$(CURRENT_VERSION)" >/dev/null && echo $(NEXT_PATCH) || echo $(CURRENT_VERSION))

# Shell fragment: prompt for a version into $$v and check it looks like x.y.z.
define ASK_VERSION
echo "Current version: $(CURRENT_VERSION)"; \
printf "New version [$(SUGGESTED_VERSION)]: "; read v; v=$${v:-$(SUGGESTED_VERSION)}; v=$${v#v}; \
echo "$$v" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$$' || { echo "Version must look like x.y.z"; exit 1; }
endef

.PHONY: help build check check-publish publish package zip bump release _preflight _bump _release

help:
	@echo "make build                  Regenerate plugin artifacts and publish/$(PLUGIN)"
	@echo "make check                  Validate plugins"
	@echo "make publish                Regenerate publish/$(PLUGIN) only"
	@echo "make check-publish          Fail if publish/$(PLUGIN) is out of sync with the source"
	@echo "make package                Build dist/$(PLUGIN)-<version>.zip"
	@echo "make zip                    Build the zip and reveal it in Finder, for a local upload"
	@echo "make bump                   Ask for a version and set it locally (no commit, tag or push)"
	@echo "make bump VERSION=x.y.z     Same, without the prompt"
	@echo "make release                Ask for a version, then commit, tag and push it"
	@echo "make release VERSION=x.y.z  Same, without the prompts"

# `aipm build` validates too, so it runs with the fields aipm rejects (displayName, privacyPolicyUrl)
# stripped from the Claude manifest, which are then set again (also when the build fails, to leave
# the tree as it was).
build:
	@node scripts/claude-extra-fields.mjs $(PLUGIN_DIR) --strip
	@pnpm exec aipm build; status=$$?; node scripts/claude-extra-fields.mjs $(PLUGIN_DIR) && exit $$status
	@$(MAKE) --no-print-directory publish

# Committed copy of the plugin without aipm.config.ts, because the Claude plugin directory only
# accepts Markdown, text, JSON, YAML and images inside a submitted folder and rejects the .ts config
# from an unverified organization, so `publish/$(PLUGIN)` is submitted instead of `$(PLUGIN_DIR)`.
# review.json is left out too: it is OpenAI submission metadata, not part of the Claude plugin.
# Delete this target and the folder once aipm reads its config from the repo root.
publish:
	@# Rebuilt from scratch each time, so a file deleted from the source disappears here too.
	@$(call COPY_PUBLISH,$(PUBLISH_DIR))
	@echo "Regenerated $(PUBLISH_DIR) from $(PLUGIN_DIR)"

# aipm's claude schema rejects displayName and privacyPolicyUrl, which Claude's directory reads from
# the committed manifest (see scripts/claude-extra-fields.mjs), so validate a scratch copy with them
# stripped.
# The copy lives under dist/ so its aipm.config.ts still resolves this repo's node_modules.
check:
	@rm -rf $(CHECK_DIR) && mkdir -p $(CHECK_DIR)
	@# publish/ is a config-less copy of the plugin, so it is left out rather than validated twice.
	@rsync -a --exclude .git --exclude node_modules --exclude dist --exclude publish ./ $(CHECK_DIR)/
	@node scripts/claude-extra-fields.mjs $(CHECK_DIR)/$(PLUGIN_DIR) --strip
	pnpm exec aipm validate $(CHECK_DIR)
	@rm -rf $(CHECK_DIR)
	@$(MAKE) --no-print-directory check-publish

# The Claude directory serves $(PUBLISH_DIR) straight off the default branch, so a copy left stale
# by an edit to $(PLUGIN_DIR) would ship an out-of-date skill and tool descriptions to real users
# with nothing visibly wrong in the repo. Regenerate into a scratch dir and fail on any difference.
# Run this before `build`, not after: `build` rewrites $(PUBLISH_DIR) and would mask the drift.
check-publish:
	@$(call COPY_PUBLISH,$(PUBLISH_CHECK_DIR))
	@diff -r $(PUBLISH_CHECK_DIR) $(PUBLISH_DIR) >/dev/null 2>&1 || { \
		echo; \
		echo "ERROR: $(PUBLISH_DIR) is out of sync with $(PLUGIN_DIR)."; \
		echo "The Claude plugin directory serves $(PUBLISH_DIR) from the default branch,"; \
		echo "so it would ship a stale plugin. Fix it with:"; \
		echo; \
		echo "    make publish && git add $(PUBLISH_DIR)"; \
		echo; \
		echo "Differences (left: regenerated, right: committed):"; \
		diff -r $(PUBLISH_CHECK_DIR) $(PUBLISH_DIR) || true; \
		rm -rf $(PUBLISH_CHECK_DIR); \
		exit 1; \
	}
	@rm -rf $(PUBLISH_CHECK_DIR)
	@echo "$(PUBLISH_DIR) is in sync with $(PLUGIN_DIR)."

package: build check
	@rm -rf dist && mkdir -p $(STAGE)
	@# OpenAI's submission portal wants review test cases under `extensions.com.openai`, but aipm's
	@# codex manifest schema is strict and rejects an `extensions` key, so the block lives in
	@# review.json and is folded into a staging copy of the manifest here. Drop this once aipm
	@# allows the key and keep the cases in the manifest instead.
	cp -R $(PLUGIN_DIR)/. $(STAGE)/
	node scripts/inject-review.mjs $(STAGE)
	@# Zip from inside the staging copy so manifests sit at the archive root.
	cd $(STAGE) && zip -qr -X ../$(PLUGIN)-$(CURRENT_VERSION).zip . -x aipm.config.ts review.json
	cp dist/$(PLUGIN)-$(CURRENT_VERSION).zip dist/$(PLUGIN).zip
	@rm -rf $(STAGE)
	@unzip -l dist/$(PLUGIN).zip

# Local shortcut: package, then show the zip in Finder (macOS) so it can be dragged into an upload.
zip: package
	@command -v open >/dev/null && open -R dist/$(PLUGIN).zip || true
	@echo "Built $(CURDIR)/dist/$(PLUGIN).zip"

# Set the version in the config and every target manifest, then rebuild. Touches no git state.
bump:
ifdef VERSION
	@$(MAKE) --no-print-directory _bump VERSION=$(VERSION)
else
	@$(ASK_VERSION); \
	$(MAKE) --no-print-directory _bump VERSION=$$v
endif

_bump:
	@echo "$(VERSION)" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$$' || { echo "VERSION must look like x.y.z"; exit 1; }
	sed -i.bak -E "s/version: '[^']*'/version: '$(VERSION)'/" $(CONFIG) && rm $(CONFIG).bak
	@grep -q "version: '$(VERSION)'" $(CONFIG) || { echo "Failed to set version in $(CONFIG)"; exit 1; }
	@# aipm validates that each target manifest matches the config, but doesn't rewrite them.
	@for f in $(MANIFESTS); do \
		sed -i.bak -E 's/"version": "[^"]*"/"version": "$(VERSION)"/' $$f && rm $$f.bak; \
		grep -q '"version": "$(VERSION)"' $$f || { echo "Failed to set version in $$f"; exit 1; }; \
	done
	$(MAKE) --no-print-directory build check

release: _preflight
ifdef VERSION
	@$(MAKE) --no-print-directory _release VERSION=$(VERSION)
else
	@$(ASK_VERSION); \
	! git rev-parse -q --verify "refs/tags/v$$v" >/dev/null || { echo "Tag v$$v already exists"; exit 1; }; \
	printf "Release v$$v and push to origin? [y/N] "; read ok; \
	case "$$ok" in [yY]*) ;; *) echo "Aborted"; exit 1;; esac; \
	$(MAKE) --no-print-directory _release VERSION=$$v
endif

# Checks that don't depend on the version, so they run before any prompt.
_preflight:
	@test "$$(git rev-parse --abbrev-ref HEAD)" = main || { echo "Releases are cut from main"; exit 1; }
	@test -z "$$(git status --porcelain)" || { echo "Working tree is not clean"; exit 1; }

_release: _preflight
	@echo "$(VERSION)" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$$' || { echo "VERSION must look like x.y.z"; exit 1; }
	@! git rev-parse -q --verify "refs/tags/v$(VERSION)" >/dev/null || { echo "Tag v$(VERSION) already exists"; exit 1; }
	git pull --ff-only origin main
	$(MAKE) --no-print-directory _bump VERSION=$(VERSION)
	git add -A
	@# A version already committed after `make bump` leaves nothing to commit; just tag it.
	git diff --cached --quiet || git commit -m "Release v$(VERSION)"
	git tag -a "v$(VERSION)" -m "v$(VERSION)"
	git push --atomic origin main "v$(VERSION)"
