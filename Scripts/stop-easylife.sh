#!/bin/bash

# 🛑 EasyLife - Script para detener todos los servicios

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}🛑 Deteniendo EasyLife...${NC}"
echo ""

# Detener backend
if [ -f "IdentityEngine/backend.pid" ]; then
    PID=$(cat IdentityEngine/backend.pid)
    if kill -0 $PID 2>/dev/null; then
        echo -e "${YELLOW}⏹️  Deteniendo backend (PID: $PID)...${NC}"
        kill $PID
        rm -f IdentityEngine/backend.pid
        echo -e "${GREEN}✅ Backend detenido${NC}"
    else
        echo -e "${YELLOW}⚠️  Backend no está corriendo${NC}"
        rm -f IdentityEngine/backend.pid
    fi
else
    echo -e "${YELLOW}⚠️  No se encontró PID del backend${NC}"
fi

# Detener frontend
if [ -f "SleepCoach/frontend.pid" ]; then
    PID=$(cat SleepCoach/frontend.pid)
    if kill -0 $PID 2>/dev/null; then
        echo -e "${YELLOW}⏹️  Deteniendo frontend (PID: $PID)...${NC}"
        kill $PID
        rm -f SleepCoach/frontend.pid
        echo -e "${GREEN}✅ Frontend detenido${NC}"
    else
        echo -e "${YELLOW}⚠️  Frontend no está corriendo${NC}"
        rm -f SleepCoach/frontend.pid
    fi
else
    echo -e "${YELLOW}⚠️  No se encontró PID del frontend${NC}"
fi

# Detener procesos de Expo/Metro
if pgrep -f "expo start" > /dev/null; then
    echo -e "${YELLOW}⏹️  Deteniendo Expo...${NC}"
    pkill -f "expo start"
    echo -e "${GREEN}✅ Expo detenido${NC}"
fi

if pgrep -f "metro" > /dev/null; then
    echo -e "${YELLOW}⏹️  Deteniendo Metro Bundler...${NC}"
    pkill -f "metro"
    echo -e "${GREEN}✅ Metro Bundler detenido${NC}"
fi

# Detener cargo run del backend
if pgrep -f "cargo run" > /dev/null; then
    echo -e "${YELLOW}⏹️  Deteniendo procesos de Cargo...${NC}"
    pkill -f "cargo run"
    echo -e "${GREEN}✅ Procesos de Cargo detenidos${NC}"
fi

echo ""
echo -e "${GREEN}✅ Todos los servicios de EasyLife han sido detenidos${NC}"
