#!/bin/bash
# claude-sync.sh - Claude Code 双向合并同步（带报表）
# 用法: claude-sync {sync|push|pull|status|report}

DOTFILES="$HOME/dotfiles"
# 自动判断仓库位置：107 上是 ~/dotfiles，Windows 上是 ~/dotfiles/claude
if [ -d "$DOTFILES/.git" ]; then
    CLAUDE_DIR="$DOTFILES"
elif [ -d "$DOTFILES/claude/.git" ]; then
    CLAUDE_DIR="$DOTFILES/claude"
else
    echo "ERROR: Git repo not found in $DOTFILES or $DOTFILES/claude"
    exit 1
fi
REPO_URL="https://github.com/sunxiaohu66322/claude-dotfiles.git"

if [ ! -d "$CLAUDE_DIR/.git" ]; then
    echo "ERROR: Git repo not found at $CLAUDE_DIR"
    exit 1
fi

cd "$CLAUDE_DIR"

if ! git remote get-url origin &>/dev/null; then
    git remote add origin "$REPO_URL"
fi

# ── 报表函数 ──

sync_report() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local hostname=$(hostname)
    local branch=$(git branch --show-current)
    local last_sync=$(git log -1 --format='%ci' 2>/dev/null || echo "从未同步")
    local local_ahead=$(git log --oneline origin/main..HEAD 2>/dev/null | wc -l)
    local remote_ahead=$(git log --oneline HEAD..origin/main 2>/dev/null | wc -l)

    echo ""
    echo "╔══════════════════════════════════════════════════════╗"
    echo "║          Claude Code 同步报表                        ║"
    echo "╚══════════════════════════════════════════════════════╝"
    echo ""
    echo "  时间:     $timestamp"
    echo "  机器:     $hostname"
    echo "  分支:     $branch"
    echo "  上次同步: $last_sync"
    echo ""

    # ── 同步方向 ──
    echo "  ┌─────────────────────────────────┐"
    if [ "$local_ahead" -gt 0 ]; then
        echo "  │ 本机有 $local_ahead 个提交待推送 →  │"
    else
        echo "  │ 本机已和远端一致，无待推送内容    │"
    fi
    if [ "$remote_ahead" -gt 0 ]; then
        echo "  │ 远端有 $remote_ahead 个提交待拉取 ←  │"
    else
        echo "  │ 远端已和本机一致，无待拉取内容    │"
    fi
    echo "  └─────────────────────────────────┘"
    echo ""

    # ── 本机新增的文件（未提交） ──
    local new_files=$(git status --short | grep '^A' | sed 's/^A  /  /')
    local modified_files=$(git status --short | grep '^M' | sed 's/^M  /  /')
    local deleted_files=$(git status --short | grep '^D' | sed 's/^D  /  /')
    local untracked_files=$(git ls-files --others --exclude-standard | sed 's/^/  /')

    echo "  ── 本机变动（尚未同步到远端）──"
    if [ -n "$new_files" ]; then
        echo ""
        echo "  新增文件:"
        echo "$new_files"
    fi
    if [ -n "$modified_files" ]; then
        echo ""
        echo "  修改文件:"
        echo "$modified_files"
    fi
    if [ -n "$deleted_files" ]; then
        echo ""
        echo "  删除文件:"
        echo "$deleted_files"
    fi
    if [ -n "$untracked_files" ]; then
        echo ""
        echo "  新发现（未跟踪）:"
        echo "$untracked_files"
    fi
    if [ -z "$new_files" ] && [ -z "$modified_files" ] && [ -z "$deleted_files" ] && [ -z "$untracked_files" ]; then
        echo "  无变动，一切同步。"
    fi
    echo ""

    # ── 远端新增的内容（待拉取） ──
    if [ "$remote_ahead" -gt 0 ]; then
        echo "  ── 远端变动（尚未同步到本机）──"
        echo ""
        local remote_changes=$(git log --oneline --name-status HEAD..origin/main 2>/dev/null)
        echo "$remote_changes" | while IFS= read -r line; do
            echo "  $line"
        done
        echo ""
    fi

    # ── 已同步的文件统计 ──
    local total_synced=$(git ls-files | wc -l)
    local memory_count=$(git ls-files 'memory/' | wc -l)
    local skills_count=$(git ls-files 'skills/' | wc -l)
    local hooks_count=$(git ls-files 'hooks/' | wc -l)
    local commands_count=$(git ls-files 'commands/' | wc -l)
    local projects_count=$(git ls-files 'projects/' | wc -l)

    echo "  ── 已同步文件统计 ──"
    echo ""
    echo "  总文件数:   $total_synced"
    echo "  记忆文件:   $memory_count"
    echo "  技能文件:   $skills_count"
    echo "  钩子文件:   $hooks_count"
    echo "  命令文件:   $commands_count"
    echo "  项目记忆:   $projects_count"
    echo ""

    # ── 不同步的文件（本地存在但被 gitignore 排除） ──
    echo "  ── 不参与同步的文件（仅本机）──"
    echo ""
    local excluded_files=$(git ls-files --others --ignored --exclude-standard | head -20 | sed 's/^/  /')
    if [ -n "$excluded_files" ]; then
        echo "$excluded_files"
        local excluded_total=$(git ls-files --others --ignored --exclude-standard | wc -l)
        if [ "$excluded_total" -gt 20 ]; then
            echo "  ... 共 $excluded_total 个文件（只显示前20个）"
        fi
    else
        echo "  无"
    fi
    echo ""

    echo "╔══════════════════════════════════════════════════════╗"
    echo "║  报表结束                                            ║"
    echo "╚══════════════════════════════════════════════════════╝"
}

# ── 同步函数 ──

sync_pull() {
    echo "=== 拉取远端更新 ==="
    git fetch origin 2>&1
    result=$(git pull --rebase --autostash origin main 2>&1)
    if echo "$result" | grep -q "CONFLICT"; then
        echo "!!! 冲突 !!!"
        git diff --name-only --diff-filter=U
        echo "请手动解决沖突，然后: git add -A && git rebase --continue"
        exit 1
    fi
    # 显示拉取了什么
    local pulled=$(echo "$result" | grep -E "Fast-forward|Updating" | head -1)
    if [ -n "$pulled" ]; then
        echo "  拉取结果: $pulled"
    fi
    local pulled_files=$(echo "$result" | grep -E "^ create mode|^ delete mode" | sed 's/^ /  /')
    if [ -n "$pulled_files" ]; then
        echo "  拉取的文件变动:"
        echo "$pulled_files"
    fi
}

sync_push() {
    echo "=== 推送本机更新 ==="
    git add -A
    if git diff-index --quiet HEAD 2>/dev/null; then
        echo "  本机无新变动，跳过推送。"
        return 0
    fi

    # 显示即将推送的变动
    local push_new=$(git diff --cached --name-status --diff-filter=A | sed 's/^A/  新增/' | head -20)
    local push_mod=$(git diff --cached --name-status --diff-filter=M | sed 's/^M/  修改/' | head -20)
    local push_del=$(git diff --cached --name-status --diff-filter=D | sed 's/^D/  删除/' | head -20)

    if [ -n "$push_new" ] || [ -n "$push_mod" ] || [ -n "$push_del" ]; then
        echo "  即将推送的变动:"
        [ -n "$push_new" ] && echo "$push_new"
        [ -n "$push_mod" ] && echo "$push_mod"
        [ -n "$push_del" ] && echo "$push_del"
    fi

    git commit -m "sync from $(hostname) at $(date +%Y-%m-%d_%H:%M:%S)" 2>&1
    sync_pull
    git push origin main 2>&1
    echo "  推送完成。"
}

sync_sync() {
    echo ""
    echo "╔══════════════════════════════════════════════════════╗"
    echo "║          Claude Code 双向同步                        ║"
    echo "╚══════════════════════════════════════════════════════╝"
    echo ""
    sync_pull
    sync_push
    echo ""
    sync_report
}

sync_status() {
    sync_report
}

case "${1:-sync}" in
    sync)   sync_sync ;;
    push)   sync_push ;;
    pull)   sync_pull ;;
    status) sync_report ;;
    report) sync_report ;;
    *)      echo "用法: claude-sync {sync|push|pull|status|report}"; exit 1 ;;
esac