# Task: place the root verses of the Four Hundred (བཞི་བརྒྱ་པ།) inside Drakpa Zangpo's commentary (one group of chapters)

Vault: C:/Users/LENOVO/Obside/Four-Hundred-Verses-rails  (cd there first; forward slashes). No python/node: use perl/awk and the Read/Grep/Write tools.
Commentary (read ONLY this copy, never edit): 0-INBOX/temp/TX-grags/source-snapshot.md
  One paragraph per non-blank line (up to ~2 KB), blank lines between.
  groups -> line range, chapters: g1 14-184 (ch 1,2) | g2 185-319 (ch 3,4) | g3 320-474 (ch 5,6,7) | g4 475-651 (ch 8,9) | g5 652-759 (ch 10,11) | g6 760-977 (ch 12,13) | g7 978-1132 (ch 14,15) | g8 1133-end (ch 16)
  Two folios are missing in the source (marked in the text near lines 418 and 702): verses whose explanation is lost are placed by position, with a note.
Your files (g = your group number):
  0-INBOX/temp/TX-grags/root_g<g>.txt : every root line you must place: block-id TAB line-number-inside-block TAB text TAB hint (commentary lines containing its first syllables; hints only, often empty).
  0-INBOX/temp/TX-grags/toc_g<g>.txt  : the commentary's own sa bcad for your chapters (titles). The leaves usually correspond to single verses. Use it to know which passage treats which verse.
  Root (read-only): 1-SOURCES/Text/བཞི་བརྒྱ་པ། རྩ་བ།.md

HOW THIS COMMENTARY WORKS: it mostly does not quote the verses; it announces a sa-bcad heading ("…པ་ནི།", "དང་པོ་ནི།", "གཉིས་པ་ནི།") and then explains the verse by paraphrase, weaving the verse's words into prose.
So you must READ your whole line range and match each verse to the passage that explains it by comparing wording and meaning. Do not guess from order or from the heading count alone:
check that the words of each verse really are the ones explained right after your insertion point.

WHERE THE VERSE GOES (the user's wishes):
 1. Immediately BEFORE the first words of the commentary's explanation of that verse. The sa-bcad lead-in ("དང་པོ་ནི།", "…བསྟན་པ་ནི།", an enumeration "… གསུམ་ལས། དང་པོ་ནི།") stays ABOVE the verse.
    If the commentary quotes verse words ("… ཞེས་…"), before the quoted words.
 2. An opponent's objection ("གལ་ཏེ་ … ཞེ་ན།"): if its content is in the root verse itself, the verse goes BEFORE the objection. If it is only the commentary's own lead-in and the verse is the answer, the verse goes AFTER the "ཞེ་ན།".
 3. NEVER cut where there is no shad: a mid-line position needs "phrase", and the text before it must end in "།". A position at a line start is always safe.
 4. Insert exactly what the passage below explains. Normally keep a whole stanza together. Split a stanza ("lines":"1-2" then "lines":"3-4", etc.) ONLY when a new sa-bcad node opens inside it, or the commentary clearly explains its halves in separate places.
    When one sa-bcad leaf treats two or more stanzas one after another, put each stanza before the sentence where ITS explanation starts; if they are really fused, give them the same position.
 5. Chapter colophon <c>-a (the root's "… རབ་ཏུ་བྱེད་པ་…པའོ།"): right before the commentary's own chapter-closing sentence for that chapter (after the preceding shad; usually after a "གཉིས་པ་ནི།" lead-in). If that sentence is lost in a missing folio, by position with a note.
    g1 also places 0-1 (translator's homage "འཕགས་པ་འཇམ་དཔལ་ལ་ཕྱག་འཚལ་ལོ།") where the commentary treats or first reaches it (else right before the first passage of the text proper), with a note.
    g8 also places a-1 (the translators' colophon) where the commentary treats the translation colophon (its "འགྱུར་བྱང་" part), after the lead-in.
 6. Every block of your root file exactly once, in root order (if the commentary really treats a verse out of order, mark "ooo":true).

OUTPUT: write 0-INBOX/temp/TX-grags/units_g<g>.json (UTF-8, Write tool), a JSON array in document order:
  {"v":"1-1","line":57,"phrase":"གང་ཟག་གང་ལ་འཆི་བདག","note":""}
  {"v":"1-7","lines":"1-2","line":80,"phrase":null,"note":"why split"}
  "line" = snapshot line number; "phrase" = exact substring of that line where the verse goes before it (null = start of line); long enough to occur once ("occ":2 picks a repeat).
  "note": short English note ONLY for doubtful placements, splits, lost passages.
Then run  perl 0-INBOX/temp/TX-grags/check.pl <g>  and fix until "errors 0".
Then spot-check yourself: for at least 15 units re-read the root stanza next to the text that follows the insertion point and confirm they are about the same thing.
Do not edit any other file. Report very briefly: number of units, splits, doubtful placements (block + line).
