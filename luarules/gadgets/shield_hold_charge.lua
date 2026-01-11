function gadget:GetInfo()
    return {
        name      = "Hold Shield Charge",
        desc      = "Prevents shields from dumping stored charge when disabled",
        author    = "Trunks",
        enabled   = true,
        layer     = 5,
    }
end

if not gadgetHandler:IsSyncedCode() then
    return
end

if not Spring.GetModOptions().shieldsholdcharge then
    Spring.Echo("[HoldCharge] not found")
    return
end

local savedCharge = {}   -- track all shields that are off and their last known charge (unitID → charge)

function gadget:UnitDestroyed(unitID)
    if savedCharge[unitID] ~= nil then
        savedCharge[unitID] = nil
    end
end

function gadget:UnitCommand(unitID, unitDefID, teamID, cmdID, cmdParams)
    if cmdID ~= CMD.ONOFF then
        return
    end
    local enabled, power = Spring.GetUnitShieldState(unitID, 0)
    if enabled == nil then
        return -- unit has no shield, ignore it
    end

    if cmdParams[1] == 0 then
        savedCharge[unitID] = power

    else
        local stored = savedCharge[unitID]
        if stored then
            Spring.SetUnitShieldState(unitID, 0, true, stored)
            savedCharge[unitID] = nil  -- remove from tracked list
    end
end
