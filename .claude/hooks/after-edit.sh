#!/usr/bin/env bash
# ファイルを編集した後に自動で動く（.claude/settings.json の PostToolUse）。
# public/ の画面を変えたら gas/Index.html を作り直し、作り直し忘れを防ぐ。
input="$(cat)"
file="$(printf '%s' "$input" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{const j=JSON.parse(s);process.stdout.write((j.tool_input&&j.tool_input.file_path)||"")}catch(e){}})')"
root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
case "$file" in
  "$root"/public/*|public/*)
    cd "$root" && node dev/build-gas-html.js >/dev/null 2>&1 \
      || { echo "gas/Index.html の作り直しに失敗しました。npm run build を実行して原因を確認してください" >&2; exit 2; }
    ;;
esac
exit 0
