# Task: extract the sa bcad (ས་བཅད) of one stretch of a Tibetan commentary

Text: Rendawa's (རེད་མདའ་བ།) commentary on Aryadeva's Four Hundred (16 chapters). Your input
`chunk_N.txt` is one consecutive stretch, one shad-unit per line as `unit: text`.
Read ALL of it (Read tool, in several parts with offset/limit). Do not skim and do not use
keyword search as a substitute: many divisions are announced without ordinals.

Record every node of the commentary's OWN outline that falls in your stretch: each division
it announces (…ལ་གཉིས། / …དང་གསུམ་གྱི། / …ལ་བཞི་ལས། / …ལ་བཞི་ཡོད་པའི། / …གཉིས་ཀྱི། — in this text the list and the word དང་པོ often sit in one unit) and each part it later opens
(དང་པོ་ནི། / གཉིས་པ་…ལ།). Never invent, merge or "tidy" a division, and do not add nodes for
mere quoted root verses or explanation.

## Output `out_N.txt` (UTF-8)
One node per line, in text order, nested by indentation (2 spaces per level):

    title<TAB>@unit<TAB>n=K

- title: verbatim words of the text for this part (normally as worded in the enumeration),
  without the ordinal, without the trailing connective (དང་ / ལ། / ནི།) and without a final
  shad. Do not rephrase or correct spelling.
- @unit: unit number where that part's own discussion OPENS (not where it is only listed).
  If a listed part is never opened separately, give the listing unit and add " listed".
- n=K: number of sub-parts the text announces for this node (n=0 for a leaf). Its children
  in your file should number K; if not, add a comment line starting "# " right below saying why.

Indentation level 0 = a chapter (རབ་བྱེད) node. The levels above chapters: if you see the
text dividing the whole work or grouping chapters (e.g. "…རབ་བྱེད་བཞི་པ་… བཞི་ལས།"), write
those as comment lines at the top: `# UPPER @unit: <verbatim announcement>`.
If your stretch begins before chapter 1 (chunk 1) or ends after chapter 16 (chunk 4), include
that front/back matter too, with its outline nested from level 0.
Chunk 2..4: if an outline is still open at your first unit, say so in a comment.

Finally reply with: number of nodes, and at most 6 one-line notes on doubtful places
(count mismatches, a part announced but never opened, ambiguous nesting).
