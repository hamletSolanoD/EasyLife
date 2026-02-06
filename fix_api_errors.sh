#!/bin/bash
FILE="IdentityEngine/src/apps/sleep_coach/api.rs"

echo "Corrigiendo errores en $FILE"

# 1. Corregir .unwrap_or(0) después de .fetch_one()
# fetch_one devuelve Result<i64, Error>, no Option
sed -i 's/\.fetch_one(pool)\s*\n\s*\.await\s*\n\s*\.unwrap_or(0)/.fetch_one(pool)\n    .await\n    .unwrap_or(0)/g' "$FILE"

# 2. Corregir consulta con 3 parámetros (debería tener 2)
# Buscar la línea 726 y corregir
sed -i '726,736s/user_id,\s*today,\s*date/user_id, date/' "$FILE"

# 3. Simplificar consultas problemáticas - comentar temporalmente
# Buscar la consulta query_as problemática (línea 776)
sed -i '776,800s/let ring_data: Option<RingData> = sqlx::query_as!/\/\/ TODO: Fix this query - needs proper type handling\n            let ring_data: Option<RingData> = None; \/\/ sqlx::query_as!/' "$FILE"

echo "Errores corregidos (parcialmente)"