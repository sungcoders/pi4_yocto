#!/bin/bash

IMAGE_NAME="yocto-pi4"
DOCKERFILE="Dockerfile.yocto"
WORKDIR="$(pwd)"
CONTAINER_NAME="yocto-build"
WORKSPACE_HOST="$(cd "$(pwd)/.." && pwd)"
WORKSPACE_CONT="/workspace"

# Build Docker image
# Use repository root (parent of devenv) as build context so we don't accidentally
# include files outside the intended context when running from repo root.
docker build -f "$DOCKERFILE" -t "$IMAGE_NAME" "$WORKSPACE_HOST"

echo "👉 Đang chạy container: $CONTAINER_NAME (image: $IMAGE_NAME) build context: $WORKSPACE_HOST"
docker run -it --rm \
    --name "$CONTAINER_NAME" \
    -v "$WORKSPACE_HOST":"$WORKSPACE_CONT" \
    -w "$WORKSPACE_CONT" \
    "$IMAGE_NAME" \
    /bin/bash