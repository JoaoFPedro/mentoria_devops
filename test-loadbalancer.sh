#!/bin/bash

# Script de teste para verificar o funcionamento do load balancer

echo "🔍 Testando Load Balancer..."
echo "=================================="

# Fazer 10 requisições e contar as respostas
for i in {1..10}
do
    echo "Requisição $i:"
    curl -s http://localhost:8080 | grep -o "Server [1-3]" || echo "Erro na requisição"
    sleep 1
done

echo ""
echo "🏥 Verificando Health Check:"
curl -s http://localhost:8080/health
echo ""

echo "📊 Status do Nginx:"
curl -s http://localhost:8080/status
echo ""

echo "🌐 Testando acesso direto aos servidores:"
echo "Server 1:" $(curl -s http://localhost:8081 | grep -o "Server 1" || echo "Offline")
echo "Server 2:" $(curl -s http://localhost:8082 | grep -o "Server 2" || echo "Offline")  
echo "Server 3:" $(curl -s http://localhost:8083 | grep -o "Server 3" || echo "Offline")