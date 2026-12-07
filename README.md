# Codespaces dotfiles

This workspace root is arranged as a GitHub Codespaces dotfiles repository.
Codespaces runs `install.sh` when the repository is selected as your dotfiles
repository.

The installer uses apt to install `fzf`, `gh`, `bat`, `eza`, `zoxide`, and
`starship`, then copies the selected bash, bat, nano, gh-dash, and font
configurations into your home directory. It adds an idempotent hook to
`~/.bashrc`. Packages unavailable in the configured apt repositories are
reported as errors after the configurations are copied.

Font files retain their upstream license notices in the font directories.
