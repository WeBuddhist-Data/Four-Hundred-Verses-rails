# Task: extract the sa bcad (ས་བཅད) of one stretch of a Tibetan commentary

Text: Tshultrim Gyatso's (ཚུལ་ཁྲིམས་རྒྱ་མཚོ) commentary རྒྱ་མཚོའི་ཟེག་མ on Aryadeva's Four Hundred
(16 chapters). Work in C:/Users/LENOVO/Obside/Four-Hundred-Verses-rails/0-INBOX/temp/TOC-tshul-khrims/.
Your input `chunk_N.txt` is one consecutive stretch, one shad-unit per line as `unit: text`
(chunk 1 = front matter + ch 1-2, chunk 2 = ch 3-4, ... chunk 8 = ch 15-16 + end matter).
Read ALL of it (Read tool, in several parts with offset/limit). Do not skim and do not use
keyword search as a substitute: many divisions are announced without ordinals.

Record every node of the commentary's OWN outline that falls in your stretch: each division
it announces (…ལ་གཉིས། / …ལ་གསུམ། / …ལ་བཞི། followed by the list / …དང་གསུམ། etc.) and each
part it later opens (དང་པོ་ནི། / གཉིས་པ་…ལ། / དང་པོ་ལ་…). Each chapter usually splits into
ལེའུའི་གཞུང་(བཤད་པ) and ལེའུའི་མཚན་(བསྟན་པ); these are real nodes, record them.
Never invent, merge or "tidy" a division, and do not add nodes for mere quoted root verses,
word glosses, or lists of doctrinal items that are explanation rather than outline.

## Output `out_N.txt` (UTF-8, Write tool)
One node per line, in text order, nested by indentation (2 spaces per level):

    title<TAB>@unit<TAB>n=K

- title: verbatim words of the text for this part (normally as worded in the enumeration),
  without the ordinal, without the trailing connective (དང་ / ལ། / ནི།) and without a final
  shad. Do not rephrase or correct spelling.
- @unit: unit number where that part's own discussion OPENS (not where it is only listed).
  If a listed part is never opened separately, give the listing unit and add " listed".
- n=K: number of sub-parts the text announces for this node (n=0 for a leaf). Its children
  in your file should number K; if not, add a comment line starting "# " right below saying why.

Indentation level 0 = a chapter (རབ་བྱེད) node. The levels above chapters: where you see the
text dividing the whole work or grouping chapters, write those as comment lines at the top:
`# UPPER @unit: <verbatim announcement, including the number and every listed name>`.
(Chunk 1 must record the whole upper outline of the work carefully, including how the 16
chapters are grouped.) If your stretch has front or back matter outside the chapters, include
it too, with its outline nested from level 0. If an outline is still open at your first unit,
say so in a comment.

Before finishing, check with a small perl script (no python/node) that every title occurs
verbatim in your chunk, every n= matches its child count and units never go backwards.
Finally reply with: number of nodes, and at most 6 one-line notes on doubtful places
(count mismatches, a part announced but never opened, ambiguous nesting).
