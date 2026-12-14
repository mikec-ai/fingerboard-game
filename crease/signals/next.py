"""Build a standalone, offline guide to three scopes of evidence."""

from pathlib import Path
import json
import csv
import sys

root = Path(__file__).parent


def rows(name):
    with (root / name).open() as f:
        return list(csv.DictReader(f))


data = {
    "levels": rows("cadence/levels.csv"),
    "effects": rows("cadence/contrast.csv"),
    "folds": rows("strictfit-stacks.csv"),
}
page = """<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1">
<title>Crease • What looks random?</title>
<style>
*{box-sizing:border-box}
body{background:#f9f8f2;color:#192f35;margin:0;line-height:1.55;font:16px/1.57 system-ui;font-variant-numeric:tabular-nums}
main{max-width:930px;padding:26px 5vw 64px;margin:auto}header,footer{display:flex;justify-content:space-between;text-transform:uppercase;color:#176856;letter-spacing:.12em;font-weight:700;font-size:12px;padding:8px 0;border-bottom:1px solid #aac2b7}
h1,h2{font:normal clamp(38px,5.9vw,60px)/1.07 Georgia,serif;letter-spacing:-.035em;margin:20px 0}
h2{font-size:clamp(27px,3.8vw,38px)}p{max-width:73ch;margin:14px 0}
section{margin-top:27px;border-top:1px solid #aac2b7;padding-top:20px}
.tag{color:#126755;font-weight:700;font-size:12px;letter-spacing:.1em;text-transform:uppercase}
aside{margin:20px 0;padding:20px;background:#e4efe9;border-left:4px solid #116e5a}
label,select{font:inherit}select{background:#fff;padding:5px;border:1px solid #a8bdb9;color:inherit;border-radius:6px;max-width:100%}
input{width:100%;accent-color:#116e5a}small,.note{font-size:14px;color:#496068}
.big{font:normal 38px Georgia;color:#0b6857}.pair{display:grid;grid-template-columns:1fr 1fr;gap:12px}
.tape{display:grid;grid-template-columns:repeat(12,1fr);gap:4px;margin:20px 0 8px}
.tape span{font-size:14px;text-align:center;color:#53696d}
.tape b{display:block;background:#e6e8e1;color:#293f43;font:600 20px/2 system-ui;border-radius:3px}
.tape .hot b{background:#126755;color:white}
button{color:white;background:#126755;border:none;font:inherit;font-weight:600;padding:6px 13px;cursor:pointer;border-radius:6px}button:hover{background:#234442}
.legend{display:flex;flex-wrap:wrap;gap:16px;font-size:14px;margin:16px 0}
.legend span{border-left:10px solid #146957;padding-left:6px}.legend span+span{border-color:#ad4929}.legend span+span+span{border-color:#587092}
.row{display:grid;grid-template-columns:54px 1fr 173px;gap:12px;padding:9px 0;border-top:1px solid #d3ded8;align-items:center}
.val{display:grid;grid-template-columns:repeat(3,1fr);text-align:right;font-size:14px;font-weight:650;color:#146957}.val b+b{color:#ad4929}.val b+b+b{color:#476490}
.bars{display:grid;gap:3px}.bars i{height:8px;background:#146957}.bars i+i{background:#ad4929}.bars i+i+i{background:#587092}
a{color:#096b61;text-underline-offset:3px}.grow{height:16px;background:#dddcd0;margin-top:12px}.grow i{background:#126755;height:100%;display:block}
@media(max-width:600px){header,footer{font-size:10px}.row{grid-template-columns:30px 1fr 127px;gap:8px}.val{font-size:12px}.legend{gap:8px;font-size:13px}.tape{gap:2px}.tape b{font-size:16px}.big{font-size:29px}aside{padding:14px}.pair{font-size:14px}main{padding-top:18px}}
</style>
<main>
<header><span>Crease / Signals</span><span>14 December 2026</span></header>
<h1>What looks random?</h1>
<p>A strip can look random in every short window and still have a cheaper folding program. The same concern about hidden structure motivated a separate test of what sequence models learn.</p>
<section><span class=tag>01 &nbsp; · &nbsp; Mathematical proposal</span>
<h2>Three bits give away a pattern</h2>
<p>Pick two fair bits independently. Put them at positions 0 and 4. Put their XOR at 11, so that the three bits contain an even number of ones. Repeat at starts three steps apart, using new bits for each group.</p>
<div class=tape id=tape></div><button id=random>Draw another strip</button>
<p id=parity aria-live=polite></p>
<p>With a random starting alignment, every 11-bit window has exactly the fair coin distribution. Across 12 positions, the three highlighted locations have even parity with probability ⅔. For fair independent bits it would be ½. This example has a proposed normalized folding cost of ⅔.</p>
<h2>How much can short tests miss?</h2>
<p>Choose any fixed number of observations in advance. A separate construction uses a polynomial sequence with random coefficients. Any such collection of distinct bits has the fair independent distribution. Varying the flip probability changes the proposed limiting cost while preserving that distribution.</p>
<aside><div class=pair><div><label for=noise>Independent flips</label><div class=big id=flip></div></div><div>Limiting coefficient<div class=big id=entropy></div></div></div>
<input type=range id=noise min=0 max=500 value=31 step=1></aside>
<small>This slider evaluates binary entropy. The coefficient is the limit of minimum paid turns times log₂(n) divided by n. A zero coefficient means slower growth than n / log₂(n). The construction depends on the chosen observation count. The new proof awaits external review.</small>
</section>
<section><span class=tag>02 &nbsp; · &nbsp; Measured prediction losses</span>
<h2>Move the training period by one bit</h2>
<p>In curriculum A the doubles of 20 and 44 appear during training. In B the doubles of 28 and 36 appear instead. Four training lengths move by one bit each. The average and variance stay fixed. These are separate experiments on binary data. No folds enter training.</p>
<label>Test &nbsp; <select id=test><option value=meter>370 electricity meters</option><option value=permuted>Shuffled time of day</option><option value=synthetic>Synthetic repetitions</option></select></label>
<div class=legend><span>Model A</span><span>Model B</span><span>First-order baseline</span></div>
<small>Average bits per bit. Shorter bars are better. Rows show samples per day or synthetic period.</small>
<div id=chart></div><aside id=effect aria-live=polite></aside>
<p>Moving the training periods changed which sequences the networks predicted best. The simple predictor still won on the meters. Adding a mixture of possible delays to that baseline reduced loss from 0.362 to 0.344 on a different year. Against a depth-eight context tree the gain was only 0.00171 bits per bit with matched starts.</p>
<small>Four paired seeds. All networks trained on synthetic data only. Derived binary series from Artur Trindade, <a href="https://doi.org/10.24432/C58C86">UCI ElectricityLoadDiagrams20112014</a>, <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>. Results concern thresholded readings, with no validation on numerical demand forecasts.</small>
</section>
<section><span class=tag>03 &nbsp; · &nbsp; Independently replayed programs</span>
<h2>What does a thinner stack cost?</h2>
<p>100,000 identical crease signs. A hinge can bend at most 32 straight layers at once. A stack elsewhere can be much thicker. Choose a total overlap limit to see a verified program.</p>
<label>Stack limit &nbsp;<select id=cap></select></label>
<aside id=fold aria-live=polite></aside>
<small>Bars show paid turns on a common 0–51,000 scale. The earlier program used 16,716 turns with no total overlap limit. Free resets, no previous tip at a hinge and no outside bends. These are feasible programs in an ideal model. No claims of optimality or physical validation.</small>
</section>
<footer><span>Internal study</span><span>Code and full tables in the package</span></footer></main>
<script>
const {levels,effects,folds}=RESULTS;
const $=id=>document.getElementById(id),num=x=>(+x).toFixed(3),comma=x=>(+x).toLocaleString('en-US');
function draw(){
 const a=Array.from({length:12},()=>Math.floor(Math.random()*2));a[11]=a[0]^a[4];
 $('tape').innerHTML=a.map((x,i)=>'<span class="'+([0,4,11].includes(i)?'hot':'')+'">'+i+'<b>'+x+'</b></span>').join('');
 $('parity').textContent='Aligned example · '+a[0]+' XOR '+a[4]+' = '+a[11]+'. The highlighted bits have even parity.';
}
function curve(){const p=$('noise').value/1000;$('flip').textContent=(100*p).toFixed(1)+'%';$('entropy').textContent=num(p===0?0:-p*Math.log2(p)-(1-p)*Math.log2(1-p))}
function show(){let g=$('test').value;
 $('chart').innerHTML=levels.filter(r=>r.group===g).map(r=>{
 let vals=[r.A,r.B,r.kt];return '<div class=row><strong>'+(r.period==='0'?'Fair':r.period)+'</strong><div class=bars>'+vals.map(x=>'<i style="width:'+x*94+'%"></i>').join('')+'</div><div class=val>'+vals.map(x=>'<b>'+num(x)+'</b>').join('')+'</div></div>'
 }).join('');
 const e=effects.find(r=>r.group===g);$('effect').innerHTML='At 20, 28, 36 and 44, seeing the double in training reduced mean loss by <b>'+(+e.meanAdvantage).toFixed(5)+'</b> bits per bit. '+(g==='permuted'?'The sign varied across seeds.':'All four seeds agreed on direction overall.');
}
function fold(){let r=folds[+$('cap').value];$('fold').innerHTML='<div class=pair><div>Paid turns<div class=big>'+comma(r.turns)+'</div></div><div>Peak total layers<div class=big>'+comma(r.stack)+'</div></div></div><div class=grow><i style="width:'+r.turns/510+'%"></i></div><p>Peak at hinge &nbsp; '+r.hinge+' layers &nbsp; · &nbsp; '+comma(r.phases)+' phases</p>'}
folds.forEach((r,i)=>$('cap').add(new Option(r.stackCap||'Unlimited',i)));
$('cap').value='7';$('cap').onchange=fold;$('noise').oninput=curve;$('test').onchange=show;$('random').onclick=draw;draw();curve();show();fold();
</script></html>"""
Path(sys.argv[1]).write_text(
    page.replace("=RESULTS;", "=" + json.dumps(data, separators=(",", ":")) + ";")
)
