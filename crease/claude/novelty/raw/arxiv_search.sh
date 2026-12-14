#!/bin/bash
# arXiv API keyword screen; sleeps between queries to respect rate limits
sleep 20
for q in 'all:"folding complexity"' 'all:pleat AND all:fold' 'abs:"simple folds"' 'all:precreasing' 'all:"mountain-valley" AND all:strip' 'all:"paper strip" AND all:folds AND all:"lower bound"'; do
  echo "== $q"
  curl -s -m 30 -G "https://export.arxiv.org/api/query" --data-urlencode "search_query=$q" --data-urlencode "max_results=60" | python3 -I -c "
import sys,re
t=sys.stdin.read()
if '<feed' not in t: print('  no feed:',t[:80])
for e in re.findall(r'<entry>(.*?)</entry>',t,re.S):
  ti=re.sub(r'\s+',' ',re.search(r'<title>(.*?)</title>',e,re.S).group(1)); pid=re.search(r'<id>(.*?)</id>',e).group(1); pub=re.search(r'<published>(.*?)</published>',e).group(1)[:4]
  print('  ',pub,'|',ti,'|',pid)"
  sleep 12
done
