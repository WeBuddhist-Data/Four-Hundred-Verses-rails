require './0-INBOX/temp/TX-zla/common.pl';
use strict; use warnings; use utf8; use JSON::PP;
our (@L,%blk,@ids);
my $D='0-INBOX/temp/SEG-zla';
sub syl { [ $_[0]=~/[\x{0F40}-\x{0FBC}]+/g ] }
sub lcs { my ($x,$y)=@_; my @p=(0)x(@$y+1); for my $a (@$x) { my $d=0; for my $j (1..@$y) { my $t=$p[$j]; $p[$j]=$a eq $y->[$j-1] ? $d+1 : ($p[$j]>$p[$j-1]?$p[$j]:$p[$j-1]); $d=$t } } $p[-1] }
my (@pada,%inv);
for my $v (@ids) { next if $v=~/a/ || $v=~/^0-/; my $k=0; for my $l (@{$blk{$v}}) { my $s=syl($l); push @pada,{v=>$v,k=>$k++,s=>$s,n=>scalar(@{$blk{$v}}),i=>scalar(@pada)}; my %u; $u{$_}++ for @$s; push @{$inv{$_}},$#pada for keys %u } }
my %memo;
sub matches { my $s=shift; my $key=join(' ',@$s); return $memo{$key} if $memo{$key}; my %c; my %u=map {($_=>1)} @$s; for (keys %u) { $c{$_}++ for @{$inv{$_}||[]} }
  my %m; for my $i (keys %c) { next if $c{$i}<3; my $p=$pada[$i]{s}; my $max=@$p>@$s?@$p:@$s; my $sim=lcs($s,$p)/$max; $m{$i}=$sim if $sim>=0.45 } $memo{$key}=\%m }
my @found;
for my $n (1..@L) { my $l=$L[$n-1]; next unless $l=~/\S/;
  my @seg; my $pos=0;
  while ($l=~/(?:[ \x{a0}]*[།༔])+[ \x{a0}]*|(?<=[གཀཤ])[ \x{a0}]+/g) { push @seg,[$pos,$+[0]]; $pos=$+[0] }
  push @seg,[$pos,length $l] if substr($l,$pos)=~/[\x{0F40}-\x{0FBC}]/;
  next if @seg<2;
  my @info;
  for my $g (@seg) { my $t=substr($l,$g->[0],$g->[1]-$g->[0]); my $s=syl($t); my $m={}; my $lead=0;
    if (@$s>=5 && @$s<=12) { $m=matches($s) }
    elsif (@$s>12) { # pada glued to lead-in words
      for my $w (7,9) { my $tail=[@$s[@$s-$w..$#$s]]; my $x=matches($tail); for (keys %$x) { next unless $x->{$_}>=0.7; $m->{$_}=$x->{$_}; $lead=$w } } }
    push @info,{t=>$t,s=>$g->[0],e=>$g->[1],m=>$m,lead=>$lead} }
  # longest runs of segments that follow consecutive root padas
  my $i=0;
  while ($i<@info) { my $best; 
    for my $p (keys %{$info[$i]{m}}) { my @run=([$i,$p,$info[$i]{m}{$p}]); my ($j,$q)=($i+1,$p+1);
      while ($j<@info && $q<@pada) { if (!$info[$j]{lead} && defined $info[$j]{m}{$q}) { push @run,[$j,$q,$info[$j]{m}{$q}]; $j++; $q++ }
        elsif (!$info[$j]{lead} && defined $info[$j]{m}{$q+1}) { push @run,[$j,$q+1,$info[$j]{m}{$q+1}]; $j++; $q+=2 }
        elsif ($j+1<@info && defined $info[$j+1]{m}{$q+1} && @{syl($info[$j]{t})}>=6 && @{syl($info[$j]{t})}<=10) { push @run,[$j,undef,0]; $j++; $q++ }
        else { last } }
      my $sc=0; $sc+=$_->[2] for @run; $best=[$sc,\@run] if !$best || $sc>$best->[0] }
    if ($best) { my @run=@{$best->[1]}; my $max=0; my $cnt=0; for (@run) { $max=$_->[2] if $_->[2]>$max; $cnt++ if defined $_->[1] }
      if ($cnt>=2 && $max>=0.65 && $best->[0]>=1.2) {
        my @r=map { my $x=$info[$_->[0]]; my $p=defined $_->[1]?$pada[$_->[1]]:undef; { t=>$x->{t}, s=>$x->{s}, e=>$x->{e}, lead=>$x->{lead}, id=>$p?"$p->{v}.".($p->{k}+1):"-", sim=>sprintf("%.2f",$_->[2]) } } @run;
        my $first=$run[0][0]; my $last=$run[-1][0];
        push @found,{line=>$n,segs=>\@r,before=>($first>0?substr($l,($info[$first]{s}>60?$info[$first]{s}-60:0),($info[$first]{s}>60?60:$info[$first]{s})):''),after=>substr($l,$info[$last]{e},60),first=>$first,last=>$last,total=>scalar(@info)};
        $i=$last+1; next } }
    $i++ } }
open my $o,'>:raw',"$D/found.json" or die; print $o JSON::PP->new->utf8->canonical->pretty->encode(\@found);
open my $r,'>:encoding(UTF-8)',"$D/review.txt" or die; my $k=0;
for my $f (@found) { print $r "## $k  line $f->{line}  segs $f->{first}-$f->{last} of $f->{total}\n  BEFORE: $f->{before}\n"; print $r "  | $_->{id} $_->{sim}".($_->{lead}?" LEAD$_->{lead}":"")."  $_->{t}\n" for @{$f->{segs}}; print $r "  AFTER: $f->{after}\n"; $k++ }
my %c; $c{scalar @{$_->{segs}}}++ for @found;
print "runs ",scalar(@found),"; by length: ",join(" ",map {"$_=$c{$_}"} sort {$a<=>$b} keys %c),"\n";
