#!/bin/bash
# Script para corregir endpoints en checkin_api_simple.rs

FILE="IdentityEngine/src/apps/sleep_coach/checkin_api_simple.rs"

echo "Corrigiendo endpoints en $FILE"

# Reemplazar Json(...) por (StatusCode::OK, Json(...))
sed -i 's/Json(serde_json::json!(check_ins))/(StatusCode::OK, Json(serde_json::json!(check_ins)))/' "$FILE"
sed -i 's/Json(check_in)/(StatusCode::OK, Json(check_in))/' "$FILE"
sed -i 's/Json(stats)/(StatusCode::OK, Json(stats))/' "$FILE"
sed -i 's/Json(serde_json::json!(check_ins))/(StatusCode::OK, Json(serde_json::json!(check_ins)))/' "$FILE"

echo "Endpoints corregidos"