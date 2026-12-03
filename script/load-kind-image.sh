#!/bin/bash

# Copyright 2022 the Kubeapps contributors.
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

IMAGE=${1:?Image not provided}
MAIN_CLUSTER=${2:?Main cluster not provided}
ADDITIONAL_CLUSTER=${3:?Additional cluster not provided}

ARCHIVE_DIR=$(mktemp -d)
trap 'rm -rf "$ARCHIVE_DIR"' EXIT
ARCHIVE="${ARCHIVE_DIR}/image.tar"

echo "Loading image ${IMAGE} into clusters ${MAIN_CLUSTER} and ${ADDITIONAL_CLUSTER}"
# CI runs on AMD64. Export only that platform so Kind's --all-platforms import
# does not try to resolve other architectures absent from Docker's image store.
docker pull --platform=linux/amd64 "${IMAGE}"
docker image save --platform=linux/amd64 -o "${ARCHIVE}" "${IMAGE}"
kind load image-archive "${ARCHIVE}" --name "${MAIN_CLUSTER}"
kind load image-archive "${ARCHIVE}" --name "${ADDITIONAL_CLUSTER}"
