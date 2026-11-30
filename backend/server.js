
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
    console.error(error.message);
    res.status(500).json({
      success: false,
      message: 'Error al conectar con PostgreSQL'
    });
  }
});

app.get('/api/sunsets', async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT
        id, title, place, description,
        TO_CHAR(date, 'YYYY-MM-DD"T"HH24:MI:SS') AS date,
        latitude, longitude, favorite, rating
      FROM sunsets
      ORDER BY id DESC
    `);

    res.json({
      success: true,
      data: result.rows
    });
  } catch (error) {
    console.error(error.message);
    res.status(500).json({
      success: false,
      message: 'Error al consultar los atardeceres'
    });
  }
});

app.post('/api/sunsets', async (req, res) => {
  try {
    const {
      title,
      place,
      description,
      date,
      latitude,
      longitude,
      favorite,
      rating
    } = req.body || {};

    if (
      typeof title !== 'string' ||
      !title.trim() ||
      typeof place !== 'string' ||
      !place.trim() ||
      typeof date !== 'string' ||
      !/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$/.test(date)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Título, lugar y fecha válida son obligatorios'
      });
    }

    if (
      (latitude != null &&
        (typeof latitude !== 'number' || !Number.isFinite(latitude) ||
          latitude < -90 || latitude > 90)) ||
      (longitude != null &&
        (typeof longitude !== 'number' || !Number.isFinite(longitude) ||
          longitude < -180 || longitude > 180)) ||
      (favorite != null && typeof favorite !== 'boolean') ||
      (rating != null && (!Number.isInteger(rating) || rating < 1 || rating > 5))
    ) {
      return res.status(400).json({
        success: false,
        message: 'GPS, favorito o calificación no válidos'
      });
    }

    const result = await pool.query(`
      INSERT INTO sunsets
      (title, place, description, date, latitude, longitude, favorite, rating)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
      RETURNING
        id, title, place, description,
        TO_CHAR(date, 'YYYY-MM-DD"T"HH24:MI:SS') AS date,
        latitude, longitude, favorite, rating
    `, [
      title.trim(),
      place.trim(),
      typeof description === 'string' ? description : '',
      date,
      latitude ?? null,
      longitude ?? null,
      favorite ?? false,
      rating ?? null
    ]);

    res.status(201).json({
      success: true,
      message: 'Atardecer guardado correctamente',
      data: result.rows[0]
    });
  } catch (error) {
    console.error(error.message);
    res.status(500).json({
      success: false,
      message: 'Error al guardar el atardecer'
    });
  }
});

app.put('/api/sunsets/:id', async (req, res) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isSafeInteger(id) || id <= 0) {
      return res.status(400).json({
        success: false,
        message: 'ID no válido'
      });
    }

    const {
      title,
      place,
      description,
      date,
      latitude,
      longitude,
      favorite,
      rating
    } = req.body || {};

    if (
      typeof title !== 'string' ||
      !title.trim() ||
      typeof place !== 'string' ||
      !place.trim() ||
      typeof date !== 'string' ||
      !/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$/.test(date)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Título, lugar y fecha válida son obligatorios'
      });
    }

    if (
      (latitude != null &&
        (typeof latitude !== 'number' ||
          !Number.isFinite(latitude) ||
          latitude < -90 || latitude > 90)) ||
      (longitude != null &&
        (typeof longitude !== 'number' ||
          !Number.isFinite(longitude) ||
          longitude < -180 || longitude > 180)) ||
      (favorite != null && typeof favorite !== 'boolean') ||
      (rating != null &&
        (!Number.isInteger(rating) || rating < 1 || rating > 5))
    ) {
      return res.status(400).json({
        success: false,
        message: 'GPS, favorito o calificación no válidos'
      });
    }

    const result = await pool.query(`
      UPDATE sunsets
      SET
        title = $1,
        place = $2,
        description = $3,
        date = $4,
        latitude = $5,
        longitude = $6,
        favorite = $7,
        rating = $8
      WHERE id = $9
      RETURNING
        id, title, place, description,
        TO_CHAR(date, 'YYYY-MM-DD"T"HH24:MI:SS') AS date,
        latitude, longitude, favorite, rating
    `, [
      title.trim(),
      place.trim(),
      typeof description === 'string' ? description : '',
      date,
      latitude ?? null,
      longitude ?? null,
      favorite ?? false,
      rating ?? null,
      id
    ]);

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Atardecer no encontrado'
      });
    }

    res.json({
      success: true,
      message: 'Atardecer actualizado correctamente',
      data: result.rows[0]
    });
  } catch (error) {
    console.error(error.message);
    res.status(500).json({
      success: false,
      message: 'Error al actualizar el atardecer'
    });
  }
});

app.delete('/api/sunsets/:id', async (req, res) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isSafeInteger(id) || id <= 0) {
      return res.status(400).json({
        success: false,
        message: 'ID no válido'
      });
    }

    const result = await pool.query(
      'DELETE FROM sunsets WHERE id = $1 RETURNING id, title',
      [id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Atardecer no encontrado'
      });
    }

    res.json({
      success: true,
      message: 'Atardecer eliminado correctamente',
      data: result.rows[0]
    });
  } catch (error) {
    console.error(error.message);
    res.status(500).json({
      success: false,
      message: 'Error al eliminar el atardecer'
    });
  }
});

app.listen(PORT, () => {
  console.log(`Sunset Diary API: http://localhost:${PORT}`);
});
