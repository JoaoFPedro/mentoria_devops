# Nginx Web Servers com Reverse Proxy e Load Balancer

Este projeto cria 3 web servers Nginx com um reverse proxy que funciona como load balancer, utilizando Docker e Docker Compose com redes isoladas.

## Estrutura do Projeto

```
nginx-web-servers/
├── docker-compose.yml          # Orquestração dos containers
├── Dockerfile                  # Dockerfile para os web servers
├── shared-config/
│   └── nginx.conf             # Configuração compartilhada dos web servers
├── server1/
│   └── index.html             # Página HTML do Server 1
├── server2/
│   └── index.html             # Página HTML do Server 2
├── server3/
│   └── index.html             # Página HTML do Server 3
├── reverse-proxy/
│   ├── Dockerfile             # Dockerfile específico do reverse proxy
│   └── nginx.conf             # Configuração completa do reverse proxy
├── test-loadbalancer.ps1       # Script de teste para Windows
└── test-loadbalancer.sh        # Script de teste para Linux/Mac
```

## Arquitetura de Rede

### Redes Docker:
- **Backend Network**: Rede isolada onde ficam os web servers
- **Frontend Network**: Rede pública onde fica o reverse proxy

### Containers:
- **nginx-server1, nginx-server2, nginx-server3**: Web servers na rede backend (porta 80 interna)
- **nginx-reverse-proxy**: Reverse proxy com acesso às redes frontend e backend

### Configuração Simplificada:
- **Configuração Compartilhada**: Um único `nginx.conf` em `shared-config/` usado por todos os web servers
- **HTML Individual**: Cada servidor mantém seu próprio `index.html` para diferenciação
- **Vantagens**: 
  - ✅ Menos arquivos de configuração para manter
  - ✅ Mudanças aplicadas automaticamente a todos os servidores
  - ✅ Estrutura mais limpa e organizada
  - ✅ Facilita atualizações e manutenção

## Como usar

1. **Certifique-se de ter Docker e Docker Compose instalados**

2. **Execute o comando para subir todos os containers:**
   ```bash
   docker-compose up --build
   ```

3. **Acesse os serviços:**
   - **Load Balancer:** http://localhost:8080 (distribui entre os 3 servidores)
   - **Server 1 direto:** http://localhost:8081
   - **Server 2 direto:** http://localhost:8082
   - **Server 3 direto:** http://localhost:8083

## 🔗 Endpoints Disponíveis

### Endpoints do Reverse Proxy:
- `GET /health` - Health check do proxy (text/plain)
- `GET /status` - Status detalhado do Nginx
- `GET /api/system` - Informações do sistema (JSON)
- `GET /api/metrics` - Métricas do load balancer (JSON)
- `GET /api/ping` - Ping avançado com timestamp (JSON)
- `GET /api/version` - Versão da API e features (JSON)
- `GET /api/config` - Configuração atual do load balancer (JSON)
- `GET /ping` - Ping simples (text/plain)

### Endpoints dos Web Servers (via Load Balancer):
- `GET /` - Página principal (HTML)
- `GET /about` - Página sobre o servidor (HTML)
- `GET /api/health` - Health check do servidor web (JSON)
- `GET /api/info` - Informações técnicas do servidor (JSON)
- `GET /api/stats` - Estatísticas básicas do servidor (JSON)
- `GET /ping` - Teste de conectividade (text/plain)

4. **Para parar os containers:**
   ```bash
   docker-compose down
   ```

## Funcionalidades do Reverse Proxy

### Load Balancing:
- **Algoritmo:** Least Connections (menos conexões ativas)
- **Health Check:** Verificação automática de falhas
- **Failover:** Remoção temporária de servidores com falha

### Cache:
- Cache de respostas 200/302 por 10 minutos
- Cache de respostas 404 por 1 minuto
- Header X-Cache-Status para debugging

### Monitoramento:
- Logs detalhados de acesso e erro
- Status page do Nginx
- Health check endpoint

### Segurança:
- Headers de proxy configurados
- Timeouts configurados
- Redes isoladas

## Teste do Load Balancer

1. **Acesse http://localhost:8080** e recarregue várias vezes
2. **Observe as cores diferentes** - cada servidor tem uma cor única
3. **Teste acesso direto** aos servidores individuais
4. **Verifique o status** em http://localhost:8080/status

## Comandos úteis

```bash
# Ver logs de todos os containers
docker-compose logs

# Ver logs do reverse proxy
docker-compose logs reverse-proxy

# Ver containers rodando
docker ps

# Reconstruir imagens
docker-compose build --no-cache

# Ver redes Docker
docker network ls

# Inspecionar rede backend
docker network inspect nginx-web-servers_backend
```