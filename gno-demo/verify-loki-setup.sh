#!/bin/bash

# Loki Setup Verification Script
# This script verifies that all Loki components are properly configured and running

echo "🔍 Loki Setup Verification"
echo "=================================="
echo ""

# Check if docker-compose file exists
echo "1️⃣  Checking docker-compose-monitoring.yml..."
if [ -f "docker-compose-monitoring.yml" ]; then
    echo "✅ docker-compose-monitoring.yml found"
    if grep -q "loki:" docker-compose-monitoring.yml; then
        echo "✅ Loki service configured"
    else
        echo "❌ Loki service not found in docker-compose file"
    fi
    if grep -q "promtail:" docker-compose-monitoring.yml; then
        echo "✅ Promtail service configured"
    else
        echo "❌ Promtail service not found in docker-compose file"
    fi
else
    echo "❌ docker-compose-monitoring.yml not found"
    exit 1
fi
echo ""

# Check if monitoring directory exists
echo "2️⃣  Checking monitoring configuration files..."
if [ -d "monitoring" ]; then
    echo "✅ monitoring/ directory exists"

    if [ -f "monitoring/loki.yml" ]; then
        echo "✅ monitoring/loki.yml found"
    else
        echo "❌ monitoring/loki.yml not found"
    fi

    if [ -f "monitoring/promtail.yml" ]; then
        echo "✅ monitoring/promtail.yml found"
    else
        echo "❌ monitoring/promtail.yml not found"
    fi

    if [ -f "monitoring/grafana/provisioning/datasources/loki-datasource.yml" ]; then
        echo "✅ Loki datasource provisioning config found"
    else
        echo "❌ Loki datasource provisioning config not found"
    fi
else
    echo "❌ monitoring/ directory not found"
    exit 1
fi
echo ""

# Check if Docker is running
echo "3️⃣  Checking Docker..."
if docker ps > /dev/null 2>&1; then
    echo "✅ Docker is running"
else
    echo "❌ Docker is not running. Please start Docker Desktop."
    exit 1
fi
echo ""

# Check if services are running
echo "4️⃣  Checking if services are running..."
if [ "$(docker ps -q -f name=gno-loki)" ]; then
    echo "✅ Loki container is running"
else
    echo "⚠️  Loki container is not running (run: docker-compose -f docker-compose-monitoring.yml up -d)"
fi

if [ "$(docker ps -q -f name=gno-promtail)" ]; then
    echo "✅ Promtail container is running"
else
    echo "⚠️  Promtail container is not running"
fi

if [ "$(docker ps -q -f name=gno-grafana)" ]; then
    echo "✅ Grafana container is running"
else
    echo "⚠️  Grafana container is not running"
fi

if [ "$(docker ps -q -f name=gno-prometheus)" ]; then
    echo "✅ Prometheus container is running"
else
    echo "⚠️  Prometheus container is not running"
fi
echo ""

# Try to connect to services
echo "5️⃣  Testing service connectivity..."

if curl -s http://localhost:3100/ready > /dev/null; then
    echo "✅ Loki is responding (http://localhost:3100)"
else
    echo "⚠️  Loki is not responding at http://localhost:3100"
fi

if curl -s http://localhost:3000/api/health > /dev/null; then
    echo "✅ Grafana is responding (http://localhost:3000)"
else
    echo "⚠️  Grafana is not responding at http://localhost:3000"
fi

if curl -s http://localhost:9090/-/healthy > /dev/null; then
    echo "✅ Prometheus is responding (http://localhost:9090)"
else
    echo "⚠️  Prometheus is not responding at http://localhost:9090"
fi
echo ""

echo "6️⃣  Checking Loki data ingestion..."
LOGS=$(curl -s 'http://localhost:3100/loki/api/v1/query_range?query={job="docker"}&start=now-1h&limit=1' 2>/dev/null | grep -o '"values"' || echo "0")
if [ "$LOGS" = '"values"' ]; then
    echo "✅ Loki is receiving logs"
else
    echo "⚠️  Loki has not received logs yet (wait a moment and try again)"
fi
echo ""

echo "=================================="
echo "✅ Setup verification complete!"
echo ""
echo "📖 Next steps:"
echo "1. Start services: docker-compose -f docker-compose-monitoring.yml up -d"
echo "2. Open Grafana: http://localhost:3000 (admin/admin)"
echo "3. Go to Explore → Select Loki → View logs"
echo ""
echo "📚 Documentation:"
echo "- LOKI_QUICKSTART.md - Quick start guide"
echo "- GRAFANA_INTEGRATION_KT.md - Detailed documentation"

