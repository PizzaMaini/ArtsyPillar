function player_climbwall() {
    vsp = -wallspeed;
    hsp = 0;
    
    // Decelerate climb speed down to a minimum of 2
    wallspeed = max(2, wallspeed - 0.15);
    
    if (wallspeed <= 2) {
        state = states.jump;
        sprite_index = spr_player_fall;
        movespeed = 0;
        railmovespeed = 6;
        raildir = -xscale;
        jumpstop = false;
        dir = xscale;
    } else {
        sprite_index = wallspeed > 4 ? spr_player_climbwall : spr_player_clingwall;
    }
    
    image_speed = 0.6;
    
    // Reaching the top of the wall
    if (!scr_hitwall(x + xscale, y)) {
        vsp = 0;
        if (wallspeed < 6) wallspeed = 6;
        railmovespeed = 0;
        
        if (wallspeed >= 6 && wallspeed < 12) {
            state = states.mach2;
            movespeed = prewallspeed;
        } else if (wallspeed >= 12) {
            flash = 8;
            state = states.mach3;
            sprite_index = spr_player_mach3;
            movespeed = prewallspeed;
        }
        
        x += xscale;
        var h = wallspeed;
        if (scr_solid(x, y + h)) {
            for (var i = 1; i < h; i++) {
                if (!scr_solid(x, y + 1)) y++;
            }
        }
    } 
    // Hitting a ceiling while climbing
    else if (scr_solid(x, y - 1) && !place_meeting(x, y - 1, obj_destroyable)) {
        state = states.bump;
        reset_anim(spr_player_ceilinghit);
        scr_sound_3d(sfx_groundpound, x, y);
    }
    
    // Letting go of dash button
    grabclimbbuffer = approach(grabclimbbuffer, 0, 1);
    if (!input_check(INPUTS.dash) && grabclimbbuffer <= 0) {
        state = states.jump;
        sprite_index = spr_player_fall;
        movespeed = 0;
        railmovespeed = 6;
        raildir = -xscale;
        jumpstop = false;
        dir = xscale;
    }
    
    // Wall jump
    if (input_buffers.jump > 0) {
        input_buffers.jump = 0;
        movespeed = wallspeed;
        railmovespeed = 0;
		if movespeed > 12
		{
			reset_anim(spr_player_mach3);
			state = states.mach3;
		}
		else
		{
			reset_anim(spr_player_mach2jump);
			state = states.mach2;
		}
        vsp = -11;
        xscale *= -1;
        jumpstop = false;
        scr_sound_3d(sfx_jump, x, y);
    }
    
    // Dust particles
    if (particle_timer > 0) {
        particle_timer--;
    } else {
        particle_timer = 8;
        create_effect(x + 12 * xscale, y, spr_cloudeffect);
    }
}
