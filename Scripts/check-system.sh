#!/bin/bash

# 🔍 EasyLife - Script de Diagnóstico del Sistema

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "🔍 EasyLife - Diagnóstico del Sistema"
echo "======================================"
echo ""

# Función para verificar comando
check_command() {
    if command -v $1 &> /dev/null; then
        echo -e "${GREEN}✅ $1 instalado${NC}"
        if [ ! -z "$2" ]; then
            VERSION=$($1 $2 2>&1 | head -1)
            echo -e "   ${BLUE}→ $VERSION${NC}"
        fi
        return 0
    else
        echo -e "${RED}❌ $1 NO instalado${NC}"
        return 1
    fi
}

# Verificar herramientas necesarias
echo -e "${YELLOW}📦 Verificando herramientas instaladas:${NC}"
echo ""

check_command "psql" "--version"
check_command "postgres" "--version"
check_command "cargo" "--version"
check_command "rustc" "--version"
check_command "node" "--version"
check_command "npm" "--version"
check_command "npx" "--version"
check_command "adb" "version" | head -1

echo ""
echo -e "${YELLOW}🔌 Verificando servicios:${NC}"
echo ""

# PostgreSQL
if pgrep -x postgres > /dev/null; then
    echo -e "${GREEN}✅ PostgreSQL está corriendo${NC}"
    pg_isready -h localhost -p 5432 &> /dev/null && \
        echo -e "   ${BLUE}→ Puerto 5432 accesible${NC}" || \
        echo -e "   ${RED}→ Puerto 5432 no accesible${NC}"
else
    echo -e "${RED}❌ PostgreSQL NO está corriendo${NC}"
    echo -e "   ${YELLOW}→ Intenta: sudo service postgresql start${NC}"
fi

# Backend
if [ -f "IdentityEngine/backend.pid" ] && kill -0 $(cat IdentityEngine/backend.pid) 2>/dev/null; then
    echo -e "${GREEN}✅ Backend está corriendo${NC}"
    echo -e "   ${BLUE}→ PID: $(cat IdentityEngine/backend.pid)${NC}"
else
    echo -e "${YELLOW}⚠️  Backend NO está corriendo${NC}"
fi

# Puerto 3000
if nc -z localhost 3000 2>/dev/null; then
    echo -e "${GREEN}✅ Puerto 3000 está en uso (Backend activo)${NC}"
else
    echo -e "${YELLOW}⚠️  Puerto 3000 libre${NC}"
fi

echo ""
echo -e "${YELLOW}🌐 Configuración de red:${NC}"
echo ""

# IPs
WSL_IP=$(hostname -I | awk '{print $1}')
WINDOWS_IP=$(cat /etc/resolv.conf | grep nameserver | awk '{print $2}')

echo -e "${BLUE}WSL IP:${NC} $WSL_IP"
echo -e "${BLUE}Windows IP (desde WSL):${NC} $WINDOWS_IP"

echo ""
echo -e "${YELLOW}📱 Dispositivos Android:${NC}"
echo ""

# ADB devices
adb devices 2>/dev/null | tail -n +2 | grep -v "^$" | while read line; do
    echo -e "${GREEN}✅${NC} $line"
done

if [ $(adb devices 2>/dev/null | tail -n +2 | grep -v "^$" | wc -l) -eq 0 ]; then
    echo -e "${YELLOW}⚠️  No hay dispositivos Android conectados${NC}"
    echo -e "   ${BLUE}→ Asegúrate de que el emulador esté corriendo en Windows${NC}"
    echo -e "   ${BLUE}→ Intenta: adb connect $WINDOWS_IP:5555${NC}"
fi

echo ""
echo -e "${YELLOW}🗄️  Base de Datos:${NC}"
echo ""

# Verificar conexión a base de datos
export PGPASSWORD="ardunity2002"
if psql -h localhost -U postgres -p 5432 -lqt 2>/dev/null | cut -d \| -f 1 | grep -qw identity_engine; then
    echo -e "${GREEN}✅ Base de datos 'identity_engine' existe${NC}"

    # Verificar migraciones
    MIGRATIONS_COUNT=$(psql -h localhost -U postgres -p 5432 -d identity_engine -tAc \
        "SELECT COUNT(*) FROM schema_migrations" 2>/dev/null || echo "0")
    echo -e "   ${BLUE}→ Migraciones aplicadas: $MIGRATIONS_COUNT${NC}"
else
    echo -e "${RED}❌ Base de datos 'identity_engine' NO existe${NC}"
    echo -e "   ${YELLOW}→ Se creará automáticamente al ejecutar start-easylife.sh${NC}"
fi

echo ""
echo -e "${YELLOW}📂 Estructura del proyecto:${NC}"
echo ""

# Verificar directorios
[ -d "IdentityEngine" ] && echo -e "${GREEN}✅ IdentityEngine/${NC}" || echo -e "${RED}❌ IdentityEngine/${NC}"
[ -d "SleepCoach" ] && echo -e "${GREEN}✅ SleepCoach/${NC}" || echo -e "${RED}❌ SleepCoach/${NC}"
[ -f "IdentityEngine/Cargo.toml" ] && echo -e "${GREEN}✅ IdentityEngine/Cargo.toml${NC}" || echo -e "${RED}❌ IdentityEngine/Cargo.toml${NC}"
[ -f "IdentityEngine/.env" ] && echo -e "${GREEN}✅ IdentityEngine/.env${NC}" || echo -e "${RED}❌ IdentityEngine/.env${NC}"
[ -f "SleepCoach/package.json" ] && echo -e "${GREEN}✅ SleepCoach/package.json${NC}" || echo -e "${RED}❌ SleepCoach/package.json${NC}"
[ -f "SleepCoach/.env" ] && echo -e "${GREEN}✅ SleepCoach/.env${NC}" || echo -e "${RED}❌ SleepCoach/.env${NC}"
[ -d "SleepCoach/node_modules" ] && echo -e "${GREEN}✅ SleepCoach/node_modules/${NC}" || echo -e "${YELLOW}⚠️  SleepCoach/node_modules/ (ejecuta: cd SleepCoach && npm install)${NC}"

echo ""
echo -e "${YELLOW}⚙️  Configuración:${NC}"
echo ""

# Leer configuración del backend
if [ -f "IdentityEngine/.env" ]; then
    echo -e "${BLUE}IdentityEngine/.env:${NC}"
    grep -E "DATABASE_URL|PORT" IdentityEngine/.env | sed 's/^/  /'
else
    echo -e "${RED}❌ IdentityEngine/.env no encontrado${NC}"
fi

echo ""

# Leer configuración del frontend
if [ -f "SleepCoach/.env" ]; then
    echo -e "${BLUE}SleepCoach/.env:${NC}"
    cat SleepCoach/.env | sed 's/^/  /'
else
    echo -e "${RED}❌ SleepCoach/.env no encontrado${NC}"
fi

echo ""
echo -e "${YELLOW}💡 Recomendaciones:${NC}"
echo ""

# Recomendaciones basadas en el diagnóstico
RECOMMENDATIONS=0

if ! command -v cargo &> /dev/null; then
    echo -e "${BLUE}→${NC} Instala Rust: curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
    RECOMMENDATIONS=$((RECOMMENDATIONS + 1))
fi

if ! pgrep -x postgres > /dev/null; then
    echo -e "${BLUE}→${NC} Inicia PostgreSQL: sudo service postgresql start"
    RECOMMENDATIONS=$((RECOMMENDATIONS + 1))
fi

if [ ! -d "SleepCoach/node_modules" ]; then
    echo -e "${BLUE}→${NC} Instala dependencias del frontend: cd SleepCoach && npm install"
    RECOMMENDATIONS=$((RECOMMENDATIONS + 1))
fi

if [ $(adb devices 2>/dev/null | tail -n +2 | grep -v "^$" | wc -l) -eq 0 ]; then
    echo -e "${BLUE}→${NC} Inicia el emulador de Android en Windows"
    echo -e "${BLUE}→${NC} Conecta ADB: adb connect $WINDOWS_IP:5555"
    RECOMMENDATIONS=$((RECOMMENDATIONS + 1))
fi

if [ $RECOMMENDATIONS -eq 0 ]; then
    echo -e "${GREEN}✅ Todo parece estar configurado correctamente${NC}"
    echo -e "${GREEN}   Puedes ejecutar: ./start-easylife.sh${NC}"
fi

echo ""
echo "======================================"
echo "Diagnóstico completado"
echo "======================================"
