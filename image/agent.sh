#!/usr/bin/env bash
# Startet den konfigurierten Coding-Agenten (AGENT=claude oder AGENT=codex) nicht-interaktiv.
# Aufruf: /factory/agent.sh <playbook-datei> <prompt> [zusätzlicher-ordner]
# Ergebnis: /work/claude.jsonl, die letzte Zeile ist immer ein Ergebnis im Format von Claude Code
# ({"type":"result","result":...,"is_error":...}), damit der Runner beide Agenten gleich auswertet.
# Fehlerausgabe: /work/claude.err
set -uo pipefail

PLAYBOOK="$1"; PROMPT="$2"; EXTRA_DIR="${3:-}"
AGENT="${AGENT:-claude}"
MODEL="${MODEL:-}"

case "$AGENT" in
claude)
  args=(-p "$PROMPT" --append-system-prompt-file "$PLAYBOOK" --dangerously-skip-permissions --output-format stream-json --verbose)
  [ -n "$MODEL" ] && args+=(--model "$MODEL")
  [ -n "$EXTRA_DIR" ] && args+=(--add-dir "$EXTRA_DIR")
  claude "${args[@]}" > /work/claude.jsonl 2> /work/claude.err
  exit $?
  ;;

codex)
  export CODEX_HOME="$HOME/.codex"
  mkdir -p "$CODEX_HOME"
  # Login: API-Key (OPENAI_API_KEY) oder ChatGPT-Abo (auth.json aus dem gemeinsamen Ordner /codex-auth)
  if [ -n "${OPENAI_API_KEY:-}" ]; then
    printenv OPENAI_API_KEY | codex login --with-api-key > /dev/null 2>> /work/claude.err \
      || { echo "Codex-Login mit OPENAI_API_KEY fehlgeschlagen" | tee -a /work/claude.err >&2; exit 1; }
  elif [ -f /codex-auth/auth.json ]; then
    cp /codex-auth/auth.json "$CODEX_HOME/auth.json"
  else
    echo "Kein Codex-Login: weder OPENAI_API_KEY noch /codex-auth/auth.json" | tee -a /work/claude.err >&2
    exit 1
  fi
  # Das Playbook als globale Anweisungen (entspricht --append-system-prompt-file bei Claude Code)
  cp "$PLAYBOOK" "$CODEX_HOME/AGENTS.md"
  # Claude-Modellnamen (Standard "opus") gelten nicht für Codex → Codex-Standardmodell verwenden
  case "$MODEL" in ""|opus|sonnet|haiku|fable|claude-*) MODEL="" ;; esac

  args=(exec --json --dangerously-bypass-approvals-and-sandbox --skip-git-repo-check --ephemeral
        --output-last-message /work/last-message.md)
  [ -n "$MODEL" ] && args+=(-m "$MODEL")
  [ -n "${CODEX_EFFORT:-}" ] && args+=(-c "model_reasoning_effort=\"$CODEX_EFFORT\"")
  START=$(date +%s)
  printf '%s' "$PROMPT" | codex "${args[@]}" - > /work/codex.jsonl 2> /work/claude.err
  CODE=$?
  END=$(date +%s)

  # Erneuerten ChatGPT-Login zurückschreiben, damit der nächste Lauf ihn bekommt
  if [ -z "${OPENAI_API_KEY:-}" ] && [ -w /codex-auth ] && ! cmp -s "$CODEX_HOME/auth.json" /codex-auth/auth.json; then
    cp "$CODEX_HOME/auth.json" /codex-auth/.auth.json.tmp && mv /codex-auth/.auth.json.tmp /codex-auth/auth.json
  fi

  # Ergebnis im Format von Claude Code für den Runner
  touch /work/last-message.md
  STEPS=$(jq -s '[.[] | select(.type == "item.completed")] | length' /work/codex.jsonl 2>/dev/null || echo null)
  FAILED=$(jq -s '[.[] | select(.type == "turn.failed" or .type == "error")] | length > 0' /work/codex.jsonl 2>/dev/null || echo false)
  USAGE=$(jq -cs '
    [.[] | select(.type == "turn.completed") | .usage | objects
      | select([.input_tokens, .cached_input_tokens, .output_tokens] | all(type == "number"))]
    | if length == 0 then null else {
        inputTokens: (map(.input_tokens) | add),
        cachedInputTokens: (map(.cached_input_tokens) | add),
        outputTokens: (map(.output_tokens) | add)
      } end
  ' /work/codex.jsonl 2>/dev/null || echo null)
  jq -cn --rawfile r /work/last-message.md --argjson code "$CODE" --argjson failed "${FAILED:-false}" \
    --argjson ms "$(( (END - START) * 1000 ))" --argjson steps "${STEPS:-null}" --argjson usage "${USAGE:-null}" \
    '{type: "result", agent: "codex", result: $r, is_error: ($code != 0 or $failed), duration_ms: $ms, num_turns: $steps, usage: $usage}' \
    > /work/claude.jsonl
  exit $CODE
  ;;

*)
  echo "Unbekannter Agent: $AGENT (erlaubt: claude, codex)" | tee -a /work/claude.err >&2
  exit 1
  ;;
esac
