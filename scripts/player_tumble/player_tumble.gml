function player_tumble() // ball is in its own state, player_ball()
{
	hsp = xscale * movespeed;
	movespeed = clamp(movespeed, 2, 20);

	// 1. Crouch-slip friction
	if (sprite_index == spr_player_crouchslip)
	{
		movespeed -= 0.25;
		if (movespeed <= 2)
		{
			state = states.crouch;
			exit;
		}
	}

	// 2. Air Dive & Dive Bounce
	if (!grounded && sprite_index != spr_player_dive && sprite_index != spr_player_crouchslip)
	{
		vsp = 10;
		sprite_index = spr_player_dive;
		scr_sound_3d_pitched(sfx_dive, x, y, 1.3, 1.315);
	}
	else if (grounded && sprite_index == spr_player_dive)
	{
		railmovespeed = 0;
		jumpstop = true;
		vsp = -11;
		sprite_index = spr_player_mach2jump;
		scr_sound_3d(sfx_bounce, x, y);
		scr_sound_3d(sfx_jump, x, y);
		state = states.mach2;
		exit;
	}

	// 3. Dive-to-Groundpound Cancel
	if (sprite_index == spr_player_dive && input_buffers.jump > 0)
	{
		input_buffers.jump = 0;
		sprite_index = spr_player_bodyslamstart;
		state = states.groundpound;
		vsp = -6;
		dir = xscale;
		exit;
	}

	// 4. Slow down to normal
	if (movespeed <= 2)
	{
		state = states.normal;
		exit;
	}

	// 5. Roll / Air-Roll Sprite Handling
	if (sprite_index == spr_player_mach2jump && grounded)
		sprite_index = spr_player_machroll;

	if (sprite_index == spr_player_machroll && movespeed > 12)
		reset_anim_on_end(spr_player_backslide);

	if (sprite_index == spr_player_machroll && !grounded)
		sprite_index = spr_player_mach2jump;

	// 6. Wall Bump
	if (state != states.groundpound && scr_hitwall(x + xscale, y))
	{
		hsp = 0;
		movespeed = 0;
		state = states.bump;
		reset_anim(spr_player_wallsplat);
		scr_sound_3d(sfx_splat, x, y);
		exit;
	}

	// 7. Ground Particles
	if (grounded && vsp >= 0)
	{
		jumpstop = false;
		if (particle_timer <= 0)
		{
			create_effect(x, y, spr_dashcloud).image_xscale = xscale;
			particle_timer = 10;
		}
		else
			particle_timer--;
	}

	if (crouchslipbuffer > 0)
		crouchslipbuffer--;

	// 8. Uncrouch / Getup Transitions
	if (!input_direction_check(INPUTS.down) && grounded && vsp >= 0 && state != states.bump && scr_can_uncrouch() && crouchslipbuffer <= 0 && sprite_index != spr_player_crouchslip)
	{
		if (input_check(INPUTS.dash))
		{
			state = (movespeed >= 12) ? states.mach3 : states.mach2;
			reset_anim(spr_player_rollgetup);
			scr_sound_3d_on(myemitter, sfx_rollgetup);
		}
		else
		{
			if (movespeed > 6)
			{
				state = states.slide;
				reset_anim(spr_player_machslidestart);
			}
			else
			{
				state = states.normal;
			}
		}
		exit;
	}

	// 9. Dive Gravity & Animation Speed
	if (sprite_index == spr_player_dive)
		vsp = 10;

	var is_rolling_spr = (sprite_index == spr_player_crouchslip || sprite_index == spr_player_machroll || sprite_index == spr_player_ball);
	image_speed = is_rolling_spr ? (abs(movespeed) / 15) : 0.35;

	if (sprite_index == spr_player_backslide && anim_ended())
		reset_anim(spr_player_backslide_loop);

	aftimg_timers.blur.do_it = true;
}
