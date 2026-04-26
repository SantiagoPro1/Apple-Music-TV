const express = require('express');
const cors = require('cors');
const axios = require('axios');
const itunesService = require('./services/itunes.service');
const musickitService = require('./services/musickit.service');
const authController = require('./controllers/auth.controller');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3001;
const APPLE_API_BASE_URL = 'https://api.music.apple.com/v1';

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

async function fetchAppleAlbums(endpointPath, developerToken, userToken, onlyAlbums = false) {
  const response = await axios.get(`${APPLE_API_BASE_URL}${endpointPath}`, {
    headers: {
      Authorization: `Bearer ${developerToken}`,
      'Music-User-Token': userToken
    },
    validateStatus: () => true
  });

  if (response.status < 200 || response.status >= 300) {
    const upstreamError = new Error(`Apple Music responded ${response.status}`);
    upstreamError.status = response.status;
    upstreamError.payload = response.data;
    throw upstreamError;
  }

  const rows = response.data?.data || [];
  const filteredRows = onlyAlbums ? rows.filter((item) => item?.type === 'albums') : rows;

  return filteredRows.map((item) => {
    const attrs = item.attributes || {};
    const artwork = attrs.artwork || {};
    const width = artwork.width || 600;
    const height = artwork.height || 600;

    return {
      id: String(item.id || ''),
      title: attrs.name || 'Album',
      artist: attrs.artistName || 'Artista desconocido',
      imageUrl: artwork.url
        ? artwork.url.replace('{w}', String(width)).replace('{h}', String(height))
        : null,
      previewUrl: null
    };
  });
}

async function handleAppleAlbums(req, res, endpointPath, onlyAlbums = false) {
  const developerToken = req.header('x-developer-token');
  const userToken = req.header('x-user-token');
  console.log(`[AppleMusic] Request ${endpointPath}`);

  if (!developerToken || !userToken) {
    console.log(`[AppleMusic] Missing tokens for ${endpointPath}`);
    return res.status(400).json({
      success: false,
      message: 'Faltan tokens en headers x-developer-token y x-user-token'
    });
  }

  try {
    const data = await fetchAppleAlbums(endpointPath, developerToken, userToken, onlyAlbums);
    console.log(`[AppleMusic] ${endpointPath} -> ${data.length} albums`);
    return res.json({ success: true, data });
  } catch (error) {
    const errorDetail = error.payload || error.response?.data || error.message;
    const upstreamStatus = error.status || error.response?.status || 500;
    console.log(
      `[AppleMusic] Error ${endpointPath}:`,
      upstreamStatus,
      typeof errorDetail === 'string' ? errorDetail : JSON.stringify(errorDetail),
    );
    return res.status(upstreamStatus).json({
      success: false,
      message:
        upstreamStatus === 401
          ? 'Apple Music rechazó la autorización. Usa un Developer Token propio en APPLE_MUSIC_DEVELOPER_TOKEN.'
          : 'No se pudieron obtener los álbumes de Apple Music',
      detail: errorDetail
    });
  }
}

app.get('/api/me/recent/played/albums', async (req, res) => {
  await handleAppleAlbums(req, res, '/me/recent/played', true);
});

app.get('/api/me/library/albums', async (req, res) => {
  await handleAppleAlbums(req, res, '/me/library/albums');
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
