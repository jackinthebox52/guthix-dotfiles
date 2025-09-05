# Dotfiles

Personal Linux dotfiles managed using the "bare repository" method. This approach tracks configuration files in their original locations without symlinks or copying.

## How It Works

Uses a **bare Git repository** in `~/Projects/guthix-dotfiles/` with work-tree set to `$HOME`. Git metadata lives in the repository directory while tracked files stay in their original locations (`.vimrc`, `.config/i3/config`, etc.).

## Installation

### Fresh System Setup
```bash
# Clone repository
git clone --bare https://github.com/yourusername/dotfiles.git $HOME/Projects/guthix-dotfiles

# Create alias
alias dotfiles='/usr/bin/git --git-dir=$HOME/Projects/guthix-dotfiles/ --work-tree=$HOME'

# Checkout files
dotfiles checkout
```

**If conflicts occur:**
```bash
# Backup existing files
dotfiles checkout 2>&1 | egrep "\s+\." | awk {'print $1'} | \
  xargs -I{} mv {} {}.backup && dotfiles checkout
```

### Configuration
```bash
# Hide untracked files
dotfiles config --local status.showUntrackedFiles no

# Make alias permanent
echo "alias dotfiles='/usr/bin/git --git-dir=\$HOME/Projects/guthix-dotfiles/ --work-tree=\$HOME'" >> ~/.bashrc

# Reload shell
source ~/.bashrc
```

## Usage

The `dotfiles` command works like `git` but operates on your home directory:

```bash
# Add files
dotfiles add .vimrc .bashrc .config/i3/config

# Check status
dotfiles status

# Commit changes
dotfiles commit -m "Update configurations"

# Push to remote
dotfiles push

# List tracked files
dotfiles ls-files

# Show staged files
dotfiles diff --cached --name-only
```

## What to Track

**Good to track:**
- Shell configs (`.bashrc`, `.zshrc`)
- Editor configs (`.vimrc`, `.config/nvim/`)
- Window manager configs (`.config/i3/`, `.config/awesome/`)
- Application configs (`.gitconfig`, `.tmux.conf`)

**Never track:**
- SSH private keys
- Passwords or tokens
- Cache/log files
- Browser data

```bash
# Use .gitignore for sensitive files
echo -e "*.log\n.ssh/id_*\n.ssh/known_hosts" >> .gitignore
dotfiles add .gitignore
```

## Repository Structure
```
$HOME/
├── Projects/
│   └── guthix-dotfiles/    # Bare repository
├── .vimrc                  # Tracked
├── .bashrc                 # Tracked
├── .config/
│   ├── i3/config          # Tracked
│   └── nvim/init.vim      # Tracked
└── .gitconfig             # Tracked
```

## Troubleshooting

**Files not in ls-files but in status?**  
Files are staged but not committed: `dotfiles commit -m "Add files"`

**Alias not working?**  
Check: `grep dotfiles ~/.bashrc && source ~/.bashrc`

**Remove sensitive file:**
```bash
dotfiles rm --cached sensitive/file
echo "sensitive/file" >> .gitignore
```

## Quick Setup Script

```bash
#!/bin/bash
git clone --bare https://github.com/yourusername/dotfiles.git $HOME/Projects/guthix-dotfiles
alias dotfiles='/usr/bin/git --git-dir=$HOME/Projects/guthix-dotfiles/ --work-tree=$HOME'
dotfiles checkout || {
    mkdir -p .config-backup
    dotfiles checkout 2>&1 | egrep "\s+\." | awk {'print $1'} | xargs -I{} mv {} .config-backup/{}
    dotfiles checkout
}
dotfiles config --local status.showUntrackedFiles no
echo "alias dotfiles='/usr/bin/git --git-dir=\$HOME/Projects/guthix-dotfiles/ --work-tree=\$HOME'" >> ~/.bashrc
```

---

**License**: MIT
