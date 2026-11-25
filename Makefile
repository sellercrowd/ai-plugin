PLUGIN := sellercrowd
PLUGIN_DIR := plugins/$(PLUGIN)
CONFIG := $(PLUGIN_DIR)/aipm.config.ts
MANIFESTS := $(wildcard $(PLUGIN_DIR)/.*-plugin/plugin.json $(PLUGIN_DIR)/.plugin/plugin.json)
# Version as stamped into the generated manifest by `aipm build`.
CURRENT_VERSION = $(shell node -p "require('./$(PLUGIN_DIR)/.claude-plugin/plugin.json').version")
NEXT_PATCH = $(shell echo $(CURRENT_VERSION) | awk -F. '{print $$1"."$$2"."$$3+1}')

.PHONY: help build check package zip release _preflight _release

help:
	@echo "make build                  Regenerate plugin artifacts"
	@echo "make check                  Validate plugins"
	@echo "make package                Build dist/$(PLUGIN)-<version>.zip"
	@echo "make zip                    Build the zip and reveal it in Finder, for a local upload"
	@echo "make release                Ask for a version, then commit, tag and push it"
	@echo "make release VERSION=x.y.z  Same, without the prompts"

build:
	pnpm exec aipm build

check:
	pnpm exec aipm validate

package: build check
	@rm -rf dist && mkdir -p dist
	@# Zip from inside the plugin dir so manifests sit at the archive root.
	cd $(PLUGIN_DIR) && zip -qr -X ../../dist/$(PLUGIN)-$(CURRENT_VERSION).zip . -x aipm.config.ts
	cp dist/$(PLUGIN)-$(CURRENT_VERSION).zip dist/$(PLUGIN).zip
	@unzip -l dist/$(PLUGIN).zip

# Local shortcut: package, then show the zip in Finder (macOS) so it can be dragged into an upload.
zip: package
	@command -v open >/dev/null && open -R dist/$(PLUGIN).zip || true
	@echo "Built $(CURDIR)/dist/$(PLUGIN).zip"

release: _preflight
ifdef VERSION
	@$(MAKE) --no-print-directory _release VERSION=$(VERSION)
else
	@echo "Current version: $(CURRENT_VERSION)"; \
	printf "New version [$(NEXT_PATCH)]: "; read v; v=$${v:-$(NEXT_PATCH)}; v=$${v#v}; \
	echo "$$v" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$$' || { echo "Version must look like x.y.z"; exit 1; }; \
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
	sed -i.bak -E "s/version: '[^']*'/version: '$(VERSION)'/" $(CONFIG) && rm $(CONFIG).bak
	@grep -q "version: '$(VERSION)'" $(CONFIG) || { echo "Failed to set version in $(CONFIG)"; exit 1; }
	@# aipm validates that each target manifest matches the config, but doesn't rewrite them.
	@for f in $(MANIFESTS); do \
		sed -i.bak -E 's/"version": "[^"]*"/"version": "$(VERSION)"/' $$f && rm $$f.bak; \
		grep -q '"version": "$(VERSION)"' $$f || { echo "Failed to set version in $$f"; exit 1; }; \
	done
	$(MAKE) build check
	git add -A
	git commit -m "Release v$(VERSION)"
	git tag -a "v$(VERSION)" -m "v$(VERSION)"
	git push --atomic origin main "v$(VERSION)"
