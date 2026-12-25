use utf8; use strict; use warnings; use open qw(:std :utf8);
chdir '0-INBOX/temp/TOC-tshul-khrims' or die;
open my $h,'<:raw','source-snapshot.md' or die; local $/; my $t=<$h>; utf8::decode($t); $t=~s/\r//g; my @L=split /\n/,$t,-1;
my $i=0; if ($L[0]=~/^---/) { $i=1; $i++ while $L[$i]!~/^---/; $i++ }
my @u; for (;$i<@L;$i++) { my $l=$L[$i]; next unless $l=~/\S/; for my $s ($l=~/.*?(?:(?:[ \x{a0}]*[།༔])+|(?<=[གཀཤ])(?=[ \x{a0}])|$)/g) { (my $x=$s)=~s/^[ \x{a0}]+|[ \x{a0}]+$//g; push @u,[$i+1,$x] if $x=~/[\x{0F40}-\x{0FBC}]/ } }
open my $o,'>:utf8','units.tsv' or die; my $n=0; print $o ++$n,"\t$_->[0]\t$_->[1]\n" for @u;
my $total=0; $total+=length $_->[1] for @u;
my @close; for my $k (0..$#u) { push @close,[$k+1,$u[$k][1]] if $u[$k][1]=~/རབ་(?:ཏུ་)?བྱེད་པ་[^།]{2,30}?འི་(?:རྣམ་(?:པར་)?བཤད|འགྲེལ|རྣམ་བཤད)/ || $u[$k][1]=~/རབ་བྱེད་[^།]{2,25}?པའོ/ }
print "units ",scalar(@u)," chars $total\n"; print "closer @$_[0]: ",substr($_->[1],-90),"\n" for @close;
