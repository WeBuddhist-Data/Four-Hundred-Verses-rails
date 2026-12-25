require './0-INBOX/temp/TX-tshul/common.pl';
use strict; use warnings; use utf8;
my $dir='0-INBOX/བཞི་བརྒྱ་པ། ཚུལ་ཁྲིམས་རྒྱ་མཚོ།';
my $t=slurp("$dir/བཞི་བརྒྱ་པ། ཚུལ་ཁྲིམས་རྒྱ་མཚོ།-transcluded.md"); $t=~s/\r//g;
my @p=grep { /\S/ } split /\n/,$t;
for my $i (0..$#p) { next unless $p[$i]=~/#\^([\w-]+)\]\]/; my $id=$1; next unless $id=~/-a[a-z]?$|^0-1|^a-1|^2-1[ab]|^14-1[124]/;
  my $b=$i>0?$p[$i-1]:''; $b=substr($b,-90) if length $b>90; print "[$id]\n  < $b\n  > ",substr($p[$i+1]//'',0,110),"\n" }
