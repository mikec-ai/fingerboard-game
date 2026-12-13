import { preview } from 'vite';

// Test exactly what Pages will serve. A supplied URL replays the same journeys
// against an already deployed build, without a local server.
let server;
try {
  if (!process.env.WATCH_URL) {
    server = await preview({ preview: { host: '127.0.0.1', port: 0 } });
    const { port } = server.httpServer.address();
    process.env.WATCH_URL = 'http://127.0.0.1:' + port + '/watch/';
  }
  console.log('Playing', process.env.WATCH_URL);
  await import('./watch-continuity.mjs');
  await import('./watch-portals.mjs');
  await import('./watch-ramble.mjs');
  if (server) await import('./watch-reach.mjs');
} finally {
  await server?.close();
}
