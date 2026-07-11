# Self-Hosted GitHub Runner

Docker-based self-hosted GitHub Actions runner.

## Setup

Copy `.env.example` to `.env` and fill in:

```env
GH_OWNER=ludndev
GH_REPOSITORY=lab-self-hosted-github-runner
GH_TOKEN=<your-token>
RUNNER_VERSION=2.323.0
RUNNER_PREFIX=dockerNode
```

## Usage

```sh
make build   # Build the Docker image
make run     # Start the runner
```
