require './0-INBOX/temp/TX-rgyal/common.pl';
use strict; use warnings; use utf8;
our ($D,$R,@L,%blk,@ids,%G);
sub spew { my ($f,$t)=@_; open my $h,'>:encoding(UTF-8)',$f or die "$f: $!"; print $h $t; close $h }
sub syl { my $s=shift; [$s=~/[\x{0F40}-\x{0FBC}]+/g] }
my @tree=split /\r?\n/,slurp("0-INBOX/temp/TOC-rgyal-tshab/tree-with-anchors.md");
my $dg='༠༡༢༣༤༥༦༧༨༩';
for my $g (sort keys %G) { my ($a,$b,@c)=@{$G{$g}};
  my @norm=map { '་'.join('་',@{syl($L[$_-1])}).'་' } $a..$b;
  my ($h,$t)=('','');
  for my $id (want($g)) { my $k=0; for my $line (@{$blk{$id}}) { $k++; my @s=@{syl($line)}; my $n=@s<4?@s:4; my $f='་'.join('་',@s[0..$n-1]).'་';
      my @hit=grep { index($norm[$_-$a],$f)>=0 } $a..$b; $h.="$id\t$k\t$line\t".(@hit?"first$n-syllables on lines @hit[0..($#hit>7?7:$#hit)]":"")."\n" } $h.="\n" }
  for my $c (@c) { (my $d=$c)=~s/(\d)/substr($dg,$1,1)/ge; my ($on,$depth)=(0,0);
    for (@tree) { next unless /^( *)\* /; my $ind=length $1; if ($on && $ind<=$depth) { $on=0 } if (/༼རབ་བྱེད་$d༽/) { $on=1; $depth=$ind } $t.="$_\n" if $on } $t.="\n" }
  spew("$D/root_g$g.txt",$h); spew("$D/toc_g$g.txt",$t);
  my $chars=0; $chars+=length $L[$_-1] for $a..$b; print "g$g lines $a-$b chapters @c blocks ",scalar(want($g))," chars $chars toc ",scalar(()=$t=~/\n/g),"\n" }
