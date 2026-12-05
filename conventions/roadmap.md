---
type: Convention
title: Roadmap
governs: Roadmap
links:
  contains: Roadmap Item
fields:
  required:
    - title
  optional: []
x_recipe:
  id: roadmap
  version: '1'
  of: 2
  source_digest: 'sha256:ef52e98002a922526cd2d3732b444c875871568bafed2313b6e800de6b2cd815'
  definition: 'sha256:ff8e7261d4829e9b4f6e374573aaee5e58d8a705adab38a153304f19dc48deb6'
  digest_rules: 1
---
# Roadmap

The spine document: a single top-level roadmap doc that CONTAINS the bundle's Roadmap
Items via typed links carrying the text `contains` (`link add <roadmap> <item> --text
contains`), making the whole roadmap → item → task chain one filtered query per hop
(`link show <id> --text contains`). Progress is DERIVED, never stored: list the
contained items and read their statuses.
