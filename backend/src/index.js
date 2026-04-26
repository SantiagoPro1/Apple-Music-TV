const express = require('express');
const cors = require('cors');
const itunesService = require('./services/itunes.service');
const musickitService = require('./services/musickit.service');
const authController = require('./controllers/auth.controller');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3001;

// Middlewares
app.use(cors());
app.use(express.json());

// Iniciar Scraper de Token al arrancar
musickitService.fetchAppleDeveloperToken();

// --- RUTAS DE AUTENTICACIÓN ---
app.get('/api/auth/session', (req, res) => authController.createSession(req, res));
app.get('/api/auth/status', (req, res) => authController.checkStatus(req, res));
app.post('/api/auth/callback', (req, res) => authController.handleCallback(req, res));
app.get('/login', (req, res) => authController.renderLoginPage(req, res));

app.get('/api/auth/developer-token', async (req, res) => {
  const token = await musickitService.fetchAppleDeveloperToken();
  res.json({ success: true, token });
});

// Endpoint de Búsqueda (iTunes)
app.get('/api/search', async (req, res) => {
  const query = req.query.q || 'Rock';
  
  try {
    const albums = await itunesService.searchAlbums(query);
    res.json({
      success: true,
      data: albums
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
});

// Endpoint de salud
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', engine: 'iTunes API' });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Servidor Apple Music TV disponible en la red local!`);
  console.log(`🔗 URL para el móvil: http://${require('os').networkInterfaces()['Ethernet']?.find(i => i.family === 'IPv4')?.address || 'tu-ip'}:${PORT}/login`);
  console.log(`🎵 iTunes Search integrado correctamente.`);
});
