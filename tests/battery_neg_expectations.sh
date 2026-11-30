#!/bin/bash
# Per-target negative expectations. Unlisted rows keep the manifest contract.
# A new Linux-only builtin without an entry fails closed on Windows.
battery_neg_matches() {
  local file=$1 exp=$2 le=$3 we=$4 l=$5 w=$6 key guard win_exp=$2
  [ "$le" = 1 ] && [ "$we" = 1 ] || return 1
  [[ "$l" == *"$exp"* ]] || return 1
  battery_windows_neg_matches "$file" "$exp" "$we" "$w"
}

# Native Windows runner exercises only this half, never a synthetic Linux run.
battery_windows_neg_matches() {
  local file=$1 win_exp=$2 we=$3 w=$4 key guard
  [ "$we" = 1 ] || return 1
  while IFS=$'\t' read -r key guard; do
    guard=${guard%$'\r'}
    if [ "$key" = "$file" ]; then
      # Registered platform diagnostics must be the entire diagnostic line.
      [[ "$w" =~ ^error:\ line\ [0-9]+:\ (.*)$ ]] || return 1
      [ "${BASH_REMATCH[1]}" = "$guard" ]
      return $?
    fi
  done < "${BASH_SOURCE[0]%/*}/battery_neg_windows.tsv"
  [[ "$w" == *"$win_exp"* ]]
}
