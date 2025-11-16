const { Pool } = require('pg');

const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'tododb',
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD || 'postgres',
  max: 20,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 2000,
});

// Initialize database (create table if not exists)
async function init() {
  try {
    await pool.query(`
      CREATE TABLE IF NOT EXISTS tasks (
        id SERIAL PRIMARY KEY,
        title VARCHAR(255) NOT NULL,
        completed BOOLEAN DEFAULT FALSE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);
    
    console.log('✅ Database initialized successfully');
  } catch (error) {
    console.error('❌ Database initialization error:', error);
    throw error;
  }
}

// Check connection
async function checkConnection() {
  try {
    await pool.query('SELECT 1');
    return true;
  } catch (error) {
    console.error('Database connection check failed:', error);
    return false;
  }
}

// Get all tasks
async function getAllTasks() {
  const result = await pool.query(
    'SELECT * FROM tasks ORDER BY created_at DESC'
  );
  return result.rows;
}

// Get single task
async function getTask(id) {
  const result = await pool.query(
    'SELECT * FROM tasks WHERE id = $1',
    [id]
  );
  return result.rows[0];
}

// Create task
async function createTask(title, completed = false) {
  const result = await pool.query(
    'INSERT INTO tasks (title, completed) VALUES ($1, $2) RETURNING *',
    [title, completed]
  );
  return result.rows[0];
}

// Update task
async function updateTask(id, title, completed) {
  const updates = [];
  const values = [];
  let paramCount = 1;

  if (title !== undefined) {
    updates.push(`title = $${paramCount}`);
    values.push(title);
    paramCount++;
  }

  if (completed !== undefined) {
    updates.push(`completed = $${paramCount}`);
    values.push(completed);
    paramCount++;
  }

  updates.push(`updated_at = CURRENT_TIMESTAMP`);
  values.push(id);

  const query = `
    UPDATE tasks 
    SET ${updates.join(', ')} 
    WHERE id = $${paramCount}
    RETURNING *
  `;

  const result = await pool.query(query, values);
  return result.rows[0];
}

// Delete task
async function deleteTask(id) {
  const result = await pool.query(
    'DELETE FROM tasks WHERE id = $1 RETURNING *',
    [id]
  );
  return result.rowCount > 0;
}

// Get stats
async function getStats() {
  const totalResult = await pool.query('SELECT COUNT(*) as total FROM tasks');
  const completedResult = await pool.query('SELECT COUNT(*) as completed FROM tasks WHERE completed = true');
  
  return {
    total: parseInt(totalResult.rows[0].total),
    completed: parseInt(completedResult.rows[0].completed),
    pending: parseInt(totalResult.rows[0].total) - parseInt(completedResult.rows[0].completed)
  };
}

// Close connection
async function close() {
  await pool.end();
  console.log('Database connection closed');
}

module.exports = {
  init,
  checkConnection,
  getAllTasks,
  getTask,
  createTask,
  updateTask,
  deleteTask,
  getStats,
  close
};
