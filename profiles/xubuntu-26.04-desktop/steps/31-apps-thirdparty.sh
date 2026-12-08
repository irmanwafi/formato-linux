step_title() {
  printf 'Chrome, VS Code, Discord, TradingView, Bitwarden, and ArtCraft'
}

step_plan() {
  say "Add the official Google Chrome repository and install google-chrome-stable."
  say "Add the official Microsoft repository and install code."
  say "Install Discord from the official vendor .deb."
  say "Install TradingView and Bitwarden from the Snap Store."
  say "Add the official ArtCraft OCI Flatpak remote and install the launcher."
}

step_apply() {
  soft "Google Chrome" install_google_chrome
  soft "Visual Studio Code" install_vscode
  soft "Discord" install_discord
  soft "TradingView" install_tradingview
  soft "Bitwarden" install_bitwarden
  soft "ArtCraft" install_artcraft
  ok "Third-party application step complete."
}
