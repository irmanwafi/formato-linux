step_title() {
  printf 'Claude Code CLI'
}

step_plan() {
  say "Install the official Claude Code native CLI for the current user."
  say "Add ~/.local/bin to PATH for graphical and login shells."
  say "Leave authentication to the user; no credentials are stored by this repo."
}

step_apply() {
  soft "Claude Code CLI" install_claude_code
  if have claude || [ -x "$HOME/.local/bin/claude" ]; then
    record_action "Claude Code" "Open a terminal, run 'claude', and sign in with the intended account."
  fi
  ok "AI tooling step complete."
}
