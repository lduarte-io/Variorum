#!/usr/bin/perl
# Drives the real client's own `app-server` door: start a thread (which starts its MCP servers), print what the client
# says of the server, then obey files in <work>: `call` holds "<tool> <arguments json>" (made on the SESSION's own
# connection; removed once answered), `stop` ends it. Usage: drive.pl <work> <server name> <client command…>
use strict; use warnings; use IPC::Open2; use IO::Select; use JSON::PP; my ($w,$name,@client)=@ARGV; $|=1;
my $j=JSON::PP->new->canonical->utf8; my $pid=open2(my $o,my $i,@client,'app-server'); $i->autoflush(1); my ($t,$next,$buf)=(undef,10,'');
sub ask { print $i $j->encode($_[0]),"\n" }
sub done { print "CLIENT stopped by the leg\n"; kill 'TERM',$pid; waitpid $pid,0; exit }
ask({id=>1,method=>'initialize',params=>{clientInfo=>{name=>'use-leg',version=>'0'},capabilities=>{experimentalApi=>JSON::PP::true}}});
my $sel=IO::Select->new($o); my $end=time+1500;
while(time<$end){ done() if -e "$w/stop";
 if($t && -e "$w/call"){ open my $f,'<',"$w/call"; my $l=<$f>; close $f; unlink "$w/call"; my ($tool,$args)=split ' ',$l,2;
   ask({id=>$next++,method=>'mcpServer/tool/call',params=>{threadId=>$t,server=>$name,tool=>$tool,arguments=>$j->decode($args||'{}')}}) }
 next unless $sel->can_read(0.5); sysread($o,my $c,65536) or last; $buf.=$c;
 while($buf=~s/^([^\n]*)\n//){ my $m=eval{$j->decode($1)} or next; my $id=$m->{id}//'';
  print "CLIENT says $m->{method} ",$j->encode($m->{params}),"\n" if ($m->{method}//'')=~/mcpServer/;
  if($id eq '1'){ print "CLIENT home $m->{result}{codexHome}\n"; ask({method=>'initialized'}); ask({id=>2,method=>'thread/start',params=>{cwd=>"$w/cwd"}}) }
  if($id eq '2'){ $t=$m->{result}{thread}{id}; print "CLIENT thread started\n" }
  if($id=~/^\d+$/ && $id>=10){ print "CLIENT call answered ",$j->encode($m->{result}//$m->{error}),"\n" } } }
print "CLIENT ended by itself\n"; kill 'TERM',$pid;
