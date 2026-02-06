#!/bin/bash
FILE="IdentityEngine/src/apps/sleep_coach/analysis/sleep_patterns.rs"

# Reemplazar chrono::Weekday:: por Weekday::
sed -i 's/chrono::Weekday::/Weekday::/g' "$FILE"

# Reemplazar match weekday { ... } que usa chrono::Weekday
sed -i 's/match weekday {/match weekday {/' "$FILE"

echo "Weekday references fixed"