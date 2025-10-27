#!/bin/bash

IMAGE_NAME="yocto-pi4"
DOCKERFILE="Dockerfile.yocto"
WORKDIR="$(pwd)"
CONTAINER_NAME="yocto-build"
WORKSPACE_HOST="$(pwd)/.."
WORKSPACE_CONT="/workspace"

# Build Docker image
docker build -f $DOCKERFILE -t $IMAGE_NAME .

# Run Docker container
# docker run --rm -it \
#     --name $CONTAINER_NAME \
#     -v "$WORKDIR:/home/yocto" \
#     $IMAGE_NAME

echo "👉 Đang chạy container: $CONTAINER_NAME (image: $IMAGE_NAME)"
docker run -it --rm \
    --name "$CONTAINER_NAME" \
    -v "$WORKSPACE_HOST":"$WORKSPACE_CONT" \
    -w "$WORKSPACE_CONT" \
    "$IMAGE_NAME" \
    /bin/bash