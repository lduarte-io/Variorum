#!/usr/bin/perl
# A logging stand-in MCP server: every byte read goes to <log>.raw; answers initialize, ping, tools/list minimally.
use strict; use warnings; use JSON::PP; use Time::HiRes 'time';
my ($log)=@ARGV; $log .= ".$$";
open my $raw,'>',"$log.raw" or die; open my $ev,'>',"$log.events" or die;
$_->autoflush(1) for ($raw,$ev,*STDOUT); my $j=JSON::PP->new->canonical; my $buf='';
printf $ev "%.3f start argv0=%s env=%s\n",time,$0,join(',',sort keys %ENV);
while(1){ my $n=sysread(STDIN,my $c,65536); last if !defined $n||$n==0; print $raw $c; $buf.=$c;
  while($buf=~s/^([^\n]*)\n//){ my $l=$1; printf $ev "%.3f in  %d bytes\n",time,length $l; my $m=eval{$j->decode($l)} or next;
    next unless exists $m->{id} && exists $m->{method}; my $r;
    if($m->{method} eq 'initialize'){ $r={protocolVersion=>$m->{params}{protocolVersion},capabilities=>{tools=>{listChanged=>JSON::PP::true}},serverInfo=>{name=>'standin',version=>'0'}} }
    elsif($m->{method} eq 'tools/list'){ $r={tools=>[{name=>'noop',description=>'Does nothing.',inputSchema=>{type=>'object',properties=>{}}}]} }
    elsif($m->{method} eq 'ping'){ $r={} }
    my $o=$j->encode($r?{jsonrpc=>'2.0',id=>$m->{id},result=>$r}:{jsonrpc=>'2.0',id=>$m->{id},error=>{code=>-32601,message=>'Method not found'}});
    print STDOUT "$o\n"; printf $ev "%.3f out %s\n",time,$m->{method}; } }
printf $ev "%.3f eof\n",time;
