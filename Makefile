.DEFAULT_GOAL := help

include .env
export

IMAGE_NAME ?= github-runner
IMAGE_TAG ?= latest

NO_CACHE ?= false
ifeq ($(NO_CACHE),true)
  BUILD_ARGS = --no-cache
else
  BUILD_ARGS =
endif

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n\nTargets:\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

.PHONY: build
build: linux-build macos-build ## Build all Docker images (linux + macos)

.PHONY: run
run: linux-run macos-run ## Run all containers (docker only)

.PHONY: up
up: linux-up macos-up ## Start all services (docker compose)

.PHONY: down
down: linux-down macos-down ## Stop and remove all services

.PHONY: logs
logs: ## Tail logs for all services
	docker compose --profile linux --profile macos logs -f

.PHONY: linux-build
linux-build: ## Build the Docker image for Linux
	cd linux && docker build $(BUILD_ARGS) \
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
ifeq ($(NO_CACHE),true)
	docker compose --profile linux build --no-cache
endif
	docker compose --profile linux up -d --build

.PHONY: linux-down
linux-down: ## Stop and remove the service for Linux
	docker compose --profile linux down

.PHONY: linux-logs
linux-logs: ## Tail service logs for Linux
	docker compose --profile linux logs -f

.PHONY: macos-build
macos-build: ## Build the Docker image for macOS
	cd macos && docker build $(BUILD_ARGS) \
		-t $(IMAGE_NAME)-macos:$(IMAGE_TAG) \
		.

.PHONY: macos-run
macos-run: ## Run the container for macOS (docker only)
	docker run -d --rm \
		-e GH_OWNER=$(GH_OWNER) \
		-e GH_REPOSITORY=$(GH_REPOSITORY) \
		-e GH_REG_TOKEN=$(GH_REG_TOKEN) \
		-e GENERATE_UNIQUE=true \
		-e CPU=Haswell-noTSX \
		-e CPUID_FLAGS=kvm=on,vendor=GenuineIntel,+invtsc,vmware-cpuid-freq=on \
		-e MASTER_PLIST_URL=https://raw.githubusercontent.com/sickcodes/osx-serial-generator/master/config-custom-sonoma.plist \
		-e SHORTNAME=sonoma \
		-e HEADLESS=true \
		-e NOPICKER=true \
		--device /dev/kvm:/dev/kvm \
		-v /tmp/.X11-unix:/tmp/.X11-unix \
		-p 50922:10022 \
		--name $(IMAGE_NAME)-macos \
		$(IMAGE_NAME)-macos:$(IMAGE_TAG)

.PHONY: macos-up
macos-up: ## Start the service (docker compose) for macOS
ifeq ($(NO_CACHE),true)
	docker compose --profile macos build --no-cache
endif
	docker compose --profile macos up -d --build

.PHONY: macos-down
macos-down: ## Stop and remove the service for macOS
	docker compose --profile macos down

.PHONY: macos-logs
macos-logs: ## Tail service logs for macOS
	docker compose --profile macos logs -f
