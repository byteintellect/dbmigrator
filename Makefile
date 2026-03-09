PWD ?= $(shell pwd)

build:
	@go build ./...

# Testing targets
.PHONY: test
test:
	go test -v -race ./...

.PHONY: test-short
test-short:
	go test -v -short ./...

.PHONY: test-coverage
test-coverage:
	go test -v -coverprofile=coverage.out -covermode=atomic ./...
	go tool cover -html=coverage.out -o coverage.html
	@go tool cover -func=coverage.out | grep total

.PHONY: benchmark
benchmark:
	go test -bench=. -benchmem ./...

# Release targets
.PHONY: release
release:
	@echo "Fetching latest tags..."
	@git fetch --tags
	@LATEST_TAG=$$(git tag --sort=-v:refname | head -1 | sed 's/v//'); \
	MAJOR=$$(echo $$LATEST_TAG | cut -d. -f1); \
	MINOR=$$(echo $$LATEST_TAG | cut -d. -f2); \
	PATCH=$$(echo $$LATEST_TAG | cut -d. -f3); \
	NEW_PATCH=$$((PATCH + 1)); \
	NEW_TAG="v$$MAJOR.$$MINOR.$$NEW_PATCH"; \
	echo "Current version: v$$LATEST_TAG"; \
	echo "New version: $$NEW_TAG"; \
	read -p "Proceed with release $$NEW_TAG? (y/n) " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		git tag $$NEW_TAG && \
		git push origin main && \
		git push origin $$NEW_TAG && \
		echo "Successfully released $$NEW_TAG"; \
	else \
		echo "Release cancelled"; \
	fi

.PHONY: release-minor
release-minor:
	@echo "Fetching latest tags..."
	@git fetch --tags
	@LATEST_TAG=$$(git tag --sort=-v:refname | head -1 | sed 's/v//'); \
	MAJOR=$$(echo $$LATEST_TAG | cut -d. -f1); \
	MINOR=$$(echo $$LATEST_TAG | cut -d. -f2); \
	PATCH=$$(echo $$LATEST_TAG | cut -d. -f3); \
	if [ $$PATCH -ge 99 ]; then \
		NEW_MINOR=$$((MINOR + 1)); \
		NEW_TAG="v$$MAJOR.$$NEW_MINOR.0"; \
	else \
		NEW_PATCH=$$((PATCH + 1)); \
		NEW_TAG="v$$MAJOR.$$MINOR.$$NEW_PATCH"; \
	fi; \
	echo "Current version: v$$LATEST_TAG"; \
	echo "New version: $$NEW_TAG"; \
	read -p "Proceed with release $$NEW_TAG? (y/n) " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		git tag $$NEW_TAG && \
		git push origin main && \
		git push origin $$NEW_TAG && \
		echo "Successfully released $$NEW_TAG"; \
	else \
		echo "Release cancelled"; \
	fi

.PHONY: release-major
release-major:
	@echo "Fetching latest tags..."
	@git fetch --tags
	@LATEST_TAG=$$(git tag --sort=-v:refname | head -1 | sed 's/v//'); \
	MAJOR=$$(echo $$LATEST_TAG | cut -d. -f1); \
	NEW_MAJOR=$$((MAJOR + 1)); \
	NEW_TAG="v$$NEW_MAJOR.0.0"; \
	echo "Current version: v$$LATEST_TAG"; \
	echo "New version: $$NEW_TAG"; \
	read -p "Proceed with major release $$NEW_TAG? (y/n) " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		git tag $$NEW_TAG && \
		git push origin main && \
		git push origin $$NEW_TAG && \
		echo "Successfully released $$NEW_TAG"; \
	else \
		echo "Release cancelled"; \
	fi
