local maxVehicles = 3
local playerVehicles = {}

AddEventHandler('playerSpawned', function()
    local playerId = source
    playerVehicles[playerId] = {}  -- Setzt eine leere Liste für die Fahrzeuge des Spielers
end)

AddEventHandler('entityCreated', function(entity)
    local playerId = source
    if IsEntityAVehicle(entity) then
        -- Füge das Fahrzeug zur Liste des Spielers hinzu
        if playerVehicles[playerId] == nil then
            playerVehicles[playerId] = {}
        end
        
        table.insert(playerVehicles[playerId], entity)  -- Füge das Fahrzeug an das Ende der Liste hinzu
        
        -- Wenn der Spieler mehr als 3 Fahrzeuge hat, lösche das älteste Fahrzeug
        if #playerVehicles[playerId] > maxVehicles then
            local oldestVehicle = table.remove(playerVehicles[playerId], 1)  -- Entfernt das erste Fahrzeug (ältestes)
            DeleteEntity(oldestVehicle)  -- Löscht das älteste Fahrzeug
            TriggerClientEvent('chat:addMessage', playerId, {
                args = {"^1Fehler", "Du kannst nur 3 Fahrzeuge gleichzeitig haben. Das älteste wurde gelöscht!"}
            })
        end
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    -- Löscht alle Fahrzeuge, wenn der Server oder das Skript gestoppt wird
    if resourceName == GetCurrentResourceName() then
        for playerId, vehicles in pairs(playerVehicles) do
            for _, vehicle in ipairs(vehicles) do
                DeleteEntity(vehicle)  -- Löscht alle Fahrzeuge des Spielers
            end
        end
    end
end)
