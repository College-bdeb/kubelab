const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const os = require('os');
require('dotenv').config();

const db = require('./database');
const cache = require('./cache');

const app = express();
const PORT = process.env.PORT || 5000;
const ENV = process.env.NODE_ENV || 'development';

// Middleware
app.use(helmet());
app.use(cors());
app.use(express.json());
app.use(morgan('combined'));

// Initialize database and cache
(async () => {
  await db.init();
  await cache.init();
})();

// ==================== ROUTES ====================

// Health check
app.get('/api/health', async (req, res) => {
  const dbStatus = await db.checkConnection();
  const cacheStatus = await cache.checkConnection();

  res.json({
    status: 'ok',
    environment: ENV,
    hostname: os.hostname(),
    uptime: process.uptime(),
    database: dbStatus ? 'connected' : 'disconnected',
    cache: cacheStatus ? 'connected' : 'disconnected',
    timestamp: new Date().toISOString()
  });
});

// Get all tasks
app.get('/api/tasks', async (req, res) => {
  try {
    // Try to get from cache first
    const cachedTasks = await cache.get('tasks');
    if (cachedTasks) {
      console.log('Serving from cache');
      return res.json(JSON.parse(cachedTasks));
    }

    // Get from database
    const tasks = await db.getAllTasks();
    
    // Cache the result
    await cache.set('tasks', JSON.stringify(tasks), 60); // 60 seconds TTL
    
    res.json(tasks);
  } catch (error) {
    console.error('Error fetching tasks:', error);
    res.status(500).json({ error: 'Failed to fetch tasks' });
  }
});

// Get single task
app.get('/api/tasks/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const task = await db.getTask(id);
    
    if (!task) {
      return res.status(404).json({ error: 'Task not found' });
    }
    
    res.json(task);
  } catch (error) {
    console.error('Error fetching task:', error);
    res.status(500).json({ error: 'Failed to fetch task' });
  }
});

// Create task
app.post('/api/tasks', async (req, res) => {
  try {
    const { title, completed = false } = req.body;
    
    if (!title || title.trim() === '') {
      return res.status(400).json({ error: 'Title is required' });
    }
    
    const task = await db.createTask(title, completed);
    
    // Invalidate cache
    await cache.del('tasks');
    
    res.status(201).json(task);
  } catch (error) {
    console.error('Error creating task:', error);
    res.status(500).json({ error: 'Failed to create task' });
  }
});

// Update task
app.put('/api/tasks/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { title, completed } = req.body;
    
    const task = await db.updateTask(id, title, completed);
    
    if (!task) {
      return res.status(404).json({ error: 'Task not found' });
    }
    
    // Invalidate cache
    await cache.del('tasks');
    
    res.json(task);
  } catch (error) {
    console.error('Error updating task:', error);
    res.status(500).json({ error: 'Failed to update task' });
  }
});

// Delete task
app.delete('/api/tasks/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const success = await db.deleteTask(id);
    
    if (!success) {
      return res.status(404).json({ error: 'Task not found' });
    }
    
    // Invalidate cache
    await cache.del('tasks');
    
    res.status(204).send();
  } catch (error) {
    console.error('Error deleting task:', error);
    res.status(500).json({ error: 'Failed to delete task' });
  }
});

// Get stats
app.get('/api/stats', async (req, res) => {
  try {
    const stats = await db.getStats();
    res.json(stats);
  } catch (error) {
    console.error('Error fetching stats:', error);
    res.status(500).json({ error: 'Failed to fetch stats' });
  }
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({ error: 'Not found' });
});

// Error handler
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Internal server error' });
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Server running on port ${PORT}`);
  console.log(`📊 Environment: ${ENV}`);
  console.log(`🖥️  Hostname: ${os.hostname()}`);
});

// Graceful shutdown
process.on('SIGTERM', async () => {
  console.log('SIGTERM received, shutting down gracefully...');
  await db.close();
  await cache.close();
  process.exit(0);
});

process.on('SIGINT', async () => {
  console.log('SIGINT received, shutting down gracefully...');
  await db.close();
  await cache.close();
  process.exit(0);
});
