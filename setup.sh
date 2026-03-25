#!/bin/bash
# Claude Code 설정 동기화 스크립트
# 맥북/미니PC 어디서든 이 스크립트를 실행하면 Claude Code 설정이 적용됩니다.

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
PROJECT_DIR="$CLAUDE_DIR/projects/-Users-$(whoami)"

echo "=== Claude Code 설정 동기화 ==="

# 1. commands 심볼릭 링크
if [ -L "$CLAUDE_DIR/commands" ] || [ -d "$CLAUDE_DIR/commands" ]; then
    echo "[!] 기존 commands 백업: commands.bak"
    rm -f "$CLAUDE_DIR/commands.bak"
    mv "$CLAUDE_DIR/commands" "$CLAUDE_DIR/commands.bak" 2>/dev/null || true
fi
ln -sf "$SCRIPT_DIR/commands" "$CLAUDE_DIR/commands"
echo "[OK] commands 연결 완료"

# 2. settings.json
if [ -f "$CLAUDE_DIR/settings.json" ]; then
    cp "$CLAUDE_DIR/settings.json" "$CLAUDE_DIR/settings.json.bak"
fi
cp "$SCRIPT_DIR/settings.json" "$CLAUDE_DIR/settings.json"
echo "[OK] settings.json 복사 완료"

# 3. settings.local.json
if [ -L "$CLAUDE_DIR/settings.local.json" ] || [ -f "$CLAUDE_DIR/settings.local.json" ]; then
    rm -f "$CLAUDE_DIR/settings.local.json.bak"
    mv "$CLAUDE_DIR/settings.local.json" "$CLAUDE_DIR/settings.local.json.bak" 2>/dev/null || true
fi
cp "$SCRIPT_DIR/settings.local.json" "$CLAUDE_DIR/settings.local.json"
echo "[OK] settings.local.json 복사 완료"

# 4. memory
mkdir -p "$PROJECT_DIR/memory"
cp "$SCRIPT_DIR/memory/"* "$PROJECT_DIR/memory/"
echo "[OK] memory 동기화 완료"

# 5. CLAUDE.md
if [ -f "$SCRIPT_DIR/projects/CLAUDE.md" ]; then
    mkdir -p "$PROJECT_DIR"
    cp "$SCRIPT_DIR/projects/CLAUDE.md" "$PROJECT_DIR/CLAUDE.md"
    echo "[OK] CLAUDE.md 복사 완료"
fi

echo ""
echo "=== 동기화 완료! ==="
echo "commands: $CLAUDE_DIR/commands -> $SCRIPT_DIR/commands"
echo "미니PC에서 스킬 수정 후 git push하면 맥북에서 git pull로 동기화됩니다."
