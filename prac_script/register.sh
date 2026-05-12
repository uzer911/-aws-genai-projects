#!/bin/bash

set -euo pipefail

########################################
# Detect OS safely
########################################

if [ -f /etc/os-release ]; then
  source /etc/os-release
  OS="${ID}"
  OSREL="${VERSION_ID%%.*}"
else
  echo "Cannot detect OS."
  exit 1
fi

ARCH=$(uname -m)

########################################
# Credentials
########################################

USERNAME="username"
PASSWORD="Password"

########################################
# Register system
########################################

echo "Registering to Red Hat Subscription Manager..."

subscription-manager register \
  --username="$USERNAME" \
  --password="$PASSWORD" \
  --auto-attach

echo "Successfully registered."

########################################
# List available subscriptions
########################################

echo "Listing available subscriptions..."

available_pools=$(subscription-manager list --available --pool-only || true)

if [ -z "${available_pools:-}" ]; then
  echo "No available subscription pools found."
else
  first_pool=$(echo "$available_pools" | head -n 1)
  echo "Attaching pool: $first_pool"
  subscription-manager attach --pool="$first_pool" || true
fi

########################################
# Enable required repositories (RHEL only)
########################################

if [[ "$OS" == "rhel" ]]; then
  echo "Enabling RHEL repositories..."

  subscription-manager repos \
    --enable="rhel-${OSREL}-for-${ARCH}-baseos-rpms" \
    --enable="rhel-${OSREL}-for-${ARCH}-appstream-rpms" \
    --enable="codeready-builder-for-rhel-${OSREL}-${ARCH}-rpms" || true
fi

########################################
# Install EPEL if RHEL or CentOS
########################################

if [[ "$OS" == "rhel" || "$OS" == "centos" ]]; then
  if ! rpm -q epel-release >/dev/null 2>&1; then
    echo "Installing EPEL..."
    dnf install -y \
      https://dl.fedoraproject.org/pub/epel/epel-release-latest-${OSREL}.noarch.rpm
  fi
fi

########################################
# Install required packages
########################################

echo "Installing packages..."

dnf install -y \
  bind-utils \
  perl \
  expect \
  wget \
  nano \
  unzip \
  openldap \
  openldap-clients

########################################
# Enable Perl module if available
########################################

dnf module enable -y perl || true

########################################
# Register insights
########################################

insights-client --register || true

echo "Operation completed successfully."
