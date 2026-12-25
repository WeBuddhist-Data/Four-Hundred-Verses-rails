require './0-INBOX/temp/TX-redmda/common.pl';
use strict; use warnings; use utf8; use JSON::PP;
our ($D,@L,%blk,%G);
my $g=shift or die "usage: check.pl <group>\n";
my ($a,$b)=@{$G{$g}};
my $U=JSON::PP->new->decode(slurp("$D/units_g$g.json"));
my @w=want($g); my %ix; $ix{$w[$_]}=$_ for 0..$#w;
my ($bad,%cov,@last); sub err { $bad++; print "ERR @_\n" }
@last=(0,-1,-1,0);
for my $u (@$U) { my $v=$u->{v}//''; unless (defined $ix{$v}) { err("unknown block '$v'"); next }
  my $n=@{$blk{$v}}; my ($f,$l)=(1,$n); if ($u->{lines}) { ($f,$l)=$u->{lines}=~/^(\d+)(?:-(\d+))?$/; $l//=$f; unless ($f && $l<=$n && $f<=$l) { err("$v bad lines $u->{lines} (block has $n)"); next } }
  err("$v line $_ placed twice") for grep { $cov{$v}{$_}++ } $f..$l;
  my ($ln,$col)=eval { pos_of($u) }; if ($@) { err("$v $@"); next }
  err("$v line $ln outside your range $a-$b") if $ln<$a || $ln>$b;
  next if $u->{ooo};
  my @cur=($ln,$col,$ix{$v},$f);
  err("$v goes back in the commentary (line $ln) - set ooo if intended") if $ln<$last[0] || ($ln==$last[0] && $col<$last[1]);
  err("$v at line $ln is out of root order - set ooo if intended") if $ix{$v}<$last[2] || ($ix{$v}==$last[2] && $f<$last[3]);
  @last=@cur }
for my $v (@w) { my $n=@{$blk{$v}}; my @m=grep { !$cov{$v}{$_} } 1..$n; err("$v missing".($cov{$v}?" lines @m":"")) if @m }
print "units ",scalar(@$U)," errors ",($bad//0),"\n";
