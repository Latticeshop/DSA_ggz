local multiplier = exModeGetCheatMultiplier();
addmoney(ceil(30 * multiplier))
addmoneyCelestial(ceil(35 * multiplier))
-- 盟军自由贸易（PlayerTech_ProductionBonus_Allies）：自己每座电厂额外那一份
addmoneyAllied(ceil(6 * multiplier))
