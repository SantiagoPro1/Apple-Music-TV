const crypto = require('crypto');
const musickitService = require('../services/musickit.service');

// Mapa en memoria para guardar sesiones temporales { uuid: { status: 'pending', token: null } }
const authSessions = new Map();

class AuthController {
  // 1. Crear sesión para la TV
  createSession(req, res) {
    const sessionId = crypto.randomUUID();
    authSessions.set(sessionId, { status: 'pending', token: null, createdAt: Date.now() });
    
    // Limpieza automática después de 10 minutos
    setTimeout(() => authSessions.delete(sessionId), 10 * 60 * 1000);

    res.json({ success: true, sessionId });
  }

  // 2. Revisar estado (Polling de la TV)
  checkStatus(req, res) {
    const { session } = req.query;
    const sessionData = authSessions.get(session);

    if (!sessionData) {
      return res.status(404).json({ success: false, message: 'Sesión no encontrada o expirada' });
    }

    res.json({
      success: true,
      status: sessionData.status,
      userToken: sessionData.token
    });
  }

  // 3. Callback del móvil (Cuando el usuario se loguea)
  async handleCallback(req, res) {
    const { sessionId, userToken } = req.body;
    
    if (authSessions.has(sessionId)) {
      authSessions.set(sessionId, {
        status: 'authorized',
        token: userToken,
        updatedAt: Date.now()
      });
      console.log(`✅ Sesión ${sessionId} autorizada con éxito.`);
      return res.json({ success: true });
    }

    res.status(400).json({ success: false, message: 'Sesión inválida' });
  }

  // 4. Servir la página de Login Móvil
  async renderLoginPage(req, res) {
    const { session } = req.query;
    const devToken = await musickitService.fetchAppleDeveloperToken(); // Obtenemos el token fresco

    const html = `
      <!DOCTYPE html>
      <html>
      <head>
        <title>Apple Music TV - Login</title>
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <script src="https://js-cdn.music.apple.com/musickit/v3/musickit.js"></script>
        <style>
          body { font-family: -apple-system, sans-serif; display: flex; flex-direction: column; align-items: center; justify-content: center; height: 100vh; background: #000; color: #fff; text-align: center; }
          button { background: #fa243c; color: white; border: none; padding: 15px 30px; border-radius: 10px; font-size: 18px; font-weight: bold; cursor: pointer; margin-top: 20px; }
          .logo { width: 80px; margin-bottom: 20px; }
        </style>
      </head>
      <body>
        <img src="https://upload.wikimedia.org/wikipedia/commons/f/fa/Apple_logo_black.svg" class="logo" style="filter: invert(1);">
        <h1>Conectar Apple Music</h1>
        <p>Presiona el botón para autorizar esta televisión.</p>
        <button id="auth-btn">Iniciar Sesión con Apple</button>

        <script>
          document.addEventListener('musickitloaded', async () => {
            try {
              await MusicKit.configure({
                developerToken: '${devToken}',
                app: { name: 'Apple Music TV', build: '1.0.0' }
              });
              const music = MusicKit.getInstance();

              document.getElementById('auth-btn').addEventListener('click', async () => {
                try {
                  const userToken = await music.authorize();
                  
                  // Enviar el token al backend
                  await fetch('/api/auth/callback', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ sessionId: '${session}', userToken })
                  });

                  document.body.innerHTML = "<h1>✅ ¡Listo!</h1><p>Ya puedes cerrar esta ventana y volver a tu TV.</p>";
                } catch (err) {
                  alert('Error al autorizar: ' + err.message);
                }
              });
            } catch (err) {
              console.error(err);
            }
          });
        </script>
      </body>
      </html>
    `;
    res.send(html);
  }
}

module.exports = new AuthController();
