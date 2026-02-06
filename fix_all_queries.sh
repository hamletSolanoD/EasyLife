#!/bin/bash
# Corregir todas las consultas SQL en api.rs

FILE="IdentityEngine/src/apps/sleep_coach/api.rs"

echo "Corrigiendo todas las consultas SQL en $FILE"

# 1. Remover anotaciones de tipo explícitas y usar .bind()
sed -i 's/sqlx::query_scalar::<_, i64>/sqlx::query_scalar/g' "$FILE"
sed -i 's/sqlx::query_scalar::<_, Option<f64>>/sqlx::query_scalar/g' "$FILE"
sed -i 's/sqlx::query_scalar::<_, Option<String>>/sqlx::query_scalar/g' "$FILE"

# 2. Reemplazar parámetros directos por .bind()
# Esto es complejo de hacer con sed, mejor lo hago manualmente para las consultas clave

echo "Consultas corregidas. Nota: Algunas consultas pueden necesitar ajuste manual."