#!/usr/bin/perl
#
# Live ban file (tom 12-21): bans an admin adds by telling a bot
# "ban NAME" / "banip HOST". Plain text, one entry per line, never run as
# Perl. Every bot re-reads it when it changes. Lives in /tmp (the Flux
# container data, kept across redeploys); BAN_FILE overrides. The image's
# banned.pl and banned_ip.pl stay the permanent list; copy bans from here
# into them by hand.
#   name Fredbot        # Tom 2026-12-21 14:02
#   host 47.206.56.     # Tom 2026-12-21 14:05
#
# Kept apart from gammonbot.pl so tests/banfile.t can load it alone.

use strict;
use warnings;
use Fcntl qw(:flock);
use POSIX qw(strftime);

sub banFilePath() {
	return ( defined $ENV{BAN_FILE} && $ENV{BAN_FILE} ne '' ) ? $ENV{BAN_FILE} : '/tmp/bans.txt';
}

# A FIBS login name: letters, digits, underscore.
sub validBanName($) {
	my $n = shift;
	return defined $n && $n =~ /^[A-Za-z0-9_]{1,30}$/ ? 1 : 0;
}

# Lines of the file as [kind, value, line]; kind '' for comments, blanks
# and lines that are not an entry (kept as they are when the file is written).
sub readBanLines($) {
	my $path = shift;
	my @lines;
	open( my $fh, '<', $path ) or return ();
	while ( my $l = <$fh> ) {
		chomp $l;
		my ( $kind, $value ) = ( '', '' );
		if ( $l =~ /^\s*(name|host)\s+(\S+)/i ) {
			$kind  = lc $1;
			$value = $kind eq 'host' ? lc $2 : $2;
			$kind = '' if $kind eq 'name' && !validBanName($value);
			$kind = '' if $kind eq 'host' && banEntryKind($value) eq '';
		}
		push @lines, [ $kind, $value, $l ];
	}
	close $fh;
	return @lines;
}

# Names and hosts in the file: (\@names, \@hosts).
sub readBanFile($) {
	my ( @names, @hosts );
	foreach my $e ( readBanLines(shift) ) {
		push @names, $e->[1] if $e->[0] eq 'name';
		push @hosts, $e->[1] if $e->[0] eq 'host';
	}
	return ( \@names, \@hosts );
}

# Add (op 'add') or remove (op 'remove') one entry, under a lock so bots
# never write over each other; the new file replaces the old in one step.
# Returns 'added', 'exists', 'removed', 'absent', or 'error: <reason>'.
sub changeBanFile($$$$$) {
	my ( $path, $op, $kind, $value, $by ) = @_;
	$value = lc $value if $kind eq 'host';
	open( my $lock, '>>', "$path.lock" ) or return "error: $!";
	flock( $lock, LOCK_EX ) or return "error: $!";

	my @lines = readBanLines($path);
	my $found = grep { $_->[0] eq $kind && $_->[1] eq $value } @lines;
	my $result;
	if ( $op eq 'add' ) {
		if ($found) { close $lock; return 'exists'; }
		my $when = strftime( '%Y-%m-%d %H:%M', localtime );
		push @lines, [ $kind, $value, sprintf( "%-4s %-24s # %s %s", $kind, $value, $by, $when ) ];
		$result = 'added';
	}
	else {
		unless ($found) { close $lock; return 'absent'; }
		@lines = grep { !( $_->[0] eq $kind && $_->[1] eq $value ) } @lines;
		$result = 'removed';
	}

	my $tmp = "$path.tmp.$$";
	my $ok  = open( my $out, '>', $tmp );
	if ($ok) {
		print $out "$_->[2]\n" foreach @lines;
		$ok = close($out) && rename( $tmp, $path );
	}
	my $err = $!;
	unlink $tmp;
	close $lock;
	return $ok ? $result : "error: $err";
}

return 1;
