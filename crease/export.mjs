import { readFileSync, writeFileSync } from 'node:fs'
const read = name => readFileSync(new URL(name, import.meta.url),'utf8')
const js = ['solver','replay','studio'].map(name=>read(name+'.mjs')
  .replace(/^import .*$/gm,'').replace(/^export /gm,'')).join('\n')
writeFileSync(process.argv[2],read('index.html').replace('<script type="module" src="./studio.mjs"></script>',()=>'<script type="module">'+js+'</script>'))
