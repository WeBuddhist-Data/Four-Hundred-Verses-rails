# Task: place the root verses of the Four Hundred (བཞི་བརྒྱ་པ།) inside Gyaltsab Je's (རྒྱལ་ཚབ་རྗེ།) commentary (one group of 2 chapters)

Vault: C:/Users/LENOVO/Obside/Four-Hundred-Verses-rails  (cd there first; forward slashes). No python/node: use perl/awk and the Read/Grep/Write tools.
Commentary (read ONLY this copy, never edit): 0-INBOX/temp/TX-rgyal/source-snapshot.md
  One paragraph or one quoted verse line per non-blank line (paragraphs can be several KB; use Read with offset/limit).
  groups -> line range, chapters: g1 14-253 (ch 1,2) | g2 254-379 (3,4) | g3 380-535 (5,6) | g4 536-697 (7,8) | g5 698-829 (9,10) | g6 830-966 (11,12) | g7 967-1132 (13,14) | g8 1133-end (15,16)
Your files (g = your group number):
  0-INBOX/temp/TX-rgyal/root_g<g>.txt : every root line you must place: block-id TAB line-number-inside-block TAB text TAB hint (commentary lines containing its first syllables; hints only, often empty).
  0-INBOX/temp/TX-rgyal/toc_g<g>.txt  : the commentary's own sa bcad for your chapters, each with the snapshot line where that node opens ("— unit U, line L"; ignore U). The leaves usually correspond to single verses. Follow this closely to know which passage treats which verse.
  Root (read-only): 1-SOURCES/Text/བཞི་བརྒྱ་པ། རྩ་བ།.md

HOW THIS COMMENTARY WORKS (verify it yourself): a sa-bcad lead-in ("དང་པོ་ནི།", "…པ་ནི།", an enumeration "… ལ་གསུམ།") → often an objection ("གལ་ཏེ… ཞེ་ན།") → the answer, which paraphrases the root verse, weaving its words into prose ("…སྟེ/ཏེ… པའི་ཕྱིར་རོ།") → an example ("དཔེར་ན…") and quotations of OTHER texts (sutras, Jataka, other treatises; do not mistake these for the root verse). The root verse is rarely quoted as a block.
So you must READ your whole line range, in order, and match each verse to the passage that explains it by comparing wording AND meaning. Do not guess from order or from the heading count alone: check that the words of each verse really are the ones explained right after your insertion point. The commentary's wording (translation recension) may differ from the root file.

WHERE THE VERSE GOES (the user's wishes: look closely at the sa bcad and at the commentary's words, and put the root where it matches):
 1. Immediately BEFORE the first words of the commentary's explanation of that verse. The sa-bcad lead-in ("དང་པོ་ནི།", "…བསྟན་པ་ནི།", "… ལ་གསུམ།" enumerations) stays ABOVE the verse.
    If the commentary quotes the verse as verse lines or quotes its words ("… ཞེས་…"), before the quoted words (verse lines: before the first quoted line, phrase null).
 2. An opponent's objection ("གལ་ཏེ་ … ཞེ་ན།"): if its content is in the root verse itself, the verse goes BEFORE the objection. If it is only the commentary's own lead-in and the verse is the answer, the verse goes AFTER the "ཞེ་ན།".
 3. NEVER cut where there is no shad: a mid-line position needs "phrase", and the text before it on that line must end in "།". A position at a line start is always safe.
 4. Insert exactly what the passage below explains. Normally keep a whole stanza together. Split a stanza ("lines":"1-2" then "lines":"3-4", etc.) ONLY when a new sa-bcad node opens inside it, or the commentary clearly explains its halves in separate places.
    When one sa-bcad leaf treats two or more stanzas one after another, put each stanza before the sentence where ITS explanation starts; if they are really fused, give them the same position.
 5. Chapter colophon <c>-a (the root's "… རབ་ཏུ་བྱེད་པ་…པའོ།"): right before the commentary's own passage that closes that chapter ("ལེའུའི་མཚན་བསྟན་པ" part: the sentence "…སློབ་དཔོན་འཕགས་པ་ལྷས་མཛད་པའི … འགྲེལ་པའོ" or the like; after the preceding shad; usually after a "གཉིས་པ་ནི།" lead-in).
    g1 also places 0-1 (translator's homage "འཕགས་པ་འཇམ་དཔལ་ལ་ཕྱག་འཚལ་ལོ།"): in the commentary's "འགྱུར་གྱི་ཕྱག" section (around lines 38-48), after the lead-in.
    g8 also places a-1 (the translators' colophon): where the commentary treats the translation colophon (its "བསྒྱུར་བྱེད་གང་གིས་བསྒྱུར་བ" part near the end), after the lead-in.
 6. Every block of your root file exactly once, in root order (if the commentary really treats a verse out of order, mark "ooo":true).
 7. If you cannot find where a verse is explained at all, still place it by position and say "not found" plainly in "note". Never invent a match.

OUTPUT: write 0-INBOX/temp/TX-rgyal/units_g<g>.json (UTF-8, Write tool), a JSON array in document order:
  {"v":"1-1","line":87,"phrase":"འཇིག་རྟེན་གསུམ་ལ་མངའ","note":""}
  {"v":"1-7","lines":"1-2","line":80,"phrase":null,"note":"why split"}
  "line" = snapshot line number; "phrase" = exact substring of that line where the verse goes before it (null = start of line); long enough to occur once on the line ("occ":2 picks a repeat).
  "note": short English note ONLY for doubtful placements, splits, out-of-root-wording oddities, missing passages.
Then run  perl 0-INBOX/temp/TX-rgyal/check.pl <g>  and fix until "errors 0".
Then spot-check yourself: for at least 20 units re-read the root stanza next to the text that follows the insertion point and confirm they are about the same thing.
Do not edit any other file. Report very briefly: number of units, splits, doubtful placements (block + line).
