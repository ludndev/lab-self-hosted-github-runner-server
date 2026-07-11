#!/bin/bash

GH_OWNER=$GH_OWNER
GH_REPOSITORY=$GH_REPOSITORY

RUNNER_SUFFIX=$(openssl rand -hex 4)
RUNNER_PREFIX=${RUNNER_PREFIX:-macosNode}
RUNNER_NAME="${RUNNER_PREFIX}-macos_x64-${RUNNER_SUFFIX}"

REG_TOKEN="$GH_REG_TOKEN"
RUNNER_VERSION=${RUNNER_VERSION:-2.323.0}
ARCH="x64" # or arm64

# Create a folder
mkdir -p actions-runner && cd actions-runner

# Download the latest runner package
curl -o actions-runner-osx-${ARCH}-${RUNNER_VERSION}.tar.gz -L https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-osx-${ARCH}-${RUNNER_VERSION}.tar.gz

# Extract the installer
tar xzf ./actions-runner-osx-${ARCH}-${RUNNER_VERSION}.tar.gz

# Configure the runner
./config.sh --unattended --url https://github.com/${GH_OWNER}/${GH_REPOSITORY} --token ${REG_TOKEN} --name ${RUNNER_NAME}

cleanup() {
    echo "Removing runner..."
    ./config.sh remove --unattended --token ${REG_TOKEN}
}

trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM

# Run it!
./run.sh & wait $!
