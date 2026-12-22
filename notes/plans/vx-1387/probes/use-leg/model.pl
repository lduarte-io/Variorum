#!/usr/bin/perl
# A model stand-in on localhost: keeps every request body in <out>, answers "done". Usage: model.pl <port> <out>
use strict; use warnings; use IO::Socket::INET; my ($port,$out)=@ARGV; my $n=0; $|=1;
my $l=IO::Socket::INET->new(LocalAddr=>'127.0.0.1',LocalPort=>$port,Listen=>5,ReuseAddr=>1) or die "$!"; print "model stand-in on $port\n"; alarm 300;
while(my $c=$l->accept){ my ($h,$b)=('',''); while(my $x=<$c>){ $h.=$x; last if $x=~/^\r?\n$/ }
  if($h=~/content-length:\s*(\d+)/i){ read($c,$b,$1) } if($h=~/^POST/){ open my $f,'>',"$out.".$n++ or die; print $f $b; close $f }
  my $s=join '',map { my ($t)=/"type":"(response[^"]*)"/; "event: $t\ndata: $_\n\n" }
   '{"type":"response.created","response":{"id":"r1"}}',
   '{"type":"response.output_item.done","item":{"type":"message","role":"assistant","id":"m1","content":[{"type":"output_text","text":"done"}]}}',
   '{"type":"response.completed","response":{"id":"r1","usage":{"input_tokens":0,"input_tokens_details":null,"output_tokens":0,"output_tokens_details":null,"total_tokens":0}}}';
  print $c "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nConnection: close\r\nContent-Length: ".length($s)."\r\n\r\n$s"; close $c }
