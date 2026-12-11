const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '.env') });
const app = require('./app');
const pool = require('./config/db');

const PORT = Number(process.env.PORT) || 5000;

async function startServer() {
  try {
    const connection = await pool.getConnection();
    console.log('Connected to MySQL database:', process.env.DB_NAME || 'quickbite_db');
    connection.release();
  } catch (err) {
    console.error('Warning: Could not connect to MySQL on startup:', err.message);
    console.error('Check server/.env and ensure MySQL is running with quickbite_db initialized.');
  }

  app.listen(PORT, () => {
    console.log(`QuickBite server running on http://localhost:${PORT}`);
  });
}

startServer();
