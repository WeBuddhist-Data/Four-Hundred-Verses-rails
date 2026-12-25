require './0-INBOX/temp/TX-zla/common.pl';
use strict; use warnings; use utf8;
our ($D,@L,%blk,@ids,%G);
sub spew { my ($f,$t)=@_; open my $h,'>:encoding(UTF-8)',$f or die "$f: $!"; print $h $t; close $h }
sub syl { my $s=shift; [$s=~/[\x{0F40}-\x{0FBC}]+/g] }
my %m; open my $h,'<:encoding(UTF-8)',"$D/matches.tsv" or die; while(<$h>){ chomp; my($v,$n,$s)=split/\t/; $m{$v}="quoted as verse lines from line $n (similarity $s)" if $n ne '-' }
for my $g (sort keys %G) { my ($a,$b,@c)=@{$G{$g}};
  my @norm=map { '་'.join('་',@{syl($L[$_-1])}).'་' } $a..$b;
  my $t='';
  for my $id (want($g)) { $t.="# $id  ".($m{$id}//'NOT found as quoted verse lines - search the prose')."\n"; my $k=0;
    for my $line (@{$blk{$id}}) { $k++; my @s=@{syl($line)}; my $n=@s<4?@s:4; my $f='་'.join('་',@s[0..$n-1]).'་';
      my @hit=grep { index($norm[$_-$a],$f)>=0 } $a..$b; $t.="$id\t$k\t$line\t".(@hit?"first$n-syllables on lines @hit[0..($#hit>5?5:$#hit)]":"")."\n" } $t.="\n" }
  spew("$D/root_g$g.txt",$t);
  my $chars=0; $chars+=length $L[$_-1] for $a..$b; print "g$g lines $a-$b chapters @c blocks ",scalar(want($g))," chars $chars\n" }
