#!/bin/bash
# Script para corregir consultas SQL en api.rs

FILE="IdentityEngine/src/apps/sleep_coach/api.rs"

echo "Corrigiendo consultas SQL en $FILE"

# 1. Corregir consultas con fetch_one que devuelven Option
sed -i 's/let average_duration: Option<f64> = sqlx::query_scalar!/let average_duration: Option<f64> = sqlx::query_scalar::<_, Option<f64>>/' "$FILE"
sed -i 's/let total_duration: Option<f64> = sqlx::query_scalar!/let total_duration: Option<f64> = sqlx::query_scalar::<_, Option<f64>>/' "$FILE"
sed -i 's/let todays_ring: Option<String> = sqlx::query_scalar!/let todays_ring: Option<String> = sqlx::query_scalar::<_, Option<String>>/' "$FILE"

# 2. Corregir consultas con fetch_one que devuelven i64
sed -i 's/let current_streak: i64 = sqlx::query_scalar!/let current_streak: i64 = sqlx::query_scalar::<_, i64>/' "$FILE"
sed -i 's/let best_streak: i64 = sqlx::query_scalar!/let best_streak: i64 = sqlx::query_scalar::<_, i64>/' "$FILE"

# 3. Corregir consulta query_as
sed -i 's/let ring_data: Option<(bool, i64, i64)> = sqlx::query_as!/let ring_data: Option<RingData> = sqlx::query_as!/' "$FILE"

# 4. Actualizar el uso de ring_data después de la consulta
sed -i 's/if let Some((success, duration_minutes, score)) = ring_data {/if let Some(ring_data) = ring_data {/' "$FILE"
sed -i 's/    let success = ring_data.success;/    let success = ring_data.success;/' "$FILE"
sed -i 's/    let duration_minutes = ring_data.duration_minutes;/    let duration_minutes = ring_data.duration_minutes;/' "$FILE"
sed -i 's/    let score = ring_data.score;/    let score = ring_data.score;/' "$FILE"

echo "Consultas SQL corregidas"