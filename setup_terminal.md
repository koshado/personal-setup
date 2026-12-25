# Terminal: zsh, Oh My Zsh and tmux

Works on Ubuntu 20.04 and 24.04. Run the commands from this folder.

## 1. Install

```
sudo apt install -y git zsh tmux zsh-autosuggestions zsh-syntax-highlighting
git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
chmod -R g-w,o-w ~/.oh-my-zsh
```

## 2. Settings

This replaces your zsh and tmux settings and keeps the old files as `.zshrc.bak` and `.tmux.conf.bak`:

```
cp --backup=simple --suffix=.bak shell/.zshrc shell/.tmux.conf ~/
```

`.zshrc` loads ROS if it is installed. zsh doesn't read `~/.bashrc`, so put anything else you added there, such as
`PATH` or `nvm` lines, in `~/.zshrc.local`. In a ROS workspace, source `setup.zsh`, not `setup.bash`.

Make zsh the default, then log out and back in:

```
chsh -s /usr/bin/zsh
```

## 3. Use tmux

Run `tmux`. Programs in it keep running when you close the terminal, but not after a restart.

| To | Press |
|---|---|
| Open a tab | Ctrl+B, then C |
| Switch tab | Ctrl+B, then its number, or click it |
| Split side by side, or top and bottom | Ctrl+B, then % or " |
| Move between splits | Click, or Ctrl+B, then an arrow |
| Close a tab or split | Ctrl+D |
| Leave it running | Ctrl+B, then D |
| Select text for the terminal's own copy | Shift+drag |

`tmux attach` returns to what you left running.

## 4. Second Claude account (optional)

Claude Code keeps its sign-in in `~/.claude`. This adds a `claude2` command that uses its own folder:

```
echo "alias claude2='CLAUDE_CONFIG_DIR=\"\$HOME/.claude-2\" claude'" >> ~/.bash_aliases
```

Open a new terminal, run `claude2` and sign in with the second account. You sign in once per account: after that,
`claude` always opens the first and `claude2` the second. The tmux tab shows which command you typed, and `/status`
inside Claude shows the account.

Settings, skills and past sessions are separate too.
