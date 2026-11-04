package.path='FFWTools/tests/?.lua;'..package.path
local T=require('stats_testlib')
local P=dofile(arg[1] or 'FFWTools/src/FFWTrainer/Scripts/Progress.lua')
local F=P.fields
FName=function(s)return {ToString=function()return s end}end
local function object(full)return {IsValid=function()return true end,GetFullName=function()return full end}end
local function row(key,amount)return {[F.name]=FName(key),[F.amount]=amount}end
local function copy(rows)
 local result={};for i,r in ipairs(rows)do result[i]=row(r[F.name]:ToString(),r[F.amount])end;return result
end
local function fixture(zero)
 local inventory={row('moneyGold',25),row('unknownFutureKey',71)}
 if zero then inventory[#inventory+1]=row('itemBow',0)end
 local gi=object('GI');local pc=object('PC');function pc:IsLocalPlayerController()return true end
 gi.playerProgress={[F.inventory]=inventory,[F.version]=9}
 gi.SG_PlayerProgress=object('Save');gi.SG_PlayerProgress.playerProgress={[F.inventory]=copy(inventory),[F.version]=9}
 gi.requiredProgressVersion=9;gi.PlayerId='synthetic-test';gi.saveCalls=0
 function gi:F_ForceSave()
  self.saveCalls=self.saveCalls+1
  self.SG_PlayerProgress.playerProgress={[F.inventory]=copy(self.playerProgress[F.inventory]),[F.version]=9}
 end
 local lib={}
 function lib:F_GetAmountFromInventory(progress,key,world,amount,contains)
  assert(world==gi);local n=0
  for _,r in ipairs(progress[F.inventory])do if r[F.name]:ToString()==key:ToString()then n=r[F.amount];break end end
  amount.amount=n;contains.contains=n>0
 end
 local levels={}
 function levels:F_CalculateXpLevel(xp,world,level)assert(world==gi);level.CurrentLevel=math.floor(xp/1000)+1 end
 return {gameInstance=gi,controller=pc,pawn=object('Pawn /Game/Levels/L_Lobby.L_Lobby:Player'),playerDatas=lib,functionLibrary=levels}
end
local function amount(progress,key)
 for _,r in ipairs(progress[F.inventory])do if r[F.name]:ToString()==key then return r[F.amount]end end
end
for _,zero in ipairs({false,true})do
 T.test((zero and 'zero XP' or 'absent XP')..' explicitly set to level one becomes owned and reaches save',function()
  local c=fixture(zero);local before=P.read(c)
  T.eq(before.values.itemBowLevel.present,false)
  local ok,_,detail=P.apply('itemBowLevel','1',c)
  T.eq(ok,true);T.eq(amount(c.gameInstance.playerProgress,'itemBow'),1,'level one needs positive XP to be owned')
  T.eq(detail.changed,true);T.eq(detail.savePrepared,true);T.eq(c.gameInstance.saveCalls,1)
  T.eq(amount(c.gameInstance.SG_PlayerProgress.playerProgress,'itemBow'),1)
  T.eq(amount(c.gameInstance.playerProgress,'moneyGold'),25)
  T.eq(amount(c.gameInstance.playerProgress,'unknownFutureKey'),71)
  local again=P.apply('itemBowLevel','1',c);T.eq(again,true);T.eq(c.gameInstance.saveCalls,1,'already owned level remains a no-op')
 end)
end
T.test('an already owned level one preserves earned partial XP',function()
 local c=fixture(true);c.gameInstance.playerProgress[F.inventory][3][F.amount]=750
 local ok,_,detail=P.apply('itemBowLevel','1',c)
 T.eq(ok,true);T.eq(detail.changed,false);T.eq(c.gameInstance.saveCalls,0)
 T.eq(amount(c.gameInstance.playerProgress,'itemBow'),750)
end)
T.finish()
