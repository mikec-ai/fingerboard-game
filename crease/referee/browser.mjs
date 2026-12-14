import {chromium} from 'playwright'
import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
const html=readFileSync(process.argv[2],'utf8')
const browser=await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium'})
try {
 for(const [width,height] of [[320,720],[844,390],[1120,900]]){
   const page=await browser.newPage({viewport:{width,height},offline:true})
   const errors=[]
   page.on('pageerror',err=>errors.push(err))
   await page.setContent(html)
   if(process.argv[3])await page.screenshot({path:process.argv[3]+width+'.png',fullPage:true})
   const results=await page.evaluate(()=>{
     const res=[]
     for(const [b,button] of [...document.querySelectorAll('button')].entries()){
       button.click()
       for(let i=0;i<2;i++){
         document.getElementById('wrong').click()
         for(let n=1;n<=7;n++){
           const t=document.getElementById('turn')
           t.value=n
           t.dispatchEvent(new Event('input'))
           const count=c=>document.querySelectorAll('.mark.'+c).length
           res.push({b,i,n,fresh:count('new'),old:count('old'),bad:document.getElementById('status').innerText.includes('Rejected'),scroll:document.body.scrollWidth>innerWidth})
         }
       }
     }
     return res
   })
   for(const {b,i,n,fresh,old,bad,scroll} of results){
     assert.equal(bad,i===0&&n===7)
     const rows=Math.max(n-4-(bad?1:0),0)
     assert.equal(old,b===2?rows:0)
     assert.equal(fresh+old,6*rows)
     assert.equal(scroll,false)
   }
   assert.deepEqual(errors,[])
   console.log(width,height,results.length,'offline viewer states passed')
   await page.close()
 }
} finally {await browser.close()}
