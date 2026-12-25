use utf8; use strict; use open ':std', ':encoding(UTF-8)';
open my $U,'<:encoding(UTF-8)','units.tsv' or die; my %u; while(<$U>){ s/[\r\n]+$//; my($n,$l,$s)=split/\t/,$_,3; $u{$n}=$s }
open my $A,'<:encoding(UTF-8)','tree-with-anchors.md' or die; my(@n,%k,%t,%at); while(<$A>){ next unless /\* (\S+) (.*?)  — unit (\d+)/; push @n,$1; $t{$1}=$2; $at{$1}=$3; my $p=$1; $k{$p}++ if $p=~s/\.\d+$// }
my %num=(གཉིས=>2,གསུམ=>3,བཞི=>4,ལྔ=>5,དྲུག=>6,བདུན=>7,བརྒྱད=>8,དགུ=>9,བཅུ=>10);
my @ord=('དང་པོ','གཉིས་པ','གསུམ་པ','བཞི་པ','ལྔ་པ','དྲུག་པ','བདུན་པ','བརྒྱད་པ','དགུ་པ','བཅུ་པ');
print "== announced count differs or not found\n";
for my $p (@n){ next unless $k{$p}; my $found=''; for my $i ($at{$p}..$at{$p}+2){ if($u{$i}=~/(?:ལ་|དེ་ལ་|་ལ་ཡང་)(གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ)(?![\x{0F40}-\x{0FBC}])/ || $u{$i}=~/དང་(གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ)(?![\x{0F40}-\x{0FBC}])/){ $found=$num{$1}; last } } print "$p \@$at{$p} children=$k{$p} announced=$found | ",substr($u{$at{$p}},0,90),"\n" if $found ne $k{$p} }
print "== opening ordinal differs or absent\n";
for my $c (@n){ my($i)=$c=~/(\d+)$/; next unless $c=~/\./; my $s=($u{$at{$c}-1}//'').' '.$u{$at{$c}}; my $o=$ord[$i-1] // '?'; next if $u{$at{$c}}=~/(?:^|་)$o/; my @o=$u{$at{$c}}=~/(?:^)($ord[0]|$ord[1]|$ord[2]|$ord[3]|$ord[4]|$ord[5]|$ord[6]|$ord[7]|$ord[8]|$ord[9])/; print "$c \@$at{$c} want $o | ",substr(($u{$at{$c}-1}//''),-50),' || ',substr($u{$at{$c}},0,70),"\n" }
