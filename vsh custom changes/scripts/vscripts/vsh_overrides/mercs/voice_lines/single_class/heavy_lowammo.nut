//=========================================================================
//Copyright LizardOfOz.
//
//Credits:
//  LizardOfOz - Programming, game design, promotional material and overall development. The original VSH Plugin from 2010.
//  Maxxy - Saxton Hale's model imitating Jungle Inferno SFM; Custom animations and promotional material.
//  Velly - VFX, animations scripting, technical assistance.
//  JPRAS - Saxton model development assistance and feedback.
//  MegapiemanPHD - Saxton Hale and Gray Mann voice acting.
//  James McGuinn - Mercenaries voice acting for custom lines.
//  Yakibomb - give_tf_weapon script bundle (used for Hale's first-person hands model).
//  Phe - game design assistance.
//=========================================================================

PrecacheArbitrarySound("heavy.low_ammo")

characterTraitsClasses.push(class extends CustomVoiceLine
{
    tickInverval = 0.5;
    wentAbove100 = true;

    function CanApply()
    {
        return player.GetPlayerClass() == TF_CLASS_HEAVY;
    }

    function OnTickAlive(timeDelta)
    {
        local minigunAmmo = GetPropIntArray(player, "m_iAmmo", 1);
        // Since the December 2026 TF2 update, scripts can't read m_iAmmo and this always returns -1,
        // which made the line play on spawn. Skip the check when the ammo can't be read.
        if (minigunAmmo < 0)
            return;
        if (minigunAmmo >= 100)
            wentAbove100 = true;
        if (minigunAmmo < 50 && wentAbove100)
        {
            wentAbove100 = false;
            EmitPlayerVO(player, "low_ammo");
        }
    }
});