const axios = require('axios');
const jwt = require('jsonwebtoken');

let cachedDeveloperToken = null;
let cachedDeveloperTokenExpiresAt = 0;

class MusicKitService {
  generateOfficialDeveloperToken() {
    const teamId = process.env.APPLE_MUSIC_TEAM_ID;
    const keyId = process.env.APPLE_MUSIC_KEY_ID;
    const privateKeyRaw = process.env.APPLE_MUSIC_PRIVATE_KEY;

    if (!teamId || !keyId || !privateKeyRaw) {
      return null;
    }

    // Allows storing multiline keys as "\n" in .env
    const privateKey = privateKeyRaw.replace(/\\n/g, '\n');
    const now = Math.floor(Date.now() / 1000);
    const exp = now + (60 * 60 * 24 * 30 * 5); // 5 months

    const token = jwt.sign({}, privateKey, {
      algorithm: 'ES256',
      expiresIn: exp - now,
      issuer: teamId,
      header: {
        alg: 'ES256',
        kid: keyId,
      },
    });

    cachedDeveloperToken = token;
    cachedDeveloperTokenExpiresAt = (exp - 3600) * 1000; // refresh 1h before expiry
    return token;
  }

  async fetchAppleDeveloperToken() {
    if (process.env.APPLE_MUSIC_DEVELOPER_TOKEN) {
      return process.env.APPLE_MUSIC_DEVELOPER_TOKEN.trim();
    }

    if (cachedDeveloperToken && Date.now() < cachedDeveloperTokenExpiresAt) {
      return cachedDeveloperToken;
    }

    const officialToken = this.generateOfficialDeveloperToken();
    if (officialToken) {
      console.log('✅ Developer Token oficial generado desde .env');
      return officialToken;
    }

    try {
      console.log('--- Iniciando Scraping de MusicKit Token ---');
      const baseUrl = 'https://beta.music.apple.com';
      
      const { data: html } = await axios.get(baseUrl, {
        headers: { 'User-Agent': 'Mozilla/5.0' }
      });

      const jsBundleRegex = /<script.*?src="(\/assets\/index-.*?\.js)"/;
      const jsMatch = html.match(jsBundleRegex);

      if (!jsMatch || !jsMatch[1]) {
        throw new Error('No se pudo encontrar el bundle de JavaScript en Apple Music.');
      }

      const jsUrl = `${baseUrl}${jsMatch[1]}`;
      const { data: jsCode } = await axios.get(jsUrl);

      const tokenRegex = /(eyJh[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+)/;
      const tokenMatch = jsCode.match(tokenRegex);

      if (!tokenMatch || !tokenMatch[1]) {
        throw new Error('No se pudo encontrar el Developer Token dentro del JS.');
      }

      const token = tokenMatch[1];
      cachedDeveloperToken = token;
      console.log('✅ Developer Token extraído con éxito:');
      console.log(`${token.substring(0, 30)}... (truncado por seguridad)`);

      return token;
    } catch (error) {
      console.error('❌ Error en MusicKit Scraper:', error.message);
      return null;
    }
  }
}

module.exports = new MusicKitService();
