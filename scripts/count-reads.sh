#!/usr/bin/env bash
# 세션 기록에서 workflow 플러그인 파일을 읽은 횟수를 센다. 무엇을 덜어낼지 정할 때 쓴다(019).
#   bash scripts/count-reads.sh <프로젝트 경로> <시작일 YYYY-MM-DD> [<끝일 YYYY-MM-DD>]
# 기록: ${CLAUDE_CONFIG_DIR:-~/.claude}/projects 아래 *.jsonl 전부(하위 에이전트 기록 subagents/ 포함).
# 기록의 cwd 가 프로젝트 경로이거나 그 아래(워크트리 .claude/worktrees/ 포함)이고, 시각의 지역 날짜가 기간 안인 것만.
# 읽기로 세는 것:
#   - Read 도구의 file_path
#   - Bash 명령 안의 cat·head·tail·sed·awk·nl·less·more 인자 가운데 확장자가 있는 파일 이름. 같은 명령 안의
#     이름=값, export 이름=값, for 이름 in … 을 풀어 $이름·${이름} 을 바꾸고, {a,b} 를 펼치고, cd 뒤 상대 경로를
#     그 폴더에 붙인다. 히어독 본문과 리다이렉트 대상은 인자가 아니다.
#   - 스킬 불러오기(Skill 도구, 사용자가 친 /start): "Base directory for this skill: <폴더>" 기록 → <폴더>/SKILL.md
# 세지 않는 것: 다른 명령(bash·ls·wc·grep·echo 등)의 인자, 에이전트 지시문의 경로, glob, $(…) 안,
#   앞 호출에서 정한 변수와 폴더, 에이전트 정의(agents/*.md), 저장소의 plugins/workflow/ 원본.
# 플러그인 파일은 경로의 . 과 .. 을 접은 뒤 /plugins/cache/<마켓>/workflow/<판>/skills/… 꼴이다. 판이 달라도 같은 파일이다.
# 도구 호출 id(스킬 불러오기는 기록 uuid)로 한 번만 센다. 한 호출이 같은 파일을 여러 번 읽어도 1번이다.
# 출력: 탭으로 나눈 "횟수 파일 브랜치들" 표, 많은 순. 저장소 plugins/workflow/skills/ 아래 .md 가운데
#   안 읽힌 것은 "0 <파일> -" 줄로 붙인다(COUNT_READS_SKILLS_DIR 로 폴더를 바꾼다). 읽은 기록 파일 수는 표준 오류로.
# 잘못된 인자나 기록 폴더가 없으면 2로 끝난다.

usage() {
  echo "사용법: bash scripts/count-reads.sh <프로젝트 경로> <시작일 YYYY-MM-DD> [<끝일 YYYY-MM-DD>]" >&2
  exit 2
}
date_re='^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
[ $# = 2 ] || [ $# = 3 ] || usage
[[ $2 =~ $date_re ]] && { [ $# = 2 ] || [[ $3 =~ $date_re ]]; } || usage
projects=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects
[ -d "$projects" ] || { echo "세션 기록 폴더가 없다: $projects" >&2; exit 2; }
skills=${COUNT_READS_SKILLS_DIR:-$(cd "$(dirname "$0")/.." && pwd)/plugins/workflow/skills}

exec perl - "$1" "$2" "${3:-}" "$projects" "$skills" <<'PERL'
use strict;
use warnings;
use utf8;
use Encode qw(decode);
use JSON::PP;
use File::Find;
use POSIX qw(strftime);
use Time::Local qw(timegm timelocal);

binmode STDOUT, ':encoding(UTF-8)';
binmode STDERR, ':encoding(UTF-8)';
my ($project, $since, $until, $projects_dir, $skills_dir) = @ARGV;
$project = decode('UTF-8', $project); # 기록의 cwd 는 JSON 에서 푼 글자다
$project =~ s{/+\z}{};
$skills_dir =~ s{/+\z}{};
my ($sy, $sm, $sd) = split /-/, $since;
my $since_epoch = timelocal(0, 0, 0, $sd, $sm - 1, $sy);
my %reader = map { $_ => 1 } qw(cat head tail sed awk nl less more);
my $plugin_re = qr{/plugins/cache/[^/]+/workflow/[^/]+/(skills/.+)\z};

# 기간 시작 전에 마지막으로 고친 기록 파일에는 기간 안의 줄이 없다
my @files;
find(sub { push @files, $File::Find::name if /\.jsonl\z/ && -f $_ && (stat _)[9] >= $since_epoch }, $projects_dir);

my $json = JSON::PP->new->utf8;
my (%seen, %count, %branches);
for my $file (sort @files) {
  open my $fh, '<', $file or next;
  while (my $line = <$fh>) {
    next if index($line, '/plugins/cache/') < 0 || index($line, '{"type":"api-request') == 0; # 요청 원문은 크고 읽기가 아니다
    my $r = eval { $json->decode($line) };
    next unless ref $r eq 'HASH' && defined $r->{cwd} && defined $r->{timestamp};
    next unless $r->{cwd} eq $project || index($r->{cwd}, "$project/") == 0;
    my $day = local_day($r->{timestamp}) // next;
    next if $day lt $since || ($until ne '' && $day gt $until);
    my $branch = $r->{gitBranch} || '-';
    my $content = ref $r->{message} eq 'HASH' ? $r->{message}{content} : undef;
    $content = [{type => 'text', text => $content}] if defined $content && !ref $content;
    next unless ref $content eq 'ARRAY';
    my $type = $r->{type} // '';
    for my $block (grep { ref eq 'HASH' } @$content) {
      my $kind = $block->{type} // '';
      if ($type eq 'assistant' && $kind eq 'tool_use' && ref $block->{input} eq 'HASH') {
        my ($name, $in) = ($block->{name} // '', $block->{input});
        my @paths = $name eq 'Read' ? ($in->{file_path} // ()) : $name eq 'Bash' ? bash_reads($in->{command} // '') : next;
        add_reads('tool:' . ($block->{id} // next), $branch, @paths);
      } elsif ($type eq 'user' && $r->{isMeta} && $kind eq 'text'
               && ($block->{text} // '') =~ /\ABase directory for this skill: (\S+)/) {
        add_reads('skill:' . ($r->{uuid} // next), $branch, "$1/SKILL.md");
      }
    }
  }
}

my @rows = map { [$count{$_}, $_, join(', ', sort keys %{$branches{$_}})] } keys %count;
if (-d $skills_dir) {
  find({no_chdir => 1, wanted => sub {
    return unless /\.md\z/ && -f;
    my $rel = 'skills/' . decode('UTF-8', substr($File::Find::name, length($skills_dir) + 1));
    push @rows, [0, $rel, '-'] unless $count{$rel};
  }}, $skills_dir);
}
print "횟수\t파일\t브랜치\n";
print join("\t", @$_), "\n" for sort { $b->[0] <=> $a->[0] || $a->[1] cmp $b->[1] } @rows;
printf STDERR "기록 파일 %d개, 기간 %s ~ %s, 프로젝트 %s\n", scalar @files, $since, $until || '끝', $project;

sub local_day { # 기록 시각(UTC)의 지역 날짜
  my ($ts) = @_;
  $ts =~ /\A(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d):(\d\d)/ or return undef;
  return strftime('%Y-%m-%d', localtime timegm($6, $5, $4, $3, $2 - 1, $1));
}

sub add_reads { # 호출 하나의 읽기. 같은 호출(두 폴더에 복사된 세션)과 한 호출 안의 같은 파일은 한 번
  my ($key, $branch, @paths) = @_;
  return if $seen{$key}++;
  my %once;
  for my $file (grep { defined && !$once{$_}++ } map { plugin_file($_) } @paths) {
    $count{$file}++;
    $branches{$file}{$branch} = 1;
  }
}

sub plugin_file { # . 과 .. 을 접은 경로가 설치본의 skills/ 아래면 skills/… 를 돌려준다
  my @kept;
  for my $part (split m{/}, shift) {
    next if $part eq '' || $part eq '.';
    if ($part eq '..') { pop @kept } else { push @kept, $part }
  }
  return ('/' . join('/', @kept)) =~ $plugin_re ? $1 : undef;
}

# Bash 명령에서 읽기 명령의 인자 가운데 확장자가 있는 파일 경로를 펼쳐 돌려준다.
# 작은따옴표 안과 \$ 의 $ 는 \x01 로 두어 풀지 않고, 끝에 $ 로 되돌린다. 모르는 변수로 시작하는 경로는 절대 경로로 본다.
sub bash_reads {
  my ($cmd) = @_;
  my (%vars, @reads, $dir);
  my $absolute = qr{\A[/~\x01]};
  for my $words (simple_commands($cmd)) {
    my @w = @$words;
    shift @w while @w && $w[0] =~ /\A(?:do|then|else|elif|if|while|until|!|\{|\}|time|done|fi)\z/;
    next unless @w;
    if ($w[0] eq 'for' && @w >= 3 && $w[2] eq 'in') {
      $vars{$w[1]} = [map { expand($_, \%vars) } @w[3 .. $#w]];
      next;
    }
    if ($w[0] eq 'cd') { # 상대 경로는 이 명령 안에서 앞서 간 폴더에만 붙인다. 세션의 폴더는 모른다
      my ($to) = grep { !/\A-/ } map { expand($_, \%vars) } @w[1 .. $#w];
      $dir = !defined $to ? undef : $to =~ $absolute ? $to : defined $dir ? "$dir/$to" : undef;
      next;
    }
    shift @w if $w[0] =~ /\A(?:export|local|declare|readonly)\z/;
    while (@w && $w[0] =~ /\A([A-Za-z_]\w*)=(.*)\z/s) {
      $vars{$1} = [expand($2, \%vars)];
      shift @w;
    }
    next unless @w;
    (my $name = $w[0]) =~ s{.*/}{};
    next unless $reader{$name};
    push @reads, map { $_ =~ $absolute || !defined $dir ? $_ : "$dir/$_" }
      grep { !/\A-/ && m{(?:\A|/)[^/]*[^/.]\.[A-Za-z0-9]+\z} } map { expand($_, \%vars) } @w[1 .. $#w];
  }
  return map { (my $s = $_) =~ tr/\x01/\$/; $s } @reads;
}

sub expand { # 변수를 바꾸고 {a,b} 를 펼친다
  my ($word, $vars) = @_;
  return map { braces($_) } expand_vars($word, $vars);
}

sub expand_vars { # $이름, ${이름} 을 아는 값으로 바꾼다. for 목록이면 값마다 하나씩. 모르는 변수는 그대로 둔다
  my ($word, $vars) = @_;
  return ($word) unless $word =~ /\A(.*?)\$(?:\{([A-Za-z_]\w*)\}|([A-Za-z_]\w*))(.*)\z/s;
  my ($pre, $name, $rest) = ($1, $2 // $3, $4);
  my @values = $vars->{$name} ? @{$vars->{$name}} : ("\x01$name");
  my @tails = expand_vars($rest, $vars);
  return map { my $v = $_; map { "$pre$v$_" } @tails } @values;
}

sub braces { # 겹치지 않은 {a,b,…} 를 펼친다
  my ($word) = @_;
  return ($word) unless $word =~ /\A(.*?)\{([^{}]*,[^{}]*)\}(.*)\z/s;
  my ($pre, $alts, $post) = ($1, $2, $3);
  return map { braces("$pre$_$post") } split /,/, $alts, -1;
}

# 명령을 단순 명령(낱말 목록)으로 나눈다. ; & | ( ) 줄바꿈이 경계다.
# 리다이렉트 대상 낱말과 히어독 본문은 버리고, $(…)·`…` 는 풀지 않고 낱말에 붙인다. 줄 첫 # 뒤는 주석이다.
sub simple_commands {
  my ($s) = @_;
  my (@cmds, @cur, @heredocs);
  my ($word, $in_word, $skip_next) = ('', 0, 0);
  my $end_word = sub {
    return unless $in_word;
    if ($skip_next) { $skip_next = 0 } else { push @cur, $word }
    ($word, $in_word) = ('', 0);
  };
  my $end_cmd = sub { $end_word->(); push @cmds, [@cur] if @cur; @cur = () };
  my $i = 0;
  my $len = length $s;
  while ($i < $len) {
    my $c = substr($s, $i, 1);
    if ($c eq "\n") {
      $end_cmd->();
      $i++;
      while (my $delim = shift @heredocs) { # 본문을 구분자 줄까지 건너뛴다
        my $nl = index($s, "\n", $i);
        my $body_line = substr($s, $i, ($nl < 0 ? $len : $nl) - $i);
        $i = $nl < 0 ? $len : $nl + 1;
        (my $trimmed = $body_line) =~ s/\A\t+//;
        unshift @heredocs, $delim unless $trimmed eq $delim || $i >= $len;
      }
    } elsif ($c eq ' ' || $c eq "\t") {
      $end_word->();
      $i++;
    } elsif ($c eq '#' && !$in_word) {
      my $nl = index($s, "\n", $i);
      $i = $nl < 0 ? $len : $nl;
    } elsif ($c =~ /[;&|()]/) {
      $end_cmd->();
      $i++;
    } elsif ($c eq '<' || $c eq '>') {
      if ($in_word && $word =~ /\A\d+\z/) { ($word, $in_word) = ('', 0) } # 2> 의 2
      $end_word->();
      if (substr($s, $i, 2) eq '<<' && substr($s, $i, 3) ne '<<<') {
        $i += 2;
        $i++ if substr($s, $i, 1) eq '-';
        $i++ while substr($s, $i, 1) =~ /[ \t]/;
        my $delim = '';
        while ($i < $len && substr($s, $i, 1) !~ /[\s;&|()<>]/) {
          my $d = substr($s, $i++, 1);
          $delim .= $d unless $d =~ /['"\\]/;
        }
        push @heredocs, $delim if $delim ne '';
      } else {
        $i++;
        $i++ while $i < $len && substr($s, $i, 1) =~ /[<>&|]/;
        $skip_next = 1;
      }
    } elsif ($c eq "'") {
      my $close = index($s, "'", $i + 1);
      $close = $len if $close < 0;
      (my $lit = substr($s, $i + 1, $close - $i - 1)) =~ tr/\$/\x01/;
      ($word, $in_word) = ($word . $lit, 1);
      $i = $close + 1;
    } elsif ($c eq '"') {
      $i++;
      while ($i < $len && substr($s, $i, 1) ne '"') {
        my $d = substr($s, $i, 1);
        if ($d eq '\\' && substr($s, $i + 1, 1) =~ /[\$`"\\\n]/) {
          my $e = substr($s, $i + 1, 1);
          $word .= $e eq '$' ? "\x01" : $e eq "\n" ? '' : $e;
          $i += 2;
        } else {
          $word .= $d;
          $i++;
        }
      }
      ($in_word, $i) = (1, $i + 1);
    } elsif ($c eq '\\') {
      my $e = substr($s, $i + 1, 1);
      if ($e eq "\n") { $i += 2; next }
      ($word, $in_word) = ($word . ($e eq '$' ? "\x01" : $e), 1);
      $i += 2;
    } elsif ($c eq '$' && substr($s, $i + 1, 1) eq '(' || $c eq '`') {
      my ($j, $depth) = ($c eq '`' ? $i + 1 : $i + 2, 1);
      if ($c eq '`') {
        $j = index($s, '`', $j);
        $j = $j < 0 ? $len : $j + 1;
      } else {
        while ($j < $len && $depth) {
          my $d = substr($s, $j++, 1);
          $depth++ if $d eq '(';
          $depth-- if $d eq ')';
        }
      }
      (my $raw = substr($s, $i, $j - $i)) =~ tr/\$/\x01/;
      ($word, $in_word) = ($word . $raw, 1);
      $i = $j;
    } else {
      ($word, $in_word) = ($word . $c, 1);
      $i++;
    }
  }
  $end_cmd->();
  return @cmds;
}
PERL
