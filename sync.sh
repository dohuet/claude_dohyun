#!/bin/bash
# 현재 Claude Code 설정을 리포에 반영하는 스크립트
# 스킬 수정 등 변경사항이 있을 때 실행 후 git push

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
PROJECT_DIR="$CLAUDE_DIR/projects/-Users-$(whoami)"

echo "=== Claude Code 설정 -> GitHub 반영 ==="

# commands (심볼릭 링크면 원본에서 복사)
if [ -L "$CLAUDE_DIR/commands" ]; then
    REAL_CMD="$(readlink "$CLAUDE_DIR/commands")"
    cp "$REAL_CMD/"*.md "$SCRIPT_DIR/commands/" 2>/dev/null || true
else
    cp "$CLAUDE_DIR/commands/"*.md "$SCRIPT_DIR/commands/" 2>/dev/null || true
fi
echo "[OK] commands 반영"

# settings
cp "$CLAUDE_DIR/settings.json" "$SCRIPT_DIR/settings.json"
if [ -L "$CLAUDE_DIR/settings.local.json" ]; then
    cp "$(readlink "$CLAUDE_DIR/settings.local.json")" "$SCRIPT_DIR/settings.local.json"
elif [ -f "$CLAUDE_DIR/settings.local.json" ]; then
    cp "$CLAUDE_DIR/settings.local.json" "$SCRIPT_DIR/settings.local.json"
fi
echo "[OK] settings 반영"

# memory
if [ -d "$PROJECT_DIR/memory" ]; then
    cp "$PROJECT_DIR/memory/"* "$SCRIPT_DIR/memory/" 2>/dev/null || true
    echo "[OK] memory 반영"
fi

# CLAUDE.md
if [ -f "$PROJECT_DIR/CLAUDE.md" ]; then
    cp "$PROJECT_DIR/CLAUDE.md" "$SCRIPT_DIR/projects/CLAUDE.md"
    echo "[OK] CLAUDE.md 반영"
fi

echo ""
echo "=== 반영 완료! 이제 git add/commit/push 하세요 ==="
