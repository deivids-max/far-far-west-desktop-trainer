package.path='FFWTools/src/FFWTrainer/Scripts/?.lua;FFWTools/tests/?.lua;'..package.path
local T=require('stats_testlib')
local f=assert(io.open('package-manifest.json','rb'))
local spec=require('Json').decode(f:read('a'));f:close()
local files={}
for _,file in ipairs(spec.files) do files[file.path]=file.source end
local function loadRuntime(name,env)
    return assert(loadfile(assert(files['GameRoot/FarFarWest/Binaries/Win64/ue4ss/Mods/FFWTrainer/Scripts/'..name..'.lua']),'t',env))()
end
local function scenario(fn)
    local e=dofile('FFWTools/tests/overlay_mouse_engine.lua').install()
    local env=setmetatable({},{__index=_G})
    env.require=function(name)
        if name=='MousePanel' then return loadRuntime(name,env) end
        return require(name)
    end
    local ok,err=pcall(fn,e,env);e.restore();assert(ok,err)
end
T.test('packaged Trainer preserves the no-world construction guard',function()
    scenario(function(e,env)
        local renderer=loadRuntime('CanvasView',env).new{
            getController=function() return e.controller end,
            viewport=function() return {width=1280,height=720,dpiScale=1} end,
            layout=function() return {width=400,height=200,margin=8,dpiScale=1,commands={}} end,
        }
        e.controller.world=nil
        renderer:render({})
        T.eq(e.constructed,0,'release mapping must preserve the tested Trainer lifecycle guard')
        T.eq(renderer.attached,false)
    end)
end)
T.test('packaged Trainer reacquires UI input even when the cursor was already visible',function()
    scenario(function(e,env)
        e.controller.bShowMouseCursor=true
        local panel=loadRuntime('MousePanel',env).new{
            host=e.object('Host'),root=e.object('Canvas'),tree=e.object('Tree'),font=e.object('Font'),
            controller=e.controller,getController=function() return e.controller end,
            library=StaticFindObject('/Script/UMG.WidgetBlueprintLibrary'),
        }
        panel:show()
        local mode=e.modes[#e.modes] and e.modes[#e.modes].mode
        panel:dispose()
        T.eq(mode,'gameAndUI','cursor visibility alone does not establish Slate input mode')
    end)
end)
T.finish()
