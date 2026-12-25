use utf8; use strict; use open ':std', ':encoding(UTF-8)';
sub syl { join '་', $_[0]=~/[\x{0F40}-\x{0FBC}]+/g }
open my $U,'<:encoding(UTF-8)','units.tsv' or die; my %u; while(<$U>){ s/[\r\n]+$//; my($n,$l,$s)=split/\t/,$_,3; $u{$n}=$s }
open my $A,'<:encoding(UTF-8)','tree-with-anchors.md' or die; my @nodes; while(<$A>){ next unless /\* (\S+) (.*?)(?: ༼[^༽]*༽)?  — unit (\d+)/; push @nodes,[$1,$2,$3] }
my @bad; for(@nodes){ my($num,$t,$at)=@$_; next if $t=~/^\[/; my $pre="་".syl(join " ",map {$u{$_}//""} 1..$at+4)."་"; my $w=syl(join " ",map {$u{$_}//""} $at..$at+1); my $n="་".syl($t)."་"; my $why=""; { my $q=syl($t); $why.="title-only-later " unless $pre=~/་\Q$q\E(?:འོ|འི|འང|འམ|ར|ས)?(?=་)/ } $why.="no-opening-marker" unless $w=~/(དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ|ལྔ་པ|དྲུག་པ|བདུན་པ|བརྒྱད་པ|དགུ་པ|བཅུ་པ)/ || index("་$w་",$n)>=0 || $w=~/་(ནི|ལ)(་|$)/; push @bad,"$num \@$at $why $t | ".substr($u{$at},0,60) if $why }
print "anchor problems (",scalar @bad,"):\n",map({"  $_\n"} @bad);
my %have; $have{$_->[2]}=1 for @nodes;
my @miss; for my $n (sort {$a<=>$b} keys %u){ my $s=syl($u{$n}); next unless $s=~/(?:^|་)(?:དང|རྣམ་པ)?་?(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ)(?:་(?:ཀྱི|ལས|ཀྱིས|སུ་ལས))$/ || $s=~/དང་(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ)$/; push @miss,$n unless grep {$have{$_}} $n-1..$n+4 }
print "announcement-like units with no node nearby (",scalar @miss,"):\n"; print "  $_: ",substr(($u{$_-1}//'').' | '.$u{$_}.' | '.($u{$_+1}//''),0,230),"\n" for @miss;
