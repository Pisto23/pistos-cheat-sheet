#!/bin/zsh

# Create a file that contains the password and set the environment variable PASSWORD_FILE to point to it before running this script.

if [ -z "$PASSWORD_FILE" ]; then
    echo "Error: PASSWORD_FILE environment variable is not set."
    exit 1
fi

password=$(<"$PASSWORD_FILE")

echo "$password" | sudo -S apt update 

# Debugging, can be disabled or enabled, your choice. Was helpful by creating the script
# set -x

# Create Docker group
sudo groupadd docker

# Add your user to the docker group
sudo usermod -aG docker $USER

# Add Docker's official GPG key:
sudo apt install ca-certificates curl -y
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update

# Install latest Version
sudo apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y

# Since we need a new session for the group change to take effect, we can use newgrp to switch to the docker group in a subshell
newgrp docker <<EONG
  echo "Testing Docker..."
  docker run hello-world
  docker image rm hello-world --force
EONG

echo "Setup done! Restart your shell or log out and back in to use Docker."
