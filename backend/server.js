
const express = require('express');
const cors = require('cors');
require('dotenv').config();

const pool = require('./db');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    message: 'Sunset Diary API funcionando correctamente'
  });
});

app.get('/api/db-check', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT current_database() AS database, current_user AS username'
    );

    res.json({
      success: true,
      connection: result.rows[0]
    });
  } catch (error) {
    console.error('Error de PostgreSQL:', error.message);

    res.status(500).json({
      success: false,
      message: 'No se pudo conectar con PostgreSQL'
    });
  }
});

app.listen(PORT, () => {
  console.log(`Sunset Diary API: http://localhost:${PORT}`);
});
