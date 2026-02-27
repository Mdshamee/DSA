#!/bin/bash

# ============================================
# Push Workspace to GitHub
# ============================================

set -e

WORKSPACE_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$WORKSPACE_DIR"

echo "📁 Workspace: $WORKSPACE_DIR"
echo ""

# --- Check if git is installed ---
if ! command -v git &> /dev/null; then
    echo "❌ Git is not installed. Install it first: brew install git"
    exit 1
fi

# --- Check if gh CLI is available (optional, for repo creation) ---
HAS_GH=false
if command -v gh &> /dev/null; then
    HAS_GH=true
fi

# --- Initialize git repo if not already ---
if [ ! -d ".git" ]; then
    echo "🔧 Initializing git repository..."
    git init
    echo ""
fi

# --- Create .gitignore if missing ---
if [ ! -f ".gitignore" ]; then
    cat > .gitignore << 'EOF'
.DS_Store
*.zwc
.zsh_history
.zcompdump*
EOF
    echo "📄 Created .gitignore"
fi

# --- Check if remote 'origin' exists ---
if ! git remote get-url origin &> /dev/null; then
    echo "🔗 No remote 'origin' found."
    echo ""

    if [ "$HAS_GH" = true ]; then
        echo "GitHub CLI detected! Creating a new repo..."
        read -rp "📝 Enter repo name (e.g. my-zsh-config): " REPO_NAME
        read -rp "🔒 Private repo? (y/n): " IS_PRIVATE

        VISIBILITY="--public"
        if [[ "$IS_PRIVATE" =~ ^[Yy]$ ]]; then
            VISIBILITY="--private"
        fi

        gh repo create "$REPO_NAME" $VISIBILITY --source=. --remote=origin
        echo "✅ GitHub repo created and remote set!"
    else
        read -rp "📝 Enter your GitHub repo URL (e.g. https://github.com/user/repo.git): " REPO_URL
        if [ -z "$REPO_URL" ]; then
            echo "❌ No URL provided. Exiting."
            exit 1
        fi
        git remote add origin "$REPO_URL"
        echo "✅ Remote 'origin' added."
    fi
    echo ""
fi

# --- Stage all files ---
echo "📦 Staging all files..."
git add -A

# --- Show status ---
echo ""
echo "📋 Changes to be committed:"
git status --short
echo ""

# --- Commit ---
read -rp "💬 Enter commit message (default: 'Update zsh config'): " COMMIT_MSG
COMMIT_MSG="${COMMIT_MSG:-Update zsh config}"

git commit -m "$COMMIT_MSG" || {
    echo "ℹ️  Nothing to commit — everything is up to date."
    exit 0
}

# --- Push ---
BRANCH=$(git branch --show-current)
BRANCH="${BRANCH:-main}"

echo ""
echo "🚀 Pushing to origin/$BRANCH..."
git push -u origin "$BRANCH"

echo ""
echo "✅ Done! Your workspace has been pushed to GitHub."
