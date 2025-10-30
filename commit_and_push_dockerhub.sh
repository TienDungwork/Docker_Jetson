#!/bin/bash
set -e
# Container hiện tại đang chạy
CONTAINER_NAME="atin-l4t-container"

# Tên image
IMAGE_NAME="face-detect-jetson"
IMAGE_TAG="v2.0"

# Docker Hub username
DOCKERHUB_USERNAME="ntiendung"

# Full image name
FULL_IMAGE="${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}"
LATEST_IMAGE="${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest"


CONTAINER_STATUS=$(docker inspect -f '{{.State.Status}}' ${CONTAINER_NAME})

docker commit \
    --author "Docker Hub Commit" \
    --message "Commit container ${CONTAINER_NAME}" \
    ${CONTAINER_NAME} \
    ${FULL_IMAGE}

if [ $? -eq 0 ]; then
    echo "Commit thành công!"
else
    echo "Commit thất bại!"
    exit 1
fi
# Tag thêm latest
docker tag ${FULL_IMAGE} ${LATEST_IMAGE}
# Kiểm tra image
docker images ${DOCKERHUB_USERNAME}/${IMAGE_NAME}

IMAGE_SIZE=$(docker images ${FULL_IMAGE} --format "{{.Size}}")
echo ""
echo "Image size: ${IMAGE_SIZE}"

# LOGIN VÀ PUSH
docker login -u ${DOCKERHUB_USERNAME}

if [ $? -ne 0 ]; then
    echo "Login thất bại!"
    exit 1
fi
echo "Login thành công!"

echo ""
echo "Dung lượng: ${IMAGE_SIZE} "

# Push versioned image
echo "Pushing ${FULL_IMAGE}..."
docker push ${FULL_IMAGE}

if [ $? -ne 0 ]; then
    echo "Push ${IMAGE_TAG} thất bại!"
    exit 1
fi
echo "Pushed ${IMAGE_TAG}"

# Push latest
echo ""
echo "Pushing ${LATEST_IMAGE}..."
docker push ${LATEST_IMAGE}

if [ $? -ne 0 ]; then
    echo "Push latest thất bại!"
    exit 1
fi
echo "Pushed latest"

# RESTART CONTAINER
CURRENT_STATUS=$(docker inspect -f '{{.State.Status}}' ${CONTAINER_NAME})
# Lưu cấu hình
cat > .dockerhub_config << EOF
DOCKERHUB_USERNAME="${DOCKERHUB_USERNAME}"
IMAGE_NAME="${IMAGE_NAME}"
IMAGE_TAG="${IMAGE_TAG}"
FULL_IMAGE="${FULL_IMAGE}"
LATEST_IMAGE="${LATEST_IMAGE}"
EOF
