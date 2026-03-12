# tmux-carelink-go

A tmux plugin that displays glucose readings from [carelink-go](https://github.com/mrowling/carelink-go) in your tmux status bar.

## Features

- Displays current blood glucose level in mmol/L
- Shows trend arrow (↑, →, ↓, etc.)
- Configurable carelink-go server URL
- Compatible with dracula-tmux theme

## Prerequisites

- [carelink-go](https://github.com/mrowling/carelink-go) running as an HTTP service
- `curl` installed on your system
- tmux plugin manager (TPM) or manual plugin installation

## Installation

### Using TPM (Tmux Plugin Manager)

Add to your `~/.tmux.conf` or `~/.config/tmux/tmux.conf`:

```bash
set -g @plugin 'mrowling/tmux-carelink-go'
```

Press `prefix + I` to install.

### Manual Installation

```bash
git clone https://github.com/mrowling/tmux-carelink-go ~/.config/tmux/plugins/tmux-carelink-go
```

Then add to your tmux config:

```bash
run-shell ~/.config/tmux/plugins/tmux-carelink-go/carelink.tmux
```

## Configuration

### Set your carelink-go server URL

Add this to your tmux config:

```bash
set -g @carelink-url "http://localhost:8080"
```

Example configurations:

```bash
# Local server
set -g @carelink-url "http://localhost:8080"

# Remote server
set -g @carelink-url "http://192.168.1.100:8080"

# HTTPS server
set -g @carelink-url "https://carelink.rowling-lab.org"
```

### Add to status bar

To display carelink data in your status bar, add `#{carelink}` to your status format:

```bash
set -g status-right 'Glucose: #(~/.config/tmux/plugins/tmux-carelink-go/scripts/carelink.sh) | %H:%M'
```

Or use a variable reference:

```bash
set -g @carelink-script "#(~/.config/tmux/plugins/tmux-carelink-go/scripts/carelink.sh)"
set -g status-right 'Glucose: #{@carelink-script} | %H:%M'
```

## Integration with dracula-tmux

If you're using the [dracula/tmux](https://github.com/dracula/tmux) theme, carelink-go can be integrated as a built-in plugin. See the [dracula-tmux integration guide](docs/DRACULA_INTEGRATION.md) for details.

Add to your dracula-tmux plugins:

```bash
set -g @dracula-plugins "carelink battery time"
set -g @dracula-carelink-colors "pink dark_gray"
```

## Output Format

The plugin displays glucose data in the following format:

```
5.8 →     # Glucose: 5.8 mmol/L, trend: flat
12.3 ↑    # Glucose: 12.3 mmol/L, trend: rising
4.2 ↓     # Glucose: 4.2 mmol/L, trend: falling
```

### Trend Arrows

- `⇈` - Rapidly rising (DoubleUp/TripleUp)
- `↑` - Rising (SingleUp)
- `↗` - Rising slowly (FortyFiveUp)
- `→` - Stable (Flat)
- `↘` - Falling slowly (FortyFiveDown)
- `↓` - Falling (SingleDown)
- `⇊` - Rapidly falling (DoubleDown/TripleDown)

### Error States

- `Set @carelink-url` - The carelink-go URL is not configured
- `No Data` - Cannot connect to carelink-go server or no response
- `Parse Error` - Invalid response from server

## Troubleshooting

### "Set @carelink-url" displayed

Add the carelink-go URL to your tmux config:

```bash
set -g @carelink-url "http://localhost:8080"
# or
set -g @carelink-url "https://carelink.rowling-lab.org"
```

Then reload your config:

```bash
tmux source-file ~/.tmux.conf
```

### "No Data" displayed

1. Check that carelink-go is running:
   ```bash
   curl http://localhost:8080/health
   ```

2. Verify the URL in your tmux config:
   ```bash
   tmux show-option -gqv "@carelink-url"
   ```

3. Test the script directly:
   ```bash
   ~/.config/tmux/plugins/tmux-carelink-go/scripts/carelink.sh
   ```

### "Parse Error" displayed

The carelink-go server returned an unexpected response. Check the server logs and verify it's running the latest version.

## Development

### Testing the script

You can test the script directly:

```bash
# Set test URL
export TMUX_CARELINK_URL="http://localhost:8080"

# Run script
./scripts/carelink.sh
```

### Customizing the output

Edit `scripts/carelink.sh` to customize the display format, add colors, or include additional data like age of reading.

## Related Projects

- [carelink-go](https://github.com/mrowling/carelink-go) - Go implementation of CareLink API bridge
- [dracula/tmux](https://github.com/dracula/tmux) - Dark theme for tmux
- [tmux-pomodoro-plus](https://github.com/olimorris/tmux-pomodoro-plus) - Similar plugin architecture

## License

MIT License

Copyright (c) 2026 Mitchell Rowling

## Credits

Based on the [carelink-go](https://github.com/mrowling/carelink-go) project.
