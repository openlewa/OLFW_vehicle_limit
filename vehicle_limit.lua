local maxVehicles = 3
local playerVehicles = {}

-- Script-/Spieler-gespawnte Fahrzeuge haben den Populationstyp 7 (Mission).
-- Ambiente Verkehrsfahrzeuge werden ignoriert, damit sie nicht mitgezählt werden.
local POPTYPE_MISSION = 7

local function pruneVehicles(list)
    for i = #list, 1, -1 do
        if not DoesEntityExist(list[i]) then
            table.remove(list, i)
        end
    end
end

AddEventHandler('entityCreated', function(entity)
    if not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then return end
    if GetEntityPopulationType(entity) ~= POPTYPE_MISSION then return end

    -- Der Spieler, dem das Fahrzeug gehört (Netzwerk-Owner)
    local playerId = NetworkGetEntityOwner(entity)
    if not playerId or playerId <= 0 then return end

    -- Füge das Fahrzeug zur Liste des Spielers hinzu
    if playerVehicles[playerId] == nil then
        playerVehicles[playerId] = {}
    end
    local vehicles = playerVehicles[playerId]
    pruneVehicles(vehicles)  -- Bereits gelöschte Fahrzeuge entfernen

    table.insert(vehicles, entity)  -- Füge das Fahrzeug an das Ende der Liste hinzu

    -- Wenn der Spieler mehr als 3 Fahrzeuge hat, lösche das älteste Fahrzeug
    if #vehicles > maxVehicles then
        local oldestVehicle = table.remove(vehicles, 1)  -- Entfernt das erste Fahrzeug (ältestes)
        if DoesEntityExist(oldestVehicle) then
            DeleteEntity(oldestVehicle)  -- Löscht das älteste Fahrzeug
        end
        TriggerClientEvent('chat:addMessage', playerId, {
            args = {"^1Fehler", "Du kannst nur " .. maxVehicles .. " Fahrzeuge gleichzeitig haben. Das älteste wurde gelöscht!"}
        })
    end
end)

AddEventHandler('playerDropped', function()
    -- Liste des Spielers freigeben (Server-IDs werden wiederverwendet)
    playerVehicles[source] = nil
end)

AddEventHandler('onResourceStop', function(resourceName)
    -- Löscht alle Fahrzeuge, wenn der Server oder das Skript gestoppt wird
    if resourceName == GetCurrentResourceName() then
        for _, vehicles in pairs(playerVehicles) do
            for _, vehicle in ipairs(vehicles) do
                if DoesEntityExist(vehicle) then
                    DeleteEntity(vehicle)  -- Löscht alle Fahrzeuge des Spielers
                end
            end
        end
    end
end)
