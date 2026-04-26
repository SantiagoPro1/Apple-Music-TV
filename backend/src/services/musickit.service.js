const axios = require('axios');

let cachedDeveloperToken = null;

class MusicKitService {
  async fetchAppleDeveloperToken() {
    if (cachedDeveloperToken) return cachedDeveloperToken;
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
