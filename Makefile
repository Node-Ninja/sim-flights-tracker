# Convenience targets across the Sim Flights Tracker projects. CI runs the same checks
# (.github/workflows/ci.yml).
SHELL := /bin/bash
NODE = source $$HOME/.nvm/nvm.sh >/dev/null && nvm use 24 >/dev/null &&

.PHONY: check-all check-mobile check-api check-messaging check-web

check-all: check-mobile check-api check-messaging check-web
	@echo "all projects OK"

check-mobile:  ## needs sft-mobile/.env.production (an empty file will do)
	cd sft-mobile && flutter pub get && flutter analyze && flutter test

check-api:     ## skips contextLoads, which needs the production environment
	cd sft-api && ./mvnw -B -q package -Dtest='!SimFlightsTrackerSimFlightsTrackerTests' -Dsurefire.failIfNoSpecifiedTests=false

check-messaging:
	$(NODE) cd sft-messaging && npm ci && npm run typecheck

check-web:
	docker build -q -f sft-web/Dockerfile -t sft-web:check . >/dev/null
