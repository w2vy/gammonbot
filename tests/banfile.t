#!/usr/bin/perl
# Live ban file (gbot/banfile.pl). Run: prove tests/
use strict;
use warnings;
use FindBin qw($RealBin);
use File::Temp qw(tempdir);
use Test::More;

our @banned_ips;
require "$RealBin/../gbot/ipban.pl";
require "$RealBin/../gbot/banfile.pl";

my $dir  = tempdir( CLEANUP => 1 );
my $path = "$dir/bans.txt";

{
	local $ENV{BAN_FILE};
	is( banFilePath(), '/tmp/bans.txt', 'default path' );
	$ENV{BAN_FILE} = $path;
	is( banFilePath(), $path, 'BAN_FILE overrides' );
}

ok( validBanName('Fredbot'),        'name ok' );
ok( validBanName('Kali_Namaha_I'),  'underscore ok' );
ok( !validBanName('bad name'),      'space refused' );
ok( !validBanName('x;rm'),          'punctuation refused' );
ok( !validBanName(''),              'empty refused' );
is( banEntryKind('1.2.3.4'),        'ip',     'kind ip' );
is( banEntryKind('1.2.3.'),         'prefix', 'kind prefix' );
is( banEntryKind('.Evil.example'),  'suffix', 'kind suffix' );
is( banEntryKind('a.evil.example'), 'host',   'kind host' );
is( banEntryKind('1.2.3'),          '',       'no trailing dot = nothing' );

# missing file = no bans
is_deeply( [ readBanFile($path) ], [ [], [] ], 'missing file = empty' );

is( changeBanFile( $path, 'add', 'name', 'Fredbot', 'Tom' ),  'added',  'add name' );
is( changeBanFile( $path, 'add', 'name', 'Fredbot', 'inim' ), 'exists', 'add twice' );
is( changeBanFile( $path, 'add', 'host', '47.206.56.', 'Tom' ), 'added', 'add prefix' );
is( changeBanFile( $path, 'add', 'host', '.EVIL.example', 'Tom' ), 'added', 'add suffix' );
is( changeBanFile( $path, 'add', 'host', '.evil.example', 'Tom' ), 'exists', 'host compare ignores capitals' );

# hand edits: comments, blanks and junk lines are kept but not used
open( my $fh, '>>', $path ) or die;
print $fh "# a note\n\nname bad;name\nhost 1.2.3\nNAME Shouty   # hand added\n";
close $fh;
my ( $n, $h ) = readBanFile($path);
is_deeply( $n, [ 'Fredbot', 'Shouty' ], 'names read' );
is_deeply( $h, [ '47.206.56.', '.evil.example' ], 'hosts read' );

is( changeBanFile( $path, 'remove', 'name', 'Fredbot', 'Tom' ), 'removed', 'remove' );
is( changeBanFile( $path, 'remove', 'name', 'Fredbot', 'Tom' ), 'absent',  'remove twice' );
open( $fh, '<', $path ) or die;
my $text = do { local $/; <$fh> };
close $fh;
like( $text, qr/^# a note$/m,       'comment kept' );
like( $text, qr/^host 1\.2\.3$/m,   'junk line kept' );
unlike( $text, qr/Fredbot/,         'removed entry gone' );
like( $text, qr/^host 47\.206\.56\.\s+# Tom \d{4}-\d\d-\d\d \d\d:\d\d$/m, 'who + when recorded' );

# two writers at once: every add lands
my $p2 = "$dir/race.txt";
my @kids;
for my $k ( 1 .. 6 ) {
	my $pid = fork();
	die unless defined $pid;
	if ( !$pid ) {
		changeBanFile( $p2, 'add', 'name', "Racer$k\_$_", 'Tom' ) for 1 .. 15;
		exit 0;
	}
	push @kids, $pid;
}
waitpid( $_, 0 ) for @kids;
( $n, $h ) = readBanFile($p2);
is( scalar(@$n), 90, '6 writers x 15 adds = 90 names' );

# write failure is reported, not fatal
like( changeBanFile( "$dir/no/such/dir/bans.txt", 'add', 'name', 'X', 'Tom' ), qr/^error: /, 'bad path = error' );

done_testing();
