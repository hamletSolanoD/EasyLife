#!/usr/bin/env python3
import re

with open('IdentityEngine/src/apps/sleep_coach/api.rs', 'r') as f:
    content = f.read()

# Patrón para encontrar consultas sqlx::query_scalar con parámetros directos
pattern = r'sqlx::query_scalar\([\s\n]*r#"([^"]+)"#,[\s\n]*([^)\s\n]+)[\s\n]*\)'

def replace_query(match):
    query = match.group(1)
    param = match.group(2).strip()
    
    # Si el parámetro es user_id o date, usar .bind()
    if param in ['user_id', 'date', 'today']:
        return f'sqlx::query_scalar(\n        r#"{query}"#\n    )\n    .bind({param})'
    
    return match.group(0)

# Aplicar reemplazo
new_content = re.sub(pattern, replace_query, content, flags=re.DOTALL)

# También necesitamos corregir .unwrap_or(Ok(0)) que es incorrecto
new_content = new_content.replace('.unwrap_or(Ok(0))', '.unwrap_or(0)')

with open('IdentityEngine/src/apps/sleep_coach/api.rs', 'w') as f:
    f.write(new_content)

print("Consultas SQL corregidas")