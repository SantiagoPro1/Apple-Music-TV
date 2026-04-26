const axios = require('axios');

class ItunesService {
  async searchAlbums(query) {
    try {
      const searchTerm = encodeURIComponent(query || 'Rock');
      // Cambiamos entity=album a entity=song para tener audios (previewUrl)
      const url = `https://itunes.apple.com/search?term=${searchTerm}&entity=song&limit=20`;
      
      console.log(`Consultando iTunes (Audio Edition): ${url}`);
      const response = await axios.get(url);
      
      if (!response.data || !response.data.results) {
        return [];
      }

      const results = response.data.results;

      return results.map(item => {
        const artworkUrl = item.artworkUrl100 || item.artworkUrl60;
        const highResImage = artworkUrl
          ? artworkUrl.replace(/100x100bb|60x60bb/, '600x600bb')
          : null;

        return {
          id: (item.trackId || item.collectionId || Math.floor(Math.random() * 1000000)).toString(),
          title: item.trackName || item.collectionName || 'Sin título',
          artist: item.artistName || 'Artista desconocido',
          imageUrl: highResImage,
          previewUrl: item.previewUrl // El audio real de 30 segundos
        };
      });
    } catch (error) {
      console.error('Error en iTunes Service:', error.message);
      throw new Error('No se pudo conectar con la API de iTunes');
    }
  }
}

module.exports = new ItunesService();
