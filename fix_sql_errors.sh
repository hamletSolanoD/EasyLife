#!/bin/bash
# Corregir errores de consultas SQL en api.rs

FILE="IdentityEngine/src/apps/sleep_coach/api.rs"

echo "Corrigiendo consultas SQL en $FILE"

# Corregir consulta de successful_rings
sed -i 's/let successful_rings: i64 = sqlx::query_scalar(/let successful_rings_result: Result<i64, _> = sqlx::query_scalar(/' "$FILE"
sed -i 's/    .unwrap_or(Ok(0))\n    .unwrap_or(0);/    .await;\n    \n    let successful_rings = successful_rings_result.unwrap_or(0);/' "$FILE"

# Corregir consulta de average_duration
sed -i 's/let average_duration: Option<f64> = sqlx::query_scalar(/let average_duration_result: Result<Option<f64>, _> = sqlx::query_scalar(/' "$FILE"
sed -i 's/    .fetch_one(pool)\n    .await\n    .unwrap_or(Ok(None))\n    .unwrap_or(None);/    .fetch_one(pool)\n    .await;\n    \n    let average_duration = average_duration_result.unwrap_or(None);/' "$FILE"

# Corregir consulta de total_duration
sed -i 's/let total_duration: Option<f64> = sqlx::query_scalar(/let total_duration_result: Result<Option<f64>, _> = sqlx::query_scalar(/' "$FILE"
sed -i 's/    .fetch_one(pool)\n    .await\n    .unwrap_or(Ok(None))\n    .unwrap_or(None);/    .fetch_one(pool)\n    .await;\n    \n    let total_duration = total_duration_result.unwrap_or(None);/' "$FILE"

# Corregir consulta de current_streak
sed -i 's/let current_streak: i64 = sqlx::query_scalar(/let current_streak_result: Result<i64, _> = sqlx::query_scalar(/' "$FILE"
sed -i 's/    .fetch_one(pool)\n    .await\n    .unwrap_or(Ok(0))\n    .unwrap_or(0);/    .fetch_one(pool)\n    .await;\n    \n    let current_streak = current_streak_result.unwrap_or(0);/' "$FILE"

# Corregir consulta de best_streak
sed -i 's/let best_streak: i64 = sqlx::query_scalar(/let best_streak_result: Result<i64, _> = sqlx::query_scalar(/' "$FILE"
sed -i 's/    .fetch_one(pool)\n    .await\n    .unwrap_or(Ok(0))\n    .unwrap_or(0);/    .fetch_one(pool)\n    .await;\n    \n    let best_streak = best_streak_result.unwrap_or(0);/' "$FILE"

# Corregir consulta de todays_ring
sed -i 's/let todays_ring: Option<String> = sqlx::query_scalar(/let todays_ring_result: Result<Option<String>, _> = sqlx::query_scalar(/' "$FILE"
sed -i 's/    .fetch_optional(pool)\n    .await\n    .unwrap_or(Ok(None))\n    .unwrap_or(None);/    .fetch_optional(pool)\n    .await;\n    \n    let todays_ring = todays_ring_result.unwrap_or(None);/' "$FILE"

echo "Consultas SQL corregidas"