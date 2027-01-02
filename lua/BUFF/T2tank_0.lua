T2tank=CreateObjectFilter({
            Rule="ANY",
            Relationship="SAME_PLAYER",
            IncludeThing = {
            "SovietHeavyAntiVehicleVehicleTech2",'AlliedAntiVehicleVehicleTech1','JapanAntiVehicleVehicleTech1','CelestialAntiVehicleVehicleTech1',
            'AlliedAntiVehicleVehicleTech3',"CelestialAntiVehicleVehicleTech3","CelestialAntiVehicleVehicleTech4",'CelestialHeavyAntiAirVehicleTech3',
            'JapanAntiVehicleVehicleTech3','SovietAntiVehicleVehicleTech3','SovietAntiVehicleVehicleTech4','SovietHeavyGrinder','AlliedFutureTank','JapanMechaX','JapanSentinelVehicle',
            'AlliedBattleFortress',
            'SovietAntiVehicleVehicleTech1',
            'CelestialMBT99A', 'CelestialMBT99B',
            'AlliedGrizzlyMainBattleTank','RheinEntenteNimravusMBT',
            'VUAntiVehicleVehicleTech1',
            -- 衍生形态：与 g_PureDrawProductionAliases 对齐（升级/强化/变体）
            "SovietHeavyAntiVehicleVehicleTech2_Enhanced",
            "AlliedAntiVehicleVehicleTech1_Enhanced",
            "AlliedAntiVehicleVehicleTech3_Enhanced",
            "JapanAntiVehicleVehicleTech1_Naval",
            "JapanAntiVehicleVehicleTech3_Movie",
            "JapanKingOniXMecha_Enhanced",
            "CelestialAntiVehicleVehicleTech1_EMC",
            "CelestialAntiVehicleVehicleTech3_EMC",
            "CelestialAntiVehicleVehicleTech4_Enhanced",
            "CelestialAntiVehicleVehicleTech4_S01",
            "SovietAntiVehicleVehicleTech3_Enhanced",
            "SovietAntiVehicleVehicleTech3_WOT",
            "SovietAntiVehicleVehicleTech4_Enhanced",
            -- 盟军超时空信标形态：仍属于上述主战载具
            "AlliedChronoBeacon_GuardianTank",
            "AlliedChronoBeacon_MirageTank",
            "AlliedChronoBeacon_FutureTank",
            "AlliedChronoBeacon_BattleFortress",
            -- 补齐：收割机甲、磁爆坦克、旧联盟（含喷火工程师形态）
            "WinterArmyReaperHeavyMecha",
            "SovietAntiVehicleVehicleTech2",
            "Overlordtank",
            "Overlordtank_SpitfireEngineer",
            }
          })

-- 这里按对象身份剔除预设守护神和塔毁后动态登记的守护神。
function g_GetChronoRaidTankUnits(anchor)
    local rawUnits, rawCount = ObjectFindObjects(anchor, nil, T2tank)
    local units = {}
    local count = 0
    for i = 1, rawCount, 1 do
        local unit = rawUnits[i]
        if g_IsPresetGuardianUnit == nil or not g_IsPresetGuardianUnit(unit) then
            count = count + 1
            units[count] = unit
        end
    end
    return units, count
end
