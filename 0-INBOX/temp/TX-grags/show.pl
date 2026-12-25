require './0-INBOX/temp/TX-grags/common.pl';
use strict; use warnings; use utf8;
our (%blk);
my $dir='0-INBOX/བཞི་བརྒྱ་པ། གྲགས་པ་བཟང་པོ།';
my $t=slurp("$dir/བཞི་བརྒྱ་པ། གྲགས་པ་བཟང་པོ།-transcluded.md"); my @l=split /\r?\n/,$t;
for my $id (@ARGV) { my ($v)=$id=~/^(\d+-(?:\d+|a))/; print "=== $id ROOT: ",join(' / ',@{$blk{$v}}),"\n";
  for my $i (0..$#l) { next unless $l[$i]=~/#\^\Q$id\E\]\]/; my $j=$i-1; $j-- while $j>0 && $l[$j]!~/\S/; print "  BEFORE: …",(length($l[$j])>220?substr($l[$j],-220):$l[$j]),"\n"; my $k=$i+1; $k++ while $k<$#l && ($l[$k]!~/\S/ || $l[$k]=~/^!\[\[/); print "  AFTER: ",substr($l[$k],0,600),"\n" } }
