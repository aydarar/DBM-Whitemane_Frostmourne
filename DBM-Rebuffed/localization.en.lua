local L

-------------------------
--  Ascended Runes  --
-------------------------
L = DBM:GetModLocalization("RebuffedAscended")

L:SetGeneralLocalization({
	name = "Ascended Runes"
})

L:SetWarningLocalization({
	WarnAscended			= "Ascended %s: %s Rune",
	SpecWarnInfectedYou		= "You're Infected! Get cured (60 s or you die)",
	SpecWarnInfectedSoon	= "Infected: %d s left - get cured NOW",
	SpecWarnInfectedCure	= "Cure Disease on >%s<",
	SpecWarnIcyPath			= "Icy Path - move out",
	SpecWarnGlaciateYou		= "Glaciated - move away from the group",
	SpecWarnGlaciateTank	= "Glaciated - do not drag mobs through the group",
	WarnGlaciate			= "Glaciate on >%s<",
	SpecWarnPermafrost		= "Permafrost (%d) on you",
	SpecWarnPermafrostDispel= "Dispel Permafrost (%d) on >%s<",
	SpecWarnWebWrap			= "Kill Web Wrap on >%s<",
	SpecWarnWebWrapTank		= "Tank webbed - heal >%s<",
	SpecWarnWebWrapYou		= "Web Wrap on you",
	SpecWarnBloodPool		= "Blood of the Loa - pull mobs out of the pool",
	SpecWarnMirrorImage		= "Mirror Image - single-target it (1 HP, AoE immune)",
	SpecWarnTitanicPower	= "Titanic Power (%d) - step 12 yd away from the mobs"
})

L:SetTimerLocalization({
	TimerInfected			= "Infected: %s",
	TimerWebWrap			= "Web Wrap: %s",
	TimerGlaciate			= "Glaciate"
})

L:SetOptionLocalization({
	WarnAscended			= "Announce the Ascended tier and rune once per dungeon",
	SpecWarnInfectedYou		= "Special warning when You're Infected! is on you (Plague rune)",
	SpecWarnInfectedSoon	= "Special warning when your infection has 15 s left",
	SpecWarnInfectedCure	= "Special warning to cure You're Infected! from others (Disease dispel)",
	SpecWarnIcyPath			= "Special warning when you stand in Icy Path (Frost rune)",
	SpecWarnGlaciateYou		= "Special warning when you are Glaciated (Frost rune)",
	SpecWarnGlaciateTank	= "Special warning when you are Glaciated as a tank",
	WarnGlaciate			= "Announce Glaciate targets",
	SpecWarnPermafrost		= "Special warning at 8 or more Permafrost stacks on you",
	SpecWarnPermafrostDispel= "Special warning to dispel 8 or more Permafrost stacks (Magic)",
	SpecWarnWebWrap			= "Special warning to kill the Web Wrap on a webbed player (Shadow rune)",
	SpecWarnWebWrapTank		= "Special warning for healers when the tank is webbed",
	SpecWarnWebWrapYou		= "Special warning when you are webbed",
	SpecWarnBloodPool		= "Special warning for tanks when a mob drops Blood of the Loa (Blood rune)",
	SpecWarnMirrorImage		= "Special warning when a mob summons a Mirror Image (Arcane rune)",
	SpecWarnTitanicPower	= "Special warning at 15 or more Titanic Power stacks (Titan rune, Ascended I; not for tanks/melee)",
	TimerInfected			= "Show timer until You're Infected! kills its carrier",
	TimerWebWrap			= "Show timer for Web Wrap stuns",
	TimerGlaciate			= "Show timer for your Glaciate",
	RangeFrameGlaciate		= "Show range frame (5 yd) while you are Glaciated"
})

L:SetMiscLocalization({
	Frost		= "Frost",
	Shadow		= "Shadow",
	Blood		= "Blood",
	Titan		= "Titan",
	Arcane		= "Arcane",
	Plague		= "Plague",
	Gladiator	= "Gladiator"
})
