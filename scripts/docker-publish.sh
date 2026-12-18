#!/usr/bin/env bash
set -euo pipefail

: "${DOCKERHUB_USERNAME:?DOCKERHUB_USERNAME is missing}"
: "${EVENT_NAME:?EVENT_NAME is missing}"
: "${COMMIT_SHA:?COMMIT_SHA is missing}"

case "$EVENT_NAME" in
    push)
        : "${DOCKERHUB_TOKEN:?DOCKERHUB_TOKEN is missing}"
        ;;
    pull_request)
        ;;
    *)
        echo "Unsupported event: $EVENT_NAME" >&2
        exit 1
        ;;
esac

cd "$(dirname "$0")/.."
IMAGE_NAME="${DOCKERHUB_USERNAME}/m324-app"

docker build -t "${IMAGE_NAME}:latest" -t "${IMAGE_NAME}:${COMMIT_SHA}" Exercise2

if [ "$EVENT_NAME" = "push" ]; then
    printf '%s' "$DOCKERHUB_TOKEN" | docker login --username "$DOCKERHUB_USERNAME" --password-stdin
    trap 'docker logout' EXIT
    docker push "${IMAGE_NAME}:${COMMIT_SHA}"
    docker push "${IMAGE_NAME}:latest"
else
    echo 'Pull request: image built without pushing.'
fi
