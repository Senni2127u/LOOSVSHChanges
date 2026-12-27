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

::SetNextBossByEntity <- function(playerEnt)
{
    SetPersistentVar("next_boss", playerEnt.entindex());
}

::SetNextBossByEntityIndex <- function(playerEntIndex)
{
    SetPersistentVar("next_boss", playerEntIndex);
}

::SetNextBossByUserId <- function(userId)
{
    local playerEnt = GetPlayerFromUserID(userId);
    SetPersistentVar("next_boss", playerEnt.entindex());
}

// If fewer than this many players are opted in, random opted out players are added
// to that round's pool until it reaches this size.
::BOSS_QUEUE_MIN_POOL <- 2;

// Opt outs are saved to tf/scriptdata/ so they carry over between maps.
// VScript can't read files over 16 KB, so the oldest opt outs are dropped before it gets that big.
::BOSS_QUEUE_OPTOUT_FILE <- "vsh_boss_optouts.txt";
::BOSS_QUEUE_OPTOUT_MAX_BYTES <- 15000;

// Chat commands: !optout, !optin, !bossqueue (shows your current status)

// Returns null if there's no file yet
::ReadBossOptOutFile <- function()
{
    local contents = FileToString(BOSS_QUEUE_OPTOUT_FILE);
    if (contents == null)
        return null;
    local optOuts = [];
    foreach (line in split(contents, "\n"))
    {
        local id = strip(line);
        if (id.len() > 0)
            optOuts.push(id);
    }
    return optOuts;
}

// Steam IDs of opted out players, oldest opt out first. Read from the file once per map.
::GetBossOptOuts <- function()
{
    local optOuts = GetPersistentVar("boss_opt_outs");
    if (optOuts == null)
    {
        optOuts = ReadBossOptOutFile();
        if (optOuts == null)
            optOuts = [];
        SetPersistentVar("boss_opt_outs", optOuts);
    }
    return optOuts;
}

::GetBossQueueId <- function(player)
{
    return NetProps.GetPropString(player, "m_szNetworkIDString");
}

::IsOptedOutOfBoss <- function(player)
{
    return GetBossOptOuts().find(GetBossQueueId(player)) != null;
}

::SetOptedOutOfBoss <- function(player, isOptedOut)
{
    // Re-read the file first, in case another server sharing this folder has changed it
    local optOuts = ReadBossOptOutFile();
    if (optOuts == null)
        optOuts = GetBossOptOuts();

    local id = GetBossQueueId(player);
    local oldIndex = optOuts.find(id);
    if (oldIndex != null)
        optOuts.remove(oldIndex);
    if (isOptedOut)
        optOuts.push(id);

    local size = 0;
    foreach (entry in optOuts)
        size += entry.len() + 1;
    while (size > BOSS_QUEUE_OPTOUT_MAX_BYTES)
    {
        size -= optOuts[0].len() + 1;
        optOuts.remove(0);
    }

    SetPersistentVar("boss_opt_outs", optOuts);
    local contents = "";
    foreach (entry in optOuts)
        contents += entry + "\n";
    StringToFile(BOSS_QUEUE_OPTOUT_FILE, contents);
}

::BossQueueMessage <- function(player, text)
{
    ClientPrint(player, 3, "\x07FFD700[VSH]\x01 " + text); // 3 = HUD_PRINTTALK
}

function OnGameEvent_player_say(params)
{
    local command = strip(params.text).tolower();
    if (command != "!optout" && command != "!optin" && command != "!bossqueue")
        return;
    local player = GetPlayerFromUserID(params.userid);
    if (!IsValidClient(player))
        return;

    // vsh.nut registers event callbacks twice, so ignore a repeat of the same message
    local lastSay = GetPersistentVar("boss_queue_last_say");
    if (lastSay != null && lastSay[0] == params.userid && lastSay[1] == Time())
        return;
    SetPersistentVar("boss_queue_last_say", [params.userid, Time()]);

    // Without a real Steam ID (still connecting to Steam, or a LAN server) there's nothing to save
    if (GetBossQueueId(player).find("[U:") != 0)
    {
        BossQueueMessage(player, "Your Steam ID isn't available yet. Please try again in a moment.");
        return;
    }

    if (command != "!bossqueue")
        SetOptedOutOfBoss(player, command == "!optout");

    if (IsOptedOutOfBoss(player))
        BossQueueMessage(player, "You are opted out of playing as the boss. You may still be picked if too few players are opted in. Type !optin to rejoin.");
    else
        BossQueueMessage(player, "You are in the boss queue. Type !optout to leave it.");
}

::PickRandomFrom <- function(list)
{
    return list[RandomInt(0, list.len() - 1)];
}

// Opted out players in the order they should be drafted:
// never played as the boss first (in random order), then the least recent boss.
::GetBossDraftOrder <- function(optedOut, playedAsBossAlready)
{
    local pool = clone optedOut;
    local order = [];
    while (pool.len() > 0)
    {
        local index = RandomInt(0, pool.len() - 1);
        order.push(pool[index]);
        pool.remove(index);
    }

    local result = [];
    foreach (player in order)
        if (playedAsBossAlready.find(player) == null)
            result.push(player);
    foreach (played in playedAsBossAlready)
        if (order.find(played) != null)
            result.push(played);
    return result;
}

::PickNextBoss <- function(playedAsBossAlready)
{
    local optedIn = [];
    local optedOut = [];
    foreach (player in GetValidPlayers())
        (IsOptedOutOfBoss(player) ? optedOut : optedIn).push(player);

    // Not enough volunteers: draft some of the opted out players
    if (optedIn.len() < BOSS_QUEUE_MIN_POOL && optedOut.len() > 0)
    {
        local lastBoss = playedAsBossAlready.len() > 0 ? playedAsBossAlready.top() : null;

        // Never override opt outs two rounds in a row while there's a volunteer
        if (optedIn.len() > 0 && optedOut.find(lastBoss) != null)
            return PickRandomFrom(optedIn);

        local pool = clone optedIn;
        foreach (player in GetBossDraftOrder(optedOut, playedAsBossAlready))
        {
            if (pool.len() >= BOSS_QUEUE_MIN_POOL)
                break;
            pool.push(player);
        }

        local lastBossIndex = pool.find(lastBoss);
        if (lastBossIndex != null && pool.len() > 1)
            pool.remove(lastBossIndex);
        return PickRandomFrom(pool);
    }

    if (RandomInt(1, 10) == 1) //We leave a small chance for a completely random selection
        return PickRandomFrom(optedIn);

    local candidates = [];
    foreach (player in optedIn)
        if (playedAsBossAlready.find(player) == null)
            candidates.push(player);
    if (candidates.len() > 0)
        return PickRandomFrom(candidates);

    // Everyone in the queue has had a turn: let the ones who waited the longest go again
    foreach (played in playedAsBossAlready)
        if (optedIn.find(played) != null)
            candidates.push(played);
    candidates.resize(clampCeiling(6, (candidates.len() + 1) / 2));
    foreach (player in candidates)
        playedAsBossAlready.remove(playedAsBossAlready.find(player));
    return PickRandomFrom(candidates);
}

function ProgressBossQueue()
{
    try
    {
        // Set by SetNextBossBy*. An explicit choice ignores opt outs.
        local nextBossIndex = GetPersistentVar("next_boss", null);
        if (nextBossIndex != null)
        {
            SetPersistentVar("next_boss", null);
            local nextBossPlayer = PlayerInstanceFromIndex(nextBossIndex);
            if (IsValidPlayer(nextBossPlayer))
                return nextBossPlayer;
        }

        // Oldest boss first, most recent last. Players who left are dropped.
        local playedAsBossAlready = [];
        foreach (played in GetPersistentVar("played_as_boss", []))
            if (IsValidClient(played))
                playedAsBossAlready.push(played);
        SetPersistentVar("played_as_boss", playedAsBossAlready);

        local newBossPlayer = PickNextBoss(playedAsBossAlready);

        local oldIndex = playedAsBossAlready.find(newBossPlayer);
        if (oldIndex != null)
            playedAsBossAlready.remove(oldIndex);
        playedAsBossAlready.push(newBossPlayer);

        if (IsOptedOutOfBoss(newBossPlayer))
            BossQueueMessage(newBossPlayer, "Your boss opt-out was overridden this round due to a lack of players in the boss queue. You are still opted out for future rounds.");
        return newBossPlayer;
    }
    catch(e)
    {
        printl("[VSH] Boss queue error, picking a random player: " + e);
        try
        {
            return GetValidPlayers()[RandomInt(0, GetValidPlayers().len() - 1)];
        }
        catch(e1)
        {
            return GetValidClients()[RandomInt(0, GetValidClients().len() - 1)];
        }
    }
}
