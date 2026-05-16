#!/bin/bash
# claude-sync.sh - Claude Code 双向合并同步
# 用法: claude-sync {sync|push|pull|status}

DOTFILES="$HOME/dotfiles"
CLAUDE_DIR="$DOTFILES/claude"
REPO_URL="https://github.com/sunxiaohu66322/claude-dotfiles.git"

if [ ! -d "$CLAUDE_DIR/.git" ]; then
    echo "ERROR: Git repo not found at $CLAUDE_DIR"
    exit 1
fi

cd "$CLAUDE_DIR"

if ! git remote get-url origin &>/dev/null; then
    git remote add origin "$REPO_URL"
fi

sync_status() {
    echo "=== Claude Sync Status ==="
    echo "Branch: $(git branch --show-current)"
    echo "Local ahead: $(git log --oneline origin/main..HEAD 2>/dev/null | wc -l)"
    echo "Remote ahead: $(git log --oneline HEAD..origin/main 2>/dev/null | wc -l)"
    echo "Uncommitted:"
    git status --short
    echo "Last sync: $(git log -1 --format='%ci' 2>/dev/null)"
}

sync_pull() {
    echo "=== Pulling ==="
    git fetch origin 2>&1
    result=$(git pull --rebase --autostash origin main 2>&1)
    if echo "$result" | grep -q "CONFLICT"; then
        echo "!!! CONFLICT !!!"
        git diff --name-only --diff-filter=U
        echo "Resolve manually, then: git add -A && git rebase --continue"
        exit 1
    fi
    echo "$result"
}

sync_push() {
    echo "=== Pushing ==="
    git add -A
    if git diff-index --quiet HEAD 2>/dev/null; then
        echo "No changes."
        return 0
    fi
    git commit -m "sync from $(hostname) at $(date +%Y-%m-%d_%H:%M:%S)" 2>&1
    sync_pull
    git push origin main 2>&1
}

sync_sync() {
    sync_pull
    sync_push
    echo ""
    sync_status
}

case "${1:-sync}" in
    sync)   sync_sync ;;
    push)   sync_push ;;
    pull)   sync_pull ;;
    status) sync_status ;;
    *)      echo "Usage: claude-sync {sync|push|pull|status}"; exit 1 ;;
esac
