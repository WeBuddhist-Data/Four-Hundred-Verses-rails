require './0-INBOX/temp/TX-zla/common.pl';
use strict; use warnings; use utf8;
our ($D,@L,%blk,@ids);
sub syl { [ $_[0]=~/[\x{0F40}-\x{0FBC}]+/g ] }
# verse-like lines of the commentary: physical lines that are short and end in a shad
my @vl; for my $i (0..$#L) { my $l=$L[$i]; next unless $l=~/\S/; my $s=syl($l); push @vl,{n=>$i+1,s=>$s,short=>(@$s<=14 && $l=~/།\s*$/)?1:0} }
# candidate quotations: runs of consecutive short lines, a window starting at each of them
my @cand; for my $k (0..$#vl) { next unless $vl[$k]{short}; push @cand,$k }
sub lcs { my ($x,$y)=@_; my @p=(0)x(@$y+1); for my $a (@$x) { my $d=0; for my $j (1..@$y) { my $t=$p[$j]; $p[$j]=$a eq $y->[$j-1] ? $d+1 : ($p[$j]>$p[$j-1]?$p[$j]:$p[$j-1]); $d=$t } } $p[-1] }
# chapter limits from the commentary's chapter colophons
my @end; for my $i (0..$#L) { push @end,$i+1 if $L[$i]=~/(?:བརྒྱ་པ|འགྲེལ་པ)་?ལས.{0,260}?རབ་ཏུ་བྱེད་པ་[^།]{2,30}?འི་འགྲེལ་[པབ]/ }
die "chapter ends ".@end unless @end==16;
open my $o,'>:encoding(UTF-8)',"$D/matches.tsv" or die; my @summary;
for my $c (1..16) { my $lo=$c==1?17:$end[$c-2]+1; my $hi=$end[$c-1];
  my @v=grep { /^$c-\d+$/ } @ids; my @k=grep { $vl[$_]{n}>=$lo && $vl[$_]{n}<=$hi } @cand;
  my @sc; for my $i (0..$#v) { my $vs=syl(join ' ',@{$blk{$v[$i]}}); my %h=map {($_=>1)} @$vs; my $nl=@{$blk{$v[$i]}};
    for my $j (0..$#k) { my $s=$k[$j]; my @w; my $e=$s; while ($e<=$#vl && $e<$s+$nl && $vl[$e]{short} && ($e==$s || $vl[$e]{n}-$vl[$e-1]{n}==1)) { push @w,@{$vl[$e]{s}}; $e++ }
      my $first=$vl[$s]{s}; my $anchor=grep { $h{$_} } @$first; next unless $anchor>=2;
      $sc[$i][$j]=2*lcs($vs,\@w)/(@$vs+@w) } }
  # monotonic alignment maximising total similarity; a verse may stay unmatched
  my (@best,@bk); my $N=@v; my $M=@k;
  for my $i (0..$N) { for my $j (0..$M) { $best[$i][$j]=0 } }
  for my $i (1..$N) { for my $j (0..$M) { my ($b,$how)=($best[$i-1][$j],'skipv');
      if ($j>0 && $best[$i][$j-1]>$b) { ($b,$how)=($best[$i][$j-1],'skipc') }
      if ($j>0) { my $s=$sc[$i-1][$j-1]; if (defined $s && $s>=0.45) { my $t=$best[$i-1][$j-1]+$s*$s; if ($t>$b) { ($b,$how)=($t,'take') } } }
      $best[$i][$j]=$b; $bk[$i][$j]=$how } }
  my %m; my ($i,$j)=($N,$M); while ($i>0) { my $h=$bk[$i][$j]; if ($h eq 'take') { $m{$i-1}=$j-1; $i--; $j-- } elsif ($h eq 'skipc') { $j-- } else { $i-- } }
  my ($ex,$weak,$none)=(0,0,0);
  for my $i (0..$#v) { if (defined $m{$i}) { my $s=$sc[$i][$m{$i}]; my $n=$vl[$k[$m{$i}]]{n}; print $o "$v[$i]\t$n\t",sprintf('%.2f',$s),"\n"; $s>=0.75?$ex++:$weak++ } else { print $o "$v[$i]\t-\t0\n"; $none++ } }
  push @summary,"ch$c lines $lo-$hi verses ".@v." good $ex weak $weak none $none" }
print "$_\n" for @summary;
