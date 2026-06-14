#using scripts\codescripts\struct;
#using scripts\shared\flag_shared;
#using scripts\shared\system_shared;
#using scripts\shared\array_shared;
#using scripts\shared\util_shared;
#using scripts\shared\laststand_shared;
#using scripts\shared\callbacks_shared;
#using scripts\shared\hud_shared;
#using scripts\shared\hud_message_shared;
#using scripts\shared\hud_util_shared;
#using scripts\shared\lui_shared;
#using scripts\shared\clientfield_shared;

#using scripts\zm\_zm_weapons;
#using scripts\zm\_zm_score;
#using scripts\zm\_zm_equipment;


#insert scripts\shared\shared.gsh;
#insert scripts\shared\version.gsh;

REGISTER_SYSTEM_EX("archipelago_core", &__init__, &__main__, undefined)

function __init__()
{
    // RK5 on spawn
    callback::on_spawned(&on_player_spawned);
}

function __main__()
{
    level thread patch_level();

}

function patch_level()
{
    mapName = GetDvarString( "mapname" );

    level flag::wait_till("initial_blackscreen_passed");

    if (mapName == "zm_moon")
    {
        level flag::init("rngmod_plates_teleported"); // Not stored as flag in map, so we will here
        level thread moon_patch_watch_plates();

        // Digger by Round 12
        level thread moon_patch_digger_rng();

        level.rngmod_box_rng = [];
        level.rngmod_box_rng[level.w_black_hole_bomb] = 0;
        level.rngmod_box_rng[level.w_quantum_bomb] = 0;
        level.rngmod_box_rng[level.w_microwavegun] = 0;

        level.rngmod_triple_odds_spins = 14;
        level.rngmod_double_odds_spins = 7;

        level.customrandomweaponweights = &customrandomweaponweights;
        level.func_magicbox_weapon_spawned = &moon_func_magicbox_weapon_spawned;
    }

    if (mapName == "zm_temple")
    {
        level.rngmod_box_rng = [];
        level.rngmod_box_rng[level.w_shrink_ray] = 0;

        level.rngmod_triple_odds_spins = 14;
        level.rngmod_double_odds_spins = 7;

        level.customrandomweaponweights = &customrandomweaponweights;
        level.func_magicbox_weapon_spawned = &temple_func_magicbox_weapon_spawned;
    }

    if (mapName == "zm_cosmodrome")
    {
        level.rngmod_thundergun = GetWeapon("thundergun");
        level.rngmod_raygun = GetWeapon("ray_gun");
        level.rngmod_raygun_mark2 = GetWeapon("raygun_mark2");
        level.rngmod_black_hole_bomb = GetWeapon("black_hole_bomb");
        level.rngmod_nesting_dolls = GetWeapon("nesting_dolls");

        level.rngmod_box_rng = [];
        level.rngmod_box_rng[level.rngmod_thundergun] = 0;
        level.rngmod_box_rng[level.rngmod_raygun] = 0;
        level.rngmod_box_rng[level.rngmod_raygun_mark2] = 0;
        level.rngmod_box_rng[level.rngmod_black_hole_bomb] = 0;
        level.rngmod_box_rng[level.rngmod_nesting_dolls] = 0;

        level.rngmod_triple_odds_spins = 14;
        level.rngmod_double_odds_spins = 7;

        level.customrandomweaponweights = &customrandomweaponweights;
        level.func_magicbox_weapon_spawned = &cosmodrome_func_magicbox_weapon_spawned;
    }
}

// Award RK5

function on_player_spawned()
{
    if (isdefined(level.super_ee_weapon))
    {
        self zm_weapons::weapon_give(level.super_ee_weapon, 0, 0, 1, 1);
    }

    // self zm_score::add_to_player_score(100000);
}



function moon_patch_digger_rng()
{
    while(true)
    {
        level waittill("between_round_over");
        if (level.round_number >= 12)
        {
            wait(2);
            if(level flag::exists("teleporter_used") && level flag::get("teleporter_used"))
            {
                continue;
            }
            if(level flag::get("digger_moving"))
            {
                continue;
            }
            wait(2);
            level flag::set("start_teleporter_digger");
            level thread util::clientnotify("Dz2e");
            wait(1);
            level notify("teleporter_vox_timer_stop");
            level thread moon_play_timer_vox("teleporter");
            return;
        }
    }
}

function moon_patch_watch_plates()
{
    level waittill("ctvg_tp_done");
    level flag::set("rngmod_plates_teleported");
}

function moon_play_timer_vox(digger_name)
{
    level endon("teleporter_vox_timer_stop");
    time_left = level.diggers_global_time;
    played180sec = 0;
	played120sec = 0;
	played60sec = 0;
	played30sec = 0;
	digger_start_time = gettime();
    while(time_left > 0)
	{
		curr_time = gettime();
		time_used = (curr_time - digger_start_time) / 1000;
		time_left = level.diggers_global_time - time_used;
		if(time_left <= 180 && !played180sec)
		{
			level thread play_mooncomp_vox("vox_mcomp_digger_start_", digger_name);
			played180sec = 1;
		}
		if(time_left <= 120 && !played120sec)
		{
			level thread play_mooncomp_vox("vox_mcomp_digger_start_", digger_name);
			played120sec = 1;
		}
		if(time_left <= 60 && !played60sec)
		{
			level thread play_mooncomp_vox("vox_mcomp_digger_time_60_", digger_name);
			played60sec = 1;
		}
		if(time_left <= 30 && !played30sec)
		{
			level thread play_mooncomp_vox("vox_mcomp_digger_time_30_", digger_name);
			played30sec = 1;
		}
		wait(1);
	}
}

function play_mooncomp_vox(alias, digger)
{
    if (!level.on_the_moon)
    {
        return;
    }
    num = 0; // Teleporter
    level.mooncomp_is_speaking = 1;
    level do_mooncomp_vox(alias + num);
    level.mooncomp_is_speaking = 0;
}

function do_mooncomp_vox(alias)
{
	players = getplayers();
	for(i = 0; i < players.size; i++)
	{
		if(players[i] zm_equipment::is_active(level.var_f486078e))
		{
			players[i] playsoundtoplayer(alias + "_f", players[i]);
		}
	}
	if(!isdefined(level.var_2ff0efb3))
	{
		return;
	}
	foreach(speaker in level.var_2ff0efb3)
	{
		playsoundatposition(alias, speaker.origin);
		wait(0.05);
	}
}

// Shangri-La / Temple Patches

function temple_patch_buttons()
{
	while(1)
	{
		if(level._sundial_buttons_pressed == level.players.size)
		{
			level._sundial_buttons_pressed = 4;
		}
		wait(0.05);
	}
}

function temple_patch_tiles()
{
	while(1)
	{
		if(level.players.size == 1)
		{
			if(isdefined(level.var_66c77de0))
			{
				level.var_d8ceed1b = level.var_66c77de0;
			}
			else if(isdefined(level.var_d8ceed1b))
			{
				level.var_66c77de0 = level.var_d8ceed1b;
			}
		}
		wait(0.05);
	}
}

function temple_patch_unknown()
{
	while(1)
	{
		if(level.var_a775df2e >= level.players.size - 1)
		{
			level.var_a775df2e = 3;
		}
		wait(0.05);
	}
}

// Box RNG Changes

// Adds extras to the pool when odds are higher
function customrandomweaponweights(a_keys)
{
    if (level.chest_moves > 0)
    {
        rng_keys = GetArrayKeys(level.rngmod_box_rng);
        foreach(w_weapon in rng_keys)
        {
            weap_rng = level.rngmod_box_rng[w_weapon];
            if (weap_rng > level.rngmod_triple_odds_spins)
            {
                // More than X spins without, add another to the item pool
                a_keys[a_keys.size] = w_weapon;
            }
            if (weap_rng > level.rngmod_double_odds_spins)
            {
                // More than X spins without, add another to the item pool
                a_keys[a_keys.size] = w_weapon;
                a_keys = array::randomize(a_keys);
            }
        }
    }

    return a_keys;
}

function moon_func_magicbox_weapon_spawned(w_weapon)
{
    // Weapon spawned, kill its rng adjustment
    if (isdefined(level.rngmod_box_rng[w_weapon]))
    {
        if (level.players.size == 1)
        {
            // For solo, do checks based on easter egg state
            plates_gersh_done = level flag::get("rngmod_plates_teleported");
            plates_qed_done = level flag::get("c_built");

            // Plates not teleported yet, don't reset Gersh odds
            if (!plates_gersh_done && w_weapon == level.w_black_hole_bomb)
            {
                return;
            }

            // Plates not QED'd yet, don't reset QED odds
            if (!plates_qed_done && w_weapon == level.w_quantum_bomb)
            {
                return;
            }
        }

        level.rngmod_box_rng[w_weapon] = 0;
    }
    else
    {
        if (level.chest_moves > 0)
        {
            // Increase weapon rng adjustment if no player has it
            if (!any_player_has_weapon_or_equipment(level.w_microwavegun))
            {
                level.rngmod_box_rng[level.w_microwavegun]++;
            }

            if (!any_player_has_weapon_or_equipment(level.w_quantum_bomb))
            {
                level.rngmod_box_rng[level.w_quantum_bomb]++;
            }

            if (!any_player_has_weapon_or_equipment(level.w_black_hole_bomb))
            {
                level.rngmod_box_rng[level.w_black_hole_bomb]++;
            }
        }
    }
}

function temple_func_magicbox_weapon_spawned(w_weapon)
{
    // Weapon spawned, kill its rng adjustment
    if (isdefined(level.rngmod_box_rng[w_weapon]))
    {
        level.rngmod_box_rng[w_weapon] = 0;
    }
    else
    {
        if (level.chest_moves > 0)
        {
            // Increase weapon rng adjustment if no player has it
            if (!any_player_has_weapon_or_equipment(level.w_shrink_ray))
            {
                level.rngmod_box_rng[level.w_shrink_ray]++;
            }
        }
    }
}

function cosmodrome_func_magicbox_weapon_spawned(w_weapon)
{
    // Weapon spawned, kill its rng adjustment
    if (isdefined(level.rngmod_box_rng[w_weapon]))
    {
        if (w_weapon == level.rngmod_raygun_mark2 || w_weapon == level.rngmod_raygun || w_weapon == level.rngmod_thundergun)
        {
            level.rngmod_box_rng[level.rngmod_raygun] = 0;
            level.rngmod_box_rng[level.rngmod_raygun_mark2] = 0;
            level.rngmod_box_rng[level.rngmod_thundergun] = 0;
        }
        level.rngmod_box_rng[w_weapon] = 0;
    }
    else
    {
        if (level.chest_moves > 0)
        {
            // Increase weapon rng adjustment if no player has it
            if (!any_player_has_weapon_or_equipment(level.rngmod_thundergun))
            {
                level.rngmod_box_rng[level.rngmod_thundergun]++;
            }

            if (!any_player_has_weapon_or_equipment(level.rngmod_raygun_mark2) && !any_player_has_weapon_or_equipment(level.rngmod_raygun))
            {
                level.rngmod_box_rng[level.rngmod_raygun]++;
                level.rngmod_box_rng[level.rngmod_raygun_mark2]++;
            }

            if (!any_player_has_weapon_or_equipment(level.rngmod_black_hole_bomb))
            {
                level.rngmod_box_rng[level.rngmod_black_hole_bomb]++;
            }

            if (level.players.size > 1 && !any_player_has_weapon_or_equipment(level.rngmod_nesting_dolls))
            {
                level.rngmod_box_rng[level.rngmod_nesting_dolls]++;
            }
        }
    }
}

function any_player_has_weapon_or_equipment(w_weapon)
{
    foreach (player in level.players)
    {
        if (player zm_weapons::has_weapon_or_upgrade(w_weapon))
        {
            return true;
        }
    }
    return false;
}
