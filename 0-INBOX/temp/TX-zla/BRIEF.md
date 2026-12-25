# Task: place the root verses of the Four Hundred (བཞི་བརྒྱ་པ།) inside Chandrakirti's (ཟླ་བ་གྲགས་པ།) commentary (one group of 2 chapters)

Vault: C:/Users/LENOVO/Obside/Four-Hundred-Verses-rails  (cd there first; forward slashes). No python/node: use perl/awk and the Read/Grep/Write tools.
Commentary (read ONLY this copy, never edit): 0-INBOX/temp/TX-zla/source-snapshot.md
  One paragraph or one quoted verse line per non-blank line; blank lines between paragraphs.
  groups -> line range, chapters: g1 17-882 (ch 1,2) | g2 883-1709 (3,4) | g3 1710-2676 (5,6) | g4 2677-3348 (7,8) | g5 3349-3868 (9,10) | g6 3869-4355 (11,12) | g7 4356-4979 (13,14) | g8 4980-end (15,16)
Your file (g = your group number):
  0-INBOX/temp/TX-zla/root_g<g>.txt : every root line you must place: block-id TAB line-number-inside-block TAB text TAB hint. Above each block a "#" line says whether an automatic matcher found it quoted as verse lines.
  The hints are only hints: the matcher can be wrong (especially below similarity 0.8) and misses verses woven into prose.
  Root (read-only): 1-SOURCES/Text/བཞི་བརྒྱ་པ། རྩ་བ།.md
The commentary has NO sa bcad; only chapters. Its chapter closing sentences read "…རབ་ཏུ་བྱེད་པ་…པའི་འགྲེལ་པའོ།".

HOW THIS COMMENTARY WORKS (verify it yourself): a lead-in (objection, question, "…བསྟན་པའི་ཕྱིར་བཤད་པ།") → the root verse quoted as separate verse lines → prose explanation.
Very often, though, a verse is NOT quoted as a block: its words are quoted inline in a paragraph, or woven piece by piece into the explanation (sometimes over several paragraphs).
The commentary's wording (a different translation recension) often differs from the root file in several syllables. Also, the commentary quotes many OTHER verses (sutras, Nagarjuna, stories): do not mistake them for the root verse.
So you must READ your whole line range, in order, and match each root verse by wording AND meaning. Do not guess from order alone.

WHERE THE VERSE GOES (the user's wishes: look closely at the commentary's words and put the root where it matches):
 1. If the commentary quotes the verse as verse lines: immediately BEFORE the first of those quoted lines (phrase null). The lead-in stays above.
    Exception: if the commentary already starts explaining/paraphrasing that verse BEFORE quoting it (the quotation only sums up), put the root verse before the start of that explanation and say so in "note".
 2. If it is not quoted as verse lines: immediately before the first words of the explanation of that verse (after the lead-in "…བཤད་པ།" / "…ཞེ་ན།"). If the verse is quoted inline after words like "བརྗོད་པར་བྱ་སྟེ།", before the quoted words.
 3. An opponent's objection: if its content is in the root verse itself, the verse goes BEFORE the objection; if the verse is the answer to it, AFTER the "ཞེ་ན།".
 4. NEVER cut where there is no shad: a mid-line position needs "phrase", and the text before it on that line must end in "།". A position at a line start is always safe. Never put a cut between two lines of a quoted verse of the commentary, except where you split the root stanza at the same place.
 5. Normally keep a whole stanza together. Split a stanza ("lines":"1-2" then "lines":"3-4", etc.) ONLY when the commentary clearly quotes or explains its halves in separate places.
 6. Chapter colophon <c>-a (the root's "… རབ་ཏུ་བྱེད་པ་…པའོ།"): right before the commentary's own chapter-closing sentence for that chapter (the sentence "སློབ་དཔོན་འཕགས་པ་ལྷའི་ཞལ་སྔ་ནས་ཀྱི… འགྲེལ་པའོ།"; mid-line needs phrase, after the preceding shad).
    g1 also places 0-1 if it is in your file (translator's homage) right before the first passage of the text proper, with a note. g8 also places a-1 (translators' colophon) if in your file, where the commentary reaches it, with a note.
 7. Every block of your root file exactly once, in root order (if the commentary really treats a verse out of order, mark "ooo":true).
 8. If you cannot find where a verse is explained at all, still place it by position and say "not found" plainly in "note". Never invent a match.

OUTPUT: write 0-INBOX/temp/TX-zla/units_g<g>.json (UTF-8, Write tool), a JSON array in document order:
  {"v":"1-1","line":57,"phrase":null,"how":"quoted","note":""}
  {"v":"1-7","lines":"1-2","line":80,"phrase":"གང་ཟག་གང་ལ","how":"woven","note":"why split"}
  "line" = snapshot line number; "phrase" = exact substring of that line where the verse goes before it (null = start of line); long enough to occur once ("occ":2 picks a repeat).
  "how": "quoted" (verse lines in the commentary), "inline" (quoted inside a paragraph), "woven" (explained without contiguous quotation).
  "note": short English note ONLY for doubtful placements, splits, out-of-root-wording oddities, missing passages.
Then run  perl 0-INBOX/temp/TX-zla/check.pl <g>  and fix until "errors 0".
Then spot-check yourself: for every "woven" unit and at least 10 others, re-read the root stanza next to the text that follows the insertion point and confirm they are about the same thing.
Do not edit any other file. Report very briefly: number of units, quoted/inline/woven counts, splits, doubtful placements (block + line).
