#!/bin/env perl
##==============================================================
##This script read in pt report_constraints -all report(dmsa supported)
##   output a timing slack range summay
##===============================================================

#initialization
$argc = @ARGV;
if($argc != 2)
{
	print ">>----> Usage : $0 report_constaints_report summary_file\n";
	print ">>----> Input report_constaints_report : ";
	$p0 = <STDIN>; chomp($p0);
	print ">>----> Input summary_file : ";
	$p1 = <STDIN>; chomp($p1);
}
else
{
	$p0 = $ARGV[0];
	$p1 = $ARGV[1];
}

#user define variables
$group_length = 39;
$column_length = 9;
@range_index_ice = (0, -0.005, -0.01, -0.03, -0.06, -0.10, -0.20, -0.30, -0.40, -0.50, -1.00, -2.00, -1415926);
@range_index_GR2B = (0, -0.005, -0.01, -0.05, -0.10, -0.20, -0.50, -1.00, -2.00, -1415926);
@range_index = @range_index_ice;

$sum_IO = "true";    # use "true" or ""

#main
open(SRC, $p0) || die "Error : Can not open report_constaints_report $p0\n";
open(TAR, ">$p1") || die "Error : Can not write summary_file $p1\n";
for($index=0; $index<@range_index; $index++)
{
	$setup_range[$index] = 0;
	$hold_range[$index] = 0;
}
$setup_tns = 0;
$hold_tns = 0;
$setup_wns = 0;
$hold_wns = 0;
while(<SRC>)
{
	if( /^\s*max_delay.*\'(\S*)\' group.*/ )
	{
		$path_group = "SETUP_$1";
		for($index=0; $index<@range_index; $index++)
		{
			$path_group->{$index} = 0;
		}
		$path_group->{TNS} = 0;
		$path_group->{WNS} = 0;
		push(@group_list, $path_group);
		$gpleng = length($path_group) + 1;
		$group_length = $gpleng if($gpleng > $group_length);
		if($path_group =~ /INPUTS$sum_IO/ || $path_group =~ /OUTPUTS$sum_IO/)
		{
			$rpt_en = 0;
		}
		else
		{
			$rpt_en = 1;
		}
	}
	elsif ( /^\s*min_delay.*\'(\S*)\' group.*/ )
	{
		$path_group = "HOLD_$1";
		for($index=0; $index<@range_index; $index++)
		{
			$path_group->{$index} = 0;
		}
		$path_group->{TNS} = 0;
		$path_group->{WNS} = 0;
		push(@group_list, $path_group);
		$gpleng = length($path_group) + 1;
		$group_length = $gpleng if($gpleng > $group_length);
		if($path_group =~ /INPUTS$sum_IO/ || $path_group =~ /OUTPUTS$sum_IO/)
		{
			$rpt_en = 0;
		}
		else
		{
			$rpt_en = 1;
		}
	}
	elsif (/^\s*removal\s*$/)
	{
		$path_group = "HOLD_removal";
		for($index=0; $index<@range_index; $index++)
		{
			$path_group->{$index} = 0;
		}
		$path_group->{TNS} = 0;
		$path_group->{WNS} = 0;
		push(@group_list, $path_group);
		$rpt_en = 1;
	}
	elsif (/^\s*recovery\s*$/)
	{
		$path_group = "SETUP_recovery";
		for($index=0; $index<@range_index; $index++)
		{
			$path_group->{$index} = 0;
		}
		$path_group->{TNS} = 0;
		$path_group->{WNS} = 0;
		push(@group_list, $path_group);
		$rpt_en = 1;
	}
	elsif (/^\s*(m[ai][xn]_capacitance)\s*$/)
	{
		$path_group = "DRC_$1";
		for($index=0; $index<@range_index; $index++)
		{
			$path_group->{$index} = 0;
		}
		$path_group->{TNS} = 0;
		$path_group->{WNS} = 0;
		push(@group_list, $path_group);
		$rpt_en = 1;
	}
	elsif (/^\s*(\S+_period)\s*$/)
	{
		$path_group = "DRC_$1";
		for($index=0; $index<@range_index; $index++)
		{
			$path_group->{$index} = 0;
		}
		$path_group->{TNS} = 0;
		$path_group->{WNS} = 0;
		push(@group_list, $path_group);
		$rpt_en = 1;
	}
	elsif (/^\s*(m[ai][xn]_fanout)\s*$/)
	{
		$rpt_en = 0;
	}
	elsif (/^\s*(\S+_net_length)\s*$/)
	{
		$rpt_en = 0;
	}
	elsif (/^\s*(m[ai][xn]_area)\s*$/)
	{
		$rpt_en = 0;
	}
	elsif (/^\s*(multiport_net)\s*$/)
	{
		$rpt_en = 0;
	}
	elsif (/^\s*(m[ai][xn]_transition)\s*$/)
	{
		$path_group = "DRC_$1";
		for($index=0; $index<@range_index; $index++)
		{
			$path_group->{$index} = 0;
		}
		$path_group->{TNS} = 0;
		$path_group->{WNS} = 0;
		push(@group_list, $path_group);
		$rpt_en = 1;
	}
	elsif (/^\s*(\S+_pulse_width)\s*$/)
	{
		$path_group = "DRC_$1";
		for($index=0; $index<@range_index; $index++)
		{
			$path_group->{$index} = 0;
		}
		$path_group->{TNS} = 0;
		$path_group->{WNS} = 0;
		push(@group_list, $path_group);
		$rpt_en = 1;
	}
	elsif (/^\s*(clock_gating_\S+)\s*$/)
	{
		$path_group = "TIM_$1";
		for($index=0; $index<@range_index; $index++)
		{
			$path_group->{$index} = 0;
		}
		$path_group->{TNS} = 0;
		$path_group->{WNS} = 0;
		push(@group_list, $path_group);
		$rpt_en = 1;
	}
	else
	{
		if(/^\s*\w+_\S+\s*$/)
		{
			die "Error : Please add in script for this UNKNOWN path group $_";
		}
	}

	if ($rpt_en)
	{
		if ( /^.*\s+(-?\d+\.\d+)\s+\(VIOLATED.*/ )
		{
			$slack = $1;
			for($index=0; $index<@range_index; $index++)
			{
				if($slack > $range_index[$index+1])
				{
					last;
				}
			}
#print "DBG : group:$path_group, index=$index, \n";
			$path_group->{$index}++;
			$path_group->{TNS} += $slack;
			$path_group->{WNS} = $slack if($path_group->{WNS} > $slack);
			if($path_group =~ /^SETUP/)
			{
				$setup_range[$index]++;
				$setup_tns += $slack;
				$setup_wns = $path_group->{WNS} if($setup_wns > $path_group->{WNS});
			}
			elsif($path_group =~ /^HOLD/)
			{
				$hold_range[$index]++;
				$hold_tns += $slack;
				$hold_wns = $path_group->{WNS} if($hold_wns > $path_group->{WNS});
			}
			else
			{
			}
		}
	}
}
close(SRC);

@group_list = sort(@group_list);
$ctime = `date +%Y%m%d%H%M`;
print TAR "#$ctime";
printf TAR ("\n%-${group_length}s|", "path_groups");
for($index=0; $index<@range_index; $index++)
{
	$string = ($range_index[$index] == -1415926) ? "total" : "$range_index[$index] ->" ;
	printf TAR ("%-${column_length}s|", "$string");
}
printf TAR ("%-${column_length}s|", "WNS");
printf TAR ("%-${column_length}s|", "TNS");
printf TAR "\n" . "-" x (${group_length} + 1 + (@range_index + 2)*(${column_length} + 1)) ;
foreach $group (@group_list)
{
	for($index=0; $index<@range_index-1; $index++)
	{
		$group->{@range_index-1} += $group->{$index};
	}
	if($group =~ /^SETUP/)
	{
		$setup_range[@range_index-1] += $group->{@range_index-1};
	}
	elsif($group =~ /^HOLD/)
	{
		$hold_range[@range_index-1] += $group->{@range_index-1};
	}
	else
	{
	}

	if($group->{TNS} != 0)
	{
		printf TAR ("\n%-${group_length}s|", "$group");
		for($index=0; $index<@range_index; $index++)
		{
			printf TAR ("%-${column_length}s|", "$group->{$index}");
		}
		printf TAR ("%-${column_length}.2f|", $group->{WNS});
		printf TAR ("%-${column_length}.2f|", $group->{TNS});
	}
}
printf TAR "\n" . "-" x (${group_length} + 1 + (@range_index + 2)*(${column_length} + 1)) ;
printf TAR ("\n%-${group_length}s|", "SETUP Total");
for($index=0; $index<@range_index; $index++)
{
	printf TAR ("%-${column_length}s|", "$setup_range[$index]");
}
printf TAR ("%-${column_length}.2f|", $setup_wns);
printf TAR ("%-${column_length}.2f|", $setup_tns);
printf TAR ("\n%-${group_length}s|", "HOLD Total");
for($index=0; $index<@range_index; $index++)
{
	printf TAR ("%-${column_length}s|", "$hold_range[$index]");
}
printf TAR ("%-${column_length}.2f|", $hold_wns);
printf TAR ("%-${column_length}.2f|", $hold_tns);
printf TAR "\n" . "-" x (${group_length} + 1 + (@range_index + 2)*(${column_length} + 1)) ;
printf TAR ("\n%-${group_length}s|", "Total");
for($index=0; $index<@range_index; $index++)
{
	$setup_hold = $setup_range[$index] + $hold_range[$index];
	printf TAR ("%-${column_length}s|", "$setup_hold");
}
printf TAR ("%-${column_length}.2f|", &min($setup_wns,$hold_wns));
printf TAR ("%-${column_length}.2f|", $setup_tns+$hold_tns);
printf TAR "\n" . "-" x (${group_length} + 1 + (@range_index + 2)*(${column_length} + 1)) . "\n";
close(TAR);

print "Please check sammary file $p1\n";

#subs
sub min()
{
	my($a,$b) = @_;
	if($a<=$b)
	{
		return($a);
	}
	else
	{
		return($b);
	}
}

#end script

