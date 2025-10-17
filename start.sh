#!/bin/bash
# start.sh - Pornește SimuliX Server
# Plasează în ROOT-ul SimuliX-Deploy/

set -e

echo "========================================="
echo "   SimuliX Server - Starting..."
echo "========================================="
echo ""

# Culori
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Verifică Docker
echo -e "${BLUE}🔍 Verificare Docker...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker nu este instalat!${NC}"
    echo "Instalează Docker: https://docs.docker.com/engine/install/"
    exit 1
fi

if ! docker info &> /dev/null 2>&1; then
    echo -e "${RED}❌ Docker nu este pornit!${NC}"
    echo "Pornește Docker: sudo systemctl start docker"
    exit 1
fi
echo -e "${GREEN}✅ Docker OK${NC}"
echo ""

# Verifică docker-compose
if ! command -v docker-compose &> /dev/null; then
    echo -e "${YELLOW}⚠️  docker-compose nu este instalat, folosesc 'docker compose'${NC}"
    DOCKER_COMPOSE="docker compose"
else
    DOCKER_COMPOSE="docker-compose"
fi

# Update submodules (dacă există)
if [ -d ".git" ]; then
    echo -e "${BLUE}📦 Actualizare submodules...${NC}"
    git submodule update --init --recursive 2>/dev/null || echo -e "${YELLOW}⚠️  Nu sunt submodules sau eroare git${NC}"
    echo ""
fi

# Verifică fișierele necesare
echo -e "${BLUE}📋 Verificare structură...${NC}"
if [ ! -d "compiler" ]; then
    echo -e "${RED}❌ Folderul 'compiler/' lipsește!${NC}"
    exit 1
fi
if [ ! -d "web" ]; then
    echo -e "${RED}❌ Folderul 'web/' lipsește!${NC}"
    exit 1
fi
if [ ! -f "compiler/main.py" ]; then
    echo -e "${RED}❌ compiler/main.py lipsește!${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Structură OK${NC}"
echo ""

# Creează directoare necesare
echo -e "${BLUE}📁 Creare directoare...${NC}"
mkdir -p outputs logs logs/nginx
echo -e "${GREEN}✅ Directoare create${NC}"
echo ""

# Oprește containerele vechi
echo -e "${YELLOW}🛑 Oprire containere existente...${NC}"
$DOCKER_COMPOSE down 2>/dev/null || true
echo ""

# Build & Start
echo -e "${BLUE}🔨 Construire imagini Docker...${NC}"
$DOCKER_COMPOSE build --no-cache

echo ""
echo -e "${BLUE}🚀 Pornire containere...${NC}"
$DOCKER_COMPOSE up -d

# Așteaptă să pornească
echo ""
echo -e "${BLUE}⏳ Așteptare servicii să pornească...${NC}"
sleep 5

# Verifică status
echo ""
echo -e "${BLUE}📊 Status containere:${NC}"
$DOCKER_COMPOSE ps

# Verifică health
echo ""
echo -e "${BLUE}🏥 Verificare health check...${NC}"
for i in {1..10}; do
    if docker inspect simulix-app | grep -q '"Status": "healthy"'; then
        echo -e "${GREEN}✅ Aplicația este healthy!${NC}"
        break
    fi
    if [ $i -eq 10 ]; then
        echo -e "${YELLOW}⚠️  Health check nu este încă ready (poate dura câteva secunde)${NC}"
    else
        echo -n "."
        sleep 2
    fi
done

# Obține IP-ul local
LOCAL_IP=$(hostname -I 2>/dev/null | awk '{print $1}' || echo "localhost")

echo ""
echo "========================================="
echo -e "${GREEN}✅ SimuliX Server ACTIV!${NC}"
echo "========================================="
echo ""
echo -e "${BLUE}🌐 Accesează aplicația:${NC}"
echo "   • Web Interface:  http://${LOCAL_IP}"
echo "   • API Endpoint:   http://${LOCAL_IP}/run-code"
echo "   • Health Check:   http://${LOCAL_IP}/health"
echo "   • Nginx (static): http://${LOCAL_IP}:8080"
echo ""
echo -e "${BLUE}📋 Comenzi utile:${NC}"
echo "   • Logs toate:     $DOCKER_COMPOSE logs -f"
echo "   • Logs app:       $DOCKER_COMPOSE logs -f simulix-app"
echo "   • Logs nginx:     $DOCKER_COMPOSE logs -f nginx"
echo "   • Status:         $DOCKER_COMPOSE ps"
echo "   • Stop:           $DOCKER_COMPOSE down"
echo "   • Restart:        $DOCKER_COMPOSE restart"
echo ""

# Întreabă dacă vrea să vadă logs
read -p "Vrei să vezi logs live? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo -e "${BLUE}📄 Logs live (Ctrl+C pentru a ieși):${NC}"
    echo ""
    $DOCKER_COMPOSE logs -f
fi
