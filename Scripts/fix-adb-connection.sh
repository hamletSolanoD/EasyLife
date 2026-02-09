#!/bin/bash

# 🔧 Script para conectar ADB de WSL con emulador de Windows
# Prueba múltiples métodos

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  🔧 Configurando ADB para WSL${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

# ========================================
# Método 1: Verificar ADB actual
# ========================================

echo -e "${BLUE}📋 Método 1: Verificar estado actual${NC}"
echo ""

adb kill-server 2>/dev/null
sleep 1
adb start-server > /dev/null 2>&1

echo "Dispositivos detectados:"
adb devices -l

DEVICE_COUNT=$(adb devices | tail -n +2 | grep -v "^$" | grep "device$" | wc -l)

if [ $DEVICE_COUNT -gt 0 ]; then
    echo ""
    echo -e "${GREEN}✅ ¡Emulador ya conectado! No necesitas hacer nada más${NC}"
    exit 0
fi

echo -e "${YELLOW}⚠️  No hay dispositivos conectados${NC}"
echo ""

# ========================================
# Método 2: Usar ADB de Windows vía .exe
# ========================================

echo -e "${BLUE}📋 Método 2: Usar ADB de Windows directamente${NC}"
echo ""

# Buscar ADB.exe de Windows
WINDOWS_USER=$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')
ANDROID_SDK_PATH="/mnt/c/Users/$WINDOWS_USER/AppData/Local/Android/Sdk/platform-tools/adb.exe"

if [ -f "$ANDROID_SDK_PATH" ]; then
    echo -e "${GREEN}✅ Encontrado ADB de Windows en: $ANDROID_SDK_PATH${NC}"
    echo ""
    echo "Ejecutando desde Windows:"
    "$ANDROID_SDK_PATH" devices

    # Crear alias para usar ADB de Windows
    echo ""
    echo -e "${CYAN}💡 Creando alias 'adb-windows'...${NC}"

    cat >> ~/.bash_aliases << 'EOF'

# ADB de Windows para usar en WSL
alias adb-windows='/mnt/c/Users/$WINDOWS_USER/AppData/Local/Android/Sdk/platform-tools/adb.exe'
EOF

    source ~/.bash_aliases 2>/dev/null

    echo -e "${GREEN}✅ Alias creado. Usa 'adb-windows' para ejecutar comandos${NC}"
    echo ""
    echo -e "${YELLOW}💡 Para usar permanentemente, agrega esto a tu ~/.bashrc:${NC}"
    echo ""
    echo -e "${BLUE}export ADB_PATH=\"$ANDROID_SDK_PATH\"${NC}"
    echo -e "${BLUE}alias adb=\"\$ADB_PATH\"${NC}"
    echo ""
else
    echo -e "${YELLOW}⚠️  No se encontró ADB de Windows en la ruta esperada${NC}"
    echo ""
fi

# ========================================
# Método 3: Configurar ADB_SERVER_SOCKET
# ========================================

echo -e "${BLUE}📋 Método 3: Configurar variables de entorno${NC}"
echo ""

WINDOWS_IP=$(cat /etc/resolv.conf | grep nameserver | awk '{print $2}')
echo -e "${CYAN}IP de Windows: $WINDOWS_IP${NC}"

echo ""
echo -e "${YELLOW}Instrucciones para configurar ADB permanentemente:${NC}"
echo ""
echo "Agrega esto a tu ~/.bashrc:"
echo ""
echo -e "${BLUE}# Usar ADB server de Windows${NC}"
echo -e "${BLUE}export ADB_SERVER_SOCKET=tcp:$WINDOWS_IP:5037${NC}"
echo ""

# ========================================
# Método 4: Port forwarding con socat
# ========================================

echo -e "${BLUE}📋 Método 4: Port forwarding (requiere socat)${NC}"
echo ""

if command -v socat &> /dev/null; then
    echo -e "${GREEN}✅ socat instalado${NC}"
    echo ""
    echo "Para crear un túnel permanente, ejecuta:"
    echo ""
    echo -e "${BLUE}socat TCP-LISTEN:5037,reuseaddr,fork TCP:$WINDOWS_IP:5037 &${NC}"
    echo ""
else
    echo -e "${YELLOW}⚠️  socat no instalado${NC}"
    echo ""
    echo "Para instalar:"
    echo -e "${BLUE}sudo apt install socat${NC}"
    echo ""
fi

# ========================================
# Resumen
# ========================================

echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  📋 Resumen de Soluciones${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

echo -e "${YELLOW}Opción A - MÁS SIMPLE (Recomendado):${NC}"
echo "  Reinicia WSL y el emulador juntos:"
echo ""
echo "  1. En Windows PowerShell:"
echo -e "     ${BLUE}wsl --shutdown${NC}"
echo "  2. Reinicia el emulador de Android"
echo "  3. Vuelve a abrir WSL"
echo "  4. Ejecuta: ${BLUE}adb devices${NC}"
echo ""

echo -e "${YELLOW}Opción B - Usar ADB de Windows:${NC}"
echo "  Agrega a ~/.bashrc:"
echo -e "  ${BLUE}export PATH=\"/mnt/c/Users/$WINDOWS_USER/AppData/Local/Android/Sdk/platform-tools:\$PATH\"${NC}"
echo ""

echo -e "${YELLOW}Opción C - Variable de entorno:${NC}"
echo "  Agrega a ~/.bashrc:"
echo -e "  ${BLUE}export ADB_SERVER_SOCKET=tcp:$WINDOWS_IP:5037${NC}"
echo ""

echo -e "${YELLOW}Opción D - Conectar manualmente cada vez:${NC}"
echo "  En Windows: ${BLUE}adb tcpip 5555${NC}"
echo "  En WSL: ${BLUE}adb connect $WINDOWS_IP:5555${NC}"
echo ""

echo -e "${CYAN}Después de aplicar una solución, ejecuta:${NC}"
echo -e "${GREEN}./connect-emulator.sh${NC}"
echo ""
