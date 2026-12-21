#!/usr/bin/perl

#######################################################################
#            The following are customizable parameters.               *
#######################################################################

# FIBS hosts denied use of the bot, for players who come back under new
# names (tom 12-21). FIBS shows a player's host as an IPv4 address, or as
# a DNS name when the address has one (rawwho field 11). Entry kinds:
#   '203.0.113.7'               one IPv4 address
#   '198.51.100.'               IPv4 prefix: ends with a dot
#   'static-1-2-3-4.isp.net'    one host name (capitals don't matter)
#   '.tamp.fl.frontiernet.net'  every host name ending in this
# A host name with an address in it (static-47-206-56-183.…) is also
# checked against the IPv4 entries. Admins are never banned by host.
# A banned player is added to %assholes (banned.pl) for this session.
#
@banned_ips = (
# testing
#	'203.0.113.7',
);

#######################################################################
#                 End of customizable parameters.                     *
#######################################################################

return 1;
