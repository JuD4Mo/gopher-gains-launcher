# Shortcuts for the stack and the builds. `make` alone lists them.

APK := gopher-gains-front/dist/gopher-gains.apk

.DEFAULT_GOAL := help
.PHONY: help up down logs test build apk apk-install restore versions

help: ## List the commands
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{ printf "  make %-12s %s\n", $$1, $$2 }'

up: ## Start the whole stack
	docker compose up -d

down: ## Stop the stack (data stays in the volumes)
	docker compose down

logs: ## Follow the API and app logs
	docker compose logs -f backend frontend

test: ## API vet and tests, then app tests (the stack must be up)
	docker compose exec backend sh -c 'go vet ./... && go test ./...'
	docker compose exec frontend npx ng test --watch=false

build: ## Check the app compiles (the stack must be up)
	docker compose exec frontend npx ng build --output-path /tmp/o

apk: ## Build the Android APK in Docker (KEYSTORE=... to sign with your own key)
	sh gopher-gains-front/tools/build-apk.sh
	@echo "Version $$(grep -m1 '"version"' gopher-gains-front/src-tauri/tauri.conf.json | cut -d'"' -f4). Install it over the old one to keep the data."

apk-install: ## Install the APK on a phone connected by USB, keeping its data
	adb install -r $(APK)

restore: ## Load the databases from the dumps (restore-db.sh)
	scripts/restore-db.sh

versions: ## Show the version and latest tag of each repository
	@printf "front  %s (tag %s)\n" "$$(grep -m1 '"version"' gopher-gains-front/src-tauri/tauri.conf.json | cut -d'"' -f4)" "$$(git -C gopher-gains-front describe --tags --abbrev=0 2>/dev/null || echo none)"
	@printf "api    tag %s\n" "$$(git -C gopher-gains describe --tags --abbrev=0 2>/dev/null || echo none)"
	@printf "launcher tag %s\n" "$$(git describe --tags --abbrev=0 2>/dev/null || echo none)"
