//Copyright: Delfite (I don't care if you use this code. Open source stuff quite literally runs the world.)

// How long the Dalokohs Bar / Fishcake max health bonus lasts, in seconds (TF2's default is 30).
// Use -1 to make it last until death.
::DALOKOHS_BUFF_DURATION <- 60.0;

characterTraitsClasses.push(class extends CharacterTrait
{
	weapon_secondary = null;

	function CanApply()
	{
		return player.GetPlayerClass() == TF_CLASS_HEAVYWEAPONS
	}

	function OnApply()
	{
		weapon_secondary = player.GetWeaponBySlot(TF_WEAPONSLOTS.SECONDARY);


		if (WeaponIs(weapon_secondary, "shotgun"))
		{
			weapon_secondary.AddAttribute("damage bonus", 1.40, -1);
			weapon_secondary.AddAttribute("weapon spread bonus", 0.7, -1);
			weapon_secondary.AddAttribute("reload time decreased", 0.85, -1);
		}
		if (WeaponIs(weapon_secondary, "family_business"))
		{
			weapon_secondary.AddAttribute("weapon spread bonus", 0.7, -1);
			weapon_secondary.AddAttribute("damage penalty", 1.0, -1);
		}
		if (WeaponIs(weapon_secondary, "panic_attack"))
		{
			weapon_secondary.AddAttribute("weapon spread bonus", 0.6, -1);
			weapon_secondary.AddAttribute("damage penalty", 1.0, -1);
		}
		if (WeaponIs(weapon_secondary, "sandvich"))
		{
			// Delfite: Small Medkits: 60 health -> 90 health
			// Delfite: Medium Medkits: 150 health -> 225 health
			weapon_secondary.AddAttribute("health from packs increased", 1.50, -1);
		}
		if (WeaponIs(weapon_secondary, "buffalo_steak_sandvich"))
		{
			weapon_secondary.AddAttribute("energy buff dmg taken multiplier", 1.0, -1);
		}
		// if (weapon_secondaryIs(weapon_secondary, "second_banana"))
		// {

		// }
		player.Regenerate(true)
	}

	// Each bite of the bar makes TF2 add "hidden maxhealth non buffed" 50 to the player for a fixed 30 seconds.
	// We replace it with our own duration. The extra 0.01 is rounded away by the game, but tells our
	// version apart from TF2's, so every new bite is noticed once and the timer isn't refreshed for free.
	function OnTickAlive(timeDelta)
	{
		local bonus = player.GetCustomAttribute("hidden maxhealth non buffed", 0);
		if (bonus > 49.995 && bonus < 50.005)
			player.AddCustomAttribute("hidden maxhealth non buffed", 50.01, DALOKOHS_BUFF_DURATION);
	}

	function OnDiscard()
    {
        if (weapon_secondary && weapon_secondary.IsValid())
        {
            weapon_secondary.RemoveAttribute("health from packs increased");
            weapon_secondary.RemoveAttribute("energy buff dmg taken multiplier");
            weapon_secondary.RemoveAttribute("damage penalty");
        }
    }
});

