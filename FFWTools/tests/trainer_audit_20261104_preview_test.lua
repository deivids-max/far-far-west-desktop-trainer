package.path='FFWTools/src/FFWTrainer/Scripts/?.lua;FFWTools/tests/?.lua;'..package.path
local T=require('stats_testlib')
local S,I,UI,L=require('Spawner'),require('Inventory'),require('TrainerUI'),require('Locale')
local originalPage=S.page
local evaluations=0
S.page=function(...)evaluations=evaluations+1;return originalPage(...)end
local snapshot=I.fromSnapshot{selected={primary='itemLongRanger',secondary='itemPistol'},
 runtime={'jokerLightWeight'},equipped={},upgrades={},inputs={heldItemName='itemLongRanger',buffGravity=0}}
local canSpawn=true
local u=UI.new{read=function()return {values={}}end,inventory=function()return snapshot end,canSpawn=function()return canSpawn end}
u:toggle('jokers');L.setCulture('en-US')
T.test('unchanged 250 ms renders reuse the same inventory preview',function()
 local before=evaluations;local first=u:model()
 for _=1,15 do local m=u:model();T.eq(m.detail,first.detail);T.eq(m.canSpawn,true)end
 canSpawn=false;T.eq(u:model().canSpawn,false,'live spawn readiness must not be cached');canSpawn=true
 T.eq(evaluations-before,1,'unchanged snapshot and selection should evaluate the effect once')
end)
T.test('refresh invalidates even an inventory object reused by the reader',function()
 local before=evaluations;u:refresh();local m=u:model()
 T.eq(type(m.detail),'string');T.eq(evaluations,before+1)
 u:model();T.eq(evaluations,before+1)
end)
T.test('language, spawn mode, card selection and search invalidate the preview',function()
 local before=evaluations;L.setCulture('zh-CN');local chinese=u:model()
 T.eq(evaluations,before+1);T.eq(chinese.detail:find('任务中',1,true)~=nil,true)
 u.spawnMode='direct';local direct=u:model();T.eq(evaluations,before+2)
 T.eq(direct.detail:find('直接获得',1,true)~=nil,true)
 u:select('jokerMindShot');local selected=u:model();T.eq(selected.selected.id,'jokerMindShot');T.eq(evaluations,before+3)
 u:setQuery('LightWeight');T.eq(u:model().selected.id,'jokerLightWeight');T.eq(evaluations,before+4)
end)
S.page=originalPage;T.finish()
