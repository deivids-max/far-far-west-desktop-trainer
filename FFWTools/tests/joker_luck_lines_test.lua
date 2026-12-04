package.path='FFWTools/src/FFWTrainer/Scripts/?.lua;'..package.path
local E=require('Effects')
local checks=0
local function has(lines,text) for _,l in ipairs(lines) do if l==text then return true end end return false end
-- Game 0.4.0.0: every Luck-rolled joker says its chance is before Luck; others do not.
for _,id in ipairs(E.luckRolled) do
    local p=E.preview(id,{},{itemName='itemPistol',itemCounts={},heroCounts={}})
    checks=checks+1;assert(has(p.lines,E.luckLine),id..' lacks the Luck line')
end
for _,id in ipairs({'jokerMindShot','jokerExtraChance','jokerVampire'}) do
    local p=E.preview(id,{},{itemName='itemPistol',itemCounts={},heroCounts={}})
    checks=checks+1;assert(not has(p.lines,E.luckLine),id..' must not carry the Luck line')
end
-- The menu's detail panel shows the Luck line for Luck-rolled jokers, in both languages.
local L,P,I=require('Locale'),require('Panel'),require('Inventory')
local snapshot=I.fromSnapshot({selected={primary='itemLongRanger',secondary='itemPistol'},
    equipped={itemHero={},itemLongRanger={}},upgrades={},runtime={},inputs={heldItemName='itemLongRanger'}})
local function panel(id) return tostring(P.description(id,snapshot,nil,'pickup')) end
for _,case in ipairs({{'zh-Hans','概率为幸运加成前；作弊引擎可重掷失败'},{'en-US','Chance before Luck; Cheat Engine re-rolls a miss'}}) do
    L.setCulture(case[1])
    for _,id in ipairs({'jokerPigshot','jokerHoarder','jokerShroomGrave','jokerCamper'}) do
        checks=checks+1;assert(panel(id):find(case[2],1,true),id..' panel lacks the Luck line in '..case[1]..': '..panel(id))
    end
    checks=checks+1;assert(not panel('jokerMindShot'):find(case[2],1,true),'Mind Shot is not a chance')
end
print(('joker_luck_lines_test: %d checks passed'):format(checks))
