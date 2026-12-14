"""Build an offline view of the recorded experiments with the standard library."""

import csv
import json
from pathlib import Path
import sys

root = Path(__file__).resolve().parent
data = {}
for k, name in zip(
    ("doubles", "main", "hinges", "stacks", "costs"),
    ("pairs/doubles", "pairs/summary", "load-check", "stack-check", "cap-results"),
):
    with (root / (name + ".csv")).open() as f:
        data[k] = list(csv.DictReader(f))
assert len(data["main"]) == 150 and len(data["doubles"]) == 18
assert all(len(data[k]) == 44 for k in ("hinges", "stacks", "costs"))
for a, b, c in zip(data["hinges"], data["stacks"], data["costs"]):
    assert all(a[x] == b[x] == c[x] for x in ("family", "n", "cap"))
    assert int(a["hinge"]) <= int(a["cap"]) < int(a["stack"])
    assert int(b["stack"]) <= int(b["cap"])
    assert a["programSHA256"] == c["programSHA256"]
    for r in a, b, c:
        for x in list(r):
            if "SHA256" in x:
                del r[x]
html = """<!doctype html>
<html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1">
<title>Crease · What did the model learn?</title>
<style>
*{box-sizing:border-box}body{margin:auto;max-width:980px;padding:28px 5% 52px;color:#172f3a;background:#fcfbf6;font:16px/1.5 system-ui;font-variant-numeric:tabular-nums}
header{display:flex;justify-content:space-between;align-items:center;text-transform:uppercase;letter-spacing:.12em;font-weight:700;color:#00695c;font-size:12px;border-bottom:1px solid #a4b8b4;padding-bottom:12px}h1,h2{font:normal clamp(30px,5vw,50px)/1.06 Georgia,serif;letter-spacing:-.035em;margin:26px 0 16px}h2{font-size:32px}p{max-width:76ch}section{padding-bottom:24px}section+section{border-top:1px solid #a4b8b4}select{font:inherit;background:white;border:1px solid #8ba6a4;border-radius:5px;color:#123f40;padding:5px 10px}
small,.fine{font:14px/1.5 system-ui;color:#48606b}.legend{display:flex;gap:18px;flex-wrap:wrap;margin:20px 0 10px;font-size:14px;align-items:center}.key{border-left:12px solid #087567;padding-left:7px}.key2{border-color:#ae4d2e}.bar{height:11px;background:#087567}.second{background:#ae4d2e}.pair{position:relative;display:grid;gap:5px;background:linear-gradient(90deg,transparent 79.76%,#819491 79.76% 80%,transparent 80%)}
.line{display:grid;grid-template-columns:85px 1fr 125px;gap:13px;align-items:center;padding:9px 0;border-bottom:1px solid #d6dfda}
.num{display:flex;justify-content:space-between;font-size:15px}.num b{color:#08665a}.num b+b{color:#9e4227}aside{padding:16px 20px;background:#e4f0e9;margin:22px 0;border-left:4px solid #087567}
table{width:100%;font-size:14px;border-collapse:collapse;margin:12px 0}td,th{text-align:right;white-space:nowrap;padding:8px 6px;border-bottom:1px solid #d6dfda}td:first-child,th:first-child{text-align:left}th{color:#456269;font-weight:600}tr.hi{background:#e6f2ea}.scroll{overflow-x:auto}
@media(max-width:600px){.line{grid-template-columns:34px 1fr 94px;gap:7px}.num{font-size:13px}.legend{gap:10px}body{padding-top:18px}.unit{display:none}header{font-size:10px}}
</style>
<header><span>Crease &nbsp; / &nbsp; Signals</span><span>14 December 2026</span></header>
<section><h1>What did the model learn?</h1>
<p>A noisy sequence that repeats every 20 bits also repeats approximately every 40. We changed two periods in a small Transformer's training set. Its advantage on unseen sequences moved to the lengths whose doubles it had seen.</p>
<div class=legend><span class=key>Trained with 40 and 56</span><span class="key key2">Swapped in 72 and 88</span><label>Seed <select id=seed><option value=mean>Both</option><option>41</option><option>73</option></select></label></div>
<div class=fine>Source loss in bits per bit. Shorter bars are better. The vertical line marks fair guessing at 1.</div>
<div id=chart aria-live=polite></div>
<aside id=takeaway></aside>
<small>Follow-up on 768 fresh pairs, 128 per period. The change at 20 and 28 minus the change at 36 and 44 averaged 0.993 bits per bit across both seeds. The 95% paired bootstrap interval was 0.981 to 1.005. Other training lengths stayed fixed. The average training length increased, so the test leaves the precise mechanism open.</small></section>
<section><h2>What can short counts hide?</h2>
<p>The main test used 1,536 pairs. Each twin has exactly the same counts of all overlapping binary strings through length nine. A positive gap means the source cost less than its twin. A predictor can win that comparison and still lose to a fair coin.</p>
<label>Source family &nbsp;<select id=family><option value=seen>Training lengths</option><option value=interpolation>Intermediate lengths</option><option value=extrapolation selected>Longer lengths</option><option value=switch>Polarity switches</option><option value=xor>Two periods combined by XOR</option><option value=null>Fair bits</option></select></label>
<div id=losses aria-live=polite></div>
<small>Each row averages 256 pairs. Intervals resample pairs at fixed model weights. The models reset every 256 bits. The order-eight fit uses all test counts as a diagnostic. Archive sizes include headers. The unsigned APC1 variant matched the full variant on every file.</small></section>
<section><h2>How thick is the stack?</h2>
<p>Every selected program respected its hinge cap. All 44 exceeded that number elsewhere on the strip. A second set of programs limits overlap everywhere. Both sets passed independent replay in the ideal mathematical model.</p>
<label>Input &nbsp;<select id=sample></select></label>
<div class=scroll id=layers></div>
<small>The two turn columns compare the selected hinge-limited program and the separate stack-limited alternative. Neither is certified optimal. Thickness counts overlapping layers on open intervals. Hardware effects and material forces remain untested.</small></section>
<section><h2>What the proof would settle</h2>
<p>For a strip with <i>n</i> prescribed signs, a counting argument forces some targets to need at least about <i>n</i> / log₂ <i>n</i> turns. The new argument aims to reach this leading term for every target. It lets a turn revisit sites already carrying the right sign, then counts the usable groups.</p>
<p>Independent internal review found no blocking flaw. Lean checks geometry and conditional accounting for the earlier construction. The new proof awaits external review. Its asymptotic thresholds give no useful estimate for the programs above.</p></section>
<header><span>Internal research</span><span>Three experiments</span></header>
<script>
const {doubles,main,hinges,stacks,costs}=DATA;
const el=id=>document.getElementById(id),num=x=>(+x).toFixed(3),fmt=x=>(+x).toLocaleString('en-US');
function update(){
 const d=doubles.filter(r=>r.seed===el('seed').value);
 el('chart').innerHTML=d.map(r=>'<div class=line><span>'+r.period+'<span class=unit> bits</span></span><div class=pair><div class=bar style="width:'+r.old_source*80+'%"></div><div class="bar second" style="width:'+r.new_source*80+'%"></div></div><div class=num><b>'+num(r.old_source)+'</b><b>'+num(r.new_source)+'</b></div></div>').join('');
 let a=d.filter(r=>r.old_source<1).map(r=>r.period),b=d.filter(r=>r.new_source<1).map(r=>r.period);
 el('takeaway').innerHTML='The original model beat fair guessing at <b>'+a.join(' and ')+'</b> bits. After the swap it beat fair guessing at <b>'+b.join(' and ')+'</b> bits.';
}
function table(head,rows){return '<table><thead><tr>'+head.map(h=>'<th>'+h+'</th>').join('')+'</tr></thead><tbody>'+rows.map(row=>'<tr>'+row.map(x=>'<td>'+x+'</td>').join('')+'</tr>').join('')+'</tbody></table>'}
function loss(){
 const group=main.filter(r=>r.family===el('family').value);
 const panels=[['Predictive scores and fitted control',{rotary:'Transformer',gru:'GRU',lag128:'128 lags',lag7:'7 lags',fit8:'Order-eight fit',frame8:'Reset fit'}],['Complete archives',{gzip9:'gzip',xz6:'XZ',zstd9:'Zstd',apc1:'APC1'}]];
 el('losses').innerHTML=panels.map(([title,items])=>'<div class=scroll>'+table([title,'Source','Twin','Gap','95% interval','Win %'],Object.entries(items).map(([id,n])=>{let r=group.find(v=>v.method===id);return [n,num(r.source),num(r.twin),num(r.gap),num(r.lo95)+' to '+num(r.hi95),(100*r.win).toFixed(1)]}))+'</div>').join('')
}
function layer(){
 let i=+el('sample').value;
 el('layers').innerHTML=table(['Cap','Hinge turns','Peak hinge','Peak stack','Stack turns','New peak stack'],hinges.slice(i,i+4).map((h,j)=>[h.cap,fmt(h.best),h.hinge,fmt(h.stack),fmt(stacks[i+j].best),stacks[i+j].stack]));
}
hinges.forEach((h,i)=>{if(i%4===0)el('sample').add(new Option(h.family+' · '+fmt(h.n)+' sites',i))});
el('seed').onchange=update;el('family').onchange=loss;el('sample').onchange=layer;
update();loss();layer();
</script></html>"""
Path(sys.argv[1]).write_text(
    html.replace("=DATA;", "=" + json.dumps(data, separators=(",", ":")) + ";")
)
