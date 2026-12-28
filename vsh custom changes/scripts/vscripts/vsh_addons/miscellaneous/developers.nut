//"This is a mousekatool thing that will help us later."

// Unusual effect ids. Any cosmetic unusual id works here.
local COMMUNITY_SPARKLE = 4;
local SUNBEAMS = 17;

// effect:   unusual effect worn on the head, comes with the bonus weapon attributes. null = neither.
// haleAttr: attribute added to Hale's fists when this person is Hale.
local developers = {
    ["[U:1:381254366]"]  = { effect = SUNBEAMS,          haleAttr = "turn to gold" },       // Senni
    ["[U:1:61845546]"]   = { effect = COMMUNITY_SPARKLE, haleAttr = "turn to gold" },       // LizardOfOz
    ["[U:1:1144504997]"] = { effect = COMMUNITY_SPARKLE, haleAttr = "turn to gold" },       // Lanko
    ["[U:1:346103890]"]  = { effect = null,              haleAttr = "ragdolls become ash" } // Delfite
};
local playerEffects = {};

local GetDeveloper = function(player)
{
    local steamid = NetProps.GetPropString(player, "m_szNetworkIDString");
    return steamid in developers ? developers[steamid] : null;
};

local RemoveEffect = function(player)
{
    local idx = player.entindex();
    if (!(idx in playerEffects))
        return;

    if (playerEffects[idx].IsValid())
        playerEffects[idx].Destroy();
    delete playerEffects[idx];
};

local GiveEffect = function(player, effect)
{
    RemoveEffect(player);

    local useHat = effect != COMMUNITY_SPARKLE;

    local wearable = SpawnEntityFromTable("tf_wearable", { rendermode = 1, renderamt = 0 }); // Fully transparent.
    wearable.SetModelSimple(useHat ? "models/player/items/demo/crown.mdl" : "models/empty.mdl");
    NetProps.SetPropBool(wearable, "m_bValidatedAttachedEntity", true);
    NetProps.SetPropBool(wearable, "m_AttributeManager.m_Item.m_bInitialized", true);
    NetProps.SetPropInt(wearable, "m_fEffects", useHat ? 17 : 16); // 1 = bone merge, 16 = no shadow.
    wearable.SetOwner(player);
    wearable.AddAttribute("attach particle effect", effect, -1);
    wearable.AcceptInput("SetParent", "!activator", player, null);
    if (!useHat)
        wearable.AcceptInput("SetParentAttachment", "head", null, null);

    playerEffects[player.entindex()] <- wearable;
};

local AddAttributes = function(player)
{
    local weapon = player.GetWeaponBySlot(TF_WEAPONSLOTS.PRIMARY);
    if (!weapon)
        return;

    weapon.AddAttribute("building cost reduction", 0.50, -1);
    weapon.AddAttribute("SET BONUS: dmg from sentry reduced", 0.01, -1);
    weapon.AddAttribute("increase player capture value", 2, -1);
    weapon.AddAttribute("SPELL: Halloween pumpkin explosions", 1, -1);
    weapon.AddAttribute("SPELL: Halloween green flames", 1, -1);
    weapon.AddAttribute("SPELL: Halloween death ghosts", 1, -1);
};

AddListener("death", 0, function(attacker, victim, params)
{
    RemoveEffect(victim);
});

AddListener("spawn", 0, function(player, params)
{
    local dev = GetDeveloper(player);
    if (!dev || !dev.effect)
        return;

    // These players may have joined spectator/been dead before being put on a team.
    if (player.GetTeam() == TEAM_SPECTATOR || !player.IsAlive())
        return;

    GiveEffect(player, dev.effect);
    AddAttributes(player);
});

//This override allows you to add any attribute to Hale's fists. -Delfite
local haleFists = ::TF_CUSTOM_WEAPONS_REGISTRY["Hale's Own Fists"];
local oldHaleWeaponFunc = haleFists.func;

haleFists.func = function(weapon, player)
{
    oldHaleWeaponFunc(weapon, player);

    local dev = GetDeveloper(player);
    if (!dev)
        return;

    weapon.AddAttribute(dev.haleAttr, 1, -1);

    // Becoming Hale removes all wearables (ClearPlayerWearables), including the effect given on spawn.
    // The fists are given right after that, so put the effect back here.
    if (dev.effect)
        GiveEffect(player, dev.effect);
};
