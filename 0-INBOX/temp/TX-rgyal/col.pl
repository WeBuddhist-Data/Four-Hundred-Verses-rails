require './0-INBOX/temp/TX-rgyal/common.pl';
use strict; use warnings; use utf8;
our (%blk);
my $t=slurp("0-INBOX/བཞི་བརྒྱ་པ། རྒྱལ་ཚབ་རྗེ།/བཞི་བརྒྱ་པ། རྒྱལ་ཚབ་རྗེ།-transcluded.md"); my @l=split /\r?\n/,$t;
for my $i (0..$#l) { next unless $l[$i]=~/#\^(\d+-a)\]\]/; my $id=$1; my $j=$i-1; $j-- while $j>0 && $l[$j]!~/\S/; my $k=$i+1; $k++ while $k<$#l && $l[$k]!~/\S/;
  print "$id | …",substr($l[$j],-60)," || ",substr($l[$k],0,150),"\n" }
