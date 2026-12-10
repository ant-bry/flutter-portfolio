# Shortcuts for the two environments. `make help` lists everything.
#
# Development -> lib/main_development.dart  (Android flavor: development)
# Production  -> lib/main_production.dart   (Android flavor: production)

DEV_TARGET  := lib/main_development.dart
PROD_TARGET := lib/main_production.dart
BASE_HREF   ?= /

# Where the portfolio-backend API lives, e.g.
#   make web API_BASE_URL=https://api.yourname.dev
# Unset: development uses http://localhost:3000, production the placeholder in
# lib/core/config/app_config.dart.
API_BASE_URL ?=
DEFINES := $(if $(API_BASE_URL),--dart-define=API_BASE_URL=$(API_BASE_URL))

.DEFAULT_GOAL := help
.PHONY: help dev dev-web dev-android dev-bundled test analyze format check l10n \
        web apk appbundle ipa macos serve-web clean

help: ## List the available commands
	@grep -hE '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[1m%-14s\033[0m %s\n", $$1, $$2}'

# ── Development ───────────────────────────────────────────────────────────────

dev: ## Run development on the default device (start the API first)
	flutter run -t $(DEV_TARGET) $(DEFINES)

dev-web: ## Run development in Chrome
	flutter run -d chrome -t $(DEV_TARGET) $(DEFINES)

dev-android: ## Run development on Android (flavor required)
	flutter run -t $(DEV_TARGET) --flavor development $(DEFINES)

dev-bundled: ## Run development with the bundled content (no API needed)
	flutter run -t $(DEV_TARGET) --dart-define=BUNDLED_CONTENT=true

test: ## Run the full test suite
	flutter test

analyze: ## Static analysis
	flutter analyze

format: ## Format lib/ and test/
	dart format lib test

l10n: ## Regenerate AppLocalizations from lib/core/l10n/arb
	flutter gen-l10n

check: format analyze test ## Format, analyze and test — run before pushing

# ── Production ────────────────────────────────────────────────────────────────

web: ## Build the website (API_BASE_URL=…, sub-path with BASE_HREF=/repo-name/)
	flutter build web --release -t $(PROD_TARGET) --base-href $(BASE_HREF) $(DEFINES)

serve-web: web ## Build the website and serve it at http://localhost:8080
	@cd build/web && python3 -m http.server 8080

apk: ## Build a production APK (sideloading / direct download)
	flutter build apk --release --flavor production -t $(PROD_TARGET) $(DEFINES)

appbundle: ## Build a production App Bundle for the Play Store
	flutter build appbundle --release --flavor production -t $(PROD_TARGET) $(DEFINES)

ipa: ## Build a production IPA for the App Store
	flutter build ipa --release -t $(PROD_TARGET) $(DEFINES)

macos: ## Build the production macOS app
	flutter build macos --release -t $(PROD_TARGET) $(DEFINES)

clean: ## Remove build artefacts and re-fetch packages
	flutter clean && flutter pub get
