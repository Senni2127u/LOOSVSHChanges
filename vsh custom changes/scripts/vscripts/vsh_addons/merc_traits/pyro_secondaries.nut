// Pyro secondary changes, combined into one trait.
// Secondaries by Senni/Delfite, assistance from Bradasparky/Horiuchi.
// This script requires modification of weapons.nut to function.

characterTraitsClasses.push(class extends CharacterTrait
{
    weapon_secondary = null;
    damageAccumulated = 0;
    lastHitWasPrimary = false;

    function CanApply()
    {
        return player.GetPlayerClass() == TF_CLASS_PYRO;
    }

    function OnApply()
    {
        weapon_secondary = player.GetWeaponBySlot(TF_WEAPONSLOTS.SECONDARY);
        if (WeaponIs(weapon_secondary, "shotgun"))
        {
            weapon_secondary.AddAttribute("damage bonus", 1.40, -1);
            weapon_secondary.AddAttribute("weapon spread bonus", 0.70, -1);
            weapon_secondary.AddAttribute("reload time decreased", 0.85, -1);
        }
        if (WeaponIs(weapon_secondary, "reserve_shooter"))
        {
            weapon_secondary.AddAttribute("weapon spread bonus", 0.70, -1);
        }
        if (WeaponIs(weapon_secondary, "panic_attack"))
        {
            weapon_secondary.AddAttribute("weapon spread bonus", 0.6, -1);
            weapon_secondary.AddAttribute("damage penalty", 1.0, -1);
        }
        if (WeaponIs(weapon_secondary, "gas_passer"))
        {
            weapon_secondary.AddAttribute("explode_on_ignite", 1, -1);
            weapon_secondary.AddAttribute("single wep deploy time decreased", 0.85, -1);
            weapon_secondary.AddAttribute("switch from wep deploy time decreased", 0.85, -1);
            weapon_secondary.AddAttribute("item_meter_damage_for_full_charge", 800, -1);
        }
    }

    function OnDiscard()
    {
        if (weapon_secondary && weapon_secondary.IsValid())
        {
            weapon_secondary.RemoveAttribute("reload time decreased");
            weapon_secondary.RemoveAttribute("damage bonus");
            weapon_secondary.RemoveAttribute("weapon spread bonus");
            weapon_secondary.RemoveAttribute("damage penalty");
            weapon_secondary.RemoveAttribute("explode_on_ignite");
            weapon_secondary.RemoveAttribute("single wep deploy time decreased");
            weapon_secondary.RemoveAttribute("switch from wep deploy time decreased");
            weapon_secondary.RemoveAttribute("item_meter_damage_for_full_charge");
        }
    }

    // ---- Manmelter crit storage ----
    //Note this will add revenge crits to any weapon Pyro has, but for now, that's only the Manmelter.
    //If for some reason Valve adds a new weapon to Pyro with revenge crit storage, an if statement will need to be added to line 74.

    function OnDamageDealt(victim, params)
    {
        // Catch for all flamethrowers in weapons.nut override, including Dragon's Fury.
        lastHitWasPrimary = player != victim && WeaponIs(params.weapon, "any_flamethrower");
    }

    function OnHurtDealtEvent(victim, params)
    {
        if (lastHitWasPrimary)
        {
            damageAccumulated += params.damageamount;
            while (damageAccumulated >= 200)
            {
                AddPropInt(player, "m_Shared.m_iRevengeCrits", 2);
                damageAccumulated -= 200;
            }
        }
    }
});
