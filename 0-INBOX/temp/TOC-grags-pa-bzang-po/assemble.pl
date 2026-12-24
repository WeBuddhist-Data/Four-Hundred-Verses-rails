use utf8; use strict; binmode STDOUT,':utf8';
sub rd { open my $h,'<:raw',$_[0] or die "$_[0]"; local $/; my $t=<$h>; utf8::decode($t); $t=~s/\r//g; $t }
sub node { my($t,$u,$n,@k)=@_; {t=>$t,u=>$u,n=>$n,k=>[@k]} }
my @top;   # level-0 nodes of all chunks, in order
for my $i (1..6) { my @st; for my $ln (split /\n/,rd("out_$i.txt")) { next if $ln=~/^\s*#/ || $ln!~/\S/; my($ind)=$ln=~/^( *)/; my $d=length($ind)/2; die "indent $i: $ln" if $d!=int $d || $d>@st; my($t,$u,$n)=split /\t/,$ln; $t=~s/^ +//; $t=~s/\x{00A0}/ /g; my($un)=$u=~/\@(\d+)/; die "bad $i: $ln" unless defined $un; my($k)=($n//'')=~/n=(\d+)/; my $x=node($t,$un,$k); $x->{listed}=1 if $u=~/listed/; if($d==0){ push @top,$x } else { push @{$st[$d-1]{k}},$x } splice @st,$d; $st[$d]=$x } }
my %at; $at{$_->{u}}=$_ for @top; die "level0 ".scalar @top unless @top==1+16+1;
my @want=(34,135,447,761,1014,1304,1599,1905,2140,2469,2966,3302,3627,3977,4427,4777,5125,5518); die "missing level0 @$_" for grep {!$at{$_}} @want;
my %title=(135=>'རྟག་པར་ཕྱིན་ཅི་ལོག་སྤོང་བའི་ཐབས་བསྟན་པ',447=>'བདེ་བར་ཕྱིན་ཅི་ལོག་སྤོང་བའི་ཐབས',761=>'གཙང་བར་ཕྱིན་ཅི་ལོག་སྤོང་བའི་ཐབས'); $at{$_}{t}=$title{$_} for keys %title;
my @dg=split //,'༠༡༢༣༤༥༦༧༨༩'; my $c=0; for (@want[1..16]) { $c++; (my $d=$c)=~s/(\d)/$dg[$1]/g; $at{$_}{mark}=" ༼རབ་བྱེད་$d༽" }
my ($spyi,@ch)=map {$at{$_}} @want[0..16]; my $end=$at{5518}; $end->{t}='མཇུག་མཐར་ཕྱིན་པའི་བྱ་བ';
my $tree=[ $spyi,
 node('གཞུང་གི་དོན་བཤད་པ',124,4,
   node('སྲིད་པ་ལ་སྐྱོ་བ་བསྐྱེད་པའི་ཕྱིར། མི་རྟག་སོགས་བཞི་བསྟན་པ',125,4,@ch[0..3]),
   node('བྱང་སེམས་ཀྱི་སྤྱོད་པ་སྤང་བྱ་དང་བཅས་པ',1304,2,$ch[4],node('སྤྱོད་པའི་མི་མཐུན་ཕྱོགས',1596,2,@ch[5,6])),
   $ch[7],
   node('གཉེན་པོ་དེ་ཁོ་ན་ཉིད་ཀྱི་བདུད་རྩི་བསྟན་པ',2464,2, node('རབ་བྱེད་ཀྱི་འབྲེལ',2467,0), node('རབ་བྱེད་སོ་སོའི་དོན་བཤད་པ',2468,8,@ch[8..15]))),
 $end ];
# checks
my @drop; sub prune { my($x)=@_; if(defined $x->{n} && $x->{n}==0 && @{$x->{k}} && $x->{u}<1596){ push @drop,map {"\@$_->{u}\t$_->{t}"} @{$x->{k}}; $x->{k}=[] } prune($_) for @{$x->{k}} } prune($_) for @$tree;
sub syl { join '་', $_[0]=~/[\x{0F40}-\x{0FBC}]+/g }
my @u=split /\n/,rd('units.tsv'); my %line; my $all=''; for(@u){ my($n,$l,$s)=split /\t/,$_,3; $line{$n}=$l; $all.=$s } my $body='་'.syl($all).'་';
my ($cnt,$prev,@noatt,@count,@order,%depth)=(0,0);
my (@md,@an);
sub walk { my($x,$num,$d)=@_; $cnt++; $depth{$d}++; my $t=$x->{t}; $t=~s/\[title lost\]/[མ་དཔེ་ཆད་པས་མཚན་མི་གསལ]/;
  push @noatt,"$num $t" if $t!~/^\[/ && index($body,'་'.syl($t).'་')<0;
  if(!$x->{listed}){ push @order,"$num \@$x->{u} after \@$prev" if $x->{u}<$prev; $prev=$x->{u} }
  my $k=@{$x->{k}}; push @count,"$num n=$x->{n} children=$k \@$x->{u}" if defined $x->{n} && $x->{n}!=$k;
  push @md, ('   ' x $d)."* $num $t".($x->{mark}//''); push @an, ('   ' x $d)."* $num $t".($x->{mark}//'')."  — unit $x->{u}, line $line{$x->{u}}".($x->{listed}?' (listed only)':'');
  my $i=0; walk($_,"$num.".(++$i),$d+1) for @{$x->{k}} }
my $i=0; walk($_,++$i,0) for @$tree;
if(1){ my $d=join("\n",@drop)."\n"; utf8::encode($d); open my $h,">:raw","unannounced-headings.txt"; print $h "# headings opened without an announced division (left out of the tree)\n",$d; for my $n (1..6){ for(split /\n/,rd("out_$n.txt")){ if(/unenumerated|unannounced|not (a )?nodes?/){ my $z="# out_$n: $_\n"; utf8::encode($z); print $h $z } } } }
sub wr { my($p,$t)=@_; utf8::encode($t); open my $h,'>:raw',$p or die; print $h $t; close $h }
wr('tree.md',"## དཀར་ཆག\n\n".join("\n",@md)."\n"); wr('tree-with-anchors.md',"## དཀར་ཆག (anchors: unit / line of the commentary body)\n\n".join("\n",@an)."\n");
print "nodes $cnt; by depth ",join(' ',map {($_+1).":$depth{$_}"} sort {$a<=>$b} keys %depth),"\n";
print "not verbatim (",scalar @noatt,"):\n",map({"  $_\n"} @noatt),"count mismatch (",scalar @count,"):\n",map({"  $_\n"} @count),"order (",scalar @order,"):\n",map({"  $_\n"} @order);
