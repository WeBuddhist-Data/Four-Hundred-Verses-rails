require './0-INBOX/temp/TX-zla/common.pl';
use strict; use warnings; use utf8;
our (@L,%blk,@ids);
sub syl { [ $_[0]=~/[\x{0F40}-\x{0FBC}]+/g ] }
sub lcs { my ($x,$y)=@_; my @p=(0)x(@$y+1); for my $a (@$x) { my $d=0; for my $j (1..@$y) { my $t=$p[$j]; $p[$j]=$a eq $y->[$j-1] ? $d+1 : ($p[$j]>$p[$j-1]?$p[$j]:$p[$j-1]); $d=$t } } $p[-1] }
my @pada; for my $v (@ids) { next if $v=~/a/||$v=~/^0-/; my $k=0; for (@{$blk{$v}}) { push @pada,[$v,++$k,syl($_)] } }
my @id;
for my $n (1..@L) { my $s=syl($L[$n-1]); next if @$s<6||@$s>11; my ($b,$bs)=(undef,0.6);
  for my $p (@pada) { my $x=lcs($s,$p->[2])/(@$s>@{$p->[2]}?@$s:@{$p->[2]}); ($b,$bs)=($p,$x) if $x>=$bs } $id[$n]=$b if $b }
my $k=0;
for my $n (1..@L) { next unless $id[$n]; my $v=$id[$n][0];
  for my $m ($n-1,$n+1) { next if $m<1||$m>@L; next unless $L[$m-1]=~/\S/; next if $id[$m] && $id[$m][0] eq $v; 
    my $s=syl($L[$m-1]); print $m<$n?"before":"after"," L$n $v.$id[$n][1] | neighbour L$m (",scalar(@$s),($id[$m]?" = $id[$m][0].$id[$m][1]":""),"): ",(@$s>14?substr($L[$m-1],-60):$L[$m-1]),"\n"; $k++ } }
print "cases $k\n";
