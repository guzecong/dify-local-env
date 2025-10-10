#!/usr/bin/env bash
set -e
cd ~/dify
echo ">>> Fetching latest upstream..."
git fetch upstream main
git checkout -B official upstream/main

echo ">>> Syncing to local-stable..."
BR=update-$(date +%Y%m%d)
git checkout -b "$BR" local-stable
git restore -s official --worktree --staged :/
git add -A
git commit -m "daily sync: update from upstream(main)" || true
git checkout local-stable
git merge --ff-only "$BR"
git push

echo ">>> Restarting Docker..."
cd docker
docker compose down
docker compose pull
docker compose up -d

echo ">>> Done. Access http://localhost/"
