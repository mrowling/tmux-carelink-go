# Testing Guide

This guide helps you test the tmux-carelink-go plugin integration.

## Prerequisites

1. **carelink-go server running**
   ```bash
   # Test if the server is responding
   curl http://your-server-url:port/health
   curl http://your-server-url:port/latest
   
   # Example with a public server
   curl https://carelink.rowling-lab.org/latest
   ```

2. **tmux plugin installed**
   ```bash
   # Verify plugin files exist
   ls -la ~/.config/tmux/plugins/tmux-carelink-go/scripts/carelink.sh
   ```

## Testing Steps

### 1. Test the Script Directly

Before integrating with tmux, test the script in isolation:

```bash
# Set the carelink URL temporarily
export TMUX_VERSION=test  # Fake tmux environment
cd ~/.config/tmux/plugins/tmux-carelink-go

# Edit the script to hardcode your URL for testing
# Or create a test wrapper:
cat > test-carelink.sh << 'EOF'
#!/usr/bin/env bash
# Temporary test wrapper
export TMUX_VERSION=test
# Replace with your actual URL
curl -s -f -m 5 "http://your-server:8080/latest" | \
  grep -o '"sgv_mmol":[0-9.]*' | cut -d: -f2
EOF

chmod +x test-carelink.sh
./test-carelink.sh
```

Expected output: A glucose number like `5.8`

### 2. Test with tmux Configuration

Add these lines to your `~/.tmux.conf` or `~/.config/tmux/tmux.conf`:

```bash
# Set your carelink-go server URL
set -g @carelink-url "http://your-server:8080"

# Test in status bar (temporary)
set -g status-right "Glucose: #(~/.config/tmux/plugins/tmux-carelink-go/scripts/carelink.sh) | %H:%M"
```

Reload tmux config:
```bash
tmux source-file ~/.tmux.conf
```

Check if the glucose value appears in your status bar.

### 3. Test with Dracula Theme

If using dracula-tmux, configure it like this:

```bash
# In your tmux.conf
set -g @plugin 'dracula/tmux'
set -g @plugin 'mrowling/tmux-carelink-go'

# Set carelink URL
set -g @carelink-url "http://your-server:8080"

# Add carelink to dracula plugins
set -g @dracula-plugins "carelink battery time"
set -g @dracula-carelink-colors "pink dark_gray"
```

Reload and check:
```bash
tmux source-file ~/.tmux.conf
```

### 4. Debug Issues

**If you see "Configure @carelink-url":**
```bash
# Check if the option is set
tmux show-option -gqv "@carelink-url"

# If empty, add to tmux.conf:
set -g @carelink-url "http://localhost:8080"
```

**If you see "No Data":**
```bash
# Test connectivity manually
curl -v http://your-server:8080/latest

# Check if curl works in the script
bash -x ~/.config/tmux/plugins/tmux-carelink-go/scripts/carelink.sh
```

**If you see "Parse Error":**
```bash
# Check the raw response
curl http://your-server:8080/latest

# Verify it contains sgv_mmol field
curl http://your-server:8080/latest | grep sgv_mmol
```

## Expected Behaviors

### Normal Operation
- Updates every 5 seconds (tmux refresh rate)
- Shows format like: `5.8 →` or `12.3 ↑`
- No flashing or errors

### Error States
- `Configure @carelink-url` - Need to set @carelink-url option
- `No Data` - Cannot reach server
- `Parse Error` - Invalid server response
- (empty) - Script not executable or path wrong

## Troubleshooting Checklist

- [ ] carelink-go server is running and accessible
- [ ] URL is correctly set via `set -g @carelink-url "..."`
- [ ] Script is executable: `chmod +x ~/.config/tmux/plugins/tmux-carelink-go/scripts/carelink.sh`
- [ ] Script works when run manually: `~/.config/tmux/plugins/tmux-carelink-go/scripts/carelink.sh`
- [ ] tmux config has been reloaded: `tmux source-file ~/.tmux.conf`
- [ ] Plugin is in the right location: `~/.config/tmux/plugins/tmux-carelink-go/`

## Manual Test Command

Run this to test the full chain:

```bash
# Set URL and test
tmux set-option -g @carelink-url "http://localhost:8080"
~/.config/tmux/plugins/tmux-carelink-go/scripts/carelink.sh
```

Should output something like: `5.8 →`
