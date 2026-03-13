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
set -g @carelink-url "https://your-server.example.com"
```

### Cloudflare Access Authentication (Optional)

If your carelink-go server is protected by [Cloudflare Access](https://developers.cloudflare.com/cloudflare-one/access-controls/service-credentials/service-tokens/), you can configure service token authentication.

#### Creating Cloudflare Service Tokens

1. In [Cloudflare One](https://one.dash.cloudflare.com), go to **Access controls** > **Service credentials** > **Service Tokens**
2. Select **Create Service Token**
3. Name your token (e.g., "tmux-carelink-go")
4. Choose a duration
5. Copy the Client ID and Client Secret

**Warning:** The Client Secret is only shown once. Store it securely.

#### Configuring Authentication

**Option 1: Using tmux options (Recommended)**

Add to your `~/.tmux.conf` or `~/.config/tmux/tmux.conf`:

```bash
set -g @carelink-cf-client-id "your-client-id.access"
set -g @carelink-cf-client-secret "your-client-secret"
```

**Option 2: Using environment variables**

Add to your shell profile (`~/.bashrc`, `~/.zshrc`, etc.):

```bash
export CARELINK_CF_CLIENT_ID="your-client-id.access"
export CARELINK_CF_CLIENT_SECRET="your-client-secret"
```

**Note:** Tmux options take precedence over environment variables if both are set.

#### How Authentication Works

The plugin sends your Client ID and Secret on every request using the `CF-Access-Client-Id` and `CF-Access-Client-Secret` headers. This is the standard Cloudflare Access service token authentication method.

#### Security Considerations

- Credentials are read from tmux options or environment variables (not written to disk)
- No credentials are logged or displayed in error messages
- Service tokens are sent securely over HTTPS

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
- `CF Auth: Both ID and Secret required` - Only one Cloudflare credential is configured (need both)
- `CF Auth Failed` - Cloudflare authentication failed (invalid or expired credentials)

## Troubleshooting

### "Set @carelink-url" displayed

Add the carelink-go URL to your tmux config:

```bash
set -g @carelink-url "http://localhost:8080"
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

### Cloudflare Authentication Issues

#### "CF Auth: Both ID and Secret required"

Only one Cloudflare credential is configured. You need to set both:

```bash
set -g @carelink-cf-client-id "your-client-id.access"
set -g @carelink-cf-client-secret "your-client-secret"
```

Then reload your config:

```bash
tmux source-file ~/.tmux.conf
```

#### "CF Auth Failed"

Your Cloudflare credentials are invalid or expired.

1. Verify your credentials are correct:
   ```bash
   tmux show-option -gqv "@carelink-cf-client-id"
   tmux show-option -gqv "@carelink-cf-client-secret"
   ```

2. Test authentication manually:
   ```bash
   curl -H "CF-Access-Client-Id: YOUR_CLIENT_ID" \
        -H "CF-Access-Client-Secret: YOUR_CLIENT_SECRET" \
        https://your-server.example.com/latest
   ```

3. If the token is expired, [renew it in Cloudflare One](https://developers.cloudflare.com/cloudflare-one/access-controls/service-credentials/service-tokens/#renew-service-tokens) or create a new service token

4. Make sure your Cloudflare Access application is configured with a **Service Auth** policy to accept service tokens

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
