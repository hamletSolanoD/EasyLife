#!/bin/bash

# 🚀 EasyLife - Script de inicio automático
# Inicia PostgreSQL, IdentityEngine (backend) y SleepCoach (frontend)
# Conecta con el emulador de Android en Windows desde WSL

set -e  # Salir en caso de error

# Configurar ADB de Windows para WSL (sin depender de .bashrc)
export PATH="/mnt/c/Users/hamle/AppData/Local/Android/Sdk/platform-tools:$PATH"

# Definir ADB como variable para usar en el script
ADB="/mnt/c/Users/hamle/AppData/Local/Android/Sdk/platform-tools/adb.exe"

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Variables de configuración
PROJECT_ROOT="/home/hamlets/projects/EasyLife"
BACKEND_DIR="$PROJECT_ROOT/IdentityEngine"
FRONTEND_DIR="$PROJECT_ROOT/SleepCoach"
DB_PASSWORD="ardunity2002"
DB_USER="postgres"
DB_NAME="identity_engine"
DB_PORT="5432"
BACKEND_PORT="3000"

# Archivos de log
BACKEND_LOG="$BACKEND_DIR/backend_running.log"
FRONTEND_LOG="$FRONTEND_DIR/frontend_running.log"

# Función para imprimir encabezados
print_header() {
    echo ""
    echo -e "${CYAN}========================================${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}========================================${NC}"
    echo ""
}

# Función para verificar si un proceso está corriendo
is_running() {
    pgrep -f "$1" > /dev/null 2>&1
}

# Función para esperar a que un puerto esté disponible
wait_for_port() {
    local port=$1
    local max_attempts=30
    local attempt=0

    echo -e "${YELLOW}⏳ Esperando que el puerto $port esté disponible...${NC}"

    while ! nc -z localhost $port 2>/dev/null; do
        attempt=$((attempt + 1))
        if [ $attempt -ge $max_attempts ]; then
            echo -e "${RED}❌ Timeout esperando el puerto $port${NC}"
            return 1
        fi
        sleep 1
    done

    echo -e "${GREEN}✅ Puerto $port está disponible${NC}"
    return 0
}

# Función para limpiar procesos al salir
cleanup() {
    echo ""
    echo -e "${YELLOW}🛑 Deteniendo servicios...${NC}"

    if [ -f "$BACKEND_DIR/backend.pid" ]; then
        kill $(cat "$BACKEND_DIR/backend.pid") 2>/dev/null || true
        rm -f "$BACKEND_DIR/backend.pid"
    fi

    if [ -f "$FRONTEND_DIR/frontend.pid" ]; then
        kill $(cat "$FRONTEND_DIR/frontend.pid") 2>/dev/null || true
        rm -f "$FRONTEND_DIR/frontend.pid"
    fi

    echo -e "${GREEN}✅ Limpieza completada${NC}"
    exit 0
}

# Registrar función de limpieza
trap cleanup SIGINT SIGTERM

# ========================================
# INICIO DEL SCRIPT
# ========================================

clear
print_header "🚀 EasyLife - Sistema de Inicio Automático"

echo -e "${BLUE}Directorio del proyecto: ${NC}$PROJECT_ROOT"
echo -e "${BLUE}Backend (IdentityEngine): ${NC}$BACKEND_DIR"
echo -e "${BLUE}Frontend (SleepCoach): ${NC}$FRONTEND_DIR"
echo ""

# ========================================
# 1. INICIAR POSTGRESQL
# ========================================

print_header "1️⃣  Iniciando PostgreSQL"

if is_running "postgres"; then
    echo -e "${GREEN}✅ PostgreSQL ya está corriendo${NC}"
else
    echo -e "${YELLOW}⚙️  Iniciando PostgreSQL...${NC}"

    # Intentar iniciar PostgreSQL de diferentes formas
    if command -v pg_ctl &> /dev/null; then
        pg_ctl -D /usr/local/var/postgres start 2>/dev/null || true
    fi

    # Intentar con systemctl (si está disponible sin sudo)
    if command -v systemctl &> /dev/null; then
        systemctl start postgresql 2>/dev/null || true
    fi

    # Esperar un momento
    sleep 2

    if is_running "postgres"; then
        echo -e "${GREEN}✅ PostgreSQL iniciado correctamente${NC}"
    else
        echo -e "${YELLOW}⚠️  PostgreSQL podría no estar corriendo en este sistema${NC}"
        echo -e "${YELLOW}   El script continuará asumiendo que PostgreSQL está disponible${NC}"
    fi
fi

# ========================================
# 2. CONFIGURAR BASE DE DATOS
# ========================================

print_header "2️⃣  Configurando Base de Datos"

echo -e "${YELLOW}🔍 Verificando si la base de datos existe...${NC}"

# Verificar si la base de datos existe
export PGPASSWORD="$DB_PASSWORD"
DB_EXISTS=$(psql -h localhost -U $DB_USER -p $DB_PORT -tAc "SELECT 1 FROM pg_database WHERE datname='$DB_NAME'" 2>/dev/null || echo "")

if [ "$DB_EXISTS" = "1" ]; then
    echo -e "${GREEN}✅ Base de datos '$DB_NAME' ya existe${NC}"
else
    echo -e "${YELLOW}📦 Creando base de datos '$DB_NAME'...${NC}"
    psql -h localhost -U $DB_USER -p $DB_PORT -c "CREATE DATABASE $DB_NAME;" 2>/dev/null || {
        echo -e "${RED}❌ Error creando la base de datos${NC}"
        echo -e "${YELLOW}   Verifica que PostgreSQL esté corriendo y las credenciales sean correctas${NC}"
    }
    echo -e "${GREEN}✅ Base de datos creada${NC}"
fi

# ========================================
# 3. EJECUTAR MIGRACIONES
# ========================================

print_header "3️⃣  Ejecutando Migraciones"

cd "$BACKEND_DIR"

# Verificar si existe una tabla de migraciones
MIGRATIONS_TABLE_EXISTS=$(psql -h localhost -U $DB_USER -p $DB_PORT -d $DB_NAME -tAc \
    "SELECT 1 FROM information_schema.tables WHERE table_name='schema_migrations'" 2>/dev/null || echo "")

if [ "$MIGRATIONS_TABLE_EXISTS" != "1" ]; then
    echo -e "${YELLOW}📋 Creando tabla de migraciones...${NC}"
    psql -h localhost -U $DB_USER -p $DB_PORT -d $DB_NAME -c \
        "CREATE TABLE IF NOT EXISTS schema_migrations (version VARCHAR(255) PRIMARY KEY, applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);" \
        2>/dev/null || true
fi

# Ejecutar migraciones en orden
echo -e "${YELLOW}🔄 Ejecutando migraciones SQL...${NC}"

MIGRATION_ERROR=0
for migration in migrations/*.sql; do
    migration_name=$(basename "$migration")

    # Verificar si ya se ejecutó
    APPLIED=$(psql -h localhost -U $DB_USER -p $DB_PORT -d $DB_NAME -tAc \
        "SELECT 1 FROM schema_migrations WHERE version='$migration_name'" 2>/dev/null || echo "")

    if [ "$APPLIED" = "1" ]; then
        echo -e "${BLUE}⏭️  $migration_name (ya aplicada)${NC}"
    else
        echo -e "${YELLOW}▶️  Aplicando $migration_name...${NC}"
        # Aplicar migración y capturar output
        MIGRATION_OUTPUT=$(psql -h localhost -U $DB_USER -p $DB_PORT -d $DB_NAME -f "$migration" 2>&1)
        MIGRATION_STATUS=$?

        if [ $MIGRATION_STATUS -eq 0 ]; then
            psql -h localhost -U $DB_USER -p $DB_PORT -d $DB_NAME -c \
                "INSERT INTO schema_migrations (version) VALUES ('$migration_name');" 2>/dev/null || true
            echo -e "${GREEN}✅ $migration_name aplicada${NC}"
        else
            echo -e "${RED}❌ Error aplicando $migration_name${NC}"
            echo -e "${RED}   $MIGRATION_OUTPUT${NC}"
            MIGRATION_ERROR=1
            break
        fi
    fi
done

if [ $MIGRATION_ERROR -eq 0 ]; then
    echo -e "${GREEN}✅ Migraciones completadas${NC}"
else
    echo -e "${RED}❌ Falló la aplicación de migraciones${NC}"
    echo -e "${YELLOW}   Revisa los errores arriba y corrige el problema${NC}"
    exit 1
fi

# ========================================
# 4. INICIAR BACKEND (IdentityEngine)
# ========================================

print_header "4️⃣  Iniciando Backend (IdentityEngine)"

cd "$BACKEND_DIR"

# Verificar si ya está corriendo
if [ -f "$BACKEND_DIR/backend.pid" ] && kill -0 $(cat "$BACKEND_DIR/backend.pid") 2>/dev/null; then
    echo -e "${GREEN}✅ Backend ya está corriendo (PID: $(cat "$BACKEND_DIR/backend.pid"))${NC}"
else
    echo -e "${YELLOW}🔧 Compilando backend...${NC}"

    # Cargar variables de entorno
    set -a
    source .env
    set +a

    # Compilar y ejecutar en segundo plano
    cargo build --release 2>&1 | tail -20

    echo -e "${YELLOW}🚀 Iniciando servidor backend...${NC}"
    nohup cargo run --release > "$BACKEND_LOG" 2>&1 &
    echo $! > "$BACKEND_DIR/backend.pid"

    # Esperar a que el backend esté listo
    wait_for_port $BACKEND_PORT || {
        echo -e "${RED}❌ El backend no pudo iniciarse${NC}"
        echo -e "${YELLOW}Ver logs en: $BACKEND_LOG${NC}"
        exit 1
    }

    echo -e "${GREEN}✅ Backend iniciado en puerto $BACKEND_PORT${NC}"
    echo -e "${BLUE}📝 Logs: $BACKEND_LOG${NC}"
fi

# ========================================
# 5. CONFIGURAR ADB Y EMULADOR
# ========================================

print_header "5️⃣  Configurando Conexión con Emulador Android"

# Usar el script dedicado para conectar al emulador
if [ -f "$PROJECT_ROOT/connect-emulator.sh" ]; then
    bash "$PROJECT_ROOT/connect-emulator.sh" || {
        echo ""
        echo -e "${YELLOW}⚠️  No se pudo conectar al emulador${NC}"
        echo -e "${YELLOW}   El script continuará, pero necesitarás conectar el emulador manualmente${NC}"
        echo -e "${YELLOW}   para que la app funcione correctamente.${NC}"
        echo ""
        read -p "Presiona Enter para continuar o Ctrl+C para salir..."
    }
else
    echo -e "${YELLOW}⚠️  Script connect-emulator.sh no encontrado${NC}"
fi

# Verificar que haya al menos un dispositivo
DEVICE_COUNT=$("$ADB" devices 2>/dev/null | grep -E "device$|device\s" | wc -l)
DEVICE_COUNT=${DEVICE_COUNT:-0}  # Asegurar que sea un número

if [ "$DEVICE_COUNT" -eq 0 ]; then
    echo ""
    echo -e "${YELLOW}⚠️  ADVERTENCIA: No hay dispositivos Android conectados${NC}"
    echo -e "${YELLOW}   La app no podrá desplegarse en el emulador.${NC}"
    echo ""
fi

# ========================================
# 6. CONFIGURAR FRONTEND PARA WINDOWS
# ========================================

print_header "6️⃣  Configurando Frontend (SleepCoach)"

cd "$FRONTEND_DIR"

# Obtener IP de WSL para que Windows pueda acceder
WSL_IP=$(hostname -I | awk '{print $1}')
echo -e "${BLUE}🌐 IP de WSL: ${NC}$WSL_IP"

# Actualizar .env para usar la IP correcta
echo -e "${YELLOW}⚙️  Configurando API URL...${NC}"

# Para emulador de Android desde WSL, usamos la IP de WSL directamente
# El emulador de Windows puede acceder a WSL a través de su IP
cat > .env << EOF
API_BASE_URL=http://$WSL_IP:3000
API_TIMEOUT=15000
EOF

echo -e "${GREEN}✅ API configurada para usar http://$WSL_IP:3000${NC}"

# Crear backup del .env si no existe
if [ ! -f ".env.backup" ]; then
    cp .env .env.backup
    echo -e "${BLUE}📦 Backup de .env creado${NC}"
fi

# Nota sobre configuración
echo ""
echo -e "${CYAN}💡 Configuración de red:${NC}"
echo -e "${BLUE}   • Expo en modo LAN: Accesible desde Windows${NC}"
echo -e "${BLUE}   • Backend en WSL: Accesible vía IP $WSL_IP${NC}"
echo -e "${BLUE}   • El emulador se conectará automáticamente${NC}"
echo ""

# ========================================
# 7. INICIAR FRONTEND
# ========================================

print_header "7️⃣  Iniciando Frontend (SleepCoach)"

# Verificar node_modules
if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}📦 Instalando dependencias de npm...${NC}"
    npm install
fi

echo -e "${YELLOW}🚀 Iniciando Expo en modo LAN...${NC}"
echo -e "${BLUE}💡 Expo se iniciará en modo LAN (accesible desde Windows)${NC}"
echo -e "${BLUE}💡 Usa 'a' para abrir en Android${NC}"
echo -e "${BLUE}💡 Presiona Ctrl+C para detener todo el sistema${NC}"
echo ""

# Verificar si hay emulador disponible
# Reusar el conteo del paso anterior para evitar reiniciar el daemon ADB
echo -e "${BLUE}🔍 Usando dispositivos detectados en paso anterior...${NC}"

if [ "$DEVICE_COUNT" -gt 0 ]; then
    echo -e "${GREEN}✅ Emulador detectado${NC}"
    echo -e "${YELLOW}💡 Después de que Expo inicie, abrirá automáticamente en el emulador${NC}"
    echo ""

    # Iniciar Expo en modo LAN con auto-open
    EXPO_DEVTOOLS_LISTEN_ADDRESS=0.0.0.0 npx expo start --lan &
    EXPO_PID=$!

    # Esperar a que Expo esté listo (puerto 8081)
    echo -e "${YELLOW}⏳ Esperando a que Expo inicie...${NC}"
    for i in {1..30}; do
        if nc -z localhost 8081 2>/dev/null; then
            echo -e "${GREEN}✅ Expo está listo${NC}"
            sleep 2

            # Abrir automáticamente en el emulador
            echo -e "${YELLOW}📱 Abriendo app en el emulador...${NC}"
            "$ADB" shell am start -a android.intent.action.VIEW -d "exp://$WSL_IP:8081" 2>/dev/null || {
                echo -e "${YELLOW}⚠️  No se pudo abrir automáticamente. Presiona 'a' en Expo${NC}"
            }
            break
        fi
        sleep 1
    done

    # Esperar a que Expo termine
    wait $EXPO_PID
else
    echo -e "${YELLOW}⚠️  No se detectó emulador${NC}"
    echo -e "${YELLOW}   Inicia el emulador manualmente y presiona 'a' en Expo${NC}"
    echo ""

    # Iniciar Expo en modo LAN normalmente
    EXPO_DEVTOOLS_LISTEN_ADDRESS=0.0.0.0 npx expo start --lan
fi

# Cuando Expo termine, limpiar todo
cleanup
