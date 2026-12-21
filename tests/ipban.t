#!/usr/bin/perl
# Ban-by-host matching (gbot/ipban.pl). Run: prove tests/ipban.t
use strict;
use warnings;
use FindBin qw($RealBin);
use Test::More;

our @banned_ips = (
	'203.0.113.7',                 # one address
	'198.51.100.',                 # prefix
	'47.206.56.',                  # prefix, matched inside a host name
	'Static-9-9-9-9.ISP.net',      # one host name, capitals don't matter
	'.evil.example',               # host suffix
	'not an entry', '300.1.1.1', '10.0', 'a_b.example',    # ignored
);
{
	local *STDOUT;
	open( STDOUT, '>', '/dev/null' );
	require "$RealBin/../gbot/ipban.pl";
	is_deeply( [ sort( loadIpBans() ) ], [ sort( '10.0', '300.1.1.1', 'a_b.example', 'not an entry' ) ], 'bad entries reported' );
}

my @yes = (
	'203.0.113.7', '198.51.100.1', '198.51.100.255',
	'static-47-206-56-183.tamp.fl.frontiernet.net',
	'pool-47.206.56.9.example.com',
	'static-9-9-9-9.isp.net', 'STATIC-9-9-9-9.isp.NET',
	'box1.evil.example', 'a.b.EVIL.example', ' 203.0.113.7 ',
);
my @no = (
	'203.0.113.70', '203.0.113.', '198.51.10.1', '198.51.1000.1',
	'static-47-206-57-183.tamp.fl.frontiernet.net',
	'static-147-206-56-183.example.com',
	'x.static-9-9-9-9.isp.net', 'badevil.example', 'evil.example',
	'', '-', undef,
);
ok( hostBanned($_),  "banned: $_" ) foreach @yes;
ok( !hostBanned($_), 'not banned: ' . ( defined $_ ? "'$_'" : 'undef' ) ) foreach @no;

is( hostAddress('static-47-206-56-183.tamp.fl.frontiernet.net'), '47.206.56.183', 'address in a name' );
is( hostAddress('host-1-2-3.example.com'), '', 'three numbers is no address' );

is_deeply( [ whoLineHost('5 Tom - - 0 0 1534.78 19578 38 1797852453 static-47-206-56-183.tamp.fl.frontiernet.net ?NT__________! tom@example.com') ],
	[ 'Tom', 'static-47-206-56-183.tamp.fl.frontiernet.net' ], 'who line: name + host' );
is_deeply( [ whoLineHost('5 Tom - -') ], [], 'short line' );
is_deeply( [ whoLineHost('12 Tom hello there a b c d e f g h') ], [], 'not a who line' );

done_testing();
