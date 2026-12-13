import { defineConfig } from 'vite';

export default defineConfig({
  base: './',
  build: { rollupOptions: { input: ['index.html', 'factory/index.html', 'watch/index.html'] } },
  define: {
    __BUILD_ID__: JSON.stringify((process.env.VITE_BUILD_ID ?? process.env.GITHUB_SHA)?.slice(0, 7) ?? 'dev'),
  },
});
