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
  
  # Fetch latest glucose reading
  local response=$(curl -s -f -m 5 "${carelink_url}/latest" 2>/dev/null)
  
  if [ $? -ne 0 ] || [ -z "$response" ]; then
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
