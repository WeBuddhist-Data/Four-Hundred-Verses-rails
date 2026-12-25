use utf8; use strict; use warnings; binmode STDOUT,':utf8';
sub rd { open my $h,'<:raw',$_[0] or die "$_[0]"; local $/; my $t=<$h>; utf8::decode($t); $t=~s/\r//g; $t }
sub node { my($t,$u,$n,@k)=@_; {t=>$t,u=>$u,n=>$n,k=>[@k]} }
my @top;
for my $i (1..4) { my @st; for my $ln (split /\n/,rd("out_$i.txt")) { next if $ln=~/^\s*#/ || $ln!~/\S/; my($ind)=$ln=~/^( *)/; my $d=length($ind)/2; die "indent $i: $ln" if $d!=int $d || $d>@st; my($t,$u,$n)=split /\t/,$ln; $t=~s/^ +//; $t=~s/\x{00A0}/ /g; my($un)=($u//'')=~/\@(\d+)/; die "bad $i: $ln" unless defined $un; my($k)=($n//'')=~/n=(\d+)/; my $x=node($t,$un,$k); $x->{listed}=1 if $u=~/listed/; if($d==0){ push @top,$x } else { push @{$st[$d-1]{k}},$x } splice @st,$d; $st[$d]=$x } }
die "level0 ".scalar @top unless @top==18;
my %at; $at{$_->{u}}=$_ for @top;
for (19,142,367,579,771,986,1239,1489,1700,1902,2162,2440,2761,3046,3366,3644,3939,3955) { die "missing \@$_" unless $at{$_} }
# chapter 9: the text's own node is the fourfold item with its two parts
my $c9=$at{1902}; $c9->{t}='རྟག་པའི་དངོས་པོ་དགག'; $c9->{u}=1915;
my ($spyir,$khyad)=@{$c9->{k}}; die "ch9 shape" unless @{$khyad->{k}}==5;
my @six=@{$khyad->{k}}; die "six1 $six[0]{t}" unless $six[0]{t} eq 'བདག་དགག';
# chapter 10 opens under item 1 of the six, chapter 11 is item 6
$six[0]{k}=[@{$at{2162}{k}}]; $six[0]{n}=2;
my $six6=node('དུས་གསུམ་རྟག་པ་དགག་པ',2441,2,@{$at{2440}{k}});
push @{$khyad->{k}},$six6;
$at{2761}{t}='བལྟ་བར་བྱ་བ་དགག';
$at{3046}{t}='དབང་པོ་དང་དོན་དགག';
my @marked=(@at{142,367,579,771,986,1239,1489,1700},$c9,$six[0],$six6,@at{2761,3046,3366,3644,3939});
my @dg=split //,'༠༡༢༣༤༥༦༧༨༩'; my $c=0; for (@marked) { $c++; (my $d=$c)=~s/(\d)/$dg[$1]/g; $_->{mark}=" ༼རབ་བྱེད་$d༽" }
my $tree=[ $at{19},
 node('ཡན་ལག་གི་དོན',135,2,
   node('ཀུན་རྫོབ་བདེན་པ་ལ་བརྟེན་ནས་སྨིན་བྱེད་ཀྱི་ལམ',138,2,
     node('འགལ་རྐྱེན་ཕྱིན་ཅི་ལོག་བཞི་བསལ་བ',141,4,@at{142,367,579,771}),
     node('མཐུན་རྐྱེན་བྱང་སེམས་ཀྱི་སྤྱོད་པ་སོགས་བསྟན་པ',985,4,@at{986,1239,1489,1700})),
   node('དོན་དམ་བདེན་པ་ལ་བརྟེན་ནས་གྲོལ་བྱེད་ཀྱི་ལམ་བཤད་པ',1903,3,
     node('སྟོང་ཉིད་གཏན་ལ་དབབ',1907,2,
       node('མཚན་གཞི་འདུས་བྱས་ཀྱི་རང་བཞིན་དགག',1910,4,$c9,@at{2761,3046,3366}),
       $at{3644}),
     $at{3939}, $at{3955})) ];
sub syl { join '་', $_[0]=~/[\x{0F40}-\x{0FBC}]+/g }
my @u=split /\n/,rd('units.tsv'); my %line; my $all=''; for(@u){ my($n,$l,$s)=split /\t/,$_,3; $line{$n}=$l; $all.=$s.' ' } my $body='་'.syl($all).'་';
sub found { my $s=syl($_[0]); $body=~/་\Q$s\E(?:འོ|འི|འང|འམ|ར|ས)?་/ }
my ($cnt,$prev,@noatt,@count,@order,%depth,@md,@an)=(0,0);
sub walk { my($x,$num,$d)=@_; $cnt++; $depth{$d}++; my $t=$x->{t};
  push @noatt,"$num $t" if !found($t);
  if(!$x->{listed}){ push @order,"$num \@$x->{u} after \@$prev" if $x->{u}<$prev; $prev=$x->{u} }
  my $k=@{$x->{k}}; push @count,"$num n=$x->{n} children=$k \@$x->{u}" if defined $x->{n} && $x->{n}!=$k;
  $t=~s/[་ ]+$//; my $sh = $t=~/[གཀཤ]$/ ? '' : $t=~/[།༎]$/ ? '' : $t=~/ང$/ ? '་།' : '།';
  push @md, ('   ' x $d)."* $num $t$sh".($x->{mark}//''); push @an, ('   ' x $d)."* $num $t$sh".($x->{mark}//'')."  — unit $x->{u}, line $line{$x->{u}}".($x->{listed}?' (listed only)':'');
  my $i=0; walk($_,"$num.".(++$i),$d+1) for @{$x->{k}} }
my $i=0; walk($_,++$i,0) for @$tree;
sub wr { my($p,$t)=@_; utf8::encode($p); utf8::encode($t); open my $h,'>:raw',$p or die "$p"; print $h $t; close $h }
my $out='../../toc-tree-བཞི་བརྒྱ་པ།_རེད་མདའ་བ.md'; my $probe=$out; utf8::encode($probe); die "output exists\n" if -e $probe && !$ENV{FORCE};
wr($out,"## དཀར་ཆག\n\n".join("\n",@md)."\n"); wr('tree-with-anchors.md',join("\n",@an)."\n");
print "nodes $cnt; by depth ",join(' ',map {($_+1).":$depth{$_}"} sort {$a<=>$b} keys %depth),"\n";
print "not verbatim (",scalar @noatt,"):\n",map({"  $_\n"} @noatt),"count mismatch (",scalar @count,"):\n",map({"  $_\n"} @count),"order (",scalar @order,"):\n",map({"  $_\n"} @order);
