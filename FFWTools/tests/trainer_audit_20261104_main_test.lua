package.path='FFWTools/tests/?.lua;'..package.path
local T=require('stats_testlib')
local timers,cancelled,queue={},0,{}
local registrations,loops=0,0
Key={F1=1,F2=2,F3=3,F4=4,F5=5,F6=6,F7=7,F8=8}
RegisterKeyBind=function()registrations=registrations+1 end
LoopInGameThreadWithDelay=function(delay,fn)assert(delay==250);loops=loops+1;timers[41]=fn;return 41 end
CancelDelayedAction=function(handle)assert(handle==41);timers[handle]=nil;cancelled=cancelled+1;return true end
ExecuteInGameThread=function(fn)queue[#queue+1]=fn end
local applied={}
local function entry(id)return {id=id,type='resource',category='resource',nameZh=id,nameEn=id,min=0,max=9999999}end
local progress={entries=function()return {entry('gold'),entry('souls')}end,
 read=function()return {canApply=true,values={gold={value=5},souls={value=13}}}end,
 apply=function(id,value)applied[#applied+1]={id=id,value=value};return true,'ok',{messageEn='ok'}end}
local locale={choose=function(_,en)return en end,refresh=function()end}
local stopped=0
local limit={status=function()return {enabled=false}end,tick=function()end,stop=function()stopped=stopped+1 end}
local renderer
local fake={Progress=progress,Spawner={context=function()return {}end},Inventory={},Locale=locale,
 Bridge={readFile=function()end,writeFile=function()return true end},
 UpgradeLimit={new=function()return limit end},TrainerView={layout=function()end},
 CanvasView={new=function(options)
  renderer={options=options,inputs={},values={}}
  function renderer:render(model)
   self.attached=model~=nil
   if model then
    self.inputs.target={resetKey=model.inputKey};self.values.target=model.inputValue
    self.inputs.query={resetKey=model.queryKey};self.values.query=model.query
   end
  end
  function renderer:input(id)return self.values[id]end
  function renderer:hide()self.attached=false end
  return renderer
 end}}
local originalLoad=loadfile
loadfile=function(path,mode,env)
 local name=path:match('/([^/]+)%.lua$')
 if fake[name]then return function()return fake[name]end end
 return originalLoad(path,mode,env)
end
local mod=dofile(arg[1] or 'FFWTools/src/FFWTrainer/Scripts/main.lua')
local function pump()local jobs=queue;queue={};for _,fn in ipairs(jobs)do fn()end end
mod.toggle('resources');pump()
T.test('a delayed permanent apply cannot follow a different selected progress entry',function()
 renderer.values.target='123';mod.action('apply')
 -- A timer/input callback can select and render another entry while this action
 -- waits for its game-thread turn. The original intent must not mutate souls.
 mod.ui:select('souls');renderer:render(mod.ui:model());renderer.values.target='987'
 pump();T.eq(#applied,0,'selection drift must cancel the original write intent')
end)
T.test('a stable selection still applies its native input',function()
 local before=#applied
 mod.ui:select('gold');renderer:render(mod.ui:model());renderer.values.target='123'
 mod.action('apply');pump();T.eq(#applied,before+1);T.eq(applied[#applied].id,'gold');T.eq(applied[#applied].value,'123')
end)
T.test('F1 pressed while closed cannot become an apply after opening',function()
 local before=#applied
 mod.ui.visible=false;mod.action('apply')
 mod.ui:toggle('resources');renderer:render(mod.ui:model());renderer.values.target='555'
 pump();T.eq(#applied,before,'a closed-panel key press has no write intent')
end)
T.test('repeated entry loads in one live VM reuse the active trainer and registrations',function()
 local beforeRegistrations,beforeLoops=registrations,loops
 local again=dofile(arg[1] or 'FFWTools/src/FFWTrainer/Scripts/main.lua')
 T.eq(again,mod,'same-VM entry load must not orphan the active trainer')
 T.eq(registrations,beforeRegistrations);T.eq(loops,beforeLoops)
end)
T.test('stopping releases the native loop and is idempotent',function()
 T.eq(type(timers[41]),'function');mod.stop();T.eq(timers[41],nil,'native loop must not retain the stopped trainer')
 T.eq(cancelled,1);mod.stop();T.eq(cancelled,1) -- game 0.4.0.0: no upgrade-budget module to stop
end)
loadfile=originalLoad
T.finish()
