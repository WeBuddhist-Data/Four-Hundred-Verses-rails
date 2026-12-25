use strict; use warnings; use utf8; use JSON::PP; binmode STDOUT,':utf8';
sub slurp { my $f=shift; utf8::encode($f) if utf8::is_utf8($f); open my $h,'<:raw',$f or die "$f: $!"; local $/; my $t=<$h>; utf8::decode($t); $t }
my $D='0-INBOX/temp/SEG-zla';
my $SRC='1-SOURCES/Commentaries/བཞི་བརྒྱ་པ། ཟླ་བ་གྲགས་པ།.md';
my $A=slurp("$D/before.md"); die "source changed\n" unless $A eq slurp($SRC);
my @L=split /\n/,$A,-1;
my $F=JSON::PP->new->utf8->decode(do { open my $h,'<:raw',"$D/found.json" or die; local $/; <$h> });
# reviewed by hand: paraphrases, or first quarter-verse fused to the lead-in without a shad
my %skip=map {($_=>1)} (0,22,27,74,79,126,155,156);
my %keep=(45=>[2,3], 138=>[1,2]);    # only these segments of the run are quoted cleanly
my %run; my $i=-1;
for my $f (@$F) { $i++; next if $skip{$i}; my @s=@{$f->{segs}}; @s=@s[@{$keep{$i}}] if $keep{$i};
  my ($v)=$s[-1]{id}=~/^([^.]+)/; push @{$run{$f->{line}}},{v=>$v,segs=>[map {[$_->{s},$_->{e}]} @s]} }
# one quotation in the commentary's own recension that the matcher cannot see
{ my $n=3991; my $l=$L[$n-1]; my $p=index($l,'ཆགས་མེད་པར་ཡང་འདོད་ཆགས་ནི'); die "11-14 p" if $p<0; my $q=index($l,'དེ་ལྟར་ཡིན་དང་འབྱུང་བར་འགྱུར',$p); die "11-14 q" if $q<0; my $e=index($l,'མ་འོངས་པ་མེད་ན',$q); die "11-14 e" if $e<0;
  push @{$run{$n}},{v=>'11-14',segs=>[[$p,$q],[$q,$e]]}; @{$run{$n}}=sort { $a->{segs}[0][0]<=>$b->{segs}[0][0] } @{$run{$n}} }
# lead-in lines glued to the first line of a quoted verse
my %gap=map {($_=>1)} (2835,2938,3273,3403,3708,3797,4160,4223,4365,4451,4753,5051,5176,5255,5371);
sub rs { my $s=shift; $s=~s/[ \t\x{a0}]+$//; $s }
sub ls { my $s=shift; $s=~s/^[ \t\x{a0}]+//; $s }
my @out; my ($nrun,$nline)=(0,0);
sub blank { push @out,'' if @out && $out[-1]=~/\S/ }
for my $n (1..@L) { my $l=$L[$n-1];
  blank() if $gap{$n};
  unless ($run{$n}) { push @out,$l; next }
  my $pos=0; my $prev; 
  for my $r (@{$run{$n}}) { my $s=$r->{segs}[0][0]; my $mid=rs(ls(substr($l,$pos,$s-$pos)));
    if ($mid=~/\S/) { blank() if $prev; push @out,$mid; blank() } elsif (!$prev || $prev ne $r->{v}) { blank() }
    for (@{$r->{segs}}) { push @out,rs(ls(substr($l,$_->[0],$_->[1]-$_->[0]))); $nline++ }
    $pos=$r->{segs}[-1][1]; $prev=$r->{v}; $nrun++ }
  my $rest=rs(ls(substr($l,$pos))); if ($rest=~/\S/) { push @out,'',$rest } elsif ($n<@L && $L[$n]=~/\S/) { push @out,'' } }
my $B=join("\n",@out);
sub bare { my $s=shift; $s=~s/[\s\x{a0}]+//g; $s }
die "text changed\n" unless bare($B) eq bare($A);
my $p=$SRC; utf8::encode($p); open my $h,'>:raw',$p or die; my $x=$B; utf8::encode($x); print $h $x; close $h;
print "quotations set apart $nrun, verse lines $nline, blank lines added before lead-in verses ",scalar(keys %gap),", file lines ",scalar(@L)," -> ",scalar(@out),"\n";
