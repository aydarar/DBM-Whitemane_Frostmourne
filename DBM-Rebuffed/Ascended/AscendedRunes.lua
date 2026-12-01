local mod	= DBM:NewMod("RebuffedAscended", "DBM-Rebuffed", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261105120000")
mod.noStatistics = true

-- Rebuffed Ascended I/II/III dungeons. Every hostile creature carries a rune aura (damage/health and, for most runes, a
-- mechanic with its own cooldown per creature).
-- Per-creature cooldowns (30 s, Blood 60 s; 35% proc on I/II, 100% on III) are not timed: in packs they are noise.
-- All ids are custom Rebuffed spells except Permafrost 68786 (also Garfrost's) and the Mirror Image summons 58831/58833/58834
-- (also the player mage's), which are filtered below.
mod:RegisterEvents(
	"SPELL_AURA_APPLIED 80964 80963 80962 80959 68786 80953 80974 80975 80954 80976 80977 80955 80978 80979 80956 80980 80981 80957 80983 80984 80958 80985 80986 80987 80988",
	"SPELL_AURA_APPLIED_DOSE 68786",
	"SPELL_AURA_REMOVED 80964 80963 80962",
	"SPELL_PERIODIC_DAMAGE 80959",
	"SPELL_CAST_SUCCESS 80960",
	"SPELL_SUMMON 58831 58833 58834",
	"UNIT_AURA player",
	"PLAYER_TARGET_CHANGED",
	"UPDATE_MOUSEOVER_UNIT",
	"ZONE_CHANGED_NEW_AREA"
)

local warnAscended				= mod:NewAnnounce("WarnAscended", 1, "Interface\\Icons\\Spell_Holy_Rune")
local warnGlaciate				= mod:NewAnnounce("WarnGlaciate", 2, "Interface\\Icons\\Spell_Frost_Glacier", false)

-- Plague (Culling of Stratholme): You're Infected! 80964, 60 s Disease, kills the carrier when it expires
local specWarnInfectedYou		= mod:NewSpecialWarning("SpecWarnInfectedYou", nil, nil, nil, 4, nil, nil, "Interface\\Icons\\Spell_Shadow_AbominationExplosion")
local specWarnInfectedSoon		= mod:NewSpecialWarning("SpecWarnInfectedSoon", nil, nil, nil, 4, nil, nil, "Interface\\Icons\\Spell_Shadow_AbominationExplosion")
local specWarnInfectedCure		= mod:NewSpecialWarning("SpecWarnInfectedCure", "RemoveDisease", nil, nil, 2, nil, nil, "Interface\\Icons\\Spell_Holy_NullifyDisease")
-- Frost (Utgarde Keep, Utgarde Pinnacle): Glaciate 80963 (4 s, on the mob's victim) drops Icy Path 80959 (1 yd, 10 s, 4% max HP / 2 s, -49% speed, Permafrost 68786 per tick)
local specWarnIcyPath			= mod:NewSpecialWarning("SpecWarnIcyPath", nil, nil, nil, 3, nil, nil, "Interface\\Icons\\Spell_Frost_IceShards")
local specWarnGlaciateYou		= mod:NewSpecialWarning("SpecWarnGlaciateYou", "-Tank", nil, nil, 2, nil, nil, "Interface\\Icons\\Spell_Frost_Glacier")
local specWarnGlaciateTank		= mod:NewSpecialWarning("SpecWarnGlaciateTank", "Tank", nil, nil, 1, nil, nil, "Interface\\Icons\\Spell_Frost_Glacier")
local specWarnPermafrost		= mod:NewSpecialWarning("SpecWarnPermafrost", nil, nil, nil, 1, nil, nil, "Interface\\Icons\\Spell_Frost_Frostbrand")
local specWarnPermafrostDispel	= mod:NewSpecialWarning("SpecWarnPermafrostDispel", false, nil, nil, 1, nil, nil, "Interface\\Icons\\Spell_Holy_DispelMagic")
-- Shadow (Azjol-Nerub, Ahn'kahet): Web Wrap 80962, 10 s stun; the web (creature 89900) frees the player when killed
local specWarnWebWrap			= mod:NewSpecialWarning("SpecWarnWebWrap", "Dps", nil, nil, 2, nil, nil, "Interface\\Icons\\Spell_Nature_Web")
local specWarnWebWrapTank		= mod:NewSpecialWarning("SpecWarnWebWrapTank", "Healer", nil, nil, 2, nil, nil, "Interface\\Icons\\Spell_Nature_Web")
local specWarnWebWrapYou		= mod:NewSpecialWarning("SpecWarnWebWrapYou", nil, nil, nil, 1, nil, nil, "Interface\\Icons\\Spell_Nature_Web")
-- Blood (Drak'Tharon Keep, Gundrak): Blood of the Loa 80960, 7 yd pool at the mob for 30 s, mobs in it heal 100% of damage dealt
local specWarnBloodPool			= mod:NewSpecialWarning("SpecWarnBloodPool", "Tank", nil, nil, 1, nil, nil, "Interface\\Icons\\Spell_Shadow_LifeDrain")
-- Arcane (Nexus, Oculus, Violet Hold): hostile Mirror Image 31216, 1 HP, skipped by AoE, 30 s
local specWarnMirrorImage		= mod:NewSpecialWarning("SpecWarnMirrorImage", "Dps", nil, nil, 1, nil, nil, "Interface\\Icons\\Spell_Magic_LesserInvisibilty")
-- Titan (Halls of Stone, Halls of Lightning), Ascended I: Titanic Power 80961, +3% damage taken per stack, 12 yd pulse every 6 s
local specWarnTitanicPower		= mod:NewSpecialWarning("SpecWarnTitanicPower", "-Tank", nil, nil, 1, nil, nil, "Interface\\Icons\\Spell_Nature_Lightning")

local timerInfected				= mod:NewTimer(60, "TimerInfected", "Interface\\Icons\\Spell_Shadow_AbominationExplosion", nil, nil, 5)
local timerWebWrap				= mod:NewTimer(10, "TimerWebWrap", "Interface\\Icons\\Spell_Nature_Web", nil, nil, 5)
local timerGlaciate				= mod:NewTimer(4, "TimerGlaciate", "Interface\\Icons\\Spell_Frost_Glacier", nil, nil, 5)

mod:AddBoolOption("RangeFrameGlaciate", true)

local runeById = {
	[80953] = {"I", "Frost"},	[80974] = {"II", "Frost"},		[80975] = {"III", "Frost"},
	[80954] = {"I", "Shadow"},	[80976] = {"II", "Shadow"},		[80977] = {"III", "Shadow"},
	[80955] = {"I", "Blood"},	[80978] = {"II", "Blood"},		[80979] = {"III", "Blood"},
	[80956] = {"I", "Titan"},	[80980] = {"II", "Titan"},		[80981] = {"III", "Titan"},
	[80957] = {"I", "Arcane"},	[80983] = {"II", "Arcane"},		[80984] = {"III", "Arcane"},
	[80958] = {"I", "Plague"},	[80985] = {"II", "Plague"},		[80986] = {"III", "Plague"},
								[80987] = {"II", "Gladiator"},	[80988] = {"III", "Gladiator"},
}

local SPELL_INFECTED, SPELL_GLACIATE, SPELL_WEB_WRAP, SPELL_ICY_PATH, SPELL_PERMAFROST = 80964, 80963, 80962, 80959, 68786
local SPELL_BLOOD_OF_THE_LOA, SPELL_TITANIC_POWER_I = 80960, 80961
local INFECTED_DURATION, INFECTED_WARN_LEFT = 60, 15
local PERMAFROST_WARN_STACKS, TITANIC_WARN_STACKS = 8, 15

local band = bit.band
local HOSTILE = COMBATLOG_OBJECT_REACTION_HOSTILE or 0x40
local playerGUID
local ascendedTier, ascendedRune	-- known once a rune aura was seen in this instance
local infections = {}				-- [destGUID] = { [sourceGUID] = expiry }, one debuff per infecting creature
local lastTitanicCheck = 0

local function isMe(guid)
	playerGUID = playerGUID or UnitGUID("player")
	return guid == playerGUID
end

local function resetInstance()
	ascendedTier, ascendedRune = nil, nil
	table.wipe(infections)
	timerInfected:Stop()
	specWarnInfectedSoon:Cancel()
end

local function noteRune(spellId)
	local rune = runeById[spellId]
	if not rune or ascendedTier then return end
	ascendedTier, ascendedRune = rune[1], rune[2]
	if mod.Options.WarnAscended then
		warnAscended:Show(ascendedTier, L[ascendedRune] or ascendedRune)
	end
end

local function scanUnit(uId)
	if ascendedTier or not UnitExists(uId) or UnitIsFriend("player", uId) then return end
	for i = 1, 40 do
		local name, _, _, _, _, _, _, _, _, _, spellId = UnitBuff(uId, i)
		if not name then return end
		if runeById[spellId] then
			noteRune(spellId)
			return
		end
	end
end

-- Earliest expiry of all infections on a player, or nil
local function nextExpiry(destGUID)
	local list = infections[destGUID]
	if not list then return end
	local soonest
	for _, expiry in pairs(list) do
		if not soonest or expiry < soonest then
			soonest = expiry
		end
	end
	return soonest
end

local function refreshInfectedTimer(destGUID, destName)
	timerInfected:Stop(destName)
	if isMe(destGUID) then
		specWarnInfectedSoon:Cancel()
	end
	local expiry = nextExpiry(destGUID)
	if not expiry then return end
	local left = expiry - GetTime()
	if left <= 0 then return end
	timerInfected:Start(left, destName)
	if isMe(destGUID) and left > INFECTED_WARN_LEFT then
		specWarnInfectedSoon:Schedule(left - INFECTED_WARN_LEFT, INFECTED_WARN_LEFT)
	end
end

function mod:OnInitialize()
	playerGUID = UnitGUID("player")
end

function mod:ZONE_CHANGED_NEW_AREA()
	resetInstance()
end

function mod:PLAYER_TARGET_CHANGED()
	scanUnit("target")
end

function mod:UPDATE_MOUSEOVER_UNIT()
	scanUnit("mouseover")
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if runeById[spellId] then
		noteRune(spellId)
	elseif spellId == SPELL_INFECTED then
		local list = infections[args.destGUID] or {}
		infections[args.destGUID] = list
		list[args.sourceGUID or "?"] = GetTime() + INFECTED_DURATION
		refreshInfectedTimer(args.destGUID, args.destName)
		if args:IsPlayer() then
			specWarnInfectedYou:Show()
		elseif self:CheckDispelFilter("disease") then
			specWarnInfectedCure:Show(args.destName)
		end
	elseif spellId == SPELL_GLACIATE then
		if args:IsPlayer() then
			if self:IsTank() then
				specWarnGlaciateTank:Show()
			else
				specWarnGlaciateYou:Show()
			end
			timerGlaciate:Start()
			if self.Options.RangeFrameGlaciate and DBM.RangeCheck and not DBM.RangeCheck:IsShown() then
				DBM.RangeCheck:Show(5, nil, nil, nil, nil, 4.5)
			end
		else
			warnGlaciate:Show(args.destName)
		end
	elseif spellId == SPELL_WEB_WRAP then
		timerWebWrap:Start(nil, args.destName)
		if args:IsPlayer() then
			specWarnWebWrapYou:Show()
		else
			specWarnWebWrap:Show(args.destName)
			local uId = DBM:GetRaidUnitId(args.destName)
			if uId and (GetPartyAssignment("MAINTANK", uId, 1) or DBM:GetUnitRole(uId) == "TANK") then
				specWarnWebWrapTank:Show(args.destName)
			end
		end
	elseif spellId == SPELL_ICY_PATH then
		if args:IsPlayer() and self:AntiSpam(1.5, 1) then
			specWarnIcyPath:Show()
		end
	elseif spellId == SPELL_PERMAFROST then
		self:SPELL_AURA_APPLIED_DOSE(args)
	end
end

function mod:SPELL_AURA_APPLIED_DOSE(args)
	-- 68786 is also Forgemaster Garfrost's; only the Frost rune (Utgarde) is handled here
	if args.spellId ~= SPELL_PERMAFROST or ascendedRune ~= "Frost" then return end
	local amount = args.amount or 1
	if amount < PERMAFROST_WARN_STACKS then return end
	if args:IsPlayer() then
		if self:AntiSpam(4, 2) then
			specWarnPermafrost:Show(amount)
		end
	elseif self:CheckDispelFilter("magic") and self:AntiSpam(4, args.destName) then
		specWarnPermafrostDispel:Show(amount, args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == SPELL_INFECTED then
		local list = infections[args.destGUID]
		if list then
			list[args.sourceGUID or "?"] = nil
			if not next(list) then
				infections[args.destGUID] = nil
			end
		end
		refreshInfectedTimer(args.destGUID, args.destName)
	elseif spellId == SPELL_WEB_WRAP then
		timerWebWrap:Stop(args.destName)
	elseif spellId == SPELL_GLACIATE then
		if args:IsPlayer() then
			timerGlaciate:Stop()
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, destGUID, _, _, spellId)
	if spellId == SPELL_ICY_PATH and isMe(destGUID) and self:AntiSpam(1.5, 1) then
		specWarnIcyPath:Show()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == SPELL_BLOOD_OF_THE_LOA and self:AntiSpam(5, args.sourceGUID) then
		specWarnBloodPool:Show()
	end
end

function mod:SPELL_SUMMON(args)
	-- The player mage's Mirror Image triggers the same summon spells; only hostile casters are Arcane runes
	if band(args.sourceFlags or 0, HOSTILE) ~= 0 and self:AntiSpam(4, 3) then
		specWarnMirrorImage:Show()
	end
end

function mod:UNIT_AURA(uId)
	if uId ~= "player" or ascendedRune ~= "Titan" or ascendedTier ~= "I" then return end
	local now = GetTime()
	if now - lastTitanicCheck < 1 then return end
	lastTitanicCheck = now
	if self:IsTank() or self:IsMelee() then return end
	local _, _, _, count = DBM:UnitDebuff("player", SPELL_TITANIC_POWER_I)
	if count and count >= TITANIC_WARN_STACKS and self:AntiSpam(8, 4) then
		specWarnTitanicPower:Show(count)
	end
end
