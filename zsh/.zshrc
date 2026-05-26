export PATH="$PATH:$(npm bin -g)"

# Claude AI 最強模式 — claude ai → claude --allow-dangerously-skip-permissions
claude() {
  if [[ "$1" == "ai" ]]; then
    shift
    command claude --allow-dangerously-skip-permissions "$@"
  else
    command claude "$@"
  fi
}
