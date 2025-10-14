# ~/dify/update-and-start.sh
#!/usr/bin/env bash
set -euo pipefail

cd ~/dify

echo ">>> Ensure upstream remote"
if ! git remote get-url upstream >/dev/null 2>&1; then
  git remote add upstream https://github.com/langgenius/dify.git
fi

echo ">>> Fetch upstream main -> official"
git fetch upstream main
git checkout -B official upstream/main

# ベースブランチを自動判定（local-stable が無ければ main）
BASE=local-stable
if ! git show-ref --verify --quiet refs/heads/local-stable; then
  BASE=main
fi

# 作業ブランチ
BR=update-$(date +%Y%m%d)
git checkout -b "$BR" "$BASE"

echo ">>> Sync working tree with official (content-only)"
git restore -s official --worktree --staged :/

# --- sanitize placeholders to avoid push-protection ---
# 公式から sk- 形式が再流入してもブロックされないように無害化
sed -i -E 's/^(SECRET_KEY\s*=\s*).*/\1CHANGE_ME_SECRET/' docker/.env.example || true
sed -i -E 's/(OPENAI_API_KEY\s*=\s*).*/\1TEST_KEY/' api/pytest.ini 2>/dev/null || true
git grep -l -I -F 'sk-' api/ 2>/dev/null | xargs -r sed -i -E 's/sk-[A-Za-z0-9_-]{5,}/SK_PLACEHOLDER/g'
# -------------------------------------------------------

# .env の所在を docker/ に揃える（あればコピー）
if [[ -f ".env" && ! -f "docker/.env" ]]; then
  cp .env docker/.env || true
fi

echo ">>> Commit update"
git add -A
git commit -m "daily sync: update from upstream(main)" || true

echo ">>> Fast-forward merge to $BASE and push"
git checkout "$BASE"
git merge --ff-only "$BR"
git push

echo ">>> Restart Docker (uses docker/.env)"
cd docker
docker compose down
docker compose pull
docker compose up -d

echo ">>> Done. Open http://localhost/"
