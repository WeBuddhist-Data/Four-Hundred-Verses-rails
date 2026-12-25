require './0-INBOX/temp/TX-zla/common.pl';
use strict; use warnings; use utf8; use JSON::PP;
our ($D,$A,$R,$ROOT,$SRC,@L,%blk,@ids,%G);
die "commentary changed since placement\n" unless $A eq slurp($SRC);
my $dir='0-INBOX/བཞི་བརྒྱ་པ། ཟླ་བ་གྲགས་པ།';
my $out="$dir/བཞི་བརྒྱ་པ། ཟླ་བ་གྲགས་པ།-transcluded.md";
my $copy="$dir/རྩ་བ། བཞི་བརྒྱ་པ། ཟླ་བ་གྲགས་པའི་ཚིགས་བཅད་ཕྱེད།.md";
my $notes="$dir/བཞི་བརྒྱ་པ། ཟླ་བ་གྲགས་པ།-transclusion-notes.md";
sub enc { my $p=shift; utf8::encode($p); $p }
sub spew { my ($f,$t)=@_; open my $h,'>:raw',enc($f) or die "write: $!"; utf8::encode($t); print $h $t; close $h }
unless (-d enc($dir)) { mkdir enc($dir) or die "mkdir: $!" }
my @U=map { @{ JSON::PP->new->decode(slurp("$D/units_g$_.json")) } } sort keys %G;
my %ix; $ix{$ids[$_]}=$_ for 0..$#ids;
my %cov; my @items;
for my $u (@U) { my $v=$u->{v}; die "unknown $v\n" unless $blk{$v}; my $n=@{$blk{$v}}; my ($f,$l)=(1,$n);
  if ($u->{lines}) { ($f,$l)=$u->{lines}=~/^(\d+)(?:-(\d+))?$/; $l//=$f } $cov{$v}{$_}++ for $f..$l;
  my ($ln,$col)=pos_of($u); push @items,{line=>$ln,col=>$col,v=>$v,f=>$f,l=>$l,u=>$u} }
for my $v (@ids) { for (1..@{$blk{$v}}) { die "coverage $v line $_ = ".($cov{$v}{$_}//0)."\n" unless ($cov{$v}{$_}//0)==1 } }
@items=sort { $a->{line}<=>$b->{line} || $a->{col}<=>$b->{col} || $ix{$a->{v}}<=>$ix{$b->{v}} || $a->{f}<=>$b->{f} } @items;
# join adjacent pieces of one stanza that landed on the same spot
my @m; for my $it (@items) { my $p=@m?$m[-1]:undef;
  if ($p && $p->{v} eq $it->{v} && $p->{line}==$it->{line} && $p->{col}==$it->{col} && $it->{f}==$p->{l}+1) { $p->{l}=$it->{l} } else { push @m,{%$it} } }
my %pieces; push @{$pieces{$_->{v}}},$_ for grep { !($_->{f}==1 && $_->{l}==@{$blk{$_->{v}}}) } @m;
my @cb;
for my $v (@ids) { next unless $pieces{$v}; my @letters=('a'..'z'); my $k=0;
  for my $p (sort { $a->{f}<=>$b->{f} } @{$pieces{$v}}) { my $id=$v.$letters[$k++]; $p->{id}=$id; my @ls=@{$blk{$v}}[$p->{f}-1..$p->{l}-1]; $ls[-1].=" ^$id"; push @cb,join("\n",@ls) } }
for my $it (@m) { my $v=$it->{v}; if ($pieces{$v}) { my ($p)=grep { $_->{f}==$it->{f} } @{$pieces{$v}}; $it->{link}="![[$copy#^$p->{id}]]" } else { $it->{link}="![[$ROOT#^$v]]" } }
my %ins; push @{$ins{$_->{line}}{$_->{col}}},$_->{link} for @m;
sub rs { my $s=shift; $s=~s/[ \t\xa0]+$//; $s }
my $nl=$A=~/\r\n/?"\r\n":"\n";
my @res;
for my $i (1..@L) { my $l=$L[$i-1];
  unless ($ins{$i}) { push @res,$l; next }
  my @cols=sort { $a<=>$b } keys %{$ins{$i}}; my @cuts=(@cols,length $l);
  push @res,rs(substr($l,0,$cols[0])) if substr($l,0,$cols[0])=~/\S/;
  for my $n (0..$#cols) { my $col=$cols[$n];
    push @res,'' if @res && $res[-1]=~/\S/;
    push @res,@{$ins{$i}{$col}},'',rs(substr($l,$col,$cuts[$n+1]-$col)) } }
my $t=join($nl,@res);
sub bare { my $s=shift; $s=~s/!\[\[[^\]]*\]\]//g; $s=~s/[\s\x{a0}]+//g; $s }
die "commentary text changed\n" unless bare($t) eq bare($A);
my %got; my %cm=map {($_->{id}=>$_)} grep { $_->{id} } @m;
while ($t=~/!\[\[([^\]#]*)#\^([\w-]+)\]\]/g) { my ($f,$b)=($1,$2);
  if ($f eq $ROOT) { die "no root block $b\n" unless $blk{$b}; $got{$b}+=@{$blk{$b}} } else { die "no copy block $b\n" unless $cm{$b}; $got{$cm{$b}{v}}+=$cm{$b}{l}-$cm{$b}{f}+1 } }
for (@ids) { die "embed coverage $_\n" unless ($got{$_}//0)==@{$blk{$_}} }
spew($copy,"---\nderived_from: $ROOT\nnote: only the stanzas that the commentary explains in separate places, split into pieces; every other stanza is transcluded from the source file itself\nstatus: draft\n---\n\n".join("\n\n",@cb)."\n") if @cb;
spew($out,$t);
my @noted=grep { $_->{note} || ($_->{how}//"") ne "quoted" } @U;
sub esc { my $s=shift//''; $s=~s/\|/\//g; $s=~s/\n/ /g; $s }
spew($notes,"# Transclusion notes — བཞི་བརྒྱ་པ། ཟླ་བ་གྲགས་པ།\n\nPlaced by reading the commentary against the root and the commentary's own wording (it has no sa bcad apart from chapters). Not checked by a human. Line numbers refer to the commentary in `1-SOURCES/Commentaries/` as of this build.\n\n| Root | Line | Kind | Note |\n|---|---|---|---|\n".join("\n",map { "| $_->{v}".($_->{lines}?" (lines $_->{lines})":"")." | $_->{line} | $_->{how} | ".esc($_->{note})." |" } @noted)."\n");
my %ep; $ep{$_}++ for map { scalar @{$ins{$_}{(sort keys %{$ins{$_}})[0]}} } keys %ins;
my $mid=grep { $_->{col}>0 } @m;
my $maxg=0; for my $i (keys %ins) { for (values %{$ins{$i}}) { $maxg=@$_ if @$_>$maxg } }
print "embeds ",scalar(@m)," split stanzas ",scalar(keys %pieces)," pieces ",scalar(@cb)," paragraph cuts $mid largest group $maxg noted ",scalar(@noted),"\n";
