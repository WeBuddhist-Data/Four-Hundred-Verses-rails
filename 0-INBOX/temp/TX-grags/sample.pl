require './0-INBOX/temp/TX-grags/common.pl';
use strict; use warnings; use utf8;
our (%blk);
my $t=slurp('0-INBOX/བཞི་བརྒྱ་པ། གྲགས་པ་བཟང་པོ།/བཞི་བརྒྱ་པ། གྲགས་པ་བཟང་པོ།-transcluded.md'); my @l=split /\r?\n/,$t;
my @e=grep { $l[$_]=~/^!\[\[1-SOURCES[^#]*#\^\d+-\d+\]\]/ } 0..$#l;
for (my $k=7;$k<@e;$k+=31) { my $i=$e[$k]; my ($id)=$l[$i]=~/#\^([\w-]+)/; my $j=$i+1; $j++ while $j<$#l && ($l[$j]!~/\S/ || $l[$j]=~/^!\[\[/); my $h=$i-1; $h-- while $h>0 && $l[$h]!~/\S/;
  print "== $id: ",join(' ',@{$blk{$id}}),"\n  lead: …",(length($l[$h])>70?substr($l[$h],-70):$l[$h]),"\n  after: ",substr($l[$j],0,260),"\n" }
