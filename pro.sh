#!/bin/bash

set -e

echo "⚡ Installing Neon FZF Environment..."

# ======================
# Update system
# ======================
sudo apt update -y

# ======================
# Install core tools
# ======================
sudo apt install -y fzf bat eza findutils

# ======================
# Fix bat naming issue (Ubuntu)
# ======================
if command -v batcat >/dev/null 2>&1; then
    sudo ln -sf $(which batcat) /usr/local/bin/bat || true
fi

# ======================
# Ensure fzf exists
# ======================
if ! command -v fzf >/dev/null 2>&1; then
    echo "Installing fzf..."
    git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
    ~/.fzf/install --all
fi

# ======================
# Add NEON FZF config to bashrc
# ======================

if ! grep -q "NEON / CYBERPUNK FZF" ~/.bashrc; then
cat << 'EOF' >> ~/.bashrc

# ==============================
# NEON / CYBERPUNK FZF CONFIG
# ==============================

export FZF_DEFAULT_OPTS="
  --color=bg+:#0f0f1f,bg:#101020,spinner:#ff00ff,header:#00ffff,fg:#ffffff,fg+:#ff00ff,info:#00ffdd,pointer:#ff1493,marker:#00ff00,prompt:#ff00ff
  --height=50%
  --layout=reverse
  --border
  --preview-window=right:60%
  --ansi
"

# ===== FZF SMART FILE OPENER =====
fzf_open_file() {
  local file
  file=$(find . -type f 2>/dev/null | fzf \
    --preview 'bat --style=numbers --color=always {}' \
    --preview-window=right:60%)
  [ -n "$file" ] && nano "$file"
}

bind '"\C-f": "fzf_open_file\n"'

# ===== NEON DIRECTORY CD =====
cdf() {
  cd "$(
    find /home /etc /usr /var 2>/dev/null | fzf \
      --preview 'eza --long --color=always --icons --group-directories-first --sort=size --all {}' \
      --preview-window=right:70%:wrap
  )"
}
EOF

fi

# ======================
# Reload shell config
# ======================
source ~/.bashrc

# ======================
# Done
# ======================

echo ""
echo "✅ Installation complete!"
echo "👉 Neon FZF is ready"
echo "👉 Try: cdf or Ctrl+F"
echo ""
