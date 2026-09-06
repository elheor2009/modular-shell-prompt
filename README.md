# modular-shell-prompt

A modular bash prompt assembled from small sourceable segments. `.bashrc` loads
the modules once, then a `PROMPT_COMMAND` hook rebuilds `PS1` after every
command.

Segments cover user and host, a depth-trimmed working directory, the current git
branch with `*` for tracked changes, and the last exit code when it is non-zero.
Colours, the separator, and the path depth limit live in `prompt/prompt.toml`.

## Install

    git clone https://github.com/elheor2009/modular-shell-prompt ~/.config/shell-prompt
    printf '%s\n' '. ~/.config/shell-prompt/.bashrc' >> ~/.bashrc

Run the checks with `bash tests/smoke.sh`.
