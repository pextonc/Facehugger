#!/bin/bash
set -Eeuo pipefail
echo
echo
if [[ "$EUID" -eq 0 ]]; then
    echo "ERROR: Run this script as your normal sudo-capable administrator, not as root or using sudo."
    exit 1
fi
echo
echo "Testing authentication..."
echo
SSH_OUTPUT=$(ssh -T git@github.com 2>&1) || true
echo "$SSH_OUTPUT"
if [[ "$SSH_OUTPUT" == *"successfully authenticated"* ]]; then
    echo "GitHub authentication successful."
else
    echo "ERROR: GitHub authentication failed."
    echo "Check that your public key has been added to GitHub."
    exit 1
fi
echo
echo
read -r -p "Enter repository [OWNER/REPO.git]: " REPO
if [[ ! "$REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+\.git$ ]]; then
    echo "Invalid repository format."
    exit 1
fi
echo
REPO_DIR="${REPO##*/}"
REPO_DIR="${REPO_DIR%.git}"

if [[ -e "$REPO_DIR" ]]; then
    echo "ERROR: Destination already exists: $REPO_DIR"
    exit 1
fi
git clone "git@github.com:$REPO"
echo
echo "Cloned Repo $REPO"
echo
ls -ld -- "$REPO_DIR"
echo
