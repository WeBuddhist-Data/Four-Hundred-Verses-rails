require './0-INBOX/temp/TX-zla/common.pl';
use strict; use warnings; use utf8; use JSON::PP;
our (@L,%blk,$D,%G);
sub short { my $l=shift; my @s=$l=~/[\x{0F40}-\x{0FBC}]+/g; @s && @s<=14 && $l=~/།\s*$/ }
for my $g (sort keys %G) { for my $u (@{ JSON::PP->new->decode(slurp("$D/units_g$g.json")) }) { my ($n,$c)=pos_of($u); next if $c>0 || $n<2;
  next unless short($L[$n-1]) && short($L[$n-2]) && !($u->{lines}&&$u->{lines}!~/^1/);
  print "$u->{v} ".($u->{lines}//'')." line $n | prev: $L[$n-2] | here: $L[$n-1]\n" } }
