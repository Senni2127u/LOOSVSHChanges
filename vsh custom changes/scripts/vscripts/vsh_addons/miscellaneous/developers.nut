//"This is a mousekatool thing that will help us later."

// sparkle:  gets the sparkle effect and bonus weapon attributes on spawn.
// haleAttr: attribute added to Hale's fists when this person is Hale.
local developers = {
    ["[U:1:381254366]"]  = { sparkle = true,  haleAttr = "turn to gold" },       // Senni
    ["[U:1:61845546]"]   = { sparkle = true,  haleAttr = "turn to gold" },       // LizardOfOz
    ["[U:1:1144504997]"] = { sparkle = true,  haleAttr = "turn to gold" },       // Lanko
    ["[U:1:346103890]"]  = { sparkle = false, haleAttr = "ragdolls become ash" } // Delfite
};
local playerParticles = {};

// These are local so they still resolve when called from another scope (e.g. the weapon code).
local GetDeveloper = function(player)
{
    local steamid = NetProps.GetPropString(player, "m_szNetworkIDString");
    return steamid in developers ? developers[steamid] : null;
};

local RemoveSparkle = function(player)
{
    local idx = player.entindex();
    if (!(idx in playerParticles))
        return;

    if (playerParticles[idx].IsValid())
        playerParticles[idx].Destroy();
    delete playerParticles[idx];
};

local GiveSparkle = function(player)
{
    RemoveSparkle(player);

    local particle = SpawnEntityFromTable("info_particle_system",
    {
        origin = player.GetOrigin(),
        effect_name = "community_sparkle",
        start_active = true
    });
    particle.AcceptInput("SetParent", "!activator", player, null);
    particle.AcceptInput("SetParentAttachment", "head", null, null);

    playerParticles[player.entindex()] <- particle;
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
    RemoveSparkle(victim);
});

AddListener("spawn", 0, function(player, params)
{
    local dev = GetDeveloper(player);
    if (!dev || !dev.sparkle)
        return;

    // These players may have joined spectator/been dead before being put on a team.
    if (player.GetTeam() == TEAM_SPECTATOR || !player.IsAlive())
        return;

    GiveSparkle(player);
    AddAttributes(player);
});

//This override allows you to add any attribute to Hale's fists. -Delfite
local haleFists = ::TF_CUSTOM_WEAPONS_REGISTRY["Hale's Own Fists"];
local oldHaleWeaponFunc = haleFists.func;

haleFists.func = function(weapon, player)
{
    oldHaleWeaponFunc(weapon, player);

    local dev = GetDeveloper(player);
    if (dev)
        weapon.AddAttribute(dev.haleAttr, 1, -1);
};
