use utf8; use strict; use warnings; binmode STDOUT,':utf8';
sub rd { open my $h,'<:raw',$_[0] or die "$_[0]"; local $/; my $t=<$h>; utf8::decode($t); $t=~s/\r//g; $t }
sub node { my($t,$u,$n,@k)=@_; {t=>$t,u=>$u,n=>$n,k=>[@k]} }
my @top;
for my $i (1..4) { my @st; for my $ln (split /\n/,rd("out_$i.txt")) { next if $ln=~/^\s*#/ || $ln!~/\S/; my($ind)=$ln=~/^( *)/; my $d=length($ind)/2; die "indent $i: $ln" if $d!=int $d || $d>@st; my($t,$u,$n)=split /\t/,$ln; $t=~s/^ +//; $t=~s/\x{00A0}/ /g; my($un)=($u//'')=~/\@(\d+)/; die "bad $i: $ln" unless defined $un; my($k)=($n//'')=~/n=(\d+)/; my $x=node($t,$un,$k); $x->{listed}=1 if $u=~/listed/; if($d==0){ push @top,$x } else { push @{$st[$d-1]{k}},$x } splice @st,$d; $st[$d]=$x } }
my %at; $at{$_->{u}}=$_ for @top; die "level0 ".scalar @top unless @top==20;
my @ch=(172,403,634,825,1035,1277,1534,1752,2041,2293,2523,2748,2998,3274,3518,3744);
for (26,46,54,3983,@ch) { die "missing level0 \@$_" unless $at{$_} }
# chapters 5-8: wording of the enumeration (@1036) instead of the chapter headings
my %title=(1035=>'དངོས་ཀྱི་དོན',1277=>'སྤྱོད་པའི་གེགས་ཉོན་མོངས་སྤང་བའི་ཐབས་བཤད་པ',1534=>'ཉོན་མོངས་ཀྱི་དམིགས་པ་འདོད་པའི་ལོངས་སྤྱོད་ལ་ཞེན་པ་སྤང་བ',1752=>'ལམ་རྒྱུད་ལ་སྐྱེ་བའི་སྣོད་རུང་དུ་བསྒྲུབ་པ་སློབ་མའི་རྒྱུད་ཡོངས་སུ་སྦྱོང་བའི་ཐབས་བསྟན་པ');
$at{$_}{t}=$title{$_} for keys %title; { my %op=(1035=>1040,1277=>1278,1534=>1535,1752=>1753); $at{$_}{u}=$op{$_} for keys %op }
my @dg=split //,'༠༡༢༣༤༥༦༧༨༩'; my $c=0; for (@ch) { $c++; (my $d=$c)=~s/(\d)/$dg[$1]/g; $at{$_}{mark}=" ༼རབ་བྱེད་$d༽" }
my @C=map {$at{$_}} @ch;
my $tree=[ $at{26}, $at{46},
 node('གཞུང་གི་དོན',51,2, $at{54},
   node('སོ་སོའི་དོན',163,2,
     node('ཀུན་རྫོབ་བདེན་པ་ལ་བརྟེན་པའི་ལམ་གྱི་རིམ་པ་བཤད་པ',166,2,
       node('ཕྱིན་ཅི་ལོག་བཞི་སྤངས་པར་བསྟན་པའི་སྒོ་ནས་སྐྱེས་བུ་འབྲིང་གི་བསམ་པ་སྦྱངས་ཏེ་སྨོན་སེམས་སྐྱེད་ཚུལ་བསྟན་པ',168,4,@C[0..3]),
       node('འཇུག་སེམས་བསྐྱེད་ནས་སྤྱོད་པ་ལ་སློབ་ཚུལ་བཤད་པ',1036,4,@C[4..7])),
     node('དོན་དམ་པའི་བདེན་པ་ལ་བརྟེན་པའི་ལམ་གྱི་རིམ་པ་བཤད་པ',2035,2,
       node('དོན་དམ་པའི་བདེན་པ་རྒྱས་པར་བཤད་པ',2038,3,
         $C[8], node('དངོས་པོ་བདེན་གྲུབ་སོ་སོར་དགག་པ',2289,5,@C[9..13]), $C[14]),
       $C[15]))),
 $at{3983} ];
sub syl { join '་', $_[0]=~/[\x{0F40}-\x{0FBC}]+/g }
my @u=split /\n/,rd('units.tsv'); my %line; my $all=''; for(@u){ my($n,$l,$s)=split /\t/,$_,3; $line{$n}=$l; $all.=$s } my $body='་'.syl($all).'་';
sub found { my $s=syl($_[0]); $body=~/་\Q$s\E(?:འོ|འི|འང|འམ|ར|ས)?་/ }
my ($cnt,$prev,@noatt,@count,@order,%depth,@md,@an)=(0,0);
sub walk { my($x,$num,$d)=@_; $cnt++; $depth{$d}++; my $t=$x->{t}; $t=~s/\[no title[^\]]*\]/[གཞུང་ནང་མཚན་མི་འདུག]/;
  push @noatt,"$num $t" if $t!~/^\[/ && !found($t);
  if(!$x->{listed}){ push @order,"$num \@$x->{u} after \@$prev" if $x->{u}<$prev; $prev=$x->{u} }
  my $k=@{$x->{k}}; push @count,"$num n=$x->{n} children=$k \@$x->{u}" if defined $x->{n} && $x->{n}!=$k;
  $t=~s/[་ ]+$//; my $sh = $t=~/[གཀཤ]$/ ? '' : $t=~/[།༎]$/ ? '' : $t=~/ང$/ ? '་།' : '།';
  push @md, ('   ' x $d)."* $num $t$sh".($x->{mark}//''); push @an, ('   ' x $d)."* $num $t$sh".($x->{mark}//'')."  — unit $x->{u}, line $line{$x->{u}}".($x->{listed}?' (listed only)':'');
  my $i=0; walk($_,"$num.".(++$i),$d+1) for @{$x->{k}} }
my $i=0; walk($_,++$i,0) for @$tree;
sub wr { my($p,$t)=@_; utf8::encode($p); utf8::encode($t); open my $h,'>:raw',$p or die "$p"; print $h $t; close $h }
my $out='../../toc-tree-བཞི་བརྒྱ་པ།_རྒྱལ་ཚབ་རྗེ.md'; my $probe=$out; utf8::encode($probe); die "output exists\n" if -e $probe && !$ENV{FORCE};
wr($out,"## དཀར་ཆག\n\n".join("\n",@md)."\n"); wr('tree-with-anchors.md',join("\n",@an)."\n");
print "nodes $cnt; by depth ",join(' ',map {($_+1).":$depth{$_}"} sort {$a<=>$b} keys %depth),"\n";
print "not verbatim (",scalar @noatt,"):\n",map({"  $_\n"} @noatt),"count mismatch (",scalar @count,"):\n",map({"  $_\n"} @count),"order (",scalar @order,"):\n",map({"  $_\n"} @order);
