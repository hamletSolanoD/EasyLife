#!/bin/bash

# 📱 EasyLife - Script para conectar con emulador de Android (WSL + Windows)
# Basado en el script original de Cursor que funcionaba

# Configurar ADB de Windows para WSL
export PATH="/mnt/c/Users/hamle/AppData/Local/Android/Sdk/platform-tools:$PATH"

# Definir ADB como variable
ADB="/mnt/c/Users/hamle/AppData/Local/Android/Sdk/platform-tools/adb.exe"

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  📱 Configurando Emulador Android${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# ========================================
# 1. Verificar que ADB esté instalado
# ========================================

if ! command -v adb &> /dev/null; then
    echo -e "${RED}❌ ADB no está instalado${NC}"
    echo -e "${YELLOW}   Instálalo con: sudo apt install adb${NC}"
    exit 1
fi

# ========================================
# 2. Obtener IP de WSL
# ========================================

WSL_IP=$(hostname -I | awk '{print $1}')
echo -e "${CYAN}🌐 IP de WSL:${NC} $WSL_IP"

# ========================================
# 3. Verificar dispositivos conectados
# ========================================

echo -e "${YELLOW}🔍 Buscando emuladores...${NC}"

# Reiniciar servidor ADB para detectar dispositivos
"$ADB" kill-server 2>/dev/null
sleep 1
"$ADB" start-server > /dev/null 2>&1

# Listar dispositivos
DEVICES=$("$ADB" devices | tail -n +2 | grep -v "^$")
DEVICE_COUNT=$(echo "$DEVICES" | grep -cE "device$|device\s" || echo "0")

echo ""
echo -e "${BLUE}📋 Dispositivos detectados:${NC}"
"$ADB" devices -l

echo ""

if [ $DEVICE_COUNT -eq 0 ]; then
    echo -e "${RED}❌ No se encontró ningún emulador${NC}"
    echo ""
    echo -e "${YELLOW}┌─────────────────────────────────────────────────┐${NC}"
    echo -e "${YELLOW}│  Para iniciar el emulador de Android:          │${NC}"
    echo -e "${YELLOW}└─────────────────────────────────────────────────┘${NC}"
    echo ""
    echo -e "${CYAN}Opción 1 - Android Studio (Recomendado):${NC}"
    echo "  1. Abre Android Studio en Windows"
    echo "  2. Ve a Device Manager (icono de teléfono 📱)"
    echo "  3. Inicia tu emulador preferido"
    echo ""
    echo -e "${CYAN}Opción 2 - Línea de comandos (Windows):${NC}"
    echo "  1. Abre PowerShell en Windows"
    echo "  2. Lista tus AVDs:"
    echo "     ${BLUE}emulator -list-avds${NC}"
    echo "  3. Inicia el emulador:"
    echo "     ${BLUE}emulator -avd <nombre_del_avd>${NC}"
    echo ""
    echo -e "${YELLOW}💡 Tip: Si ya tienes el emulador corriendo en Windows,${NC}"
    echo -e "${YELLOW}   es posible que ADB en WSL no lo detecte automáticamente.${NC}"
    echo ""
    echo -e "${CYAN}   Solución:${NC}"
    echo "   1. En Windows, abre CMD/PowerShell"
    echo "   2. Ejecuta: ${BLUE}adb tcpip 5555${NC}"
    echo "   3. Luego en WSL ejecuta:"
    echo "      ${BLUE}adb connect \$(cat /etc/resolv.conf | grep nameserver | awk '{print \$2}'):5555${NC}"
    echo ""
    exit 1
fi

echo -e "${GREEN}✅ Encontrado(s) $DEVICE_COUNT emulador(es)${NC}"
echo ""

# Mostrar información de cada dispositivo
for device in $("$ADB" devices | tail -n +2 | grep -E "device$|device\s" | awk '{print $1}'); do
    MODEL=$("$ADB" -s $device shell getprop ro.product.model 2>/dev/null | tr -d '\r')
    ANDROID_VERSION=$("$ADB" -s $device shell getprop ro.build.version.release 2>/dev/null | tr -d '\r')
    echo -e "${BLUE}   📱 Dispositivo:${NC} $device"
    echo -e "${BLUE}      Modelo:${NC} ${MODEL:-Desconocido}"
    echo -e "${BLUE}      Android:${NC} ${ANDROID_VERSION:-N/A}"
    echo ""
done

# ========================================
# 4. Exportar variables para Expo
# ========================================

echo -e "${CYAN}🔧 Configuración para Expo:${NC}"
echo ""
echo -e "${BLUE}   EXPO_DEVTOOLS_LISTEN_ADDRESS=0.0.0.0${NC}"
echo -e "${BLUE}   Expo URL: exp://$WSL_IP:8081${NC}"
echo ""
echo -e "${YELLOW}💡 Usa estos comandos para iniciar Expo:${NC}"
echo ""
echo -e "${GREEN}   cd SleepCoach${NC}"
echo -e "${GREEN}   EXPO_DEVTOOLS_LISTEN_ADDRESS=0.0.0.0 npx expo start --lan${NC}"
echo ""
echo -e "${YELLOW}💡 O presiona 'a' cuando Expo esté corriendo para abrir en Android${NC}"
echo ""

# Guardar información para uso posterior
export EMULATOR_DEVICE=$("$ADB" devices | tail -n +2 | grep -E "device$|device\s" | head -1 | awk '{print $1}')
export WSL_IP=$WSL_IP

echo -e "${GREEN}✅ Configuración completa${NC}"
echo ""

# ========================================
# 5. Función helper para abrir Expo en emulador
# ========================================

echo -e "${CYAN}📱 Para abrir la app en el emulador automáticamente:${NC}"
echo ""
echo -e "${BLUE}   Después de iniciar Expo, ejecuta:${NC}"
echo -e "${GREEN}   adb shell am start -a android.intent.action.VIEW -d \"exp://$WSL_IP:8081\"${NC}"
echo ""

exit 0
