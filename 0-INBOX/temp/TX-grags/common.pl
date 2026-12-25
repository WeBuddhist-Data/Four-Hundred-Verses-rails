use strict; use warnings; use utf8; use open qw(:std :utf8);
our $D='0-INBOX/temp/TX-grags';
sub slurp { my ($f)=@_; utf8::encode($f) if utf8::is_utf8($f); open my $h,'<:raw',$f or die "open $f: $!"; local $/; my $t=<$h>; close $h; utf8::decode($t); $t=~s/^\x{feff}//; $t }
our $ROOT='1-SOURCES/Text/བཞི་བརྒྱ་པ། རྩ་བ།.md';
our $SRC='1-SOURCES/Commentaries/བཞི་བརྒྱ་པ། གྲགས་པ་བཟང་པོ།.md';
our $A=slurp("$D/source-snapshot.md"); our @L=split(/\r?\n/,$A,-1); our $R=slurp($ROOT);
our (%blk,@ids);
for my $b (split(/\r?\n[ \t]*\r?\n/,$R)) {
  my @ls=grep { /\S/ && !/^\s*#/ } split(/\r?\n/,$b); next unless @ls && $ls[-1]=~/\^([0-9a]+-[0-9a]+)\s*$/; my $id=$1;
  s/\s*\^[\w-]+\s*$//, s/\s+$//, s/^\s+// for @ls; $blk{$id}=[@ls]; push @ids,$id }
our %G=( 1=>[14,184,1,2], 2=>[185,319,3,4], 3=>[320,474,5,6,7], 4=>[475,651,8,9], 5=>[652,759,10,11], 6=>[760,977,12,13], 7=>[978,1132,14,15], 8=>[1133,scalar(@L),16] );
sub want { my $g=shift; my (undef,undef,@c)=@{$G{$g}}; my %c=map {($_=>1)} @c; my @w=grep { /^(\d+)-/ && $c{$1} } @ids; unshift @w,'0-1' if $g==1; push @w,'a-1' if $g==8; @w }
# position of a unit: (line, column); dies with a message on a bad one
sub pos_of { my $u=shift; my $n=$u->{line}; die "no line\n" unless $n && $n<=@L; (my $l=$L[$n-1])=~s/\xa0/ /g; die "line $n is blank\n" unless $l=~/\S/; my $col=0;
  if (defined $u->{phrase} && length $u->{phrase}) { (my $p=$u->{phrase})=~s/\xa0/ /g; my @at; my $i=-1; push @at,$i while ($i=index($l,$p,$i+1))>=0;
    die "phrase not found on line $n: $p\n" unless @at;
    die "phrase occurs ".@at." times on line $n (make it longer, or give occ): $p\n" if @at>1 && !$u->{occ};
    $col=$at[($u->{occ}||1)-1];
    die "cut not after a shad, line $n: $p\n" if substr($l,0,$col)=~/\S/ && substr($l,0,$col)!~/[།༔]\s*$/; }
  ($n,$col) }
1;
