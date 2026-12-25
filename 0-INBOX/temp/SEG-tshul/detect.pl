require './0-INBOX/temp/TX-tshul/common.pl';
use strict; use warnings; use utf8; use JSON::PP;
our (%blk,@ids);
my $D='0-INBOX/temp/SEG-tshul';
my @L=split /\n/,slurp("$D/before.md"),-1;
sub syl { [ $_[0]=~/[\x{0F40}-\x{0FBC}]+/g ] }
sub lcs { my ($x,$y)=@_; my @p=(0)x(@$y+1); for my $a (@$x) { my $d=0; for my $j (1..@$y) { my $t=$p[$j]; $p[$j]=$a eq $y->[$j-1] ? $d+1 : ($p[$j]>$p[$j-1]?$p[$j]:$p[$j-1]); $d=$t } } $p[-1] }
my (@pada,%inv);
for my $v (@ids) { next if $v=~/a/ || $v=~/^0-/; my $k=0; for my $l (@{$blk{$v}}) { push @pada,{v=>$v,k=>++$k,s=>syl($l)}; my %u=map {($_=>1)} @{$pada[-1]{s}}; push @{$inv{$_}},$#pada for keys %u } }
my %memo;
sub matches { my $s=shift; my $key=join(' ',@$s); return $memo{$key} if $memo{$key}; my %c; my %u=map {($_=>1)} @$s; for (keys %u) { $c{$_}++ for @{$inv{$_}||[]} }
  my %m; for my $i (keys %c) { next if $c{$i}<3; my $p=$pada[$i]{s}; my $sim=lcs($s,$p)/(@$p>@$s?@$p:@$s); $m{$i}=$sim if $sim>=0.45 } $memo{$key}=\%m }
# every non-blank line cut into shad segments, in document order
my @S;
for my $n (1..@L) { my $l=$L[$n-1]; next unless $l=~/[^\s\x{a0}]/; my $pos=0; my @c;
  while ($l=~/(?:[ \t\x{a0}]*[།༔])+[ \t\x{a0}]*|(?<=[གཀཤ])[ \t\x{a0}]+/g) { push @c,[$pos,$+[0]]; $pos=$+[0] }
  if ($pos<length $l) { if (substr($l,$pos)=~/[\x{0F40}-\x{0FBC}]/ || !@c) { push @c,[$pos,length $l] } else { $c[-1][1]=length $l } }
  for (@c) { my $t=substr($l,$_->[0],$_->[1]-$_->[0]); my $s=syl($t); my $m={}; my $lead=0;
    if (@$s>=5 && @$s<=12) { $m=matches($s) }
    if (@$s>9 && !grep { $m->{$_}>=0.65 } keys %$m) { for my $w (7,9) { next if @$s<=$w; my $x=matches([@$s[@$s-$w..$#$s]]); for (keys %$x) { next unless $x->{$_}>=0.7; $m->{$_}=$x->{$_}; $lead=1 } } }
    push @S,{n=>$n,a=>$_->[0],b=>$_->[1],t=>$t,m=>$m,lead=>$lead,len=>scalar @$s} } }
my @run; my $i=0;
while ($i<@S) { my $best;
  for my $p (keys %{$S[$i]{m}}) { my @r=([$i,$p,$S[$i]{m}{$p}]); my ($j,$q)=($i+1,$p+1);
    while ($j<@S && $q<@pada) { my $m=$S[$j]{m};
      if (!$S[$j]{lead} && defined $m->{$q}) { push @r,[$j,$q,$m->{$q}]; $j++; $q++ }
      elsif (!$S[$j]{lead} && defined $m->{$q+1}) { push @r,[$j,$q+1,$m->{$q+1}]; $j++; $q+=2 }
      elsif ($j+1<@S && !$S[$j+1]{lead} && defined $S[$j+1]{m}{$q+1} && $S[$j]{len}>=6 && $S[$j]{len}<=10) { push @r,[$j,$q,0]; $j++; $q++ }
      else { last } }
    my $sc=0; $sc+=$_->[2] for @r; $best=[$sc,\@r] if !$best || $sc>$best->[0] || ($sc==$best->[0] && $p<$best->[1][0][1]) }
  if ($best) { my @r=@{$best->[1]}; my $max=0; for (@r) { $max=$_->[2] if $_->[2]>$max }
    if (@r>=2 && $max>=0.65 && $best->[0]>=1.2) { push @run,\@r; $i=$r[-1][0]+1; next } }
  $i++ }
my @out;
open my $o,'>:encoding(UTF-8)',"$D/review.txt" or die; my ($k,%fl)=(0);
for my $r (@run) { my @g=map { my $x=$S[$_->[0]]; { n=>$x->{n},a=>$x->{a},b=>$x->{b},v=>$pada[$_->[1]]{v},k=>$pada[$_->[1]]{k},sim=>$_->[2]+0,lead=>$x->{lead},len=>$x->{len} } } @$r;
  # already a paragraph of its own?
  my $ok=1; for my $j (0..$#g) { my $x=$g[$j]; my $l=$L[$x->{n}-1]; $ok=0 if substr($l,0,$x->{a})=~/[^\s\x{a0}]/ || substr($l,$x->{b})=~/[^\s\x{a0}]/;
    if ($j) { my $gap=$x->{n}-$g[$j-1]{n}; $ok=0 unless $gap==($x->{v} eq $g[$j-1]{v} ? 1 : 2) } }
  $ok=0 if $g[0]{n}>1 && $L[$g[0]{n}-2]=~/[^\s\x{a0}]/; $ok=0 if $g[-1]{n}<@L && $L[$g[-1]{n}]=~/[^\s\x{a0}]/;
  my @why;
  push @why,'lead' if grep { $_->{lead} } @g; push @why,'gap' if grep { !$_->{sim} } @g; push @why,'low' if grep { $_->{sim} && $_->{sim}<0.7 } @g;
  push @why,'odd' if $g[0]{k}%2==0 || $g[-1]{k}%2==1; push @why,'len' if grep { !$_->{lead} && $_->{len}!=7 && $_->{len}!=9 } @g;
  my $pi=$r->[0][0]-1; my $ni=$r->[-1][0]+1;
  push @why,'prev7' if $pi>=0 && ($S[$pi]{len}==7||$S[$pi]{len}==9) && $g[0]{k}!=1; push @why,'next7' if $ni<@S && ($S[$ni]{len}==7||$S[$ni]{len}==9) && $g[-1]{k}%2;
  push @out,{segs=>\@g,ok=>$ok};
  unless ($ok) { $fl{$_}++ for @why;
    print $o "## $k L$g[0]{n}-$g[-1]{n} [@why]\n  BEFORE: ",($pi>=0?substr($S[$pi]{t},-70):''),"\n";
    print $o "  | $_->{v}.$_->{k} ",sprintf("%.2f",$_->{sim}),($_->{lead}?' LEAD':''),"  L$_->{n}  ",substr($L[$_->{n}-1],$_->{a},$_->{b}-$_->{a}),"\n" for @g;
    print $o "  AFTER: ",($ni<@S?substr($S[$ni]{t},0,70):''),"\n" }
  $k++ }
open my $j,'>:raw',"$D/found.json" or die; print $j JSON::PP->new->utf8->canonical->pretty->encode(\@out);
my @bad=grep { !$_->{ok} } @out; my $pd=0; $pd+=@{$_->{segs}} for @bad;
print "root quotations of 2+ lines ",scalar(@out),", already separate ",scalar(@out)-@bad,", to separate ",scalar(@bad)," (verse lines $pd)\nflags: ",join(' ',map {"$_=$fl{$_}"} sort keys %fl),"\n";
