package.path='FFWTools/src/FFWTrainer/Scripts/?.lua;FFWTools/src/FFWTrainer/Scripts/?.lua;FFWTools/tests/?.lua;'..package.path
local T=require('stats_testlib')
-- Pass the audit backup's src directory to reproduce the original failure.
local source=arg[1] or 'FFWTools/src'
local Bridge=assert(loadfile(source..'/FFWTrainer/Scripts/Bridge.lua'))()
local Json=require('Json')

T.test('a failed retry preserves the sole backup left by an interrupted settings rotation',function()
    local path='FFWTools/tests/Data/audit-20261104-settings.json'
    local previous='{"unlimited":false,"spawnMode":"direct"}'
    os.remove(path);os.remove(path..'.tmp');os.remove(path..'.bak')
    local file=assert(io.open(path..'.bak','wb'));assert(file:write(previous));assert(file:close())
    local rename=os.rename
    os.rename=function(from,to)
        if from==path..'.tmp' and to==path then return nil,'simulated sharing violation' end
        return rename(from,to)
    end
    local called,ok,err=pcall(Bridge.writeFile,path,'{"unlimited":false,"spawnMode":"ground"}')
    os.rename=rename
    local recovered=Bridge.readFile(path..'.bak')
    os.remove(path);os.remove(path..'.tmp');os.remove(path..'.bak')
    T.eq(called,true);T.eq(ok,nil);T.eq(err,'simulated sharing violation')
    T.eq(recovered,previous,'failed retry must retain the only complete settings file')
end)

for _,case in ipairs({
    {name='absent primary',primary=false,want='direct'},
    {name='malformed primary',primary='{"unlimited":',want='direct'},
    {name='readable primary takes precedence',primary='{"unlimited":false,"spawnMode":"ground"}',want='ground'},
    {name='failed restore retains newer rollback',primary=false,rollback='{"spawnMode":"direct"}',backup='{"spawnMode":"ground"}',want='direct'},
}) do
T.test('trainer startup settings recovery: '..case.name,function()
    local writes=0
    local env=setmetatable({},{__index=_G});env._G=env
    env.RegisterKeyBind=function() end
    env.ExecuteInGameThread=function() end
    env.LoopInGameThreadWithDelay=function() end
    env.Key={}
    env.io=setmetatable({open=function(path,mode)
        if mode~='rb' then writes=writes+1;error('startup must not write settings') end
        if path:match('/Data/settings%.json%.bak$') then
            return {read=function() return case.backup or Json.encode{unlimited=false,spawnMode='direct'} end,close=function() return true end}
        end
        if case.rollback and path:match('/Data/settings%.json%.rollback$') then
            return {read=function() return case.rollback end,close=function() return true end}
        end
        if case.primary and path:match('/Data/settings%.json$') then
            return {read=function() return case.primary end,close=function() return true end}
        end
        return nil,'primary file was rotated before interruption'
    end},{__index=io})
    local mod=assert(loadfile(source..'/FFWTrainer/Scripts/main.lua','t',env))()
    T.eq(mod.ui.spawnMode,case.want,'use the newest readable preference instead of silently selecting defaults')
    T.eq(writes,0)
end)
end
T.finish()
