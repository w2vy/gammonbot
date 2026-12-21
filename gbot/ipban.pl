#!/usr/bin/perl
#
# Ban by host (tom 12-21): matching for the entries in banned_ip.pl.
# Kept apart from gammonbot.pl so tests/ipban.t can load it alone.

use strict;
use warnings;

our @banned_ips;

my $OCTET = qr/(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)/;

my ( %ban_ip, @ban_prefix, %ban_host, @ban_suffix );
my $ban_loaded = 0;

# The kind of a host entry: ip, prefix, suffix, host, or '' when it is none.
sub banEntryKind($) {
	my $e = lc( defined $_[0] ? $_[0] : '' );
	$e =~ s/^\s+|\s+$//g;
	return 'ip'     if $e =~ /^$OCTET(?:\.$OCTET){3}$/;
	return 'prefix' if $e =~ /^(?:$OCTET\.){1,3}$/;
	return 'suffix' if $e =~ /^\.[a-z0-9-]+(?:\.[a-z0-9-]+)+$/;
	return 'host'   if $e =~ /^[a-z0-9-]+(?:\.[a-z0-9-]+)+$/ && $e =~ /[a-z]/;
	return '';
}

# Sort the entries by kind once; anything else is reported and ignored.
sub loadIpBans() {
	( %ban_ip, @ban_prefix, %ban_host, @ban_suffix ) = ();
	my @bad;
	foreach my $raw (@banned_ips) {
		my $e = lc( defined $raw ? $raw : '' );
		$e =~ s/^\s+|\s+$//g;
		next if $e eq '';
		my $kind = banEntryKind($e);
		if    ( $kind eq 'ip' )     { $ban_ip{$e} = 1; }
		elsif ( $kind eq 'prefix' ) { push @ban_prefix, $e; }
		elsif ( $kind eq 'suffix' ) { push @ban_suffix, $e; }
		elsif ( $kind eq 'host' )   { $ban_host{$e} = 1; }
		else                        { push @bad, $raw; }
	}
	$ban_loaded = 1;
	print "banned_ip.pl: ignored entry '$_'\n" foreach @bad;
	return @bad;
}

# The IPv4 address a host shows: the host itself, or four numbers in a row
# inside a host name (static-47-206-56-183.tamp.fl.frontiernet.net).
sub hostAddress($) {
	my $host = shift;
	return $host if $host =~ /^$OCTET(?:\.$OCTET){3}$/;
	if ( $host =~ /(?<![0-9])($OCTET)[-.]($OCTET)[-.]($OCTET)[-.]($OCTET)(?![0-9])/ ) {
		return "$1.$2.$3.$4";
	}
	return '';
}

# True when a FIBS host matches an entry in banned_ip.pl.
sub hostBanned($) {
	my $host = lc( defined $_[0] ? $_[0] : '' );
	$host =~ s/^\s+|\s+$//g;
	return 0 if $host eq '' || $host eq '-';
	loadIpBans() unless $ban_loaded;

	my $ip = hostAddress($host);
	if ( $ip ne '' ) {
		return 1 if $ban_ip{$ip};
		foreach my $p (@ban_prefix) {
			return 1 if substr( $ip, 0, length($p) ) eq $p;
		}
	}
	if ( $host =~ /[a-z]/ ) {
		return 1 if $ban_host{$host};
		foreach my $s (@ban_suffix) {
			return 1 if length($host) > length($s)
			  && substr( $host, -length($s) ) eq $s;
		}
	}
	return 0;
}

# Name and host from a CLIP who line:
# 5 name opponent watching ready away rating experience idle login host client email
sub whoLineHost($) {
	my @f = split( / /, shift );
	return () unless @f >= 11 && $f[0] eq '5';
	return ( $f[1], $f[10] );
}

return 1;
