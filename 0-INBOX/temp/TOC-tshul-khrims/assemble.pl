use utf8; use strict; use warnings; binmode STDOUT,':utf8';
sub rd { open my $h,'<:raw',$_[0] or die "$_[0]"; local $/; my $t=<$h>; utf8::decode($t); $t=~s/\r//g; $t }
sub node { my($t,$u,$n,@k)=@_; {t=>$t,u=>$u,n=>$n,k=>[@k]} }
my @top;
for my $i (1..8) { my @st; for my $ln (split /\n/,rd("out_$i.txt")) { next if $ln=~/^\s*#/ || $ln!~/\S/; my($ind)=$ln=~/^( *)/; my $d=length($ind)/2; die "indent $i: $ln" if $d!=int $d || $d>@st; my($t,$u,$n)=split /\t/,$ln; $t=~s/^ +//; $t=~s/\x{00A0}/ /g; my($un)=($u//'')=~/\@(\d+)/; die "bad $i: $ln" unless defined $un; my($k)=($n//'')=~/n=(\d+)/; my $x=node($t,$un,$k); $x->{listed}=1 if $u=~/listed/; if($d==0){ push @top,$x } else { push @{$st[$d-1]{k}},$x } splice @st,$d; $st[$d]=$x } }
my %at; $at{$_->{u}}=$_ for @top;
my @chu=(274,822,1442,1823,2297,2804,3242,3636,4104,4665,5244,5850,6409,7007,7581,8099);
for (50,71,81,@chu,8695) { die "missing \@$_" unless $at{$_} }
die "level0 ".scalar @top unless @top==20;
$at{1442}{t}='འཁོར་བ་མི་གཙང་བའི་རང་བཞིན་དུ་བསམ་པའི་སྒོ་ནས་གཙང་བར་འཛིན་པ་ཕྱིན་ཅི་ལོག་སྤོངས་པའི་ཐབས་བཤད་པ';
$at{3636}{t}='ལམ་རྒྱུད་ལ་སྐྱེ་བའི་སྣོད་རུང་དུ་སྒྲུབ་པ་སློབ་མའི་རྒྱུད་ཡོངས་སུ་སྦྱོང་བའི་ཐབས་བསྟན་པ';
$at{5850}{t}='བལྟ་བྱ་བདེན་གྲུབ་དགག་པ';
$at{6409}{t}='དབང་པོ་དང་དོན་བདེན་གྲུབ་དགག་པ';
$at{7007}{t}='མཐར་འཛིན་དགག་པ';
$at{8099}{t}='རབ་ཏུ་བྱེད་པ་བརྩམ་པའི་དགོས་པ་དང་ཀླན་ཀ་ལྷག་མ་སྤང་བའི་སྒོ་ནས་དཔོན་སློབ་གཏན་ལ་དབབ་པ་བསྒོམ་པ་བསྟན་པ';
my @dg=split //,'༠༡༢༣༤༥༦༧༨༩'; my $c=0; for (@at{@chu}) { $c++; (my $d=$c)=~s/(\d)/$dg[$1]/g; $_->{mark}=" ༼རབ་བྱེད་$d༽" }
my $tree=[ $at{50}, $at{71},
 node('གཞུང་གི་དོན',79,2,
   $at{81},
   node('ལེའུ་སོ་སོའི་དོན',262,2,
     node('ཀུན་རྫོབ་ཀྱི་བདེན་པ་ལ་བརྟེན་པའི་ལམ་གྱི་རིམ་པ་བཤད་པ',265,2,
       node('ཕྱིན་ཅི་ལོག་བཞི་སྤང་བར་བསྟན་པའི་སྒོ་ནས་སྐྱེས་བུ་འབྲིང་གི་བསམ་པ་སྦྱངས་ཏེ་སྨོན་སེམས་སྐྱེད་ཚུལ་བསྟན་པ',269,4,@at{274,822,1442,1823}),
       node('འཇུག་སེམས་བསྐྱེད་ནས་སྤྱོད་པ་ལ་སློབ་ཚུལ་བཤད་པ',2277,4,@at{2297,2804,3242,3636})),
     node('དོན་དམ་པའི་བདེན་པ་ལ་བརྟེན་པའི་ལམ་གྱིས་རིམ་པ་བཤད་པ',4097,2,
       node('དོན་དམ་པའི་བདེན་པ་རྒྱས་པར་བཤད་པ',4100,3,
         $at{4104},
         node('དངོས་པོ་བདེན་གྲུབ་སོ་སོར་དགག་པ',4659,5,@at{4665,5244,5850,6409,7007}),
         $at{7581}),
       $at{8099}))),
 $at{8695} ];
sub syl { join '་', $_[0]=~/[\x{0F40}-\x{0FBC}]+/g }
my @u=split /\n/,rd('units.tsv'); my %line; my $all=''; for(@u){ my($n,$l,$s)=split /\t/,$_,3; $line{$n}=$l; $all.=$s.' ' } my $body='་'.syl($all).'་';
sub found { my $s=syl($_[0]); $body=~/་\Q$s\E(?:འོ|འི|འང|འམ|ར|ས)?་/ }
my ($cnt,$prev,@noatt,@count,@order,%depth,@md,@an)=(0,0);
sub walk { my($x,$num,$d)=@_; $x->{t}="[གཞུང་ནང་མཚན་མི་འདུག]" if $x->{t} eq "གསུམ་པ"; $cnt++; $depth{$d}++; my $t=$x->{t};
  push @noatt,"$num $t" if !found($t);
  if(!$x->{listed}){ push @order,"$num \@$x->{u} after \@$prev" if $x->{u}<$prev; $prev=$x->{u} }
  my $k=@{$x->{k}}; push @count,"$num n=$x->{n} children=$k \@$x->{u}" if defined $x->{n} && $x->{n}!=$k;
  $t=~s/[་ ]+$//; my $sh = $t=~/[གཀཤ]$/ ? '' : $t=~/[།༎]$/ ? '' : $t=~/ང$/ ? '་།' : '།';
  push @md, ('   ' x $d)."* $num $t$sh".($x->{mark}//''); push @an, ('   ' x $d)."* $num $t$sh".($x->{mark}//'')."  — unit $x->{u}, line $line{$x->{u}}".($x->{listed}?' (listed only)':'');
  my $i=0; walk($_,"$num.".(++$i),$d+1) for @{$x->{k}} }
my $i=0; walk($_,++$i,0) for @$tree;
sub wr { my($p,$t)=@_; utf8::encode($p); utf8::encode($t); open my $h,'>:raw',$p or die "$p"; print $h $t; close $h }
my $out='../../toc-tree-བཞི་བརྒྱ་པ།_ཚུལ་ཁྲིམས་རྒྱ་མཚོ.md'; my $probe=$out; utf8::encode($probe); die "output exists\n" if -e $probe && !$ENV{FORCE};
wr($out,"## དཀར་ཆག\n\n".join("\n",@md)."\n"); wr('tree-with-anchors.md',join("\n",@an)."\n");
print "nodes $cnt; by depth ",join(' ',map {($_+1).":$depth{$_}"} sort {$a<=>$b} keys %depth),"\n";
print "not verbatim (",scalar @noatt,"):\n",map({"  $_\n"} @noatt),"count mismatch (",scalar @count,"):\n",map({"  $_\n"} @count),"order (",scalar @order,"):\n",map({"  $_\n"} @order);
