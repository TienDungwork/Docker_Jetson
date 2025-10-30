#!/bin/bash
set -e

# Update package lists.
sudo apt update

# Install the NVIDIA Container Toolkit.
sudo apt install -y nvidia-container

sudo apt update

# Download the Docker installation script.
wget https://get.docker.com -O docker_install.sh

# Check if the Docker installation
if [ ! -s docker_install.sh ]; then
  echo "ERROR: Docker installation script download failed or file is empty."
  rm -f docker_install.sh
  exit 1
fi

# Make the Docker installation script executable.
chmod +x docker_install.sh

# Install Docker.
sudo ./docker_install.sh

rm docker_install.sh

# Enable and start the Docker service.
sudo systemctl --now enable docker

# Configure NVIDIA Container Toolkit.
sudo nvidia-ctk runtime configure --runtime=docker

echo "NVIDIA Docker installation complete."
exit 0
