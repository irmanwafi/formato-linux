# Linux shell setup, MacBook port

Makes an Ubuntu machine behave like the MacBook shell: the two-line
prompt, `gp`, `ghglab`, `cc`, `ccc`, `ccd`, `claude-glm`, `claude-ds`,
and `cm`. Two files:

- `zshrc`: copy to `~/.zshrc` on the Linux machine.
- `README.md`: this file.

The MacBook `~/.zshrc` is the source of truth. Change it there first,
then update this copy and commit. The `cc` family and `cm` are not in
`zshrc`; they come from `~/claude-machine`, same as on the MacBook.

## Install on Ubuntu

    sudo apt install -y zsh
    chsh -s "$(command -v zsh)"
    git clone https://github.com/irmanwafi/claude-machine.git "$HOME/claude-machine"
    cp 99-archive/shell/zshrc "$HOME/.zshrc"
    exec zsh

`chsh` asks for your password. Log out and back in if a new terminal
still runs bash. Then verify:

    echo "$SHELL"
    type gp ghglab cm claude-glm
    cm status

## Keys

Provider keys live in `~/.config/claude-machine/.env` and are in no
repository. Copy them machine to machine over SSH, never through git.
From the MacBook, where `newhost` is the new machine's Tailscale name:

    ssh newhost 'mkdir -p ~/.config/claude-machine && chmod 700 ~/.config/claude-machine'
    scp -p ~/.config/claude-machine/.env newhost:'.config/claude-machine/.env'
    ssh newhost 'chmod 600 ~/.config/claude-machine/.env'

## Differences from the MacBook

- `fnm` and `opencode` PATH entries are harmless when the tools are
  not installed. `oc` needs opencode; install it separately.
- `ghglab` needs `gh` and `glab`. `gh` is section 08 of the Ubuntu
  guide. `glab` is in neither guide. Install it or expect `ghglab`,
  and therefore `gp`, to abort on the GitLab half.
- `cm projects` and `cm start` expect repositories under `~/litrepo`.
- DeepSeek on PC01: the Ubuntu guide sources
  `~/.config/claude-code/deepseek.env` from `.bashrc`. zsh does not
  read `.bashrc`, so a zsh login only uses the claude-machine
  providers. Keep one system per shell: bash keeps the guide file,
  zsh uses the providers. Never source deepseek.env from `.zshrc`.
