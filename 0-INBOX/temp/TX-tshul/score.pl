require './0-INBOX/temp/TX-tshul/common.pl';
use strict; use warnings; use utf8;
our ($D,%blk,@ids);
my $dir='0-INBOX/བཞི་བརྒྱ་པ། ཚུལ་ཁྲིམས་རྒྱ་མཚོ།';
my $t=slurp("$dir/བཞི་བརྒྱ་པ། ཚུལ་ཁྲིམས་རྒྱ་མཚོ།-transcluded.md");
my $c=eval { slurp("$dir/རྩ་བ། བཞི་བརྒྱ་པ། ཚུལ་ཁྲིམས་རྒྱ་མཚོའི་ཚིགས་བཅད་ཕྱེད།.md") } // ""; my %cp;
for my $b (split /\n[ \t]*\n/,$c) { next unless $b=~/\^([\w-]+)\s*$/; my $id=$1; (my $x=$b)=~s/\^[\w-]+\s*$//; $cp{$id}=$x }
sub syl { grep { !/^(?:པ|བ|པའི|བའི|དང|ལ|ན|ནི|དེ|གྱི|ཀྱི|གི|ཡི|སུ|དུ|ར|ཏུ|ཡིན|པར|བར|མེད|ཡོད|མི|གང|འདི|གྱིས|ཀྱིས|གིས|ཕྱིར|ཡང|མ|ཞེ|སྟེ|ཏེ|རོ|སོ|ནོ|ལྟར|བཞིན)$/ } $_[0]=~/[\x{0F40}-\x{0FBC}]+/g }
my @parts=split /(!\[\[[^\]]*\]\]\n?(?:!\[\[[^\]]*\]\]\n?)*)/,$t; my @seg;
for (my $i=1;$i<@parts;$i+=2) { my @l=($parts[$i]=~/!\[\[([^\]#]*)#\^([\w-]+)\]\]/g); my @e; while(@l){ my ($f,$b)=splice @l,0,2; my $text= $f=~/ཚིགས་བཅད་ཕྱེད/ ? $cp{$b} : join(' ',@{$blk{$b}}); push @e,[$b,$text] } push @seg,[\@e,$parts[$i+1]//''] }
sub score { my ($v,$s)=@_; my %h=map {($_=>1)} syl(substr($s,0,700)); my %u=map {($_=>1)} syl($v); return 0 unless %u; (grep { $h{$_} } keys %u)/(keys %u) }
my @low; my $n=0; my $sum=0;
for my $i (0..$#seg) { for my $e (@{$seg[$i][0]}) { my ($id,$v)=@$e; next if $id=~/-a$|^0-/; my $s=score($v,$seg[$i][1]); $n++; $sum+=$s;
  my $prev=$i>0?score($v,$seg[$i-1][1]):0; my $next=$i<$#seg?score($v,$seg[$i+1][1]):0;
  push @low,[$s,$id,$prev,$next] if $s<0.4 || $prev>$s+0.25 || $next>$s+0.25 } }
printf "scored %d mean %.2f flagged %d\n",$n,$sum/$n,scalar @low;
printf "%s own=%.2f prev=%.2f next=%.2f\n",$_->[1],$_->[0],$_->[2],$_->[3] for @low;
