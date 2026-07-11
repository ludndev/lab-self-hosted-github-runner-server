#!/bin/bash

GH_OWNER=$GH_OWNER
GH_REPOSITORY=$GH_REPOSITORY

RUNNER_SUFFIX=$(openssl rand -hex 4)
RUNNER_PREFIX=${RUNNER_PREFIX:-dockerNode}
RUNNER_NAME="${RUNNER_PREFIX}-linux_x64-${RUNNER_SUFFIX}"

REG_TOKEN="$GH_REG_TOKEN"

cd /home/docker/actions-runner

./config.sh --unattended --url https://github.com/${GH_OWNER}/${GH_REPOSITORY} --token ${REG_TOKEN} --name ${RUNNER_NAME}

cleanup() {
    echo "Removing runner..."
    ./config.sh remove --unattended --token ${REG_TOKEN}
}

trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM

./run.sh & wait $!

