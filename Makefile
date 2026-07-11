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
run: ## Run the container
	docker run -d --rm \
		-e GH_OWNER=$(GH_OWNER) \
		-e GH_REPOSITORY=$(GH_REPOSITORY) \
		-e GH_TOKEN=$(GH_TOKEN) \
		--name $(IMAGE_NAME) \
		$(IMAGE_NAME):$(IMAGE_TAG)
