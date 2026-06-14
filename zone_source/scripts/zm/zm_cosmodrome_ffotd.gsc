#using scripts\codescripts\struct;
#using scripts\shared\flag_shared;
#using scripts\zm\zm_cosmodrome_eggs;

#namespace zm_cosmodrome_ffotd;

function autoexec init()
{
	level waittill("start_zombie_round_logic");
	patch_switches_pressed();
	patch_lander_movement();
	wait(0.05);
	level.black_hole_bomb_loc_check_func = &patch_nesting_dolls;
}

function patch_switches_pressed()
{
	level flag::wait_till("rerouted_power");
	a_switches = struct::get_array("sync_switch_start", "targetname");
	switches_pressed = 0;
	while(!level flag::get("switches_synced"))
	{
		foreach(s_switch in a_switches)
		{
			if(isdefined(s_switch.pressed) && s_switch.pressed)
			{
				switches_pressed++;
			}
		}
		if(switches_pressed == level.players.size)
		{
			foreach(s_switch in a_switches)
			{
				s_switch.pressed = 1;
			}
		}
		switches_pressed = 0;
		wait(0.05);
	}
}

function patch_lander_movement()
{
	level flag::wait_till("pressure_sustained");
	lander = GetEnt("lander", "targetname");
	while(!level flag::get("passkey_confirmed"))
	{
		level waittill("lander_launched");
		if(level.players.size == 1)
		{
			if(lander.called)
			{
				start = lander.depart_station;
				dest = lander.station;
				letter = level.var_8093285f[start][dest];
				model = level.var_46651379[letter];
				lander thread award_lander_letter(letter, model);
			}
		}
		level flag::wait_till("lander_grounded");
	}
}

function award_lander_letter(letter, model)
{
	level endon("lander_grounded");
	while(1)
	{
		if(DistanceSquared(model.origin, self.origin) < 32000)
		{
			break;
		}
		wait(0.05);
	}
	level flag::set("letter_acquired");
	playsoundatposition("zmb_powerup_grabbed", model.origin);
	model ghost();
	if(letter == level.var_ce30083b[level.var_4a825f7])
	{
		level.var_4a825f7++;
		if(level.var_4a825f7 == level.var_ce30083b.size)
		{
			level flag::set("passkey_confirmed");
		}
	}
	else
	{
		level.var_4a825f7 = 0;
	}
}

function patch_nesting_dolls(grenade, model, info)
{
	if(isdefined(level.var_81ac6ac4) && grenade istouching(level.var_81ac6ac4))
	{
		trig = spawn("trigger_damage", grenade.origin, 0, 15, 72);
		grenade thread namespace_f23e8c1a::function_61f25aa1(trig);
		if(level.players.size == 1)
		{
			trig thread do_nesting_dolls_damage();
		}
	}
	return 0;
}

function do_nesting_dolls_damage()
{
	wait(0.05);
	self notify("damage", 1, level.players[0], undefined, undefined, undefined, undefined, undefined, undefined, GetWeapon("nesting_dolls"));
}

function main_start()
{
}

function main_end()
{
	spawncollision("collision_player_64x64x256", "collider", (189.68, 666.753, -208), VectorScale((0, 1, 0), 45.4));
	spawncollision("collision_player_wall_64x64x10", "collider", (-48, 1135, -454), VectorScale((0, 1, 0), 270));
	spawncollision("collision_player_wall_64x64x10", "collider", (-48, 1135, -390), VectorScale((0, 1, 0), 270));
	spawncollision("collision_player_wall_64x64x10", "collider", (-48, 1135, -334), VectorScale((0, 1, 0), 270));
	spawncollision("collision_player_wall_64x64x10", "collider", (-104, 1135, -454), VectorScale((0, 1, 0), 270));
	spawncollision("collision_player_wall_64x64x10", "collider", (-104, 1135, -390), VectorScale((0, 1, 0), 270));
	spawncollision("collision_player_wall_64x64x10", "collider", (-104, 1135, -334), VectorScale((0, 1, 0), 270));
	spawncollision("collision_player_wall_512x512x10", "collider", (-1803.5, 1895, 333), (0, 0, 0));
	spawncollision("collision_player_wall_512x512x10", "collider", (-1815.5, 1743, 333), (0, 0, 0));
	spawncollision("collision_player_wall_512x512x10", "collider", (-1822.5, 1881, 333), (0, 0, 0));
	spawncollision("collision_player_wall_512x512x10", "collider", (-1822.5, 1755, 333), (0, 0, 0));
	spawncollision("collision_player_wedge_32x256", "collider", (-1541, 1648, 156), VectorScale((0, 1, 0), 180));
	spawncollision("collision_player_wall_512x512x10", "collider", (-1303.83, 1560.5, 353), VectorScale((0, 1, 0), 111.398));
	spawncollision("collision_player_wall_512x512x10", "collider", (-1254, 1717.5, 353), (0, 0, 0));
	spawncollision("collision_player_wall_512x512x10", "collider", (-883, 2232, 5), (0, 0, 0));
	spawncollision("collision_player_wall_256x256x10", "collider", (-883, 1728, -44), (0, 0, 0));
	spawncollision("collision_player_wall_512x512x10", "collider", (158, 2172, 5), (0, 0, 0));
	spawncollision("collision_player_ramp_256x24", "collider", (151, 1768, -40), (270, 82.546, 97.454));
	spawncollision("collision_player_ramp_256x24", "collider", (151, 1738, -40), (270, 82.546, 97.454));
	spawncollision("collision_player_64x64x256", "collider", (-742.002, 866.631, 348), VectorScale((0, 1, 0), 334.8));
	spawncollision("collision_player_64x64x256", "collider", (-760.949, 1008.22, 460.75), VectorScale((0, 1, 0), 334.2));
	spawncollision("collision_player_wall_256x256x10", "collider", (84, -173.5, -44), VectorScale((0, 1, 0), 270));
	e_temp = spawncollision("collision_clip_wall_128x128x10", "collider", (-72, 1136, -421.5), VectorScale((0, 1, 0), 270));
	e_temp disconnectpaths();
	spawncollision("collision_clip_wall_128x128x10", "collider", (-72, 1136, -373.5), VectorScale((0, 1, 0), 270));
}

