require './0-INBOX/temp/TX-zla/common.pl';
use strict; use warnings; use utf8;
our ($D,@L,%blk,@ids);
my %m; open my $h,'<:encoding(UTF-8)',"$D/matches.tsv" or die; my @order; while(<$h>){ chomp; my($v,$n,$s)=split/\t/; $m{$v}=[$n,$s]; push @order,$v }
for my $id (@ARGV) { my ($k)=grep { $order[$_] eq $id } 0..$#order; my $p=$k-1; $p-- while $p>=0 && $m{$order[$p]}[0] eq '-'; my $q=$k+1; $q++ while $q<@order && $m{$order[$q]}[0] eq '-';
  my ($a,$b)=($m{$order[$p]}[0],$m{$order[$q]}[0]);
  print "=== $id (prev $order[$p] \@$a, next $order[$q] \@$b)\n ROOT: ",join(' / ',@{$blk{$id}}),"\n";
  for ($a..$b) { my $l=$L[$_-1]; next unless $l=~/\S/; print " $_: ",(length($l)<120?$l:substr($l,0,100)." …[".length($l)."]… ".substr($l,-60)),"\n" } }
