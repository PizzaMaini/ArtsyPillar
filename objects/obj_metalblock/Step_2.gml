with obj_player
{
	var kill = false
	if (state == states.mach3 || (state == states.tumble && movespeed >= 12) || state == states.slip) && place_meeting(x + hsp + xscale, y, other)
		kill = true
	else if ( state == states.groundpound || state == states.superjump || state == states.slip || state == states.piledriver) && place_meeting(x, y + sign(vsp), other)
		kill = true
	
	if kill
		instance_destroy(other)
}
