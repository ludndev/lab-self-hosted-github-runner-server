.DEFAULT_GOAL := help

include .env
export

IMAGE_NAME ?= github-runner
IMAGE_TAG ?= latest

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n\nTargets:\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

.PHONY: build
build: ## Build the Docker image
	docker build \
		--build-arg RUNNER_VERSION=$(RUNNER_VERSION) \
		-t $(IMAGE_NAME):$(IMAGE_TAG) \
		.

.PHONY: run
run: ## Run the container (docker only)
	docker run -d --rm \
		-e GH_OWNER=$(GH_OWNER) \
		-e GH_REPOSITORY=$(GH_REPOSITORY) \
		-e GH_REG_TOKEN=$(GH_REG_TOKEN) \
		--name $(IMAGE_NAME) \
		$(IMAGE_NAME):$(IMAGE_TAG)

.PHONY: up
up: ## Start the service (docker compose)
	docker compose up -d --build

.PHONY: down
down: ## Stop and remove the service
	docker compose down

.PHONY: logs
logs: ## Tail service logs
	docker compose logs -f
