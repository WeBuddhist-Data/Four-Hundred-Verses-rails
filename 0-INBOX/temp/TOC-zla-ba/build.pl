use utf8; use strict; use warnings; binmode STDOUT,':utf8';
sub rd { open my $h,'<:raw',$_[0] or die "$_[0]: $!"; local $/; my $t=<$h>; utf8::decode($t); $t }
my $dir='1-SOURCES/Commentaries'; opendir my $d,$dir or die; my ($f)=grep { my $n=$_; utf8::decode($n); index($n,'ཟླ་བ་གྲགས་པ')>=0 } readdir $d;
my @l=split /\r?\n/,rd("$dir/$f"); my @ord=('དང་པོ','གཉིས་པ','གསུམ་པ','བཞི་པ','ལྔ་པ','དྲུག་པ','བདུན་པ','བརྒྱད་པ','དགུ་པ','བཅུ་པ','བཅུ་གཅིག་པ','བཅུ་གཉིས་པ','བཅུ་གསུམ་པ','བཅུ་བཞི་པ','བཅོ་ལྔ་པ','བཅུ་དྲུག་པ');
my @t; for my $i (0..$#l) { while ($l[$i]=~/(?:བརྒྱ་པ|འགྲེལ་པ)་?ལས[།་ \x{a0}]*((?:(?!ལས[།་ ]).){0,200}?)(?:་ཞེས་བྱ་བ)?་སྟེ[།་ \x{a0}]*རབ་ཏུ་བྱེད་པ་([^།]{2,30}?)འི་འགྲེལ་[པབ]/g) { push @t,[$i+1,$1,$2] } }
die "found ".scalar(@t)."\n".join('',map {"$_->[0] $_->[2]\n"} @t) unless @t==16;
my (@md,@an);
for my $n (0..15) { my ($ln,$title,$o)=@{$t[$n]}; $o=~s/་$//; die "ordinal $ln: $o" unless $o eq $ord[$n];
  die "title not in line" unless index($l[$ln-1],$title)>=0;
  push @md,"* རབ་བྱེད་$ord[$n]། $title།"; push @an,"$md[-1]  — line $ln" }
sub wr { my ($p,$x)=@_; utf8::encode($x); open my $h,'>:raw',$p or die; print $h $x }
my $out='0-INBOX/toc-tree-བཞི་བརྒྱ་པ།_ཟླ་བ་གྲགས་པ.md'; my $p=$out; utf8::encode($p); die "exists\n" if -e $p;
wr($p,"## དཀར་ཆག\n\n".join("\n",@md)."\n"); wr('0-INBOX/temp/TOC-zla-ba/tree-with-anchors.md',join("\n",@an)."\n");
print join("\n",@an),"\n";
