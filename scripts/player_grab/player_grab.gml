function player_grab() 
{
	hsp = xscale * movespeed
	
	if (movespeed < 10)
		movespeed += 0.5
	
	vsp = 0
	
	if (input_buffers.jump > 0 && !input_direction_check(INPUTS.down) && coyote_time)
	{
		input_buffers.jump = 0
		jumpstop = false
		vsp = -11
		state = states.mach2
		reset_anim(spr_player_longjump)
		scr_sound_3d_on(myemitter, sfx_rollgetup)
		particle_create(x, y, particles.genericpoof, xscale, 1, spr_jumpdust)
	}
	
	if (input_direction_check(INPUTS.down) && !input_check(INPUTS.jump) && grounded)
	{
		movespeed = 12
		crouchslipbuffer = 25
		state = states.tumble
		sprite_index = spr_player_crouchslip
		scr_sound_3d(sfx_dive, x, y)
		particle_create(x, y, particles.genericpoof, xscale, 1, spr_jumpdust)
	}
	
	if (scr_hitwall(x + xscale, y))
	{
		sprite_index = spr_player_suplexbump
		state = states.jump
		jumpstop = true
		hsp = 0
		movespeed = 0
		vsp = -5
		scr_sound_3d(sfx_splat, x, y)
		create_effect(x + (16 * xscale), y, spr_bumpeffect)
	}
	
	image_speed = 0.35
	switch (sprite_index)
	{
		case spr_player_suplexdash:
			if anim_ended()
				state = states.normal
			break;
	}
	
	if anim_ended() && input_check(INPUTS.dash) && sprite_index == spr_player_suplexdash
	{
		state = states.mach2
		sprite_index = spr_player_mach2
	}
	
	if P_MOVE != 0 && P_MOVE != xscale
	{
		if !grounded
		{
			var _snd = scr_sound_3d(sfx_rollgetup, x, y)
			audio_sound_set_track_position(_snd, 0.4)
			reset_anim(spr_player_suplexcancel)
			state = states.jump
		}
		else
			state = states.normal
		movespeed = 0
	}
	
	if state == states.normal
		dir = P_MOVE
	
	aftimg_timers.blur.do_it = true
}