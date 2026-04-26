const axios = require('axios');
require('dotenv').config();

class SpotifyService {
  constructor() {
    this.accessToken = null;
    this.tokenExpiration = null;
  }

  async getAccessToken() {
    // Retornar token cacheado si aún es válido
    if (this.accessToken && this.tokenExpiration > Date.now()) {
      return this.accessToken;
    }

    if (process.env.TOKEN_MODE !== 'live') {
      return 'mock_token_123';
    }

    const clientId = process.env.SPOTIFY_CLIENT_ID;
    const clientSecret = process.env.SPOTIFY_CLIENT_SECRET;

    if (!clientId || !clientSecret) {
      throw new Error('Credenciales de Spotify faltantes en .env');
    }

    const credentials = Buffer.from(`\${clientId}:\${clientSecret}`).toString('base64');

    try {
      const response = await axios.post(
        'https://accounts.spotify.com/api/token',
        'grant_type=client_credentials',
        {
          headers: {
            'Authorization': `Basic \${credentials}`,
            'Content-Type': 'application/x-www-form-urlencoded'
          }
        }
      );

      this.accessToken = response.data.access_token;
      // Guardar expiración restando 5 minutos de margen por seguridad
      this.tokenExpiration = Date.now() + (response.data.expires_in - 300) * 1000;
      
      return this.accessToken;
    } catch (error) {
      console.error('Error obteniendo token de Spotify:', error.response?.data || error.message);
      throw new Error('No se pudo obtener el token de Spotify');
    }
  }

  async searchAlbums(query) {
    if (process.env.TOKEN_MODE !== 'live') {
      // Mock Data
      return Array.from({ length: 8 }).map((_, i) => ({
        id: `mock_\${i}`,
        title: `Álbum Mock \${i}`,
        artist: `Artista Mock \${i}`,
        imageUrl: null
      }));
    }

    const token = await this.getAccessToken();

    try {
      const response = await axios.get('https://api.spotify.com/v1/search', {
        params: {
          q: query,
          type: 'album',
          limit: 20
        },
        headers: {
          'Authorization': `Bearer \${token}`
        }
      });

      // Mapear la respuesta al formato limpio requerido por Flutter
      return response.data.albums.items.map(item => ({
        id: item.id,
        title: item.name,
        artist: item.artists.map(a => a.name).join(', '),
        imageUrl: item.images.length > 0 ? item.images[0].url : null
      }));
    } catch (error) {
      console.error('Error buscando álbumes en Spotify:', error.response?.data || error.message);
      throw new Error('Error al buscar en Spotify');
    }
  }
}

module.exports = new SpotifyService();
