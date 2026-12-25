require './0-INBOX/temp/TX-tshul/common.pl';
use strict; use warnings; use utf8; use JSON::PP;
our (@L,$D,%G);   # @L = old snapshot
my $S='0-INBOX/temp/SEG-tshul';
my @N=split /\n/,slurp("$S/after.md"),-1;
my (@os,$o); $o=0; for my $l (@L) { push @os,$o; (my $x=$l)=~s/[\s\x{a0}]+//g; $o+=length $x }
my (@ns,$n); $n=0; for my $l (@N) { push @ns,$n; (my $x=$l)=~s/[\s\x{a0}]+//g; $n+=length $x }
die "length differs $o $n\n" unless $o==$n;
sub newpos { my $off=shift; my $i=0; my ($lo,$hi)=(0,$#N); while ($lo<$hi) { my $m=int(($lo+$hi+1)/2); if ($ns[$m]<=$off) { $lo=$m } else { $hi=$m-1 } }
  $lo-- while $lo>0 && $N[$lo]!~/[^\s\x{a0}]/; $lo++ while $N[$lo]!~/[^\s\x{a0}]/ || $off>=$ns[$lo]+length($N[$lo]=~s/[\s\x{a0}]+//gr);
  my $need=$off-$ns[$lo]; my $col=0; my $seen=0; for my $c (split //,$N[$lo]) { last if $seen==$need && $c!~/[\s\x{a0}]/; $seen++ unless $c=~/[\s\x{a0}]/; $col++ }
  $col=0 unless $need; ($lo+1,$col) }
sub oldline { my $k=shift; return $k unless $k>=1 && $k<=@L; my $i=$k-1; $i++ while $i<$#L && $L[$i]!~/[^\s\x{a0}]/; (newpos($os[$i]))[0] }
my ($cnt,$moved)=(0,0);
for my $g (1..8) { my $U=JSON::PP->new->utf8->decode(do { open my $h,'<:raw',"$S/units-before/units_g$g.json" or die; local $/; <$h> });
  for my $u (@$U) { my ($ln,$col)=pos_of($u); (my $pre=substr($L[$ln-1],0,$col))=~s/[\s\x{a0}]+//g; my ($nl,$nc)=newpos($os[$ln-1]+length $pre);
    $moved++ if $nl!=$ln; $u->{line}=$nl; delete $u->{occ};
    if ($nc==0) { $u->{phrase}=undef } else { my $l=$N[$nl-1]; (my $lz=$l)=~s/\xa0/ /g; my $p=substr($lz,$nc,40); $u->{phrase}=$p; my @at; my $i=-1; push @at,$i while ($i=index($lz,$p,$i+1))>=0; if (@at>1) { my $k=0; $k++ while $at[$k]!=$nc; $u->{occ}=$k+1 } }
    $u->{note}=~s/\b([Ll]ines?) (\d+)/"$1 ".oldline($2)/ge if $u->{note}; $cnt++ }
  open my $h,'>:raw',"$D/units_g$g.json" or die; print $h JSON::PP->new->utf8->canonical->pretty->encode($U); close $h }
my %new=map { my ($a,$b,@c)=@{$G{$_}}; ($_=>[$a==12?12:oldline($a),$b>=@L?0:oldline($b+1)-1,@c]) } keys %G;
my $pl=slurp("$D/common.pl");
my $gs=join(', ',map { my @x=@{$new{$_}}; "$_=>[$x[0],".($x[1]||'scalar(@L)').",$x[2],$x[3]]" } 1..8);
$pl=~s/^our %G=.*$/our %G=( $gs );/m or die "no G";
open my $h,'>:encoding(UTF-8)',"$D/common.pl" or die; print $h $pl; close $h;
print "units remapped $cnt, moved to new line $moved\n";
