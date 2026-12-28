::is_thorne <- GetMapName().find("vsh_thorne") == 0;

this.Include <- function(path)
{
	if (is_thorne)
	{
		IncludeScript("vssaxtonhale/" + path);
		return;
	}

	switch (path)
	{
		case "give_tf_weapon/_util.nut":
		case "give_tf_weapon/SwitchToBest().nut":
		case "give_tf_weapon/GiveWeapon().nut":
		case "give_tf_weapon/GetWeapon().nut":
		case "give_tf_weapon/GetWeaponTable().nut": 
		case "/mercs/voice_lines/single_class/heavy_lowammo.nut": //All of these are the result of fixing a bad patch from Valve on December 16th, 2026, If Valve would stop breaking shit the community has to then fix, that'd be nice.


		case "__lizardlib/weapons.nut":
		case "__lizardlib/game_events.nut":
		case "__lizardlib/character_trait.nut":
		case "/_gamemode/boss_queue.nut":
		case "/bosses/saxton_hale/abilities/saxton_punch.nut":
		case "/bosses/saxton_hale/abilities/sweeping_charge.nut": 
		case "/mercs/merc_traits/single_class/demo_boots.nut":
		case "/mercs/merc_traits/single_class/demo_shield.nut":
		case "/mercs/merc_traits/single_class/pyro_powerjack.nut":
		case "/mercs/merc_traits/single_class/engineer_sentry.nut":
		case "/mercs/merc_traits/single_class/demo_jumper_ammo.nut":
		case "/mercs/merc_traits/single_class/medic_resistance.nut":
		case "/mercs/merc_traits/single_class/spy_backstab.nut": //Has to be loaded prior to Soldier's Market Gardener, it uses the backstab mechanic.
		// case "/mercs/merc_traits/single_class/soldier_market_gardener.nut":
		case "/mercs/merc_traits/single_class/heavy_received_knockback.nut":
		case "/mercs/merc_traits/all_class/melee_buffs.nut":
		case "/mercs/voice_lines/all_class/silent_tie.nut":

        // Dummy case to catch all of the above, add more if you wish
        // Make sure the dir matches the original path. Ex: "/mercs/..." as opposed to "mercs/..."
		case "fallthrough":
        {
            // Slice the / down here so it includes properly (might not be necessary)
            if (path[0] == '/')
                path = path.slice(1);

            // Uncomment the print below to verify in console that
            // all the files that SHOULD be included, are included

    		//printl("Including: vsh_overrides/" + path + "\n");
            IncludeScript("vsh_overrides/" + path);
            return;
        }
	}

	IncludeScript("vssaxtonhale/" + path);
}
