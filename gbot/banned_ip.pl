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
# Hindu Gods operator
'fctnnbsc38w-142-162-17-41.dhcp-dynamic.fibreop.nb.bellaliant.net',
'static-198-44-157-219.cust.tzulo.com',
# bot_lupib_r
'143.58.211.15.bcube.co.uk',
# PipsterBot
'static.144.0.119.168.clients.your-server.de',
# Oystein & Chris
'vmi3030803.contaboserver.net',
# MonteCarlo
'246.234.223.199.bc.googleusercontent.com',
# bonehead
'slc1.xzibition.com',
# VirtueBot
'sophsoft.com'
);

#######################################################################
#                 End of customizable parameters.                     *
#######################################################################

return 1;
