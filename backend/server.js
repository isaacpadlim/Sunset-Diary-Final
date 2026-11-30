const express = require('express');
const cors = require('cors');
require('dotenv').config();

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

app.listen(PORT, () => {
  console.log(`Sunset Diary API: http://localhost:${PORT}`);
});
