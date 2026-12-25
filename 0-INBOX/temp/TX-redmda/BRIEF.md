# Task: place the root verses of the Four Hundred (བཞི་བརྒྱ་པ།) inside Rendawa's (རེད་མདའ་བ།) commentary (one group of 2 chapters)

Vault: C:/Users/LENOVO/Obside/Four-Hundred-Verses-rails  (cd there first; forward slashes). No python/node: use perl/awk and the Read/Grep/Write tools.
Commentary (read ONLY this copy, never edit): 0-INBOX/temp/TX-redmda/source-snapshot.md
  One paragraph or one quoted verse line per non-blank line (paragraphs can be several KB; use Read with offset/limit).
  groups -> line range, chapters: g1 12-227 (ch 1,2) | g2 228-341 (3,4) | g3 342-505 (5,6) | g4 506-639 (7,8) | g5 640-793 (9,10) | g6 794-980 (11,12) | g7 981-1153 (13,14) | g8 1154-end (15,16)
Your files (g = your group number):
  0-INBOX/temp/TX-redmda/root_g<g>.txt : every root line you must place: block-id TAB line-number-inside-block TAB text TAB hint (commentary lines containing its first syllables; hints only, often empty).
  0-INBOX/temp/TX-redmda/toc_g<g>.txt  : the commentary's own sa bcad for your line range, each with the snapshot line where that node opens ("— unit U, line L"; ignore U). The leaves usually correspond to one verse or a few. Follow this closely to know which passage treats which verse.
  Root (read-only): 1-SOURCES/Text/བཞི་བརྒྱ་པ། རྩ་བ།.md

HOW THIS COMMENTARY WORKS (verify it yourself): a sa-bcad lead-in ("དང་པོ་ནི།", "…པ་ནི།", an enumeration "… ལ་གཉིས།") → often an objection ("གལ་ཏེ… ཞེ་ན།", sometimes on its own line) → the answer, which paraphrases the root verse, weaving its words into prose ("…ཏེ/སྟེ… པའི་ཕྱིར་རོ།") → an example ("དཔེར་ན…") and quoted verses from OTHER texts (set off as verse lines, followed by "ཞེས་གསུངས་པ་ལྟར"; do not mistake these for the root verse). The root verse is rarely quoted as a block. One paragraph often explains the end of one verse, then announces and explains the next, so cuts inside a paragraph (after a shad, with "phrase") are common.
So you must READ your whole line range, in order, and match each verse to the passage that explains it by comparing wording AND meaning. Do not guess from order or from the heading count alone: check that the words of each verse really are the ones explained right after your insertion point. The commentary's wording (translation recension) may differ from the root file.

WHERE THE VERSE GOES (the user's wishes: look closely at the sa bcad and at the commentary's words, and put the root where it matches):
 1. Immediately BEFORE the first words of the commentary's explanation of that verse. The sa-bcad lead-in ("དང་པོ་ནི།", "…བསྟན་པ་ནི།", "… ལ་གཉིས།" enumerations) stays ABOVE the verse.
    If the commentary quotes the verse as verse lines or quotes its words ("… ཞེས་…"), before the quoted words (verse lines: before the first quoted line, phrase null).
 2. An opponent's objection ("གལ་ཏེ་ … ཞེ་ན།"): if its content is in the root verse itself, the verse goes BEFORE the objection. If it is only the commentary's own lead-in and the verse is the answer, the verse goes AFTER the "ཞེ་ན།".
 3. NEVER cut where there is no shad: a mid-line position needs "phrase", and the text before it on that line must end in "།". A position at a line start is always safe.
 4. Insert exactly what the passage below explains. Normally keep a whole stanza together. Split a stanza ("lines":"1-2" then "lines":"3-4", etc.) ONLY when a new sa-bcad node opens inside it, or the commentary clearly explains its halves in separate places.
    When one sa-bcad leaf treats two or more stanzas one after another, put each stanza before the sentence where ITS explanation starts; if they are really fused, give them the same position.
 5. Chapter colophon <c>-a (the root's "… རབ་ཏུ་བྱེད་པ་…པའོ།"): right before the commentary's own sentence that closes that chapter ("རྣལ་འབྱོར་སྤྱོད་པ་བཞི་བརྒྱ་པ་ལས། … རབ་ཏུ་བྱེད་པ་…པའི་འགྲེལ་པའོ"), after the preceding shad.
    g1 also places 0-1 (translator's homage "འཕགས་པ་འཇམ་དཔལ་ལ་ཕྱག་འཚལ་ལོ།"): this commentary does not seem to treat it; if so place it before line 14 (the commentator's own homage) and say so in "note".
    g8 also places a-1 (the translators' colophon): this commentary does not seem to treat it; if so place it before line 1335 (the commentator's own colophon) and say so in "note".
 6. Every block of your root file exactly once, in root order (if the commentary really treats a verse out of order, mark "ooo":true).
 7. If you cannot find where a verse is explained at all, still place it by position and say "not found" plainly in "note". Never invent a match.

OUTPUT: write 0-INBOX/temp/TX-redmda/units_g<g>.json (UTF-8, Write tool), a JSON array in document order:
  {"v":"1-1","line":87,"phrase":"འཇིག་རྟེན་གསུམ་ལ་མངའ","note":""}
  {"v":"1-7","lines":"1-2","line":80,"phrase":null,"note":"why split"}
  "line" = snapshot line number; "phrase" = exact substring of that line where the verse goes before it (null = start of line); long enough to occur once on the line ("occ":2 picks a repeat).
  "note": short English note ONLY for doubtful placements, splits, out-of-root-wording oddities, missing passages.
Then run  perl 0-INBOX/temp/TX-redmda/check.pl <g>  and fix until "errors 0".
Then spot-check yourself: for at least 20 units re-read the root stanza next to the text that follows the insertion point and confirm they are about the same thing.
Do not edit any other file. Report very briefly: number of units, splits, doubtful placements (block + line).
