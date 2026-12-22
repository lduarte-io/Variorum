#!/bin/zsh -f
# client.zsh <work> <app bundle> <socket> <key file> <port> session|tools
#   session  the client's own door held open (drive.pl): its startup status for the server, then tool calls by file
#   tools    one real session with a prompt, the model a stand-in on <port>: prints the server's tools the MODEL was offered
# The client runs inside fence.sb with its own fresh home; ~/.codex is denied to it. The key is read from a file and
# written only into the leg's own configuration (mode 600), never printed.
setopt err_exit no_unset; here=${0:A:h}; work=${1:A} app=${2:A} sock=$3 keyfile=$4 port=$5 mode=$6
root=${$(readlink -f $(whence -p codex)):h:h}; client=($root/node_modules/@openai/codex-*/vendor/*/bin/codex(N)); [[ -x ${client[1]:-} ]]
[[ $app != /Applications/* && -x $app/Contents/MacOS/variorum-mcp && -S $sock ]] || { print -u2 "STOP: no Debug bundle with a shim, or no socket"; exit 1 }
rm -rf $work/codex-home $work/home $work/tmp $work/cwd; mkdir -p $work/{codex-home,home,tmp,cwd}; umask 077
cat > $work/codex-home/config.toml <<TOML
model = "none"
model_provider = "standin"
check_for_update_on_startup = false
[analytics]
enabled = false
[model_providers.standin]
name = "standin"
base_url = "http://127.0.0.1:$port/v1"
wire_api = "responses"
requires_openai_auth = false
request_max_retries = 0
stream_max_retries = 0
[mcp_servers.variorum-dev]
command = "$app/Contents/MacOS/variorum-mcp"
required = $([[ $mode == tools ]] && print true || print false)
startup_timeout_sec = 20
[mcp_servers.variorum-dev.env]
VARIORUM_MCP_KEY = "$(<$keyfile)"
TOML
cd $work/cwd
run=(env -i PATH=/usr/bin:/bin TERM=dumb LANG=en_US.UTF-8 HOME=$work/home CODEX_HOME=$work/codex-home TMPDIR=$work/tmp
  /usr/bin/sandbox-exec -D HOMEDIR=$HOME -D WORK=$work -D CODEX=$root -D APP=$app -D SOCK=${sock:A} -f $here/fence.sb $client[1])
if [[ $mode == session ]]; then
  rm -f $work/stop $work/call; exec perl $here/drive.pl $work variorum-dev $run
fi
rm -f $work/model.*(N); perl $here/model.pl $port $work/model & standin=$!; sleep 1
$run exec --skip-git-repo-check -s read-only "say done" < /dev/null 2>&1 | grep -v '^$' | tail -4 || true
kill $standin 2>/dev/null || true
perl -MJSON::PP -e 'local $/; my %s; for my $f (@ARGV){ open my $h,"<",$f or next; my $b=<$h>; $s{$1}++ while $b=~/"((?:mcp__variorum[_-]dev__)?(?:list_my_activity|list_notes|read_note|search|list_wings|show_in_app|export_note|list_note_lineage))"/g }
  print "MODEL was offered: ",(join(", ",sort keys %s)||"nothing of Variorum'"'"'s"),"\n"' $work/model.*(N)
