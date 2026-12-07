# Shortcuts for the two environments. `make help` lists everything.
#
# Development -> lib/main_development.dart  (Android flavor: development)
# Production  -> lib/main_production.dart   (Android flavor: production)

DEV_TARGET  := lib/main_development.dart
PROD_TARGET := lib/main_production.dart
BASE_HREF   ?= /

.DEFAULT_GOAL := help
.PHONY: help dev dev-web dev-android test analyze format check \
        web apk appbundle ipa macos serve-web clean

help: ## List the available commands
	@grep -hE '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[1m%-14s\033[0m %s\n", $$1, $$2}'

# ── Development ───────────────────────────────────────────────────────────────

dev: ## Run development on the default device (web, iOS, desktop)
	flutter run -t $(DEV_TARGET)

dev-web: ## Run development in Chrome
	flutter run -d chrome -t $(DEV_TARGET)

dev-android: ## Run development on Android (flavor required)
	flutter run -t $(DEV_TARGET) --flavor development

test: ## Run the full test suite
	flutter test

analyze: ## Static analysis
	flutter analyze

format: ## Format lib/ and test/
	dart format lib test

check: format analyze test ## Format, analyze and test — run before pushing

# ── Production ────────────────────────────────────────────────────────────────

web: ## Build the website (override the sub-path with BASE_HREF=/repo-name/)
	flutter build web --release -t $(PROD_TARGET) --base-href $(BASE_HREF)

serve-web: web ## Build the website and serve it at http://localhost:8080
	@cd build/web && python3 -m http.server 8080

apk: ## Build a production APK (sideloading / direct download)
	flutter build apk --release --flavor production -t $(PROD_TARGET)

appbundle: ## Build a production App Bundle for the Play Store
	flutter build appbundle --release --flavor production -t $(PROD_TARGET)

ipa: ## Build a production IPA for the App Store
	flutter build ipa --release -t $(PROD_TARGET)

macos: ## Build the production macOS app
	flutter build macos --release -t $(PROD_TARGET)

clean: ## Remove build artefacts and re-fetch packages
	flutter clean && flutter pub get
