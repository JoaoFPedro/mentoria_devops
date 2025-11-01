const express = require('express');
const redis = require('redis');

const app = express();
const PORT = 3000;

// Conectar ao Redis
const redisClient = redis.createClient({
  socket: {
    host: process.env.REDIS_HOST || 'redis',
    port: process.env.REDIS_PORT || 6379
  }
});

redisClient.on('error', err => console.log('Redis Client Error', err));

(async () => {
  await redisClient.connect();
})();

// Endpoint com cache Redis
app.get('/api/cached-data', async (req, res) => {
  const cacheKey = 'expensive-operation';
  
  try {
    // Tentar buscar do cache
    const cachedData = await redisClient.get(cacheKey);
    
    if (cachedData) {
      return res.json({
        data: JSON.parse(cachedData),
        source: 'cache',
        timestamp: new Date().toISOString()
      });
    }
    
    // Simular operação "cara"
    const data = {
      result: 'Dados processados',
      computation: Math.random() * 1000,
      server: process.env.HOSTNAME
    };
    
    // Armazenar no cache por 60 segundos
    await redisClient.setEx(cacheKey, 60, JSON.stringify(data));
    
    res.json({
      data: data,
      source: 'database',
      timestamp: new Date().toISOString()
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Endpoint para limpar cache
app.delete('/api/cache', async (req, res) => {
  await redisClient.flushAll();
  res.json({ message: 'Cache limpo' });
});

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'healthy', redis: redisClient.isOpen });
});

app.listen(PORT, () => {
  console.log(`API Backend rodando na porta ${PORT}`);
});