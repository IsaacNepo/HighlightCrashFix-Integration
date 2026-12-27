--[[
Highlight Crash Fix (componentactions.lua)

EntityScript:UnregisterComponentActions and EntityScript:HasActionComponent
both do this for every mod that has an entry in self.modactioncomponents:

    id = CheckModComponentIds(self, modname)[name]

CheckModComponentIds returns nil when that mod has no component actions
registered on this side, so the game crashes with:

    [string "scripts/componentactions.lua"]: attempt to index a nil value

On clients the entries come from the server over the network
(entityscript.lua: OnModActionComponentsDirty). The usual triggers are removing
a component such as "highlight" (the mouse-hover glow) or checking an entity
for "hauntable" while playing as a ghost.

The game also prints "Mod component actions are out of sync for mod X". X is
only the entry being read at that moment, not necessarily the cause: most of
the mods named in the logs we checked register no component actions at all, and
those logs also had network errors ("Failed to read net var data"). Why the
entry shows up is still unknown. This mod only stops the crash.

What it changes:

  1. CheckModComponentIds, a local shared by the two functions above, is
     replaced through debug.setupvalue. A missing table now counts as empty.
     The two game functions themselves are left alone, so wrappers from other
     mods keep working.
  2. RegisterComponentActions gets a thin wrapper. The game also assumes that
     every mod with component actions has a replicated list on the entity. Mods
     missing from the server's list (client-only mods) do not have one, so they
     get a placeholder that ignores updates.

Nothing here touches save data.
]]

-- The modmain.lua sandbox only exposes a short, curated list of bare
-- globals (pairs, ipairs, table, type, tostring, print, GLOBAL, ...);
-- general Lua stdlib names such as pcall/assert/debug/error are NOT
-- in that list and must be fetched explicitly through GLOBAL (which
-- is aliased to the engine's real, unrestricted _G).
local _G = GLOBAL
local pcall = _G.pcall
local assert = _G.assert

local function modprint(s)
    print("[Highlight Crash Fix] "..tostring(s))
end

-- Everything that follows is wrapped in a single pcall: if the game's
-- internals ever change shape (a future patch renames these locals, or
-- something as basic as the debug library is unavailable in some
-- deployment), we want a clean "fix not applied" message, never a
-- broken mod load that could take other mods down with it.
local applied, setup_err = pcall(function()
    local EntityScript = assert(_G.EntityScript, "GLOBAL.EntityScript not found")
    local debug = assert(_G.debug, "debug library not available")

    -- Find a named upvalue of fn, also looking inside functions it wraps, since
    -- another mod may have hooked it first. Returns owner function, index, value.
    local function FindUpvalue(fn, name)
        local queue, seen = { fn }, {}
        for _, current in ipairs(queue) do
            if type(current) == "function" and not seen[current] then
                seen[current] = true
                local i = 1
                while true do
                    local upname, upvalue = debug.getupvalue(current, i)
                    if upname == nil then
                        break
                    elseif upname == name then
                        return current, i, upvalue
                    end
                    table.insert(queue, upvalue)
                    i = i + 1
                end
            end
        end
    end

    -- Look everything up before changing anything, so a failure leaves the game as it was.
    local orig_Register = EntityScript.RegisterComponentActions
    assert(type(orig_Register) == "function", "EntityScript:RegisterComponentActions not found (game update?)")

    local MOD_ACTION_COMPONENT_IDS
    local targets = {}
    for _, method in ipairs({ "UnregisterComponentActions", "HasActionComponent" }) do
        local owner, index, check = FindUpvalue(EntityScript[method], "CheckModComponentIds")
        local _, _, ids = FindUpvalue(check, "MOD_ACTION_COMPONENT_IDS")
        if type(ids) == "table" then
            MOD_ACTION_COMPONENT_IDS = ids
            table.insert(targets, { owner = owner, index = index })
        else
            modprint(method..": CheckModComponentIds not found, left alone (game update, or replaced by another mod)")
        end
    end
    assert(#targets > 0, "no function to patch")

    local NO_IDS = {}
    local reported = {}
    local function CheckModComponentIds(self, modname)
        local ids = MOD_ACTION_COMPONENT_IDS[modname]
        if ids == nil then
            if not reported[modname] then
                reported[modname] = true
                modprint("Crash avoided: there is no component action table for "..tostring(modname)
                    .." on this side. This does not mean that mod is the cause.")
            end
            return NO_IDS
        end
        return ids
    end

    -- Lua 5.1 can collect a function that debug.setupvalue has just stored in a local shared by several functions, and the
    -- next call crashes. The game keeps this mod's environment, so a reference here keeps the function alive.
    KEPT = CheckModComponentIds

    for _, target in ipairs(targets) do
        debug.setupvalue(target.owner, target.index, CheckModComponentIds)
    end

    local NO_NETLIST = { set = function() end }
    function EntityScript:RegisterComponentActions(name, ...)
        local netlists = self.actionreplica ~= nil and self.actionreplica.modactioncomponents or nil
        if netlists ~= nil then
            for modname, idmap in pairs(MOD_ACTION_COMPONENT_IDS) do
                if idmap[name] ~= nil and netlists[modname] == nil then
                    netlists[modname] = NO_NETLIST
                end
            end
        end
        return orig_Register(self, name, ...)
    end
end)

if applied then
    modprint("Fix applied: a missing mod action table now counts as empty.")
else
    modprint("Fix NOT applied: "..tostring(setup_err))
end
