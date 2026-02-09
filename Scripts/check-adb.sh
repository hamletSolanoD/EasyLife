#!/bin/bash

# Script para verificar que ADB esté funcionando correctamente

# Configurar ADB de Windows para WSL
export PATH="/mnt/c/Users/hamle/AppData/Local/Android/Sdk/platform-tools:$PATH"

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  🔍 Verificando Configuración ADB${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

# 1. Verificar que el alias esté cargado
echo -e "${BLUE}1. Verificando alias de ADB...${NC}"
if alias adb 2>/dev/null | grep -q "adb.exe"; then
    echo -e "${GREEN}   ✅ Alias configurado correctamente${NC}"
else
    echo -e "${YELLOW}   ⚠️  Alias no configurado. Recargando bashrc...${NC}"
    source ~/.bashrc
    if alias adb 2>/dev/null | grep -q "adb.exe"; then
        echo -e "${GREEN}   ✅ Alias ahora está configurado${NC}"
    else
        echo -e "${RED}   ❌ No se pudo cargar el alias${NC}"
        exit 1
    fi
fi
echo ""

# 2. Verificar que adb.exe exista
echo -e "${BLUE}2. Verificando que adb.exe exista...${NC}"
if [ -f "/mnt/c/Users/hamle/AppData/Local/Android/Sdk/platform-tools/adb.exe" ]; then
    echo -e "${GREEN}   ✅ adb.exe encontrado${NC}"
else
    echo -e "${RED}   ❌ adb.exe no encontrado${NC}"
    exit 1
fi
echo ""

# 3. Ejecutar adb.exe directamente
echo -e "${BLUE}3. Verificando dispositivos con adb.exe...${NC}"
/mnt/c/Users/hamle/AppData/Local/Android/Sdk/platform-tools/adb.exe devices
echo ""

# 4. Ejecutar adb con el alias
echo -e "${BLUE}4. Verificando dispositivos con alias 'adb'...${NC}"
adb devices
echo ""

# 5. Contar dispositivos
DEVICE_COUNT=$(adb devices 2>/dev/null | tail -n +2 | grep -v "^$" | grep -c "\sdevice" || echo "0")

if [ $DEVICE_COUNT -gt 0 ]; then
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  ✅ ¡ÉXITO! Emulador conectado${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "${CYAN}Dispositivos encontrados: $DEVICE_COUNT${NC}"
    echo ""
    echo -e "${YELLOW}🚀 Ahora puedes ejecutar:${NC}"
    echo -e "${GREEN}   ./start-easylife.sh${NC}"
    echo ""
else
    echo -e "${RED}========================================${NC}"
    echo -e "${RED}  ❌ No se detectó el emulador${NC}"
    echo -e "${RED}========================================${NC}"
    echo ""
    echo -e "${YELLOW}Verifica que:${NC}"
    echo "  1. El emulador esté corriendo en Windows"
    echo "  2. En Windows PowerShell: adb devices"
    echo "     Debería mostrar: emulator-5554"
    echo ""
fi
