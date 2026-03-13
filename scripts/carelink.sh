#!/usr/bin/env bash
# Carelink-go tmux plugin
# Displays glucose readings from carelink-go HTTP API

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CACHE_FILE="/tmp/tmux-carelink-cache-${USER}"
CACHE_DURATION=60  # seconds

# Get carelink-go URL from tmux option
get_carelink_url() {
  local url=$(tmux show-option -gqv "@carelink-url")
  echo "$url"
}

# Get Cloudflare Client ID from tmux option or environment variable
get_cf_client_id() {
  local client_id=$(tmux show-option -gqv "@carelink-cf-client-id")
  if [ -z "$client_id" ]; then
    client_id="${CARELINK_CF_CLIENT_ID}"
  fi
  echo "$client_id"
}

# Get Cloudflare Client Secret from tmux option or environment variable
get_cf_client_secret() {
  local client_secret=$(tmux show-option -gqv "@carelink-cf-client-secret")
  if [ -z "$client_secret" ]; then
    client_secret="${CARELINK_CF_CLIENT_SECRET}"
  fi
  echo "$client_secret"
}

# Convert trend number to arrow symbol
get_trend_arrow() {
  local trend=$1
  case $trend in
    1) echo "⇈" ;;  # DoubleUp/TripleUp
    2) echo "↑" ;;  # SingleUp
    3) echo "↗" ;;  # FortyFiveUp
    4) echo "→" ;;  # Flat
    5) echo "↘" ;;  # FortyFiveDown
    6) echo "↓" ;;  # SingleDown
    7) echo "⇊" ;;  # DoubleDown/TripleDown
    *) echo "" ;;   # NONE or unknown
  esac
}

# Check if cache is valid
is_cache_valid() {
  if [ ! -f "$CACHE_FILE" ]; then
    return 1
  fi
  
  local cache_time=$(stat -c %Y "$CACHE_FILE" 2>/dev/null || stat -f %m "$CACHE_FILE" 2>/dev/null)
  local current_time=$(date +%s)
  local age=$((current_time - cache_time))
  
  [ $age -lt $CACHE_DURATION ]
}

# Fetch and display glucose data
main() {
  local carelink_url=$(get_carelink_url)
  
  # Check if URL is configured
  if [ -z "$carelink_url" ]; then
    echo "Set @carelink-url"
    return
  fi
  
  # Use cache if valid
  if is_cache_valid; then
    cat "$CACHE_FILE"
    return
  fi
  
  # Get Cloudflare credentials
  local cf_client_id=$(get_cf_client_id)
  local cf_client_secret=$(get_cf_client_secret)
  
  # Check if credentials are partially configured
  if [ -n "$cf_client_id" ] && [ -z "$cf_client_secret" ]; then
    echo "CF Auth: Both ID and Secret required"
    return
  fi
  if [ -z "$cf_client_id" ] && [ -n "$cf_client_secret" ]; then
    echo "CF Auth: Both ID and Secret required"
    return
  fi
  
  local response=""
  local curl_exit_code=0
  
  # If Cloudflare credentials are configured, use them on every request
  if [ -n "$cf_client_id" ] && [ -n "$cf_client_secret" ]; then
    response=$(curl -s -f -m 5 \
      -H "CF-Access-Client-Id: ${cf_client_id}" \
      -H "CF-Access-Client-Secret: ${cf_client_secret}" \
      "${carelink_url}/latest" 2>/dev/null)
    curl_exit_code=$?
    
    # Check for authentication failure
    if [ $curl_exit_code -ne 0 ]; then
      echo "CF Auth Failed"
      return
    fi
    
  else
    # No Cloudflare auth configured, use regular request
    response=$(curl -s -f -m 5 "${carelink_url}/latest" 2>/dev/null)
    curl_exit_code=$?
  fi
  
  if [ $curl_exit_code -ne 0 ] || [ -z "$response" ]; then
    echo "No Data"
    return
  fi
  
  # Parse JSON response using basic grep/sed
  local sgv_mmol=$(echo "$response" | grep -o '"sgv_mmol":[0-9.]*' | cut -d: -f2)
  local trend=$(echo "$response" | grep -o '"trend":[0-9]*' | cut -d: -f2)
  local age_minutes=$(echo "$response" | grep -o '"age_minutes":[0-9]*' | cut -d: -f2)
  
  if [ -z "$sgv_mmol" ]; then
    echo "Parse Error"
    return
  fi
  
  # Build output
  local output="${sgv_mmol}"
  
  # Add trend arrow if available
  if [ -n "$trend" ]; then
    local arrow=$(get_trend_arrow "$trend")
    if [ -n "$arrow" ]; then
      output="${output} ${arrow}"
    fi
  fi
  
  # Cache the result
  echo "$output" > "$CACHE_FILE"
  echo "$output"
}

main
