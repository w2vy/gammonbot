#!/usr/bin/perl

#######################################################################
#            The following are customizable parameters.               *
#######################################################################

# True if we want to log everything, false to be quiet
#$DO_PRINT = 0;

# Maintance mode, only allow admins to play if true - set in botlist.pl config file loaded at runtime
#$maint_mode = 0;

#######################################################################
#                 End of customizable parameters.                     *
#######################################################################

# Now include other files needed to complete config

if ($BOTID =~ m/^BlunderBot/ ) {
  require "blunderer.pl";
} else {
    require "worldclass.pl";
}

require "banned.pl";
require "banned_ip.pl";
require "ipban.pl";
require "banfile.pl";

return 1;
