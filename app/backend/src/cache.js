const redis = require('redis');

let client = null;

// Initialize Redis client
async function init() {
  try {
    client = redis.createClient({
      socket: {
        host: process.env.REDIS_HOST || 'localhost',
        port: process.env.REDIS_PORT || 6379,
      },
      password: process.env.REDIS_PASSWORD || undefined,
    });

    client.on('error', (err) => {
      console.error('Redis Client Error:', err);
    });

    client.on('connect', () => {
      console.log('✅ Redis connected');
    });

    await client.connect();
  } catch (error) {
    console.error('❌ Redis initialization error:', error);
    // Continue without cache if Redis is not available
    client = null;
  }
}

// Check connection
async function checkConnection() {
  if (!client || !client.isOpen) {
    return false;
  }
  
  try {
    await client.ping();
    return true;
  } catch (error) {
    console.error('Redis connection check failed:', error);
    return false;
  }
}

// Get value
async function get(key) {
  if (!client || !client.isOpen) {
    return null;
  }
  
  try {
    return await client.get(key);
  } catch (error) {
    console.error('Redis GET error:', error);
    return null;
  }
}

// Set value with optional TTL
async function set(key, value, ttl = null) {
  if (!client || !client.isOpen) {
    return false;
  }
  
  try {
    if (ttl) {
      await client.setEx(key, ttl, value);
    } else {
      await client.set(key, value);
    }
    return true;
  } catch (error) {
    console.error('Redis SET error:', error);
    return false;
  }
}

// Delete key
async function del(key) {
  if (!client || !client.isOpen) {
    return false;
  }
  
  try {
    await client.del(key);
    return true;
  } catch (error) {
    console.error('Redis DEL error:', error);
    return false;
  }
}

// Close connection
async function close() {
  if (client && client.isOpen) {
    await client.quit();
    console.log('Redis connection closed');
  }
}

module.exports = {
  init,
  checkConnection,
  get,
  set,
  del,
  close
};
