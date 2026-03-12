#!/usr/bin/env bash
# Carelink-go tmux plugin
# Displays glucose readings from carelink-go HTTP API

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Get carelink-go URL from tmux option or use default from custom URL input
get_carelink_url() {
  local url=$(tmux show-option -gqv "@carelink-url")
  if [ -z "$url" ]; then
    url="TYPE_YOUR_URL_HERE"
  fi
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

# Fetch and display glucose data
main() {
  local carelink_url=$(get_carelink_url)
  
  # Check if URL is configured
  if [ "$carelink_url" = "TYPE_YOUR_URL_HERE" ]; then
    echo "Configure @carelink-url"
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
  
  echo "$output"
}

main
