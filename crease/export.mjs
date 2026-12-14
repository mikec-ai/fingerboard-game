import { readFileSync, writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { build } from 'vite'

const root = fileURLToPath(new URL('.', import.meta.url))
const output = await build({
  root, configFile: false, logLevel: 'error',
  build: { write: false, lib: { entry: root + 'studio/main.ts', name: 'Crease', formats: ['iife'] } }
})
const [{output: [chunk]}] = [output].flat()
if (chunk.type !== 'chunk') throw Error('Missing viewer bundle')
const html = readFileSync(root+'index.html', 'utf8')
const tag = '<script type="module" src="./studio/main.ts"></script>'
if (!html.includes(tag)) throw Error('Missing viewer entry')
writeFileSync(process.argv[2], html.replace(tag, () => '<script>'+chunk.code+'</script>'))
