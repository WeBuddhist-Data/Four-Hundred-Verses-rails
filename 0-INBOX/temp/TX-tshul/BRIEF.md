# Task: place the root verses of the Four Hundred (བཞི་བརྒྱ་པ།) inside Tshultrim Gyatso's (ཚུལ་ཁྲིམས་རྒྱ་མཚོ།) commentary (one group of 2 chapters)

Vault: C:/Users/LENOVO/Obside/Four-Hundred-Verses-rails  (cd there first; forward slashes). No python/node: use perl/awk and the Read/Grep/Write tools.
Commentary (read ONLY this copy, never edit): 0-INBOX/temp/TX-tshul/source-snapshot.md
  One paragraph or one quoted verse line per non-blank line (paragraphs can be several KB; use Read with offset/limit).
  groups -> line range, chapters: g1 12-623 (ch 1,2) | g2 624-998 (3,4) | g3 999-1444 (5,6) | g4 1445-1885 (7,8) | g5 1886-2346 (9,10) | g6 2347-2884 (11,12) | g7 2885-3419 (13,14) | g8 3420-end (15,16)
Your files (g = your group number):
  0-INBOX/temp/TX-tshul/root_g<g>.txt : every root line you must place: block-id TAB line-number-inside-block TAB text TAB hint (commentary lines containing its first syllables; hints only).
  0-INBOX/temp/TX-tshul/toc_g<g>.txt  : the commentary's own sa bcad for your line range, each with the snapshot line where that node opens ("— unit U, line L"; ignore U). Follow this closely to know which passage treats which verse.
  Root (read-only): 1-SOURCES/Text/བཞི་བརྒྱ་པ། རྩ་བ།.md

HOW THIS COMMENTARY WORKS (verify it yourself): usually a sa-bcad lead-in ("དང་པོ་ནི།", enumeration "… ལ་གཉིས།"), sometimes an objection ("གལ་ཏེ… ཞེ་ན།"), then the ROOT STANZA QUOTED AS VERSE LINES (often with spelling variants from the root file), then the word-by-word explanation. Beware: (a) many other quoted verses are from OTHER texts; (b) a root stanza may be re-quoted later, or a later/earlier stanza cited as support - transclude at the place where the stanza is actually being commented; (c) some stanzas may not be quoted as verse lines but only paraphrased or quoted two lines at a time; (d) around lines 2415-2440 the source repeats a passage (a known duplication) - use the first occurrence and note it.
So you must READ your whole line range, in order, and check every stanza against its place. Do not rely on the hints or on order alone.

WHERE THE VERSE GOES (the user's wishes: look closely at the sa bcad and at the commentary's words, and put the root where it matches):
 1. Where the commentary quotes the stanza as verse lines: immediately BEFORE the first quoted line (line = that line, phrase null). The sa-bcad lead-in and any objection that precede the quotation stay ABOVE.
    If the stanza is not quoted as verse lines: immediately before the first words of its explanation; an objection whose content is in the root verse goes after the transclusion, a mere lead-in objection stays above.
 2. NEVER cut where there is no shad: a mid-line position needs "phrase", and the text before it on that line must end in "།". A position at a line start is always safe.
 3. Normally keep a whole stanza together. Split a stanza ("lines":"1-2" then "lines":"3-4", etc.) ONLY when the commentary quotes/explains its halves in separate places (a new sa-bcad node opens between them).
    When the commentary quotes two or more stanzas together, give each its own unit at its own first quoted line.
 4. Chapter colophon <c>-a (the root's "… རབ་ཏུ་བྱེད་པ་…པའོ།"): right before the commentary's own passage that closes that chapter (the "ལེའུའི་མཚན་(བསྟན་པ་)ནི།" lead-in stays above; place before the words "བྱང་ཆུབ་སེམས་དཔའི་རྣལ་འབྱོར་སྤྱོད་པ་བཞི་བརྒྱ་པ་ལས…", after the preceding shad).
    g1 also places 0-1 (translator's homage "འཕགས་པ་འཇམ་དཔལ་ལ་ཕྱག་འཚལ་ལོ།"): line 62, the "འགྱུར་གྱི་ཕྱག་ནི།" section, after that lead-in.
    g8 also places a-1 (the translators' colophon): where the commentary treats who translated the text ("བསྒྱུར་བྱེད་གང་གིས་བསྒྱུར་བ", in the མཇུག་གི་དོན section near the end), after the lead-in.
 5. Every block of your root file exactly once, in root order (if the commentary really treats a verse out of order, mark "ooo":true).
 6. If you cannot find where a verse is explained at all, still place it by position and say "not found" plainly in "note". Never invent a match.

OUTPUT: write 0-INBOX/temp/TX-tshul/units_g<g>.json (UTF-8, Write tool), a JSON array in document order:
  {"v":"1-1","line":122,"phrase":null,"note":""}
  {"v":"1-7","lines":"1-2","line":80,"phrase":null,"note":"why split"}
  "line" = snapshot line number; "phrase" = exact substring of that line where the verse goes before it (null = start of line); long enough to occur once on the line ("occ":2 picks a repeat).
  "note": short English note ONLY for doubtful placements, splits, stanzas not quoted as verse lines, wording that differs from the root in a way that changes the meaning, missing passages.
Then run  perl 0-INBOX/temp/TX-tshul/check.pl <g>  and fix until "errors 0".
Then spot-check yourself with a small perl script that prints each root stanza beside the first 4 commentary lines after its insertion point, and confirm every pair matches.
Do not edit any other file. Report very briefly: number of units, splits, doubtful placements (block + line), meaning-changing wording differences.
