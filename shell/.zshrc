export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)
source "$ZSH/oh-my-zsh.sh"

export PATH="$HOME/.local/bin:$PATH"
[ -f ~/.bash_aliases ] && source ~/.bash_aliases

for setup in /opt/ros/*/setup.zsh(N); do source "$setup"; done
if (( $+commands[ros2] )); then
    argcomplete=${commands[register-python-argcomplete3]:-register-python-argcomplete}
    eval "$($argcomplete ros2)"
    eval "$($argcomplete colcon)"
fi

# Settings for this PC only
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
