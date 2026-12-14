import { readFileSync, writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { build } from 'vite'

const root = fileURLToPath(new URL('.', import.meta.url))
const bundle = await build({
  root, configFile:false, logLevel:'error',
  build:{ write:false, lib:{ entry:root+'main.mjs', name:'CreaseBudget', formats:['iife'] } }
})
const [{output:[script]}] = [bundle].flat()
const template = readFileSync(root+'index.html','utf8')
const tag = '<script type="module" src="./main.mjs"></script>'
if (script.type !== 'chunk' || !template.includes(tag)) throw Error('Missing study entry')
writeFileSync(process.argv[2],template.replace(tag,()=>'<script>'+script.code+'</script>'))
