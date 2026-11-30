#!/bin/bash

# 1. Configure Git identity
git config --global user.name "${GIT_USER_NAME:-Developer}"
git config --global user.email "${GIT_USER_EMAIL:-dev@example.com}"

# 2. Always create the workspace folder so VS Code opens a real workspace
mkdir -p /home/coder/project

# 3. Clone your GitHub repo into the workspace if empty
if [ -n "$REPO_URL" ] && [ -n "$GITHUB_TOKEN" ] && [ ! -d "/home/coder/project/.git" ]; then
  AUTH_REPO_URL=$(echo "$REPO_URL" | sed "s|https://|https://${GITHUB_TOKEN}@|")
  git clone "$AUTH_REPO_URL" /home/coder/project
fi

# 4. Auto-commit and push changes every 2 minutes in background
(
  cd /home/coder/project || exit
  while true; do
    sleep 120
    if [ -d ".git" ] && [ -n "$(git status --porcelain)" ]; then
      git add .
      git commit -m "auto-save: $(date -u +'%Y-%m-%d %H:%M:%S UTC')"
      git push
    fi
  done
) &

# 5. Keep container awake via external URL ping every 10 minutes
(
  while true; do
    sleep 600
    if [ -n "$RENDER_EXTERNAL_URL" ]; then
      curl -s "$RENDER_EXTERNAL_URL/healthz" > /dev/null
    fi
  done
) &

# 6. Launch code-server opened directly inside /home/coder/project
exec code-server /home/coder/project --bind-addr 0.0.0.0:8080 --auth password
