require './0-INBOX/temp/TX-zla/common.pl';
use strict; use warnings; use utf8; use JSON::PP;
our (@L,$D,%G);
my $old=slurp('0-INBOX/temp/SEG-zla/before.md'); my $new=slurp('1-SOURCES/Commentaries/བཞི་བརྒྱ་པ། ཟླ་བ་གྲགས་པ།.md');
die "snapshot is not the old text\n" unless join("\n",@L) eq join("\n",split(/\n/,$old,-1));
my @N=split /\n/,$new,-1;
sub cnt { my $s=shift; $s=~s/[\s\x{a0}]+//g; length $s }
# non-blank characters before each new line
my @nb; my $c=0; for (@N) { push @nb,$c; $c+=cnt($_) }
sub newpos { my $off=shift; for my $i (0..$#N) { my $k=cnt($N[$i]); next unless $k && $off<$nb[$i]+$k; my $need=$off-$nb[$i]; my $col=0; my $seen=0; my $l=$N[$i];
    for my $p (0..length($l)-1) { next if substr($l,$p,1)=~/[\s\x{a0}]/; if ($seen==$need) { $col=$need?$p:0; return ($i+1,$col) } $seen++ } } die "offset $off not found\n" }
my @ob; $c=0; for (@L) { push @ob,$c; $c+=cnt($_) }
sub newline { my $n=shift; return $n if $n>@L; my ($m)=newpos($ob[$n-1]); $m }
for my $g (sort keys %G) { my $U=JSON::PP->new->decode(slurp("$D/units_g$g.json"));
  for my $u (@$U) { my ($n,$col)=pos_of($u); (my $l=$L[$n-1])=~s/\xa0/ /g; my ($m,$nc)=newpos($ob[$n-1]+cnt(substr($l,0,$col)));
    $u->{line}=$m; delete $u->{phrase}; delete $u->{occ};
    if ($nc>0) { (my $x=$N[$m-1])=~s/\xa0/ /g; my $ph=substr($x,$nc,60); my $occ=0; my $i=-1; while (($i=index($x,$ph,$i+1))>=0 && $i<=$nc) { $occ++ } $u->{phrase}=$ph; $u->{occ}=$occ }
    $u->{note}=~s{\b([Ll]ines?\s+|L)(\d{2,4}(?:(?:\s*(?:and|,|/|-|–)\s*)\d{3,4})*)}{ my ($a,$b)=($1,$2); $b=~s/(\d+)/newline($1)/ge; "$a$b" }ge if $u->{note} }
  my $p="$D/units_g$g.json"; open my $h,'>:raw',$p or die; print $h JSON::PP->new->utf8->canonical->pretty->encode($U) }
# chapter ranges in the new text
my @r; for my $g (sort keys %G) { push @r,join(' ',$g,newline($G{$g}[0]),$g==8?'end':newline($G{$g}[1]+1)-1) }
print "$_\n" for @r;
