require './0-INBOX/temp/TX-zla/common.pl';
use strict; use warnings; use utf8; use JSON::PP;
our (@L,%blk);
my $F=JSON::PP->new->utf8->decode(do { open my $h,'<:raw','0-INBOX/temp/SEG-zla/found.json' or die; local $/; <$h> });
my %run; push @{$run{$_->{line}}},$_ for @$F;
my %ex=map {($_=>1)} (0,22,74,155,156);
sub n { scalar(()=$_[0]=~/[\x{0F40}-\x{0FBC}]+/g) }
print "== full text of doubtful runs\n";
for my $i (45,76,79,96,126,138,27) { my $f=$F->[$i]; my $l=$L[$f->{line}-1]; my $s=$f->{segs}[0]{s}; my $e=$f->{segs}[-1]{e}; my $a=$s>120?$s-120:0; print "#$i L$f->{line}: ",substr($l,$a,$e-$a+80),"\n  ROOT: ",join(' / ',@{$blk{(split /\./,$f->{segs}[-1]{id})[0]}}),"\n" }
print "== inline units with no run on their line(s)\n";
for my $g (1..8) { my $U=JSON::PP->new->utf8->decode(do { open my $h,'<:raw',"0-INBOX/temp/TX-zla/units_g$g.json" or die; local $/; <$h> });
  for my $u (@$U) { next unless ($u->{how}//'') eq 'inline'; next if $u->{v}=~/a|^0-/; my $n=$u->{line};
    my $hit; for my $ln ($n..$n+6) { last if $ln>@L; for my $f (@{$run{$ln}||[]}) { $hit=1 if grep { index($_->{id},"$u->{v}.")==0 } @{$f->{segs}} } }
    print "$u->{v} ",($u->{lines}//''), " L$n\n" unless $hit } }
print "== possible continuation padas outside a run\n";
my $i=-1; for my $f (@$F) { $i++; next if $ex{$i}; my $l=$L[$f->{line}-1]; my @s=@{$f->{segs}};
  my $rest=substr($l,$s[-1]{e}); my @nx=split /(?:[ \x{a0}]*[།༔])+[ \x{a0}]*/,$rest; my $head=substr($l,0,$s[0]{s}); my @pv=grep { /\S/ } split /(?:[ \x{a0}]*[།༔])+[ \x{a0}]*/,$head;
  my $c=0; for (@nx) { last unless n($_)==7||n($_)==9; $c++ } my $p=0; for (reverse @pv) { last unless n($_)==7||n($_)==9; $p++ }
  my ($lk)=$s[-1]{id}=~/\.(\d+)$/; my ($fk)=$s[0]{id}=~/\.(\d+)$/;
  print "#$i L$f->{line} ",join(",",map {$_->{id}} @s)," before=$p [",($p?$pv[-1]:''),"] after=$c [",($c?$nx[0]:''),"]\n" if $c||$p }
