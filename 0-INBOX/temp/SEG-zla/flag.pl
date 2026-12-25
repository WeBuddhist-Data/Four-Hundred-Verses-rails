use utf8; use strict; use warnings; use JSON::PP; use open qw(:std :utf8);
open my $h,'<:raw','0-INBOX/temp/SEG-zla/found.json' or die; local $/; my $F=JSON::PP->new->utf8->decode(<$h>);
my ($nf,$i)=(0,-1);
for my $f (@$F) { $i++; my @s=@{$f->{segs}}; my @why;
  push @why,'lead' if grep { $_->{lead} } @s; push @why,'gap' if grep { $_->{id} eq '-' } @s;
  push @why,'low' if grep { $_->{sim}<0.7 && $_->{id} ne '-' } @s;
  my $b=$f->{before}; $b=~s/[ \x{a0}]+$//; push @why,'noshad' if $b ne '' && $b!~/[།༔གཀཤ]$/;
  my ($fk)=$s[0]{id}=~/\.(\d+)$/; my ($lk)=$s[-1]{id}=~/\.(\d+)$/; push @why,'odd' if ($fk&&$fk%2==0)||($lk&&$lk%2==1);
  for (@s) { my @y=$_->{t}=~/[\x{0F40}-\x{0FBC}]+/g; if (@y!=7 && @y!=9) { push @why,'len'.scalar(@y); last } }
  next unless @why; $nf++;
  print "#$i L$f->{line} [@why] ",join(",",map {$_->{id}} @s),"\n  <",substr($f->{before},-45),"\n  ",join(" / ",map { my $t=$_->{t}; $t=~s/[ \x{a0}།]+$//; $t } @s),"\n  >",substr($f->{after},0,40),"\n" }
print "flagged $nf of ",scalar(@$F),"\n";
