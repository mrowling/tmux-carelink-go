#!/usr/bin/env bash
# Quick setup script for tmux-carelink-go

set -e

echo "=== tmux-carelink-go Setup ==="
echo ""

# Detect tmux config location
if [ -f "$HOME/.config/tmux/tmux.conf" ]; then
  TMUX_CONF="$HOME/.config/tmux/tmux.conf"
  PLUGIN_DIR="$HOME/.config/tmux/plugins"
elif [ -f "$HOME/.tmux.conf" ]; then
  TMUX_CONF="$HOME/.tmux.conf"
  PLUGIN_DIR="$HOME/.tmux/plugins"
else
  echo "Error: Could not find tmux config file"
  echo "Expected: ~/.tmux.conf or ~/.config/tmux/tmux.conf"
  exit 1
fi

echo "Found tmux config: $TMUX_CONF"
echo "Plugin directory: $PLUGIN_DIR"
echo ""

# Check if already installed
if [ -d "$PLUGIN_DIR/tmux-carelink-go" ]; then
  echo "tmux-carelink-go is already installed at:"
  echo "  $PLUGIN_DIR/tmux-carelink-go"
  echo ""
  read -p "Reinstall? (y/N) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 0
  fi
  rm -rf "$PLUGIN_DIR/tmux-carelink-go"
fi

# Create plugin directory if needed
mkdir -p "$PLUGIN_DIR"

# Clone or copy plugin
if [ -d "$(pwd)/.git" ] && [ -f "$(pwd)/scripts/carelink.sh" ]; then
  # We're in the plugin repo, copy it
  echo "Copying plugin files..."
  cp -r "$(pwd)" "$PLUGIN_DIR/tmux-carelink-go"
  echo "✓ Plugin installed"
else
  # Clone from GitHub (when published)
  echo "Cloning from GitHub..."
  git clone https://github.com/mrowling/tmux-carelink-go.git "$PLUGIN_DIR/tmux-carelink-go"
  echo "✓ Plugin cloned"
fi

echo ""
echo "=== Configuration ==="
echo ""

# Ask for carelink-go URL
read -p "Enter your carelink-go server URL (e.g., http://localhost:8080 or https://carelink.rowling-lab.org): " CARELINK_URL

if [ -z "$CARELINK_URL" ]; then
  echo "Warning: No URL provided. You'll need to configure @carelink-url manually."
else
  # Check if already configured
  if grep -q "@carelink-url" "$TMUX_CONF"; then
    echo "⚠ @carelink-url already configured in $TMUX_CONF"
    read -p "Replace existing configuration? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
      # Replace existing line
      sed -i.bak "s|set -g @carelink-url.*|set -g @carelink-url \"$CARELINK_URL\"|" "$TMUX_CONF"
      echo "✓ Updated carelink-go URL"
    fi
  else
    # Add new configuration
    echo "" >> "$TMUX_CONF"
    echo "# carelink-go configuration" >> "$TMUX_CONF"
    echo "set -g @carelink-url \"$CARELINK_URL\"" >> "$TMUX_CONF"
    echo "✓ Added carelink-go URL to $TMUX_CONF"
  fi
fi

echo ""
echo "=== Testing Connection ==="

if [ -n "$CARELINK_URL" ]; then
  echo "Testing: $CARELINK_URL/health"
  if curl -s -f -m 5 "$CARELINK_URL/health" > /dev/null 2>&1; then
    echo "✓ carelink-go server is responding"
    
    echo "Testing: $CARELINK_URL/latest"
    RESPONSE=$(curl -s -f -m 5 "$CARELINK_URL/latest" 2>/dev/null)
    if [ $? -eq 0 ]; then
      echo "✓ Latest data retrieved successfully"
      echo "  Response: $RESPONSE"
    else
      echo "⚠ Could not retrieve latest data"
    fi
  else
    echo "⚠ Could not connect to carelink-go server"
    echo "  Make sure carelink-go is running at: $CARELINK_URL"
  fi
fi

echo ""
echo "=== Next Steps ==="
echo ""
echo "1. Add to your tmux status bar:"
echo "   set -g status-right 'Glucose: #($PLUGIN_DIR/tmux-carelink-go/scripts/carelink.sh) | %H:%M'"
echo ""
echo "2. Or use with dracula-tmux:"
echo "   set -g @dracula-plugins \"carelink battery time\""
echo "   set -g @dracula-carelink-colors \"pink dark_gray\""
echo ""
echo "3. Reload tmux config:"
echo "   tmux source-file $TMUX_CONF"
echo ""
echo "4. Test the script manually:"
echo "   $PLUGIN_DIR/tmux-carelink-go/scripts/carelink.sh"
echo ""
echo "For more help, see: $PLUGIN_DIR/tmux-carelink-go/README.md"
