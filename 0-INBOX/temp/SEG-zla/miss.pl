require './0-INBOX/temp/TX-zla/common.pl';
use strict; use warnings; use utf8; use JSON::PP;
our (@L,%blk,@ids);
my $F=JSON::PP->new->utf8->decode(do { open my $h,'<:raw','0-INBOX/temp/SEG-zla/found.json' or die; local $/; <$h> });
sub syl { [ $_[0]=~/[\x{0F40}-\x{0FBC}]+/g ] }
sub lcs { my ($x,$y)=@_; my @p=(0)x(@$y+1); for my $a (@$x) { my $d=0; for my $j (1..@$y) { my $t=$p[$j]; $p[$j]=$a eq $y->[$j-1] ? $d+1 : ($p[$j]>$p[$j-1]?$p[$j]:$p[$j-1]); $d=$t } } $p[-1] }
my @pada; for my $v (@ids) { next if $v=~/a/||$v=~/^0-/; my $k=0; for (@{$blk{$v}}) { push @pada,[$v,++$k,syl($_)] } }
print "== uncovered consecutive quotation pairs\n";
for my $n (1..@L) { my $l=$L[$n-1]; my @seg; my $pos=0;
  while ($l=~/(?:[ \x{a0}]*[།༔])+[ \x{a0}]*|(?<=[གཀཤ])[ \x{a0}]+/g) { push @seg,[$pos,$+[0]]; $pos=$+[0] }
  next if @seg<2;
  my @cov=map { [$_->{segs}[0]{s},$_->{segs}[-1]{e}] } grep { $_->{line}==$n } @$F;
  for my $i (0..$#seg-1) { my ($x,$y)=@seg[$i,$i+1]; next if grep { $x->[0]<$_->[1] && $y->[1]>$_->[0] } @cov;
    my $s=syl(substr($l,$x->[0],$x->[1]-$x->[0])); my $t=syl(substr($l,$y->[0],$y->[1]-$y->[0])); next if @$s<6||@$s>11||@$t<6||@$t>11;
    for my $p (0..$#pada-1) { my $a=lcs($s,$pada[$p][2])/(@$s>@{$pada[$p][2]}?@$s:@{$pada[$p][2]}); next if $a<0.6; my $b=lcs($t,$pada[$p+1][2])/(@$t>@{$pada[$p+1][2]}?@$t:@{$pada[$p+1][2]}); next if $b<0.6 || $a+$b<1.35;
      print "L$n segs $i-".($i+1)." $pada[$p][0].$pada[$p][1] ",sprintf("%.2f %.2f",$a,$b),": ",substr($l,$x->[0],$y->[1]-$x->[0]),"\n  before: ",substr($l,($x->[0]>40?$x->[0]-40:0),($x->[0]>40?40:$x->[0])),"\n"; last } } }
print "== inline units not covered\n";
for (['9-7',3437],['10-17',3779],['10-17',3790],['11-14',3991],['13-11',4479]) { my ($v,$n)=@$_; print "--- $v L$n ROOT: ",join(' / ',@{$blk{$v}}),"\n",$L[$n-1],"\n" }
