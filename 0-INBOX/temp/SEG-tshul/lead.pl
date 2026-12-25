require './0-INBOX/temp/TX-tshul/common.pl';
use strict; use warnings; use utf8;
our (%blk);
my $t=slurp('0-INBOX/བཞི་བརྒྱ་པ། ཚུལ་ཁྲིམས་རྒྱ་མཚོ།/བཞི་བརྒྱ་པ། ཚུལ་ཁྲིམས་རྒྱ་མཚོ།-transcluded.md');
my @l=grep { /[^\s\x{a0}]/ } split /\n/,$t;
sub syl { [ $_[0]=~/[\x{0F40}-\x{0FBC}]+/g ] }
sub lcs { my ($x,$y)=@_; my @p=(0)x(@$y+1); for my $a (@$x) { my $d=0; for my $j (1..@$y) { my $u=$p[$j]; $p[$j]=$a eq $y->[$j-1] ? $d+1 : ($p[$j]>$p[$j-1]?$p[$j]:$p[$j-1]); $d=$u } } $p[-1] }
sub sim { my ($x,$y)=(syl($_[0]),syl($_[1])); return 0 unless @$x && @$y; lcs($x,$y)/(@$x>@$y?@$x:@$y) }
for my $i (0..$#l-2) { next unless $l[$i]=~/#\^([\w-]+)\]\]/; my $v=$1; next if $v=~/a|^0-/; my $p=$blk{$v}[0]; my $n=$l[$i+1];
  next if $n=~/^!\[\[/ || sim($n,$p)>=0.45 || @{syl($n)}>=10;
  for my $j (2,3) { next unless $i+$j<=$#l; if (sim($l[$i+$j],$p)>=0.6) { print "$v: [$n] then [",substr($l[$i+$j],0,60),"]\n"; last } } }
