.DEFAULT_GOAL := help

include .env
export

IMAGE_NAME ?= github-runner
IMAGE_TAG ?= latest

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n\nTargets:\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

.PHONY: linux-build
linux-build: ## Build the Docker image for Linux
	cd linux && docker build \
		--build-arg RUNNER_VERSION=$(RUNNER_VERSION) \
		-t $(IMAGE_NAME):$(IMAGE_TAG) \
		.

.PHONY: linux-run
linux-run: ## Run the container (docker only)
	docker run -d --rm \
		-e GH_OWNER=$(GH_OWNER) \
		-e GH_REPOSITORY=$(GH_REPOSITORY) \
		-e GH_REG_TOKEN=$(GH_REG_TOKEN) \
		--name $(IMAGE_NAME) \
		$(IMAGE_NAME):$(IMAGE_TAG)

.PHONY: linux-up
linux-up: ## Start the service (docker compose) for Linux
	docker compose --profile linux up -d --build

.PHONY: linux-down
linux-down: ## Stop and remove the service for Linux
	docker compose --profile linux down

.PHONY: linux-logs
linux-logs: ## Tail service logs for Linux
	docker compose --profile linux logs -f

.PHONY: macos-setup-run
macos-setup-run: ## Setup and run the macOS runner locally (without docker)
	cd macos/scripts && ./start.sh

.PHONY: macos-up
macos-up: ## Start the service (docker compose) for macOS
	docker compose --profile macos up -d --build

.PHONY: macos-down
macos-down: ## Stop and remove the service for macOS
	docker compose --profile macos down

.PHONY: macos-logs
macos-logs: ## Tail service logs for macOS
	docker compose --profile macos logs -f
