// Pyro melee changes, combined into one trait.
// Axtinguisher HP refresh by Senni, some code adapted from Lizard of Oz's code.

characterTraitsClasses.push(class extends CharacterTrait
{
    weapon_melee = null;
    lastHitWasAxtinguisher = false;

    function CanApply()
    {
        return player.GetPlayerClass() == TF_CLASS_PYRO;
    }

    function OnApply()
    {
        weapon_melee = player.GetWeaponBySlot(TF_WEAPONSLOTS.MELEE);
        if (WeaponIs(weapon_melee, "powerjack"))
        {
            weapon_melee.AddAttribute("heal on kill", 0, -1);
            weapon_melee.AddAttribute("move speed bonus", 1.30, -1);
            weapon_melee.AddAttribute("dmg taken increased", 1, -1);
            weapon_melee.AddAttribute("damage penalty", 0.40, -1);
            weapon_melee.AddAttribute("provide on active", 1, -1);
        }
    }

    function OnDiscard()
    {
        if (weapon_melee && weapon_melee.IsValid())
        {
            weapon_melee.RemoveAttribute("heal on kill");
            weapon_melee.RemoveAttribute("move speed bonus");
            weapon_melee.RemoveAttribute("dmg taken increased");
            weapon_melee.RemoveAttribute("damage penalty");
            weapon_melee.RemoveAttribute("provide on active");
        }
    }

    // ---- Axtinguisher ----

    function OnDamageDealt(victim, params)
    {
        lastHitWasAxtinguisher = player != victim && WeaponIs(params.weapon, "axtinguisher");
    }

    function OnHurtDealtEvent(victim, params)
    {
        if (!lastHitWasAxtinguisher)
            return;

        // 190 or less is not a burning hit (Axtinguisher is included in the 100% crit boost for melees).
        // Above 190 is a burning hit, therefore give HP.
        if (params.damageamount > 190)
        {
            local newHealth = player.GetHealth() + player.GetMaxHealth() / 2.0;
            local maxOverheal = player.GetMaxHealth() * 1;
            player.SetHealth(clampCeiling(newHealth, maxOverheal));
        }
    }
});
