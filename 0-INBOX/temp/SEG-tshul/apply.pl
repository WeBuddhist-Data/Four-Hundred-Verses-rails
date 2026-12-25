require './0-INBOX/temp/TX-tshul/common.pl';
use strict; use warnings; use utf8; use JSON::PP;
our (%blk,$SRC);
my $D='0-INBOX/temp/SEG-tshul';
my $A=slurp("$D/before.md"); die "source changed\n" unless $A eq slurp($SRC);
my @L=split /\n/,$A,-1;
sub syl { [ $_[0]=~/[\x{0F40}-\x{0FBC}]+/g ] }
sub lcs { my ($x,$y)=@_; my @p=(0)x(@$y+1); for my $a (@$x) { my $d=0; for my $j (1..@$y) { my $t=$p[$j]; $p[$j]=$a eq $y->[$j-1] ? $d+1 : ($p[$j]>$p[$j-1]?$p[$j]:$p[$j-1]); $d=$t } } $p[-1] }
# same segmentation as detect.pl; gap = newlines before the piece (0 = same line)
my (@P,%at); my $last;
for my $n (1..@L) { my $l=$L[$n-1]; next unless $l=~/[^\s\x{a0}]/; my $pos=0; my @c;
  while ($l=~/(?:[ \t\x{a0}]*[།༔])+[ \t\x{a0}]*|(?<=[གཀཤ])[ \t\x{a0}]+/g) { push @c,[$pos,$+[0]]; $pos=$+[0] }
  if ($pos<length $l) { if (substr($l,$pos)=~/[\x{0F40}-\x{0FBC}]/ || !@c) { push @c,[$pos,length $l] } else { $c[-1][1]=length $l } }
  my $first=1; for (@c) { push @P,{t=>substr($l,$_->[0],$_->[1]-$_->[0]),gap=>($first ? (defined $last ? $n-$last : $n-1) : 0)}; $first=0; $at{"$n:$_->[0]"}=$#P }
  $last=$n }
my @orig=map { $_->{gap} } @P;
my $F=JSON::PP->new->utf8->decode(do { open my $h,'<:raw',"$D/found.json" or die; local $/; <$h> });
# read by hand: 0,256 are verse blocks already; 139,267,300,325 are explanation that reuses root words, not quotations
my %skip=map {($_=>1)} (0,139,256,267,300,325);
# first quarter fused with a long sentence and no shad before it: leave that line in the prose
my %dropfirst=map {($_=>1)} (360,375,380);
my %prev=(148=>1);
my ($nq,$nl,@added)=(0,0);
for my $k (0..$#$F) { my $f=$F->[$k]; next if $f->{ok} || $skip{$k};
  my @r=map { my $i=$at{"$_->{n}:$_->{a}"}; die "lost $k\n" unless defined $i; [$i,$_->{v},$_->{k}] } @{$f->{segs}};
  shift @r if $dropfirst{$k};
  unshift @r,[$r[0][0]-1,$r[0][1],$r[0][2]-1] if $prev{$k};
  # a last quarter that runs on into the following words
  my ($i,$v,$q)=@{$r[-1]}; if ($k==253) { push @r,[$i+1,$v,4]; push @added,"$k:$v.4" }
  elsif ($q<@{$blk{$v}} && $i+1<@P) { my $s=syl($P[$i+1]{t}); my $p=syl($blk{$v}[$q]);
    if (@$s>@$p+2 && lcs([@$s[0..$#$p]],$p)/@$p>=0.7) { push @r,[$i+1,$v,$q+1]; push @added,"$k:$v.".($q+1) } }
  for my $j (0..$#r) { my ($i,$v)=@{$r[$j]};
    if ($j==0) { $P[$i]{gap}=2 if $P[$i]{gap}<2 && $i>0 }
    else { $P[$i]{gap}=$v eq $r[$j-1][1] ? 1 : 2 } $nl++ }
  my $x=$r[-1][0]+1; $P[$x]{gap}=2 if $x<@P && $P[$x]{gap}<2;
  $nq++ }
my $B=''; for my $i (0..$#P) { my $t=$P[$i]{t}; my $g=$P[$i]{gap};
  if ($g && !$orig[$i]) { $B=~s/[ \t\x{a0}]+$//; $t=~s/^[ \t\x{a0}]+// }
  $B.=("\n" x $g).$t }
$B.="\n" x (@L-($last//0)) if @L>($last//0);
sub bare { my $s=shift; $s=~s/[\s\x{a0}]+//g; $s }
die "text changed\n" unless bare($B) eq bare($A);
open my $h,'>:raw',"$D/after.md" or die; { my $x=$B; utf8::encode($x); print $h $x } close $h;
print "quotations set apart $nq, verse lines $nl, run-on last quarters added: @added\nfile lines ",scalar(@L)," -> ",scalar(split /\n/,$B,-1),"\n";
