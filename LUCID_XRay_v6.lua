-- LUCID X-Ray v8 | client Luau | OpenCraft
-- Base: LUCID_XRay_v7.lua SHA-256 63b3c56605ba34bec0882021c71970de5303741cfb6db7f274a2df25984db50a
-- Dump_82093421323837 (2).zip, SHA-256 301fabd09602d3ed9b3ee54fe01071ef478397139d8c716b3f0085d01f207df8
-- Constants.GAME_VERSION identifies the game version, not Roblox PlaceVersion.
-- Mining uses controls.InputState. Optional sale uses the normal SMP command handler.
local Build = {
    place = 82093421323837, version = "0.2.3",
    shared = "OpenCraftShared", client = "OpenCraftClient", world = "OpenCraftWorld",
    -- Constants and ChunkMath: +Y up, 4 studs/block, index = x + 16*z + 256*y.
    side = 16, block = 4, heights = {[128]=true, [384]=true}, bytes = 2, mask = 1023,
    -- BlockRegistry keys, RestBlocks (copper), instances.txt (rendered parts).
    -- BlockRegistry.p82 ID assignments, WorldGen.BLOCKS, RestBlocks IDs 734/735/821.
    -- Used only on this dump's layout. A live registry entry takes precedence.
    known = {
        [12]="coal_ore",[13]="iron_ore",[14]="gold_ore",[15]="diamond_ore",
        [38]="quartz_ore",[39]="ancient_debris",[304]="emerald_ore",[310]="redstone_ore",
        [330]="deepslate_coal_ore",[331]="deepslate_iron_ore",[332]="deepslate_gold_ore",
        [333]="deepslate_diamond_ore",[334]="deepslate_emerald_ore",[335]="deepslate_lapis_ore",
        [336]="deepslate_redstone_ore",[337]="lapis_ore",[734]="copper_ore",
        [735]="deepslate_copper_ore",[821]="cinder_gold_ore",
    },
    -- Constants.REACH_BLOCKS, CameraRig.MODE_FIRST, BlockRegistry.ID.
    air=0, lava=37, water=11, reach=5, first=0, shortHeight=128, tallHeight=384,
    -- ItemRegistry.ID.Diamond and key, InventoryOps.HOTBAR / INV, I18nServer /sell hand.
    sale={item=107,key="diamond",hotbar=9,slots=36,stack=64,threshold=8,command="/sell hand"},
    -- Material allowlist, resolved via ItemRegistry.Get().blockId and BlockRegistry.Get().key.
    plugs={stone=true,cobblestone=true,cobbled_deepslate=true,deepslate=true,tuff=true,
        granite=true,diorite=true,andesite=true,dirt=true,blackstone=true,basalt=true,cinderrock=true},
    terrain={stone=true,deepslate=true,tuff=true,granite=true,diorite=true,andesite=true,
        dirt=true,cobblestone=true,cinderrock=true,basalt=true,blackstone=true,sandstone=true},
    -- SettingsSchema, Constants.HORIZON_OFF and MIN_RENDER_DISTANCE.
    fast={cloudsMode="off",particlesMode="minimal",smoothLighting=false,entityShadows=false,
        biomeBlend=0,horizonDistance=4,renderDistance=4},

    ores = {
        {"Алмаз",   "58E8ED", true,  {"diamond_ore","deepslate_diamond_ore"}},
        {"Железо",  "EFC3A5", true,  {"iron_ore","deepslate_iron_ore"}},
        {"Золото",  "FFCE4A", true,  {"gold_ore","deepslate_gold_ore","cinder_gold_ore"}},
        {"Уголь",   "919BAB", true,  {"coal_ore","deepslate_coal_ore"}},
        {"Изумруд", "45EE99", true,  {"emerald_ore","deepslate_emerald_ore"}},
        {"Медь",    "F08756", true,  {"copper_ore","deepslate_copper_ore"}},
        {"Лазурит", "508AFF", true,  {"lapis_ore","deepslate_lapis_ore"}},
        {"Редстоун","FF506B", true,  {"redstone_ore","deepslate_redstone_ore"}},
        {"Кварц",   "FFF4E8", true,  {"quartz_ore"}},
        {"Древние обломки","C1908A",true,{"ancient_debris"}},
    }
}
local S, B, BYTES, MASK = Build.side, Build.block, Build.bytes, Build.mask
local LAYER = S*S
local floor, min, max, clamp = math.floor, math.min, math.max, math.clamp
local function registryMap(registry, keys)
    local result, count = {}, 0
    for id = 0, MASK do
        local ok,def = pcall(registry.Get,id)
        if ok and type(def) == "table" and keys[def.key] then
            result[id] = keys[def.key]
            count += 1
        end
    end
    return result, count
end

local function bufferHeight(buf)
    if typeof(buf) ~= "buffer" then return nil end
    local h = buffer.len(buf) / (BYTES*LAYER)
    if Build.heights[h] then return h end
    return nil
end

local function axisGap(p, base)
    return max(0,base+0.5-p,p-(base+S-0.5))
end

-- Cache one 16-layer slice at a time. Keep every ore in the slice for instant filter changes.
local function scanSlice(job, ids)
    local out = {}
    local base = job.y*LAYER
    for offset = 0, LAYER*S-1 do
        local id = bit32.band(buffer.readu16(job.buf,(base+offset)*BYTES), MASK)
        local ore = ids[id]
        if ore then
            out[#out+1] = {
                x=job.x+offset%S+0.5, y=job.y+floor(offset/LAYER)+0.5,
                z=job.z+floor(offset/S)%S+0.5, ore=ore,
                index=base+offset, id=id,
            }
        end
    end
    return out
end

local function sliceKey(cx, sy, cz)
    return cx.."/"..sy.."/"..cz
end

-- VoxelRenderer p244 ChunkBuffer takes chunk coordinates. p242 GetBlock takes voxel coordinates.
local function collectJobs(api, cache, x,y,z,r)
    local jobs, nextCache, loaded, invalid = {}, {}, 0, false
    for cx = floor((x-r)/S), floor((x+r)/S) do
        local dx = axisGap(x,cx*S)
        for cz = floor((z-r)/S), floor((z+r)/S) do
            local dz = axisGap(z,cz*S)
            local d2 = dx*dx+dz*dz
            if d2 <= r*r then
                local ok,buf=pcall(api.ChunkBuffer,cx,cz)
                if not ok then invalid=true buf=nil end
                local height = bufferHeight(buf)
                if height then
                    loaded += 1
                    for sy = max(0,floor((y-r)/S)), min(height/S-1,floor((y+r)/S)) do
                        local dy = axisGap(y,sy*S)
                        if d2+dy*dy <= r*r then
                            local key = sliceKey(cx,sy,cz)
                            local job = cache[key]
                            if not job or job.direct or bufferHeight(job.buf)~=height then
                                job = {x=cx*S,y=sy*S,z=cz*S,buf=buf,stamp=-1}
                            elseif job.buf~=buf then
                                -- Some readers return fresh snapshots of the same column.
                                -- Use the newest data, keeping completed slices in round-robin order.
                                job.buf=buf
                            end
                            job.dist = d2+dy*dy
                            nextCache[key] = job
                            jobs[#jobs+1] = job
                        end
                    end
                elseif buf ~= nil then
                    invalid = true
                end
            end
        end
    end
    table.sort(jobs,function(a,b)
        if a.stamp ~= b.stamp then return a.stamp < b.stamp end
        return a.dist < b.dist
    end)
    return jobs,nextCache,loaded,invalid
end

local function gather(cache, x,y,z,r)
    local list = {}
    for _,job in pairs(cache) do
        if job.hits then
            for _,hit in ipairs(job.hits) do
                if hit.ore.on or hit.ore.mine then
                    local dx,dy,dz = hit.x-x,hit.y-y,hit.z-z
                    local d = dx*dx+dy*dy+dz*dz
                    if d<=r*r and ((job.direct and d<=144)
                        or (job.buf and bit32.band(buffer.readu16(job.buf,hit.index*BYTES),MASK)==hit.id)) then
                        hit.d = d
                        list[#list+1] = hit
                    end
                end
            end
        end
    end
    return list
end

local function nearestFirst(a,b)
    if a.d ~= b.d then return a.d < b.d end
    if a.x ~= b.x then return a.x < b.x end
    if a.y ~= b.y then return a.y < b.y end
    return a.z < b.z
end

-- Retain a bounded set for each ore so common ores cannot evict all diamonds.
local function pushNear(heap,h,k)
    local n=#heap
    if n==k then
        if not nearestFirst(h,heap[1]) then return end
        local i=1
        while i*2<=n do
            local j=i*2
            if j<n and nearestFirst(heap[j],heap[j+1]) then j+=1 end
            if not nearestFirst(h,heap[j]) then break end
            heap[i]=heap[j]
            i=j
        end
        heap[i]=h
    else
        local i=n+1
        while i>1 and nearestFirst(heap[floor(i/2)],h) do
            heap[i]=heap[floor(i/2)]
            i=floor(i/2)
        end
        heap[i]=h
    end
end
local function choose(hits,ores,cap)
    local buckets,selected,spares={},{},{}
    for _,ore in ipairs(ores) do buckets[ore]={} end
    for _,h in ipairs(hits) do
        if h.ore.on then pushNear(buckets[h.ore],h,cap) end
    end
    local groups=0
    for _,ore in ipairs(ores) do if #buckets[ore]>0 then groups+=1 end end
    local quota=floor(cap/max(1,groups))
    for _,ore in ipairs(ores) do
        local b=buckets[ore]
        if #b>quota then table.sort(b,nearestFirst) end
        for i,h in ipairs(b) do
            if i<=quota then selected[#selected+1]=h else pushNear(spares,h,cap) end
        end
    end
    table.sort(spares,nearestFirst)
    for i=1,min(#spares,cap-#selected) do selected[#selected+1]=spares[i] end
    table.sort(selected,nearestFirst)
    return selected
end

-- Grid positions use feet cells, never the block under the player. Unknown is nil.
local dirs={{1,0},{-1,0},{0,1},{0,-1}}
local function key3(x,y,z) return x..":"..y..":"..z end
local function same(a,b) return a and b and a.x==b.x and a.y==b.y and a.z==b.z end
local function cell(x,y,z) return {x=x,y=y,z=z} end
local function center(p) return Vector3.new((p.x+.5)*B,(p.y+.5)*B,(p.z+.5)*B) end
local function hazard(a) return not a or a.danger end
local function safeSpace(read,x,y,z)
    if hazard(read(x,y,z)) or hazard(read(x,y+1,z)) then return false end
    for _,d in ipairs(dirs) do
        if hazard(read(x+d[1],y,z+d[2])) then return false end
    end
    return true
end
local function canDig(read,p)
    local x,y,z=p.x,p.y,p.z
    local a=read(x,y,z)
    if not a or not a.dig or not safeSpace(read,x,y,z) then return false end
    local up=read(x,y+1,z)
    return not up.falling and not hazard(read(x,y-1,z))
end
local function standable(read,p)
    local support=read(p.x,p.y-1,p.z)
    if not support or not support.floor or support.danger then return false end
    for y=p.y,p.y+1 do
        local block=read(p.x,y,p.z)
        if not block or not block.air or not safeSpace(read,p.x,y,p.z) then return false end
    end
    return true
end
-- Walk or carve a two-block tunnel. Descents are limited to one supported step.
-- Ascents require headroom above the jump. No placement over holes.
local function transition(read,a,b,target,cuts)
    local dy=b.y-a.y
    local horizontal=math.abs(b.x-a.x)+math.abs(b.z-a.z)
    if horizontal==0 and dy==-1 then
        local ground=read(b.x,b.y-1,b.z)
        if not ground or not ground.floor or ground.falling or ground.danger or not canDig(read,b) then return nil end
        if cuts then cuts[#cuts+1]=b end
        return 3.5,b
    end
    if math.abs(dy)>1 or horizontal~=1 then return nil end
    local support=read(b.x,b.y-1,b.z)
    if not support or not support.floor or support.danger or
        (target.x==b.x and target.z==b.z and target.y==b.y-1) then return nil end
    local work,price=nil,1+math.abs(dy)*1.5
    local function clear(x,y,z)
        local block=read(x,y,z)
        if not block or not safeSpace(read,x,y,z) then return false end
        if block.air then return true end
        local p=cell(x,y,z)
        if same(p,target) or not canDig(read,p) then return false end
        if cuts then cuts[#cuts+1]=p end
        price+=2
        if not work then work=p end
        return true
    end
    if dy>0 and not clear(a.x,a.y+2,a.z) then return nil end
    for y=max(a.y,b.y)+1,b.y,-1 do if not clear(b.x,y,b.z) then return nil end end
    return price,work
end
local function goal(p,t)
    local horizontal=math.abs(p.x-t.x)+math.abs(p.z-t.z)
    return same(p,t) or (horizontal==1 and t.y>=p.y and t.y<=p.y+1)
end
local function heuristic(p,t)
    return max(0,math.abs(p.x-t.x)+math.abs(p.z-t.z)-1)+max(0,p.y-t.y,t.y-p.y-1)
end
-- End a walk early only when the predicted eye ray reaches the ore. The
-- caller checks the real eye again on arrival, before giving any input.
local function route(read,start,target,pause,visible,blocked)
    local function step(a,b,cuts)
        if blocked and same(a,start) and b.x==blocked.x and b.z==blocked.z then return nil end
        return transition(read,a,b,target,cuts)
    end
    if not canDig(read,target) then return nil,"Руда закрыта / опасна" end
    if not standable(read,start) then return nil,"Нет опоры для старта" end
    local function reached(p)
        return goal(p,target) or (visible and not same(p,start) and visible(p,target))
    end
    -- Try both L-shaped corridors before paying for the general search.
    local function corridor(xFirst)
        local p,steps,score=start,{},0
        for i=1,130 do
            if reached(p) then
                local path={}
                for j=#steps,1,-1 do path[#path+1]=steps[j] end
                return path,score
            end
            local dx,dz=target.x-p.x,target.z-p.z
            local h=math.abs(dx)+math.abs(dz)
            local up=target.y-p.y
            local b,cost,cuts= nil,nil,{}
            if up<0 and (h<=1 or -up>=h) then
                b=cell(p.x,p.y-1,p.z)
                cost=step(p,b,cuts)
            end
            if not cost then
                if h==0 then return end
                local useX=dx~=0 and (xFirst or dz==0)
                local x=p.x+(useX and math.sign(dx) or 0)
                local z=p.z+(useX and 0 or math.sign(dz))
                local dy=up>1 and 1 or (up<0 and -1 or 0)
                b=cell(x,p.y+dy,z)
                cost=step(p,b,cuts)
                if not cost and dy~=0 then
                    cuts={}
                    b=cell(x,p.y,z)
                    cost=step(p,b,cuts)
                end
            end
            if not cost then return end
            b.cuts=cuts
            steps[i],p,score=b,b,score+cost
            if pause then pause(i,true) end
        end
    end
    local xFirst=math.abs(start.x-target.x)>=math.abs(start.z-target.z)
    local fast,price=corridor(xFirst)
    if start.x~=target.x and start.z~=target.z and (not fast or price>#fast) then
        local other,alt=corridor(not xFirst)
        if other and (not fast or alt<price) then fast=other end
    end
    if fast then return fast end
    local open,best={},{}
    local function push(p,g,prev)
        local k=key3(p.x,p.y,p.z)
        if best[k] and best[k]<=g then return end
        best[k]=g
        local node={p=p,g=g,f=g+5.25*heuristic(p,target),prev=prev,k=k}
        local i=#open+1
        while i>1 and open[floor(i/2)].f>node.f do open[i]=open[floor(i/2)] i=floor(i/2) end
        open[i]=node
    end
    local function pop()
        local a=open[1]
        local tail=table.remove(open)
        if #open>0 then
            local i=1
            while i*2<=#open do
                local j=i*2
                if j<#open and open[j+1].f<open[j].f then j+=1 end
                if open[j].f>=tail.f then break end
                open[i]=open[j]
                i=j
            end
            open[i]=tail
        end
        return a
    end
    push(start,0,nil)
    for expansion=1,640 do
        if #open==0 then return nil,"Нет безопасного прохода" end
        local node=pop()
        if node.g==best[node.k] then
            local p=node.p
            if reached(p) then
                local path={}
                while node.prev do
                    local cuts={}
                    if not transition(read,node.prev.p,node.p,target,cuts) then return nil end
                    node.p.cuts=cuts
                    path[#path+1]=node.p
                    node=node.prev
                end
                return path
            end
            if p.y>target.y and p.y>start.y-32 then
                local below=cell(p.x,p.y-1,p.z)
                local cost=step(p,below)
                if cost then push(below,node.g+cost,node) end
            end
            for _,dir in ipairs(dirs) do
                for _,dy in ipairs({0,-1,1}) do
                    local b=cell(p.x+dir[1],p.y+dy,p.z+dir[2])
                    if math.abs(b.x-start.x)<=48 and math.abs(b.z-start.z)<=48 and math.abs(b.y-start.y)<=32 then
                        local cost=step(p,b)
                        if cost then
                            local last=node.prev and node.prev.p
                            if last and (b.x-p.x~=p.x-last.x or b.z-p.z~=p.z-last.z) then cost+=.65 end
                            push(b,node.g+cost,node)
                        end
                    end
                end
            end
        end
        if pause then pause(expansion) end
    end
    return nil,"Лимит поиска"
end

-- Runtime
if game.PlaceId ~= Build.place then
    warn("[LUCID] Другой плейс. Ожидался "..Build.place..", получен "..tostring(game.PlaceId))
    return
end
local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local player = Players.LocalPlayer
if not player then warn("[LUCID] Запуск возможен только на клиенте") return end
local guiRoot = player:WaitForChild("PlayerGui",15)
if not guiRoot then warn("[LUCID] PlayerGui не найден") return end
local screenName = "LucidXRay_"..Build.place
local previous = guiRoot:FindFirstChild(screenName)
if previous and previous:GetAttribute("LucidOwner") == screenName then
    local stop = previous:FindFirstChild("Unload")
    if stop then stop:Fire() end
    if previous.Parent then previous:Destroy() end
end
local function make(class,parent,props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local screen = make("ScreenGui",guiRoot,{Name=screenName,ResetOnSpawn=false,
    DisplayOrder=310,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
screen:SetAttribute("LucidOwner",screenName)
local unload = make("BindableEvent",screen,{Name="Unload"})
local alive, connections, pool, anchor = true, {}, {}, nil
local client={rebuild=true,dirty=true,nextSweep=0,hits={}}
local perf={on=true,slow=false,saved={},dt=1/60}
local sale={on=false,nextCheck=0,note=""}
local mine={on=false,status="Выключен",avoid={},nextPlan=0}
local ui={page=1,goal=512,zoom=1,follow=false}
local pointer={focused=true,step=screenName.."_Mouse_"..tostring(os.clock())}
-- Path cells are stored in reverse order. Project to full viewport pixels after the camera update.
do
    local layer,used,frames=nil,0,{}
    local green,amber,blue,ink=Color3.fromHex("64FFA7"),Color3.fromHex("FFB747"),Color3.fromHex("399FFF"),Color3.fromHex("071624")
    local camera,w,h
    local lastView={}
    local function bar(x,y,len,thick,angle,color,z)
        used+=1
        local f=frames[used]
        if not f then
            f=make("Frame",layer,{Name="Segment",BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Active=false})
            frames[used]=f
        end
        f.BackgroundColor3=color
        f.Position=UDim2.fromOffset(x,y)
        f.Size=UDim2.fromOffset(len,thick)
        f.Rotation=angle
        f.ZIndex=z
        f.Visible=true
    end
    local function interval(x,dx,limit,lo,hi)
        if math.abs(dx)<1e-6 then
            if x<0 or x>limit then return 1,0 end
            return lo,hi
        end
        local u,v=-x/dx,(limit-x)/dx
        return max(lo,min(u,v)),min(hi,max(u,v))
    end
    local function line(x,y,u,v,color,width,border)
        local dx,dy=u-x,v-y
        local lo,hi=interval(x,dx,w,0,1)
        lo,hi=interval(y,dy,h,lo,hi)
        if lo>=hi then return end
        local mid=(lo+hi)*.5
        local length=math.sqrt(dx*dx+dy*dy)*(hi-lo)
        if not (length>.5 and length<=w+h+1) then return end
        local angle=math.deg(math.atan2(dy,dx))
        x,y=x+dx*mid,y+dy*mid
        if border then bar(x,y,length+4,width+4,angle,ink,2) end
        bar(x,y,length+1,width,angle,color,border and 3 or 1)
    end
    local function segment(a,b,p,q,color,width,border)
        local near=.05
        if p.Z<near and q.Z<near then return end
        if p.Z<near then
            p=camera:WorldToViewportPoint(a+(b-a)*((near-p.Z)/(q.Z-p.Z)))
        elseif q.Z<near then
            q=camera:WorldToViewportPoint(b+(a-b)*((near-q.Z)/(p.Z-q.Z)))
        end
        line(p.X,p.Y,q.X,q.Y,color,width,border)
    end
    -- Draw a line to the destination; never draw a marker or a block outline.
    local function guide(pos,color)
        local q=camera:WorldToViewportPoint(pos)
        local x,y=q.X,q.Y
        if q.Z<.05 or x<8 or x>w-8 or y<8 or y>h-8 then
            local v=camera.CFrame:PointToObjectSpace(pos)
            local dx,dy=v.X,-v.Y
            if math.abs(dx)+math.abs(dy)<.001 then dy=1 end
            local scale=min((w*.5-8)/max(.0001,math.abs(dx)),(h*.5-8)/max(.0001,math.abs(dy)))
            x,y=w*.5+dx*scale,h*.5+dy*scale
        end
        line(w*.5,h*.84,x,y,color,4,true)
    end
    function mine.hidePath(destroy)
        if lastView.camera then table.clear(lastView) end
        if layer then
            if destroy then
                layer:Destroy()
                layer,frames,used=nil,{},0
            else layer.Enabled=false end
        end
    end
    function mine.updatePath()
        camera=workspace.CurrentCamera
        local seal=mine.seal and mine.seal.p
        local t=(mine.collect and mine.collect.destination) or mine.target
        if not mine.on or not screen.Enabled or not camera or (not seal and not t) then mine.hidePath() return end
        w,h=camera.ViewportSize.X,camera.ViewportSize.Y
        if w<64 or h<64 then mine.hidePath() return end
        if not layer or not layer.Parent then
            mine.hidePath(true)
            layer=make("ScreenGui",guiRoot,{Name="LucidRoute",ResetOnSpawn=false,DisplayOrder=309,
                IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
            pcall(function() layer.ScreenInsets=Enum.ScreenInsets.None layer.ClipToDeviceSafeArea=false end)
        end
        local n=mine.path and #mine.path or 0
        local v=lastView
        if layer.Enabled and v.camera==camera and v.cf==camera.CFrame and v.fov==camera.FieldOfView
            and v.w==w and v.h==h and v.goal==t and v.seal==seal and v.action==mine.action and v.plan==mine.plan
            and v.path==mine.path and v.n==n and v.revision==mine.pathRevision and v.slow==perf.slow then return end
        v.camera,v.cf,v.fov,v.w,v.h=camera,camera.CFrame,camera.FieldOfView,w,h
        v.goal,v.seal,v.action,v.plan=t,seal,mine.action,mine.plan
        v.path,v.n,v.revision,v.slow=mine.path,n,mine.pathRevision,perf.slow
        layer.Enabled=true
        local before=used
        used=0
        if seal then
            guide(center(seal),blue)
        else
            local path=mine.path
            local action=mine.action
            local nextCell=path and path[n]
            local nextCut=action and not action.walk and action.p
            if not action and nextCell then
                for _,cut in ipairs(nextCell.cuts) do
                    if not (mine.cleared and mine.cleared[key3(cut.x,cut.y,cut.z)]) then
                        nextCut=cut
                        break
                    end
                end
            end
            -- Only the next action gets a guide from the bottom of the screen.
            local nextPoint=nextCut or (action and action.p) or nextCell or t
            local isMining=nextCut or (n==0 and not mine.collect and not mine.plan)
            local directionColor=isMining and amber or green
            guide(center(nextPoint),directionColor)
            local last,projection
            for i=n,1,-1 do
                local pos=center(path[i])
                local q=camera:WorldToViewportPoint(pos)
                if last then segment(last,pos,projection,q,green,5,true) end
                last,projection=pos,q
            end
            if last then
                local pos=center(t)
                segment(last,pos,projection,camera:WorldToViewportPoint(pos),green,4,true)
            end
        end
        for i=used+1,before do frames[i].Visible=false end
    end
end

local function releaseMouse()
    if pointer.bound then
        Run:UnbindFromRenderStep(pointer.step)
        pointer.bound=false
    end
    if pointer.modal and pointer.modal.Parent then pointer.modal.Modal=false end
    if pointer.before then
        Input.MouseBehavior=pointer.before.behavior
        Input.MouseIconEnabled=pointer.before.icon
        pointer.before=nil
    end
end
local api, ids, changed, cache, queue, cursor = nil,nil,nil,{},{},1
local parts, snapshot, partCursor, world = {},nil,1,nil
local enabled, radius, alpha, limit = false, 24, 35, Input.TouchEnabled and 64 or 96
local binds = {power=Enum.KeyCode.X,menu=Enum.KeyCode.RightShift}
local ores, keys, palette = {}, {}, {}
for i,row in ipairs(Build.ores) do
    local ore = {title=row[1],color=Color3.fromHex(row[2]),on=row[3]}
    ores[i],palette[i] = ore,ore.color
    for _,name in ipairs(row[4]) do keys[name]=ore end
end
for _,hex in ipairs({"AE87FF","FF80C6","CAFA51","FFFFFF","21B8B8"}) do
    table.insert(palette,Color3.fromHex(hex))
end
local function listen(signal,fn)
    local link = signal:Connect(fn)
    table.insert(connections,link)
    return link
end
-- Only local, reversible visual changes. Leave physics, liquid effects and collision intact.
local function setFast(on)
    perf.on=on
    for i=#perf.saved,1,-1 do
        local r=perf.saved[i]
        pcall(function()
            if r.obj[r.k]==r.value then
                r.obj[r.k]=r.before
                if r.signal then r.signal:Fire(r.k,r.before) end
            end
        end)
        perf.saved[i]=nil
    end
    if not on then return end
    local function save(obj,k,value,signal)
        if not obj then return end
        local before=obj[k]
        if before==value or type(before)~=type(value) then return end
        if type(value)=="number" and before<value then return end
        obj[k]=value
        table.insert(perf.saved,{obj=obj,k=k,before=before,value=value,signal=signal})
        if signal then signal:Fire(k,value) end
    end
    local lighting=game:GetService("Lighting")
    if lighting then
        pcall(save,lighting,"GlobalShadows",false)
        for _,fx in ipairs(lighting:GetChildren()) do
            if fx:IsA("BloomEffect") or fx:IsA("DepthOfFieldEffect") or fx:IsA("SunRaysEffect") then
                pcall(save,fx,"Enabled",false)
            end
        end
    end
    local state=client.state
    if state and state.Settings and state.SettingChanged and state.SettingChanged.Fire then
        for k,value in pairs(Build.fast) do pcall(save,state.Settings,k,value,state.SettingChanged) end
    end
end
-- SkyAndAudio updates these properties as the environment changes.
-- Remember its latest values separately from the reversible FPS settings.
do
    local light=game:GetService("Lighting")
    local wanted={Ambient=Color3.fromHex("FFFFFF"),OutdoorAmbient=Color3.fromHex("FFFFFF"),
        Brightness=2,ExposureCompensation=.5}
    local before={}
    local function refresh()
        if not alive or not perf.bright then return end
        for key,value in pairs(wanted) do
            local old=light[key]
            if old~=value then
                before[key]=old
                light[key]=value
            end
        end
    end
    function perf.setBright(on)
        if on==perf.bright then return end
        perf.bright=on
        if on then
            refresh()
            Run:BindToRenderStep(pointer.step.."_Bright",Enum.RenderPriority.Last.Value,refresh)
        else
            Run:UnbindFromRenderStep(pointer.step.."_Bright")
            for key,old in pairs(before) do
                if light[key]==wanted[key] then light[key]=old end
            end
            table.clear(before)
        end
        if perf.paintLight then perf.paintLight() end
    end
    perf.bright=false
end
local function releaseDig()
    local input=mine.input or client.input
    mine.input=nil
    if mine.down then
        mine.down=false
        if input and input.PrimaryDown and input.PrimarySource=="mouse" then
            input.PrimaryDown=false
            pcall(function() input.PrimaryReleased:Fire() end)
        end
        if input and input.PrimarySource=="mouse" then input.PrimarySource=mine.previousSource end
    end
    if input and mine.delta and input.TouchLookDelta==mine.delta then input.TouchLookDelta=Vector2.zero end
    mine.delta=nil
end
local function brake()
    if mine.walk then
        local hum=mine.walk
        mine.walk=nil
        if hum.Parent then pcall(function() hum:Move(Vector3.zero,false) end) end
    end
end
local function cancelRoute(reason)
    if mine.seal and mine.stopSeal then mine.stopSeal() end
    releaseDig()
    brake()
    mine.action,mine.plan,mine.path,mine.target,mine.origin=nil,nil,nil,nil,nil
    mine.cleared,mine.noShortcut,mine.blocked=nil,nil,nil
    mine.collect=nil
    mine.hidePath()
    mine.status=reason or "Ожидание"
end
local function stopMine(reason)
    if mine.on and ui.session then ui.session.ended=os.clock() end
    if sale.cancel then sale.cancel() end
    sale.book=nil
    mine.on=false
    cancelRoute(reason or "Выключен")
    mine.avoid={}
    mine.lastReject=nil
    if mine.paint then mine.paint() end
end
local function forgetParts()
    if client.added then client.added:Disconnect() client.added=nil end
    if client.removed then client.removed:Disconnect() client.removed=nil end
    world,snapshot,parts,partCursor=nil,nil,{},1
end

local function clearMarkers()
    if anchor then anchor:Destroy() end
    anchor,pool = nil,{}
end
local function reset()
    cache,queue,cursor = {},{},1
    forgetParts()
    client.hits={} client.dirty=true client.rebuild=true
    if mine.on then cancelRoute() end
    clearMarkers()
end
local function cleanup()
    if not alive then return end
    alive = false
    releaseMouse()
    stopMine()
    if mine.stepName then Run:UnbindFromRenderStep(mine.stepName) end
    if mine.drawName then Run:UnbindFromRenderStep(mine.drawName) end
    mine.hidePath(true)
    perf.setBright(false)
    setFast(false)
    if changed then changed:Disconnect() end
    for _,c in ipairs(connections) do c:Disconnect() end
    reset()
end
local function close()
    cleanup()
    if screen.Parent then screen:Destroy() end
end
listen(unload.Event,close)
listen(screen.Destroying,cleanup)
local markerSize = Vector3.new(B,B,B)*0.87
local function drawBoxes(list,position,n)
    if anchor and not anchor.Parent then clearMarkers() end
    if n > 0 and not anchor then
        anchor = make("Part",workspace,{Name="LucidOreOrigin",Anchored=true,CanCollide=false,
            CanTouch=false,CanQuery=false,Transparency=1,CastShadow=false,
            Size=Vector3.new(1,1,1),CFrame=CFrame.new(position.X,position.Y,position.Z)})
    end
    -- Keep local offsets small even when the player is thousands of blocks from spawn.
    if n>0 and (anchor.Position-position).Magnitude>128 then
        anchor.CFrame=CFrame.new(position.X,position.Y,position.Z)
    end
    local origin=n>0 and anchor.CFrame
    for i=1,n do
        local hit = list[i]
        local box = pool[i]
        if not box then
            box = make("BoxHandleAdornment",anchor,{Name="Ore",Adornee=anchor,AlwaysOnTop=true,
                Visible=false,ZIndex=2})
            pool[i] = box
        end
        local size=markerSize
        local cf=origin:ToObjectSpace(CFrame.new(hit.x*B,hit.y*B,hit.z*B))
        if box.Size~=size then box.Size=size end
        if box.CFrame~=cf then box.CFrame=cf end
        if box.Color3~=hit.ore.color then box.Color3=hit.ore.color end
        if box.Transparency==nil or math.abs(box.Transparency-alpha/100)>0.001 then box.Transparency=alpha/100 end
        if not box.Visible then box.Visible=true end
    end
    for i=n+1,#pool do if pool[i].Visible then pool[i].Visible=false end end
end

-- Deduplicate the scan and the world renderer by voxel, including merged ore cuboids.
-- Only verified ids enter the mining queue. Visual hints never become commands.
local function gatherParts(x,y,z,list)
    local seen,out={},{}
    local function add(hit)
        local k=key3(floor(hit.x),floor(hit.y),floor(hit.z))
        if not seen[k] then
            seen[k]=true
            out[#out+1]=hit
        end
    end
    local get,loaded,pending=api and api.GetBlock,api and api.IsLoaded,api and api.IsPending
    local function live(vx,vy,vz)
        if not get or not loaded or not loaded(vx,vz) then return nil end
        if pending and pending(vx,vy,vz) then return false end
        return get(vx,vy,vz)
    end
    for _,h in ipairs(list) do
        local vx,vy,vz=floor(h.x),floor(h.y),floor(h.z)
        local id=live(vx,vy,vz)
        if ids and ids[h.id]==h.ore and (id==h.id or (not get and not h.direct)) then add(h) end
    end
    local function aligned(n) return math.abs(n-math.round(n))<.01 end
    for part in pairs(parts) do
        local ore=keys[part.Name]
        if not world or part.Parent~=world or not ore then
            parts[part]=nil
        elseif (ore.on or ore.mine) and (part.Transparency or 0)<1 and (part.LocalTransparencyModifier or 0)<1 then
            local pos,size=part.Position,part.Size
            local sx,sy,sz=size.X/B,size.Y/B,size.Z/B
            local a,b,c=pos.X/B-sx*.5,pos.Y/B-sy*.5,pos.Z/B-sz*.5
            if aligned(a) and aligned(b) and aligned(c) and aligned(sx) and aligned(sy) and aligned(sz)
                and sx>=.99 and sy>=.99 and sz>=.99 and sx*sy*sz<=S*LAYER
                and a<=x+radius and a+sx>=x-radius and b<=y+radius and b+sy>=y-radius
                and c<=z+radius and c+sz>=z-radius then
                for vx=math.round(a),math.round(a+sx)-1 do
                    for vy=math.round(b),math.round(b+sy)-1 do
                        for vz=math.round(c),math.round(c+sz)-1 do
                            local d=(vx+.5-x)^2+(vy+.5-y)^2+(vz+.5-z)^2
                            if d<=radius*radius and not seen[key3(vx,vy,vz)] then
                                local id=live(vx,vy,vz)
                                if id==nil or (id and ids and ids[id]==ore) then
                                    add({x=vx+.5,y=vy+.5,z=vz+.5,d=d,ore=ore,id=id})
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return out
end


local function scanParts()
    if not snapshot then return end
    local last = min(partCursor+(perf.slow and 319 or 639),#snapshot)
    for i=partCursor,last do
        local p = snapshot[i]
        if p.Parent == world and keys[p.Name] and p:IsA("BasePart") then parts[p]=true client.dirty=true end
    end
    partCursor=last+1
    if partCursor>#snapshot then snapshot=nil end
end

-- Session telemetry is independent of inventory credits and /sell.
function ui.begin(now)
    ui.session={started=now,blocks=0,items=0,diamonds=0,ores=0,trail={},revision=0}
    ui.zoom,ui.follow,ui.nextMap=1,false,0
end
function ui.broken(a)
    local s=ui.session
    if not s or not a.held or a.counted then return end
    a.counted=true
    s.blocks+=1
    if a.focus and not a.pickup then s.untracked=true end
    if ids and ids[a.id] then s.ores+=1 end
end
function ui.picked(job,n)
    local s=ui.session
    if not s or not n or n<=(job.recorded or 0) then return end
    if job.expected and job.expected[Build.sale.item] and next(job.expected)==Build.sale.item
        and not next(job.expected,Build.sale.item) then s.diamonds+=n-(job.recorded or 0) end
    s.items+=n-(job.recorded or 0)
    job.recorded=n
end
function ui.sample(s,p)
    local trail=s.trail
    local n=#trail
    local a,b=trail[n-1],trail[n]
    if same(p,b) then return end
    if a and (p.x-b.x)*(b.z-a.z)==(p.z-b.z)*(b.x-a.x)
        and (p.y-b.y)*(b.x-a.x)==(p.x-b.x)*(b.y-a.y)
        and (p.z-b.z)*(b.y-a.y)==(p.y-b.y)*(b.z-a.z)
        and (p.x-b.x)*(b.x-a.x)+(p.z-b.z)*(b.z-a.z)+(p.y-b.y)*(b.y-a.y)>0 then
        trail[n]=p
    else
        if n>=512 then
            local shorter={trail[1]}
            for i=3,n-1,2 do shorter[#shorter+1]=trail[i] end
            shorter[#shorter+1]=b
            s.trail=shorter
            trail=shorter
            s.simplified=true
        end
        trail[#trail+1]=p
    end
    s.revision+=1
end
local forceRefresh=true
local panel,footer,setOpen,syncMouse,toggleEnabled
local hex=Color3.fromHex
local mint,white,muted,glass,shade,gold=hex("61F0CE"),hex("F5FAFC"),hex("B6CCD1"),hex("14252D"),hex("324851"),hex("FFC95B")
local function rect(class,parent,name,x,y,w,h,bg,r)
    local f=make(class,parent,{Name=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=bg or glass,BackgroundTransparency=bg and 0 or 1,BorderSizePixel=0})
    if r then make("UICorner",f,{CornerRadius=UDim.new(0,r)}) end
    return f
end
local function box(parent,name,x,y,w,h,bg,r)
    return rect("Frame",parent,name,x,y,w,h,bg,r)
end
local function stroke(f,c,t)
    return make("UIStroke",f,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Thickness=1,Color=c or white,Transparency=t or .73})
end
local function pane(parent,name,x,y,w,h)
    local f=box(parent,name,x,y,w,h,glass,18)
    f.BackgroundTransparency=.22
    f.Active=true
    stroke(f)
    make("UIGradient",f,{Rotation=32,Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,hex("504942")),ColorSequenceKeypoint.new(.42,hex("162931")),
        ColorSequenceKeypoint.new(1,hex("1D3D47"))})})
    f.BackgroundColor3=white
    return f
end
local function textStyle(f,str,size,col,center,bold)
    f.Text=str
    f.TextSize=size
    f.TextColor3=col or white
    f.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    f.TextXAlignment=center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
    f.TextTruncate=Enum.TextTruncate.AtEnd
    return f
end
local function label(p,str,x,y,w,h,size,col,center,bold)
    return textStyle(rect("TextLabel",p,"Label",x,y,w,h),str,size,col,center,bold)
end
local function button(p,name,str,x,y,w,h,fn,bg,size)
    local b=textStyle(rect("TextButton",p,name,x,y,w,h,bg,11),str,size or 16,nil,true,true)
    b.Active=true
    b.AutoButtonColor=bg~=nil
    if bg then b.BackgroundTransparency=.15 end
    listen(b.Activated,fn)
    return b
end
local function move(f,x,y,w,h)
    f.Position=UDim2.fromOffset(x,y)
    f.Size=UDim2.fromOffset(w,h)
end
local function line(p,x,y,x2,y2,c,t)
    local a,b=x2-x,y2-y
    local f=box(p,"Line",(x+x2)/2,(y+y2)/2,math.sqrt(a*a+b*b),t,c)
    f.AnchorPoint=Vector2.new(.5,.5)
    f.Rotation=math.deg(math.atan2(b,a))
    return f
end
local function part(v,name,dims,cf,c)
    return make("Part",v,{Name=name,Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,
        CastShadow=false,Size=dims,CFrame=cf,Color=c,Material=Enum.Material.SmoothPlastic})
end
local function viewport(p,x,y,w,h)
    local v=rect("ViewportFrame",p,"Scene",x,y,w,h)
    v.Ambient=hex("B7BFCB")
    v.LightColor=hex("FFF8F0")
    v.LightDirection=Vector3.new(-.36,-1,-.6)
    local cam=make("Camera",v,{FieldOfView=22})
    v.CurrentCamera=cam
    return v,cam
end
-- All icons are local; no uploaded asset IDs or HTTP dependencies.
local function initUI()

    local function logo(parent,x,y,width)
        -- Horizontal slices of the two faces of the supplied lightning-cut letter.
        local mark=box(parent,"Lucid",x,y,width,width*.85)
        for _,poly in ipairs({{{0,1},{.17,.71},{.34,.59},{.24,.81},{.69,.39},{.52,.74},{1,.74},{.84,1}},
            {{.095,.69},{.39,0},{.77,0},{.50,.47},{.44,.53},{.5,.38}}}) do
            for i=0,35 do
                local h=(i+.5)/36
                local xs={}
                for j,a in ipairs(poly) do
                    local b=poly[j%#poly+1]
                    if (a[2]<h)~=(b[2]<h) then xs[#xs+1]=a[1]+(b[1]-a[1])*(h-a[2])/(b[2]-a[2]) end
                end
                table.sort(xs)
                for j=1,#xs,2 do
                    local f=box(mark,"Edge",0,0,1,1,white)
                    f.Position=UDim2.fromScale(xs[j],i/36)
                    f.Size=UDim2.new(xs[j+1]-xs[j],0,1/36,1)
                end
            end
        end
    end
    local function cube(p,i,x,y,size)
        local v,cam=viewport(p,x,y,size,size)
        cam.CFrame=CFrame.lookAt(Vector3.new(4.5,4.2,5.6),Vector3.zero)
        local ore=Color3.fromHex(Build.ores[i][2])
        local stone=i==9 and hex("88443D") or i==10 and hex("674239") or hex("65717C")
        if i==4 then ore=hex("151C24") end
        part(v,"Core",Vector3.new(1.72,1.72,1.72),CFrame.new(),stone)
        for face=1,3 do
            local turn=face==1 and CFrame.new() or face==2 and CFrame.Angles(0,math.pi/2,0) or CFrame.Angles(-math.pi/2,0,0)
            for k,spot in ipairs({{-2,2},{1,1},{2,-2},{-1,-1},{0,2},{-2,0},{0,-2},{2,2}}) do
                local col=k<5 and ore or stone:Lerp(k%2==0 and white or Color3.new(),.17)
                local u=spot[1]*.286*(face==2 and -1 or 1)
                local pos=turn*CFrame.new(u,spot[2]*.286,.879)
                part(v,"Pixel",Vector3.new(.27,.27,.11),pos,col)
                if k<5 then
                    part(v,"Edge",Vector3.new(.26,.09,.04),pos*CFrame.new(0,.085,.045),col:Lerp(white,.38))
                end
            end
        end
    end
    local function toggle(p,x,y)
        local rail=box(p,"Track",x,y,48,26,shade,14)
        stroke(rail,nil,.82)
        local dot=box(rail,"Thumb",3,3,20,20,white,11)
        local last
        return function(on)
            on=not not on
            if on==last then return end
            rail.BackgroundColor3=on and mint or shade
            local pos=UDim2.fromOffset(on and 25 or 3,3)
            if last==nil then dot.Position=pos else Tween:Create(dot,TweenInfo.new(.12),{Position=pos}):Play() end
            last=on
        end
    end
    local function icon(p,n,x,y)
        local f=box(p,"Icon",x,y,32,32)
        local paths={
            {{1,11,8,3,24,3,31,11,16,30,1,11,31,11},{8,3,16,30,24,3}},
            {{3,29,25,7},{2,26,22,6},{10,3,18,3,28,13,30,21,24,14,16,7,10,3}},
            {{1,6,31,6},{1,16,31,16},{1,26,31,26}},
            {{6,3,22,3,22,9},{22,23,22,29,6,29,6,3},{12,16,31,16,25,10},{31,16,25,22}}
        }
        for _,path in ipairs(paths[n]) do
            for i=1,#path-2,2 do line(f,path[i],path[i+1],path[i+2],path[i+3],white,2) end
        end
        if n==3 then for i,u in ipairs({9,24,13}) do box(f,"Grip",u-3,10*i-8,7,8,white,4) end end
        return f
    end
    local root=box(screen,"Bounds",0,0,1,1)
    root.Size=UDim2.fromScale(1,1)
    local badge=pane(root,"Watermark",10,8,436,46)
    badge.ZIndex=4
    local badgeScale=make("UIScale",badge,{Scale=1})
    logo(badge,13,10,30)
    label(badge,"LUCID",52,0,76,46,19,white,false,true)
    label(badge,"OpenCraft",137,0,102,46,16)
    local fps=label(badge,"— FPS",238,0,86,46,16,white,true)
    local ping=label(badge,"— ms",329,0,76,46,16,white,true)
    for _,x in ipairs({123,232,326}) do box(badge,"Rule",x,11,1,24,muted).BackgroundTransparency=.6 end
    local badgeTag=box(badge,"State",410,18,10,10,muted,6)
    local badgeGrip=box(badge,"Open",0,0,390,46)
    badgeGrip.Active=true
    local stopBadge=button(badge,"Stop","",0,52,278,43,function() stopMine("Ручной стоп") end,hex("54303F"),15)
    local openRoute
    local mapBadge=button(badge,"Route","Маршрут",286,52,150,43,function() openRoute() end,shade,16)
    sale.line=label(badge,"",0,100,436,32,14,mint,true)
    sale.line.BackgroundTransparency=.18
    panel=box(root,"Panel",0,0,1080,554)
    panel.Active=true
    local scale=make("UIScale",panel,{Scale=1})
    local dock=pane(panel,"Navigation",0,0,108,554)
    local brand=box(dock,"Logo",25,22,58,56)
    logo(brand,1,1,56)
    local header=pane(panel,"Header",126,0,954,66)
    local head=box(header,"Grip",0,0,405,66)
    head.Active=true
    local title=label(head,"Руды",20,0,292,66,26,white,false,true)
    local count=label(head,"",219,0,168,66,16,muted)
    local power=box(header,"Power",584,0,292,66)
    label(power,"Подсветка",0,0,128,66,18)
    local bindCaption=label(power,"X",126,14,96,38,14,white,true)
    local powerSwitch=toggle(power,233,20)
    local pages=rect("ScrollingFrame",panel,"Pages",126,82,954,444)
    pages.CanvasSize=UDim2.fromOffset(0,444)
    pages.ScrollBarThickness=3
    pages.ScrollBarImageColor3=mint
    pages.ScrollingDirection=Enum.ScrollingDirection.Y
    pages.ClipsDescendants=true
    local children,tabs,lights={},{},{}
    for i,name in ipairs({"Ores","AutoMine","Settings","Route"}) do children[i]=box(pages,name,0,0,954,444) end
    local orePage,minePage,settings,detail=table.unpack(children)
    footer=label(panel,"",126,528,954,24,14,white,true)
    footer.BackgroundTransparency=.24
    make("UICorner",footer,{CornerRadius=UDim.new(0,10)})
    local overlay=box(panel,"Overlay",0,0,1080,554,hex("071119"),18)
    overlay.ZIndex=9
    overlay.BackgroundTransparency=.25
    overlay.Active=true
    overlay.Visible=false
    local popup=pane(overlay,"Palette",0,0,442,298)
    popup.AnchorPoint=Vector2.new(.5,.5)
    popup.Position=UDim2.fromScale(.5,.5)
    local popupTitle=label(popup,"",20,4,340,50,19,white,false,true)
    local picked,capture,slide
    local bindingButtons={}
    local function cancelBind()
        capture=nil
        for key,b in pairs(bindingButtons) do b.Text=binds[key].Name end
        bindCaption.Text=binds.power.Name
    end
    -- CharacterController.frameUpdate (p244) applies LockCenter every frame on PC.
    -- OpenCraftCharacter is scheduled at Camera + 1 in the second dump.
    local function showMouse()
        if not alive or not screen.Parent or not panel.Visible or not screen.Enabled
            or not pointer.focused or GuiService.MenuIsOpen then return end
        if Input.MouseBehavior~=Enum.MouseBehavior.Default then Input.MouseBehavior=Enum.MouseBehavior.Default end
        if not Input.MouseIconEnabled then Input.MouseIconEnabled=true end
    end
    syncMouse=function()
        if not (alive and screen.Parent and screen.Enabled and panel.Visible and Input.MouseEnabled and pointer.focused)
            or GuiService.MenuIsOpen then
            releaseMouse()
            return
        end
        if pointer.bound then return end
        pointer.before={behavior=Input.MouseBehavior,icon=Input.MouseIconEnabled}
        pointer.modal.Modal=true
        Run:BindToRenderStep(pointer.step,Enum.RenderPriority.Last.Value+1,showMouse)
        pointer.bound=true
        showMouse()
    end
    local layout
    setOpen=function(value)
        cancelBind()
        overlay.Visible=false
        slide=nil
        panel.Visible=value
        if mine.paint then mine.paint() end
        if not value and layout and mine.on then layout() end
        if value then ui.nextMap=0 end
        syncMouse()
    end
    local function setTab(n)
        cancelBind()
        overlay.Visible=false
        slide=nil
        ui.page=n
        pages.CanvasPosition=Vector2.zero
        title.Text=({"Руды","AutoMine","Настройки","Маршрут"})[n]
        power.Visible=n==1
        for i,page in ipairs(children) do
            page.Visible=n==i
            if tabs[i] then
                local active=i==(n==4 and 2 or n)
                tabs[i].BackgroundTransparency=active and .5 or 1
                lights[i].Visible=active
            end
        end
        ui.nextMap=0
        if layout then layout() end
        if mine.paint then mine.paint() end
    end
    openRoute=function() setTab(4) setOpen(true) end
    for i,name in ipairs({"Руды","AutoMine","Настройки"}) do
        local b=button(dock,"Nav"..i,"",7,104+(i-1)*110,94,92,function() setTab(i) end,hex("347566"))
        tabs[i]=b
        lights[i]=box(b,"Active",0,15,4,62,mint,2)
        icon(b,i,31,11)
        label(b,name,2,52,90,32,14,white,true,true)
    end
    local exit=button(dock,"Unload","",7,469,94,70,close)
    icon(exit,4,31,8)
    label(exit,"Выгрузить",2,41,90,24,13,muted,true)
    local back=button(header,"Back","‹",6,7,50,52,function() setTab(2) end,nil,32)
    pointer.modal=button(header,"Minimize","×",892,6,54,54,function() setOpen(false) end,nil,30)
    toggleEnabled=function()
        enabled=not enabled
        powerSwitch(enabled)
        badgeTag.BackgroundColor3=enabled and mint or muted
        forceRefresh=true
        if not enabled then stopMine() reset() end
        footer.Text=enabled and "Поиск руды…" or "Подсветка выключена"
    end
    button(power,"Toggle","",0,0,292,66,toggleEnabled)
    button(badge,"QuickToggle","",391,0,45,46,toggleEnabled)
    local tiles,swatches={},{}
    local function countOre()
        local n=0
        for _,ore in ipairs(ores) do if ore.on then n+=1 end end
        return n.." / "..#ores
    end
    for i,ore in ipairs(ores) do
        local tile=pane(orePage,"Ore"..i,0,0,178,214)
        tiles[i]=tile
        local edge=tile:FindFirstChildOfClass("UIStroke")
        local flip=toggle(tile,116,14)
        cube(tile,i,24,43,130)
        label(tile,ore.title,3,169,172,40,i==10 and 16 or 19,white,true,true)
        local function paint()
            flip(ore.on)
            edge.Color=ore.on and mint or white
            edge.Transparency=ore.on and .2 or .76
            if ui.page==1 then count.Text=countOre() end
        end
        button(tile,"Filter","",0,0,178,214,function()
            ore.on=not ore.on
            paint()
            forceRefresh=true
        end)
        local chooseColor=button(tile,"ChooseColor","",0,0,62,54,function()
            picked=i
            popupTitle.Text="Цвет • "..ore.title
            overlay.Visible=true
        end)
        swatches[i]=box(chooseColor,"Swatch",16,16,22,22,ore.color,12)
        paint()
    end
    button(popup,"Close","×",380,4,54,48,function() overlay.Visible=false end,nil,25)
    for i,color in ipairs(palette) do
        button(popup,"Color"..i,"",22+(i-1)%5*81,62+floor((i-1)/5)*77,72,65,function()
            if picked then
                ores[picked].color=color
                swatches[picked].BackgroundColor3=color
                forceRefresh=true
                ores[picked].repaint()
            end
            overlay.Visible=false
        end,color)
    end
    local mineButton=button(header,"Start","",566,10,306,46,function()
        if mine.on then stopMine("Ручной стоп") return end
        for _,o in ipairs(ores) do
            if o.mine then
                if not enabled then toggleEnabled() end
                mine.start()
                return
            end
        end
        stopMine("Выбери руду")
    end,shade,17)
    local picker=pane(minePage,"Targets",1,1,503,442)
    label(picker,"Что добывать",20,4,300,58,22,white,false,true)
    local pickedCount=label(picker,"",366,5,114,54,17,muted,true)
    for i,ore in ipairs(ores) do
        ore.mine=i==1
        local b=button(picker,"Pick"..i,"",15+floor((i-1)/5)*241,65+(i-1)%5*74,231,65,function()
            if mine.on then stopMine("Выбор изменён") end
            ore.mine=not ore.mine
            ore.repaint()
        end,shade)
        local edge=stroke(b)
        cube(b,i,4,7,50)
        local name=label(b,ore.title,58,0,131,65,i==10 and 15 or 17,white,false,true)
        name.TextWrapped=true
        local tick=label(b,"",194,19,26,26,17,glass,true,true)
        make("UICorner",tick,{CornerRadius=UDim.new(1,0)})
        stroke(tick,nil,.4)
        function ore.repaint()
            b.BackgroundColor3=ore.mine and hex("226053") or shade
            b.BackgroundTransparency=ore.mine and .24 or .62
            edge.Color=ore.mine and mint or white
            edge.Transparency=ore.mine and .14 or .82
            tick.Text=ore.mine and "✓" or ""
            tick.BackgroundColor3=mint
            tick.BackgroundTransparency=ore.mine and 0 or 1
            local n=0
            for _,o in ipairs(ores) do if o.mine then n+=1 end end
            pickedCount.Text=n.." / "..#ores
        end
        ore.repaint()
    end
    local preview=pane(minePage,"RoutePreview",518,1,435,234)
    label(preview,"Маршрут",18,0,182,50,21,white,false,true)
    local previewStatus=label(preview,"",183,0,230,50,14,mint)
    previewStatus.TextXAlignment=Enum.TextXAlignment.Right
    ui.preview=previewStatus
    local auto=pane(minePage,"SalePanel",518,249,435,194)
    label(auto,"Автоселл",19,2,205,50,21,white,false,true)
    local sellFlip=toggle(auto,363,15)
    local saleTrack=box(auto,"Progress",21,64,318,12,shade,6)
    local saleFill=box(saleTrack,"Fill",0,0,0,12,mint,6)
    local amount=label(auto,"",344,46,80,46,17,white,true)
    label(auto,"Только добыча",20,87,222,38,16)
    label(auto,"Резерв блоков",20,121,222,38,16)
    label(auto,tostring(Build.sale.stack),351,121,70,38,17,white,true,true)
    local saleNote=label(auto,"",20,156,396,28,14,muted)
    sale.button=button(auto,"AutoSell","",0,0,435,88,function()
        if mine.on then stopMine("Настройки продажи изменены") end
        sale.failed=false
        sale.on=not sale.on
        sale.nextCheck=0
        sale.note=sale.on and "Жду добычу" or ""
        sale.paint()
    end)
    function sale.paint()
        sellFlip(sale.on)
        local n=sale.progress and sale.progress() or 0
        amount.Text=n.." / "..Build.sale.threshold
        saleFill.Size=UDim2.fromScale(min(1,n/Build.sale.threshold),1)
        saleNote.Text=sale.note
    end
    local mapCard=pane(detail,"FullRoute",1,1,652,442)
    label(mapCard,"Весь маршрут",18,0,238,54,21,white,false,true)
    ui.mapTarget=label(mapCard,"",260,0,367,54,16,mint)
    ui.mapTarget.TextXAlignment=Enum.TextXAlignment.Right
    local function scene(p,x,y,w,h)
        local v,cam=viewport(p,x,y,w,h)
        local layer=box(p,"Overlay",x,y,w,h)
        layer.ClipsDescendants=true
        local hint=label(layer,"",6,0,w-12,h,16,muted,true)
        hint.TextWrapped=true
        return {v=v,cam=cam,layer=layer,w=w,h=h,hint=hint,bars={},models={}}
    end
    ui.mini=scene(preview,6,49,423,178)
    ui.full=scene(mapCard,5,53,642,323)
    button(preview,"Expand","",0,0,435,234,openRoute)
    line(mapCard,19,406,46,406,mint,4)
    label(mapCard,"Пройдено",53,384,100,44,15)
    for i=0,2 do line(mapCard,157+i*10,406,163+i*10,406,white,3) end
    label(mapCard,"Впереди",195,384,94,44,15)
    local function zoom(delta)
        ui.zoom=clamp(ui.zoom+delta,1,5)
        ui.follow=ui.zoom>1
        ui.nextMap=0
    end
    button(mapCard,"Plus","+",428,381,58,50,function() zoom(.5) end,shade,24)
    button(mapCard,"Minus","−",497,381,58,50,function() zoom(-.5) end,shade,24)
    button(mapCard,"Focus","◎",566,381,64,50,function()
        ui.follow=not ui.follow
        ui.zoom=ui.follow and 2 or 1
        ui.nextMap=0
    end,shade,26)
    local stats=pane(detail,"Session",668,1,285,442)
    label(stats,"За сессию",20,0,247,56,22,white,false,true)
    local function metric(y,str,c)
        box(stats,"Rule",16,y,253,1,muted).BackgroundTransparency=.74
        local heading=label(stats,str,20,y+3,249,29,15,muted)
        return label(stats,"0",20,y+28,245,43,28,c,false,true),heading
    end
    local clockLabel=metric(56,"Время",white)
    local gainLabel,gainTitle=metric(133,"Подобрано с целей",mint)
    local blocksLabel=metric(210,"Вскопано блоков",white)
    local oreLabel=label(stats,"",20,280,252,28,14,muted)
    label(stats,"Цель",20,311,60,44,16,white,false,true)

    local function adjust(n) ui.goal=clamp(ui.goal+n,1,999999) mine.paint() end
    button(stats,"Less","−",78,311,44,44,function() adjust(-1) end,shade,21)
    button(stats,"More","+",217,311,46,44,function() adjust(1) end,shade,21)
    local target=rect("TextBox",stats,"Goal",123,311,92,44)
    textStyle(target,"512",18,mint,true,true)
    target.ClearTextOnFocus=true

    listen(target.FocusLost,function()
        local n=tonumber(target.Text)
        if n and n%1==0 and n>=1 and n<=999999 then ui.goal=n end
        target.Text=tostring(ui.goal)
        mine.paint()
    end)
    local progress=box(stats,"Track",19,375,247,13,shade,7)
    local filled=box(progress,"Fill",0,0,0,13,mint,7)
    local ratio=label(stats,"",20,393,173,39,16)
    local percent=label(stats,"",198,393,75,39,16,mint,true,true)
    function mine.paint()
        local m=mine.on
        local n=ui.page
        mineButton.Visible=n==2 or n==4
        mineButton.Text=m and "■   Остановить   [H]" or "Запустить AutoMine"
        mineButton.BackgroundColor3=m and hex("643B49") or hex("216759")
        stopBadge.Visible=m and not panel.Visible
        mapBadge.Visible=m and not panel.Visible
        stopBadge.Text="Стоп  •  "..mine.status
        local pickup=mine.lastPickup
        sale.line.Text=(sale.on or sale.failed) and sale.note or (pickup and os.clock()<pickup.untilTime and pickup.text or "")
        sale.line.Visible=m and not panel.Visible and sale.line.Text~=""
        sale.paint()
        count.Text=n==1 and countOre() or n==3 and "" or mine.status
        if not count.Visible and (n==2 or n==4) then footer.Text=mine.status end
        local s=ui.session
        local blocks=s and s.blocks or 0
        local t=s and floor((s.ended or os.clock())-s.started) or 0
        clockLabel.Text=string.format("%02d:%02d:%02d",floor(t/3600),floor(t/60)%60,t%60)
        gainLabel.Text=s and s.untracked and "≥ "..s.items or tostring(s and s.items or 0)
        gainTitle.Text=s and s.items>0 and s.items==s.diamonds and "Подобрано алмазов" or "Подобрано с целей"
        blocksLabel.Text=tostring(blocks)
        oreLabel.Text="Из них руды  •  "..(s and s.ores or 0)
        if not target:IsFocused() then target.Text=tostring(ui.goal) end
        local k=min(1,blocks/ui.goal)
        filled.Size=UDim2.fromScale(k,1)
        ratio.Text=blocks.." / "..ui.goal
        percent.Text=floor(100*k).."%"
    end
    local view=pane(settings,"Display",1,1,503,442)
    label(view,"Подсветка",20,0,350,68,23,white,false,true)
    local function stepper(y,name,lo,hi,step,get,set,unit)
        local f=box(view,"Setting",20,y,463,114)
        label(f,name,0,0,314,40,18)
        local value=label(f,"",343,0,120,40,18,mint)
        value.TextXAlignment=Enum.TextXAlignment.Right
        local rail=box(f,"Slider",66,64,331,7,shade,4)
        local fill=box(rail,"Fill",0,0,1,7,mint,4)
        local dot=box(rail,"Thumb",0,-7,21,21,white,11)
        dot.AnchorPoint=Vector2.new(.5,0)
        local function apply(x)
            set(clamp(lo+math.round((x-lo)/step)*step,lo,hi))
            local t=(get()-lo)/(hi-lo)
            fill.Size=UDim2.fromScale(t,1)
            dot.Position=UDim2.new(t,0,0,-7)
            value.Text=tostring(get())..unit
            forceRefresh=true
        end
        local hit=box(f,"Drag",53,43,357,50)
        hit.Active=true
        listen(hit.InputBegan,function(input)
            if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
            slide={input=input,update=function(pos)
                local t=clamp((pos.X-rail.AbsolutePosition.X)/max(1,rail.AbsoluteSize.X),0,1)
                apply(lo+(hi-lo)*t)
            end}
            slide.update(input.Position)
        end)
        button(f,"Decrease","−",0,43,50,50,function() apply(get()-step) end,shade,23)
        button(f,"Increase","+",413,43,50,50,function() apply(get()+step) end,shade,23)
        apply(get())
    end
    stepper(75,"Радиус в блоках",4,48,4,function() return radius end,function(n) radius=n end,"")
    stepper(192,"Прозрачность",0,90,5,function() return alpha end,function(n) alpha=n end,"%")
    stepper(309,"Лимит блоков",32,256,32,function() return limit end,function(n) limit=n end,"")
    local keyboard=pane(settings,"Binds",518,1,435,234)
    label(keyboard,"Клавиши",20,0,300,58,22,white,false,true)
    for i,k in ipairs({"menu","power","stop"}) do
        local y=60+(i-1)*55
        label(keyboard,({"Меню","Подсветка","Стоп AutoMine"})[i],20,y,220,47,17)
        if i==3 then label(keyboard,"H",242,y,173,47,17,muted,true,true)
        else
            bindingButtons[k]=button(keyboard,"Bind"..k,"",242,y,173,47,function()
                cancelBind()
                capture=k
                bindingButtons[k].Text="Нажми клавишу"
            end,shade,15)
        end
    end
    local graphics=pane(settings,"Graphics",518,249,435,194)
    label(graphics,"Графика",20,0,215,58,22,white,false,true)
    label(graphics,"FPS Boost",20,60,280,56,18)
    label(graphics,"Fullbright",20,122,280,56,18)
    local fast,bright=toggle(graphics,361,75),toggle(graphics,361,137)
    function perf.paintLight() bright(perf.bright) end
    fast(perf.on)
    perf.paintLight()
    button(graphics,"Fast","",0,56,435,60,function() setFast(not perf.on) fast(perf.on) end)
    button(graphics,"Light","",0,118,435,62,function() perf.setBright(not perf.bright) end)
    local moving,movedPanel,movedBadge
    local W,H=1080,554
    local function place(obj,x,y)
        local area=root.AbsoluteSize
        local onBadge=obj==badge
        local s=onBadge and badgeScale.Scale or scale.Scale
        local w,h=onBadge and 436 or W,onBadge and (mine.on and 132 or 46) or H
        obj.Position=UDim2.fromOffset(clamp(x,0,max(0,area.X-w*s)),clamp(y,0,max(0,area.Y-h*s)))
    end
    local groups={}
    local function fit(f,x,y,s)
        if not groups[f] then groups[f]=make("UIScale",f,{Scale=1}) end
        groups[f].Scale=s
        f.Position=UDim2.fromOffset(x,y)
    end
    function ui.metrics(x,y,touch)
        local tall=y>x*1.04
        local w=tall and 560 or 1080
        local b=min(touch and .76 or 1.22,(x-16)/436,(y-8)/140)
        b=max(.05,b)
        local top=math.ceil(46*b)+14
        local minH=tall and 810 or (touch and 390 or 554)
        local s=max(.05,min((x-18)/w,(y-top-10)/minH,touch and .84 or 1.32))
        return tall,w,clamp(floor((y-top-10)/s),minH,tall and 1220 or 554),s,b,top
    end
    local dockScale=make("UIScale",dock,{Scale=1})
    layout=function()
        local a=root.AbsoluteSize
        if a.X<32 or a.Y<64 then return end
        local tall,w,h,s,b,top=ui.metrics(a.X,a.Y,Input.TouchEnabled and not Input.KeyboardEnabled)
        W,H=w,h
        scale.Scale=s
        badgeScale.Scale=b
        local factor=tall and 1 or H/554
        dockScale.Scale=factor
        move(dock,54*(1-factor),0,tall and W or 108,tall and 98 or 554)
        brand.Position=tall and UDim2.fromOffset(13,23) or UDim2.fromOffset(25,22)
        for i,tab in ipairs(tabs) do
            move(tab,tall and 88+(i-1)*123 or 7,tall and 3 or 104+(i-1)*110,94,92)
        end
        move(exit,tall and 458 or 7,tall and 14 or 469,94,70)
        local left=tall and 0 or 126
        local width=W-left
        local topY=tall and 110 or 0
        move(header,left,topY,width,66)
        move(head,0,0,tall and 180 or 405,66)
        back.Visible=ui.page==4
        move(title,ui.page==4 and 54 or 20,0,tall and 148 or 230,66)
        title.TextSize=tall and 21 or 26
        count.Visible=not tall
        move(count,ui.page==1 and 119 or 222,0,320,66)
        move(power,width-370,0,292,66)
        move(mineButton,width-(tall and 334 or 388),10,tall and 264 or 306,46)
        move(pointer.modal,width-62,6,54,54)
        local pageH=H-topY-110
        move(pages,left,topY+82,width,pageH)
        move(footer,left,H-26,width,24)
        if tall and ui.page~=1 and ui.page~=3 then footer.Text=mine.status end
        local heights=tall and {908,1050,1050,950} or {444,444,444,444}
        pages.CanvasSize=UDim2.fromOffset(0,heights[ui.page])
        for i,c in ipairs(children) do c.Size=UDim2.fromOffset(width,heights[i]) end
        for i,tile in ipairs(tiles) do
            local cols=tall and 3 or 5
            tile.Position=UDim2.fromOffset(2+(i-1)%cols*(tall and 188 or 193),2+floor((i-1)/cols)*227)
        end
        for _,f in ipairs({picker,view}) do fit(f,tall and 6 or 1,1,tall and 1.08 or 1) end
        for _,f in ipairs({preview,keyboard}) do fit(f,tall and 6 or 518,tall and 494 or 1,tall and 1.25 or 1) end
        for _,f in ipairs({auto,graphics}) do fit(f,tall and 6 or 518,tall and 799 or 249,tall and 1.25 or 1) end
        fit(mapCard,tall and 5 or 1,1,tall and .84 or 1)
        fit(stats,tall and 5 or 668,tall and 390 or 1,tall and 1.25 or 1)
        stats.Size=UDim2.fromOffset(tall and 437 or 285,442)
        for _,f in ipairs({clockLabel,gainLabel,blocksLabel}) do
            f.TextXAlignment=tall and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
            f.Size=UDim2.fromOffset(tall and 394 or 245,43)
        end
        progress.Size=UDim2.fromOffset(tall and 396 or 247,13)
        move(percent,tall and 343 or 198,393,75,39)

        panel.Size=UDim2.fromOffset(w,h)
        overlay.Size=panel.Size
        place(panel,movedPanel and panel.Position.X.Offset or (a.X-w*s)/2,movedPanel and panel.Position.Y.Offset or top+(a.Y-top-h*s)/2)
        place(badge,movedBadge and badge.Position.X.Offset or 10,movedBadge and badge.Position.Y.Offset or 6)
        ui.nextMap=0
    end
    local function press(input)
        return input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch
    end
    local function drag(handle,f)
        listen(handle.InputBegan,function(input)
            if moving or not press(input) then return end
            moving={input=input,obj=f,origin=f.Position,start=input.Position}
        end)
    end
    drag(badgeGrip,badge)
    drag(head,panel)
    local function changes(d,input)
        return d and (input==d.input or (d.input.UserInputType==Enum.UserInputType.MouseButton1
            and input.UserInputType==Enum.UserInputType.MouseMovement))
    end
    listen(Input.InputChanged,function(input)
        if changes(slide,input) then slide.update(input.Position) end
        if not changes(moving,input) then return end
        local d=input.Position-moving.start
        if not moving.moved and d.Magnitude<6 then return end
        moving.moved=true
        if moving.obj==panel then movedPanel=true else movedBadge=true end
        place(moving.obj,moving.origin.X.Offset+d.X,moving.origin.Y.Offset+d.Y)
    end)
    listen(Input.InputEnded,function(input)
        if slide and input==slide.input then slide=nil end
        if moving and input==moving.input then
            if moving.obj==badge and not moving.moved then setOpen(not panel.Visible) end
            moving=nil
        end
    end)
    local function overUI(pos)
        for _,o in ipairs(guiRoot:GetGuiObjectsAtPosition(pos.X,pos.Y)) do
            if o:IsDescendantOf(screen) and o~=root then return true end
        end
        return false
    end
    listen(Input.InputBegan,function(input,processed)
        local key=input.KeyCode
        if mine.on and (key==Enum.KeyCode.H or ((key==Enum.KeyCode.W or key==Enum.KeyCode.S
            or key==Enum.KeyCode.A or key==Enum.KeyCode.D or key==Enum.KeyCode.Space) and not Input:GetFocusedTextBox())
            or (press(input) and not overUI(input.Position))) then
            stopMine("Ручной стоп")
            return
        end
        if not pointer.focused or GuiService.MenuIsOpen or not screen.Enabled or Input:GetFocusedTextBox()
            or input.UserInputType~=Enum.UserInputType.Keyboard then return end
        if capture then
            if key==Enum.KeyCode.Escape then cancelBind() return end
            if key==Enum.KeyCode.Unknown or key==Enum.KeyCode.H then return end
            local other=capture=="power" and "menu" or "power"
            if binds[other]==key then bindingButtons[capture].Text="Уже занято" return end
            binds[capture]=key
            cancelBind()
        elseif key==binds.menu then setOpen(not panel.Visible)
        elseif key==binds.power and (not processed or panel.Visible) then toggleEnabled() end
    end)
    local frames,elapsed,lastNet=0,0,-10
    function ui.tick(now,dt)
        frames+=1
        elapsed+=dt
        if elapsed>=.6 then
            fps.Text=math.round(frames/elapsed).." FPS"
            frames,elapsed=0,0
            if now-lastNet>1.5 then
                lastNet=now
                local ok,v=pcall(function() return player:GetNetworkPing() end)
                ping.Text=ok and type(v)=="number" and v>=0 and v<60 and math.round(v*1000).." ms" or "— ms"
            end
        end
        if mine.on and now>=(ui.nextSample or 0) then
            ui.nextSample=now+.10
            ui.track()
        end
        if panel.Visible and (ui.page==2 or ui.page==4) and now>=(ui.nextMap or 0) then
            ui.nextMap=now+((perf.slow or Input.TouchEnabled) and .42 or .25)
            local ok,err=pcall(ui.draw,now)
            if not ok then
                ui.nextMap=now+2
                warn("[LUCID] Локатор • "..tostring(err))
            end
        end
    end
    setTab(1)
    listen(Input.WindowFocusReleased,function()
        moving,slide=nil,nil
        pointer.focused=false
        if mine.on then stopMine("Нет фокуса") end
        cancelBind()
        releaseMouse()
    end)
    listen(Input.WindowFocused,function() pointer.focused=true syncMouse() end)
    listen(GuiService.MenuOpened,function() if mine.on then stopMine("Пауза") end releaseMouse() end)
    listen(GuiService.MenuClosed,syncMouse)
    listen(screen:GetPropertyChangedSignal("Enabled"),function()
        if not screen.Enabled and mine.on then stopMine("Пауза") end
        syncMouse()
    end)
    listen(Input:GetPropertyChangedSignal("MouseEnabled"),syncMouse)
    listen(root:GetPropertyChangedSignal("AbsoluteSize"),layout)
    layout()

end
initUI()
local mode,dimension,issue="parts",nil,"Загрузка"
local lastResolve,resolving=-10,false
local function usable(a)
    return type(a)=="table" and (a.RendererUp==true or a.WorldReady==true)
        and (type(a.ChunkBuffer)=="function" or (type(a.GetBlock)=="function" and type(a.IsLoaded)=="function"))
end
local function module(parent,name)
    local obj=parent and parent:FindFirstChild(name)
    if not obj then return nil end
    local ok,value=pcall(require,obj)
    if ok and type(value)=="table" then return value end
end
local function useApi(a,map)
    if api and api~=a and mine.on then stopMine("Мир изменился") end
    if changed then changed:Disconnect() changed=nil end
    reset()
    api,ids,dimension,client.seed=a,map,a.Dimension,a.Seed
    if a.BlockChanged and type(a.BlockChanged.Connect)=="function" then
        changed=a.BlockChanged:Connect(function(x,y,z)
            if not enabled or type(x)~="number" or type(y)~="number" or type(z)~="number" then return end
            local job=cache[sliceKey(floor(x/S),floor(y/S),floor(z/S))]
            if job then
                job.stamp=-1
                -- Keep existing hits until the rescan, validating each with live GetBlock.
                -- Do not keep resetting a partially read slice on a stream of edits.
                if not job.partial then client.rebuild=true end
                client.dirty=true
            end
        end)
    end
    client.rebuild=true
    forceRefresh=true
    mine.waitApi=nil
end
-- A runtime may expose the published voxel table without providing the shared
-- registry module. Check live, rendered ore keys against both the getter and layout.
local function matchesDump(a)
    if type(a.GetBlock)~="function" or type(a.ChunkBuffer)~="function" then return false end
    local samples,used,count=0,{},0
    for part in pairs(parts) do
        samples+=1
        if samples>64 then break end
        if part.Parent==world and keys[part.Name] and not used[part.Name] then
            local pos=part.Position
            local x,y,z=floor(pos.X/B),floor(pos.Y/B),floor(pos.Z/B)
            local buf=a.ChunkBuffer(floor(x/S),floor(z/S))
            local height=bufferHeight(buf)
            if height and y>=0 and y<height then
                local id=bit32.band(buffer.readu16(buf,(y*LAYER+z%S*S+x%S)*BYTES),MASK)
                if Build.known[id]==part.Name and a.GetBlock(x,y,z)==id then
                    used[part.Name]=true
                    count+=1
                    if count>=2 then return true end
                end
            end
        end
    end
    return false
end
local function resolve()
    local sharedFolder=Replicated:FindFirstChild(Build.shared)
    local ps=player:FindFirstChild("PlayerScripts")
    local folder=ps and ps:FindFirstChild(Build.client)
    local cfg=module(sharedFolder,"Constants")
    local cm=module(sharedFolder,"ChunkMath")
    if cfg and cfg.BLOCK_SIZE~=B then return "Изменён размер блока" end
    local versionOK=cfg and cfg.GAME_VERSION==Build.version
    if cm and (cm.CHUNK_SIZE~=S or cm.ID_MASK~=MASK or cm.BYTES_PER_VOXEL~=BYTES
        or (cm.index and cm.index(1,2,3)~=1+3*S+2*LAYER)) then return "Формат изменился" end
    -- VoxelAPI explicitly publishes its active instance. A second module instance may
    -- be the uninitialized stub. Never use a stub as an all-air map.
    local a=_G.OpenCraftVoxel
    local function current(candidate)
        if not usable(candidate) then return false end
        local char=player.Character
        local rootPart=char and char:FindFirstChild("HumanoidRootPart")
        if not rootPart or not candidate.IsLoaded then return true end
        local p=rootPart.Position
        local ok,loaded=pcall(candidate.IsLoaded,floor(p.X/B),floor(p.Z/B))
        return ok and loaded==true
    end
    local backup=a
    if not current(a) and type(getrenv)=="function" then
        local ok,export=pcall(function() return getrenv()._G.OpenCraftVoxel end)
        if ok and usable(export) then a=export end
    end
    if not current(a) then
        local published=module(folder,"VoxelAPI")
        if current(published) or not usable(a) then a=published end
    end
    if not usable(a) and usable(backup) then a=backup end
    if not usable(a) then return "Нет активных чанков" end
    local reg=module(sharedFolder,"BlockRegistry")
    local map={}
    if reg and type(reg.Get)=="function" then map=registryMap(reg,keys) end
    -- Only use the matching dump's fallback IDs with corroborating layout information.
    if (versionOK and cm) or (not next(map) and not cfg and matchesDump(a)) then
        for id,k in pairs(Build.known) do
            local def
            if reg and reg.Get then
                local ok,d=pcall(reg.Get,id)
                if ok then def=d end
            end
            if not def or def.key==k then map[id]=keys[k] end
        end
    end
    if not next(map) then return "Нет реестра руд" end
    if not alive then return end
    client.reg=reg
    client.constants=cfg
    if api~=a then useApi(a,map) else
        local different=false
        for id,ore in pairs(map) do if ids[id]~=ore then different=true break end end
        for id in pairs(ids) do if not map[id] then different=true break end end
        ids=map
        if different then cache,queue,cursor={},{},1 client.rebuild=true client.dirty=true end
    end
    local state=module(folder,"ClientState")
    if not alive then return end
    if state and client.state~=state then
        if client.state and mine.on then stopMine("Клиент изменился") end
        client.state=state
        if perf.on then setFast(true) end
    end
    local controls=folder and folder:FindFirstChild("controls")
    client.input=module(controls,"InputState")
    client.look=module(controls,"RobloxLook")
    client.tools=module(sharedFolder,"EnchantRules")
    client.verified=versionOK and cfg.REACH_BLOCKS==Build.reach and reg and reg.ID
        and reg.ID.Lava==Build.lava and reg.ID.Air==Build.air and reg.ID.Water==Build.water
        and Build.known[reg.ID.DiamondOre]=="diamond_ore" and Build.known[reg.ID.DeepslateDiamondOre]=="deepslate_diamond_ore"
    client.items=module(sharedFolder,"ItemRegistry")
    client.inventoryOps=module(sharedFolder,"InventoryOps")
    client.loot=module(sharedFolder,"BlockLoot")
    return nil
end
local function tryResolve(now)
    if resolving or now-lastResolve<(mine.on and 1.5 or 3) then return end
    lastResolve,resolving=now,true
    task.spawn(function()
        local ok,result=pcall(resolve)
        resolving=false
        if not alive then return end
        if not ok then
            warn("[LUCID] "..tostring(result))
            issue="Модуль недоступен"
        else issue=result end
    end)
end
-- Track replicated/rendered parts incrementally. Never poll 27k children every second.
local function addPart(p)
    if p.Parent==world and keys[p.Name] and p:IsA("BasePart") then
        parts[p]=true
        client.dirty=true
    end
end
local function refreshParts(now)
    local folder=workspace:FindFirstChild(Build.world)
    if folder~=world then
        forgetParts()
        world=folder
        client.nextSweep=0
        client.dirty=true
        if folder then
            client.added=folder.ChildAdded:Connect(addPart)
            client.removed=folder.ChildRemoved:Connect(function(p)
                if parts[p] then parts[p]=nil client.dirty=true end
            end)
        end
    end
    if world and not snapshot and now>=client.nextSweep then
        snapshot,partCursor=world:GetChildren(),1
        client.nextSweep=now+(api and 30 or 12)
    end
end
-- If ChunkBuffer is not available, read nearby loaded cells using GetBlock.
-- Query-only samples are capped at 12 blocks to limit calls on slow devices.
local function readJobs(a,x,y,z)
    local jobs,near={},{}
    local r=min(radius,12)
    local height=(a.WorldTall or y>=Build.shortHeight) and Build.tallHeight or Build.shortHeight
    for cx=floor((x-r)/S),floor((x+r)/S) do
        for cz=floor((z-r)/S),floor((z+r)/S) do
            if a.IsLoaded(cx*S,cz*S) then
                for sy=max(0,floor((y-r)/S)),min(height/S-1,floor((y+r)/S)) do
                    local k=sliceKey(cx,sy,cz)
                    local job=cache[k]
                    if not job or not job.direct then
                        job={x=cx*S,y=sy*S,z=cz*S,direct=true,stamp=-1}
                    end
                    job.dist=axisGap(x,job.x)^2+axisGap(y,job.y)^2+axisGap(z,job.z)^2
                    if job.dist<=r*r then near[k]=job jobs[#jobs+1]=job end
                end
            end
        end
    end
    table.sort(jobs,function(a1,b1)
        if a1.stamp~=b1.stamp then return a1.stamp<b1.stamp end
        return a1.dist<b1.dist
    end)
    return jobs,near
end
local function refreshQueue(now,x,y,z)
    if api and (not usable(api) or api.Dimension~=dimension or client.seed~=api.Seed) then
        if mine.on then stopMine("Мир изменился") end
        reset()
        if not usable(api) then api=nil ids=nil else dimension=api.Dimension client.seed=api.Seed end
    end
    if not api or mode=="parts" or now-lastResolve>=12 or (mine.on and (not client.verified or mine.waitApi)) then tryResolve(now) end
    refreshParts(now)
    local jobs,near={},{}
    mode="parts"
    if api then
        local loaded=0
        if type(api.ChunkBuffer)=="function" then
            local ok,j,n,l=pcall(collectJobs,api,cache,x,y,z,radius)
            if ok and l>0 and #j>0 then jobs,near,loaded=j,n,l mode="voxels" end
        end
        if loaded==0 and type(api.GetBlock)=="function" and type(api.IsLoaded)=="function" then
            local ok,j,n=pcall(readJobs,api,x,y,z)
            if ok and #j>0 then jobs,near=j,n mode="direct" end
        end
        if mode=="parts" then issue="Нет данных чанков" elseif issue=="Нет данных чанков" then issue=nil end
    end
    if #queue~=#jobs then client.dirty=true end
    for k,j in pairs(cache) do if near[k]~=j then client.dirty=true break end end
    queue,cache,cursor=jobs,near,1
end
local function processJobs(now)
    local t=os.clock()
    local budget=perf.slow and 1 or 3
    for _=1,budget do
        local job=queue[cursor]
        if not job or (job.stamp>=0 and now-job.stamp<(mine.on and 3.5 or 6)) then break end
        if job.direct then
            local p=job.partial or {index=0,hits={}}
            job.partial=p
            for i=p.index,min(p.index+383,S*LAYER-1) do
                local x,y,z=job.x+i%S,job.y+floor(i/LAYER),job.z+floor(i/S)%S
                local id=api.GetBlock(x,y,z)
                if ids[id] then p.hits[#p.hits+1]={x=x+.5,y=y+.5,z=z+.5,ore=ids[id],id=id} end
                p.index=i+1
                if i%64==63 and os.clock()-t>0.0007 then break end
            end
            if p.index<S*LAYER then return end
            job.hits=p.hits
            job.partial=nil
        else
            local ok,current=pcall(api.ChunkBuffer,job.x/S,job.z/S)
            if not ok or not bufferHeight(current) or job.y+S>bufferHeight(current) then
                job.hits=nil client.rebuild=true client.dirty=true
                cursor+=1
                return
            end
            job.buf=current
            job.hits=scanSlice(job,ids)
        end
        cursor+=1
        job.stamp=now
        client.dirty=true
        if os.clock()-t>0.0008 then break end
    end
end

-- Only use live, loaded data for movement. A render part alone is never permission to mine.
local function voxel(x,y,z)
    local a=api
    if not a or y<0 or y>=Build.tallHeight or not a.IsLoaded(x,z)
        or a.IsPending(x,y,z) then return nil end
    if y>=Build.shortHeight and not a.WorldTall then
        local buf=a.ChunkBuffer and a.ChunkBuffer(floor(x/S),floor(z/S))
        if bufferHeight(buf)~=Build.tallHeight then return nil end
    end
    local id=a.GetBlock(x,y,z)
    if type(id)~="number" or id%1~=0 or id<0 or id>MASK then return nil end
    return id
end
local air={air=true,id=Build.air}
local function readLive(x,y,z)
    local id=voxel(x,y,z)
    if not id then return nil end
    if id==Build.air then return air end
    local reg=client.reg
    local def=reg.Get(id)
    if not def or not def.key then return nil end
    local k=def.key
    local wet=api.GetFluid and api.GetFluid(x,y,z)
    local danger=id==Build.lava or id==Build.water or wet==Build.water or wet==Build.lava
        or def.liquid or k=="magma" or k=="magma_block" or k=="fire" or k=="soul_fire"
        or k=="cactus" or k=="campfire" or k=="powder_snow"
    local falling=k=="gravel" or k=="sand" or k=="red_sand" or string.find(k,"concrete_powder",1,true)
        or string.find(k,"anvil",1,true)
    local full=not danger and not falling and reg.IsFullCube(id)
    local dig=full and (Build.terrain[k] or (ids[id] and ids[id].mine)) and reg.Breakable(id,false)
    return {id=id,danger=danger,falling=falling,floor=full,dig=dig}
end
local function liveTarget(t)
    return t and ids[t.id] and ids[t.id].mine and voxel(t.x,t.y,t.z)==t.id
end
local function avoidTarget(now,reason)
    local t=mine.target
    if t then mine.avoid[key3(t.x,t.y,t.z)]=now+2.5 end
    mine.lastReject=reason
    cancelRoute(reason)
    mine.nextPlan,mine.nextAim=now+.03,now+.03
end
local function nearestMine(start,now,tool)
    local best,distance=nil,math.huge
    local unsuitable=false
    for _,hit in ipairs(client.hits) do
        if hit.id and hit.ore.mine then
            local x,y,z=floor(hit.x),floor(hit.y),floor(hit.z)
            local d=(x-start.x)^2+(z-start.z)^2+2*(y-start.y)^2
            if d<distance and not mine.avoid[key3(x,y,z)] and voxel(x,y,z)==hit.id then
                if client.reg.CanHarvest(hit.id,tool) then
                    best=cell(x,y,z)
                    best.id=hit.id
                    distance=d
                else unsuitable=true end
            end
        end
    end
    return best,unsuitable
end

-- Check the actual crosshair before looking at ESP. A clear reachable block
-- needs neither a walking route nor a standing cell next to the ore.
function mine.direct(start,now,tool,scan)
    for k,expiry in pairs(mine.avoid) do if expiry<=now then mine.avoid[k]=nil end end
    local eye,look=client.state.AimRay()
    if not eye or not look then return nil end
    local best,dist,wrong=nil,math.huge,false
    local function consider(x,y,z,ray)
        if x==start.x and z==start.z and y<start.y then return end
        local id=voxel(x,y,z)
        if not id or not ids[id] or not ids[id].mine or mine.avoid[key3(x,y,z)] then return end
        if not client.reg.CanHarvest(id,tool) then wrong=true return end
        local p=cell(x,y,z)
        local delta=center(p)-eye
        local d=delta.Magnitude
        if d<.01 or d>=dist or d>Build.reach*B or not canDig(readLive,p) then return end
        local hit=ray or api.Raycast(eye,delta.Unit,Build.reach)
        if not hit or not hit.hit or hit.blockId~=id or hit.vx~=x or hit.vy~=y or hit.vz~=z then return end
        p.id=id
        best,dist=p,d
    end
    local ray=api.Raycast(eye,look,Build.reach)
    if ray and ray.hit then consider(ray.vx,ray.vy,ray.vz,ray) end
    if best or not scan then return best,wrong end
    local checked=0
    for _,h in ipairs(client.hits) do
        if h.id and h.ore.mine and h.d<=((Build.reach+2)^2) then
            consider(floor(h.x),floor(h.y),floor(h.z))
            checked+=1
            if checked>=96 then break end
        end
    end
    if not best then
        for y=start.y-1,start.y+2 do
            for z=start.z-1,start.z+1 do
                for x=start.x-1,start.x+1 do consider(x,y,z) end
            end
        end
    end
    return best,wrong
end

function mine.inReach(eye,p,t)
    if not eye or (t.x==p.x and t.z==p.z and t.y<p.y) then return false end
    local d=center(t)-eye
    if d.Magnitude<.01 or d.Magnitude>Build.reach*B then return false end
    local r=api.Raycast(eye,d.Unit,Build.reach)
    return r and r.hit and r.blockId==t.id and r.vx==t.x and r.vy==t.y and r.vz==t.z
end

local function planRoute(start)
    local target=mine.target
    mine.origin=start
    mine.status="Строю путь"
    mine.planStart=os.clock()
    local eye=client.state.AimRay()
    local offset=eye and eye.Y-start.y*B
    mine.plan=coroutine.create(function()
        local memo={}
        local function read(x,y,z)
            -- Relative coordinates plus one-cell margins stay inside 128 along each axis.
            local k=((x-start.x+64)*128+z-start.z+64)*128+y-start.y+64
            if memo[k]==nil then memo[k]=readLive(x,y,z) or false end
            return memo[k] or nil
        end
        local function visible(p,t)
            if not offset or offset<=0 or offset>B*2 or (p.x-t.x)^2+(p.z-t.z)^2>Build.reach^2 then return false end
            return mine.inReach(Vector3.new((p.x+.5)*B,p.y*B+offset,(p.z+.5)*B),p,t)
        end
        local since=os.clock()
        local function pause(n,fast)
            if n%(perf.slow and 18 or 44)==0 or os.clock()-since>(perf.slow and .0012 or .0025) then
                mine.status=(fast and "Проверяю путь • " or "Обход • ")..n
                coroutine.yield()
                since=os.clock()
            end
        end
        local blocked=mine.blocked
        if blocked and (os.clock()>blocked.untilTime or not same(blocked.from,start)) then
            mine.blocked,blocked=nil,nil
        end
        local shortcut=not mine.noShortcut and visible or nil
        return route(read,start,target,pause,shortcut,blocked and blocked.p)
    end)
end
function mine.advancePlan(now)
    if now-mine.planStart>1.25 then avoidTarget(now,"Поиск • смена цели") return end
    local ok,result,reason=coroutine.resume(mine.plan)
    if not ok then error(result) end
    if coroutine.status(mine.plan)~="dead" then return end
    mine.plan=nil
    if not result then avoidTarget(now,reason or "Нет обхода") return end
    mine.path=result
    return true
end
local function where(root)
    local pos=root.Position
    local x,y,z=floor(pos.X/B),floor(pos.Y/B),floor(pos.Z/B)
    for below=1,3 do
        local v=readLive(x,y-below,z)
        if not v then return nil end
        if not v.air then
            local p=cell(x,y-below+1,z)
            if standable(readLive,p) then return p end
            return nil
        end
    end
end
-- Compact route recorder. Y is up, grid units are blocks. Only the current
-- path is predicted; history is taken from the character, never the planner.
do
    function ui.track()
        local s=ui.session
        local c=player.Character
        local r=c and c:FindFirstChild("HumanoidRootPart")
        if not s or not r or s.ended then return end
        local p=r.Position/B
        if not (math.abs(p.X)<1e7 and math.abs(p.Y)<1e7 and math.abs(p.Z)<1e7) then return end
        local q=cell(floor(p.X),floor(p.Y),floor(p.Z))
        local a=s.trail[#s.trail]
        if a and (math.abs(q.x-a.x)+math.abs(q.z-a.z)+math.abs(q.y-a.y)>8) then
            -- Do not join the ends of a teleport with a fictitious tunnel.
            s.trail={}
        end
        ui.sample(s,q)
        local d=r.CFrame.LookVector
        s.facing=Vector3.new(d.X,0,d.Z)
    end
    function ui.route(s)
        local steps,cuts,goal={},{}
        if mine.on and not s.ended then
            goal=mine.seal and mine.seal.p or (mine.collect and mine.collect.destination) or mine.target
            if mine.seal then
                steps[1]=goal
            elseif not mine.plan and not (mine.collect and mine.collect.search) then
                local path=mine.path or {}
                for i=#path,1,-1 do
                    local v=path[i]
                    steps[#steps+1]=v
                    for _,p in ipairs(v.cuts or {}) do
                        if not (mine.cleared and mine.cleared[key3(p.x,p.y,p.z)]) then cuts[#cuts+1]=p end
                    end
                end
                if goal and not same(goal,steps[#steps]) and (mine.path or mine.action) then steps[#steps+1]=goal end
                if mine.action and not mine.action.walk and #cuts==0 then cuts[1]=mine.action.p end
            end
        end
        return steps,cuts,goal
    end
    local function pos(p)
        return Vector3.new(p.x,p.y*.46,p.z)
    end
    -- Distant camera with narrow FOV. Project overlays with the same perspective.
    local axis=Vector3.new(.65,1.52,1).Unit
    local right=Vector3.new(axis.Z,0,-axis.X).Unit
    local up=axis:Cross(right)
    local function projection(scene,trail,steps,me,goal,zoom)
        local origin=pos(me)
        local x1,x2,y1,y2,d=-2,2,-2,2,2
        local function include(p)
            local v=pos(p)-origin
            local x,y=v:Dot(right),v:Dot(up)
            x1,x2=min(x1,x),max(x2,x)
            y1,y2=min(y1,y),max(y2,y)
            d=max(d,math.abs(v:Dot(axis)))
        end
        for _,list in ipairs({trail,steps}) do for _,p in ipairs(list) do include(p) end end
        if goal then include(goal) end
        local w,h=scene.w,scene.h
        local mid=zoom>1 and Vector3.zero or right*((x1+x2)/2)+up*((y1+y2)/2)
        local units=max((x2-x1+3)*h/(w-50),(y2-y1+3)*h/(h-44))
        local distance=units*8+d+6
        local focus=distance*h/units*zoom
        scene.cam.FieldOfView=math.deg(2*math.atan(h/(2*focus)))
        -- Roblox cameras clamp the angle to one degree.
        focus=h/(2*math.tan(math.rad(scene.cam.FieldOfView)*.5))
        scene.cam.CFrame=CFrame.lookAt(mid+axis*distance,mid)
        local function project(v)
            local a=v-mid
            local scale=focus/max(.1,distance-a:Dot(axis))
            return w/2+a:Dot(right)*scale,h/2-a:Dot(up)*scale
        end
        return project,origin
    end
    local function block(scene,v,c,h)
        local i=scene.used+1
        if i>225 then return end
        scene.used=i
        local m=scene.models[i]
        if not m then
            m=part(scene.v,"Voxel",Vector3.one,CFrame.new(),c)
            scene.models[i]=m
        end
        m.Transparency=0
        m.CFrame=CFrame.new(v-Vector3.new(0,.29,0))
        m.Size=Vector3.new(.98,h,.98)
        m.Color=c
    end
    local stone,wall,water,lava=hex("637585"),hex("354555"),hex("2699E3"),hex("FF6723")
    local function terrain(scene,trail,steps,origin)
        local last=scene.used or 0
        scene.used=0
        local seen={}
        local function sample(p,dx,dz)
            local x,y,z=p.x+dx,p.y,p.z+dz
            local k=key3(x,y,z)
            if seen[k] or scene.used>=225 then return end
            seen[k]=true
            local a=voxel(x,y,z)
            if not a then return end
            local below=voxel(x,y-1,z)
            local f=api.GetFluid and api.GetFluid(x,y,z)
            local color,h
            if a==Build.water or f==Build.water or below==Build.water then color,h=water,.44
            elseif a==Build.lava or f==Build.lava or below==Build.lava then color,h=lava,.44
            elseif a~=Build.air then color,h=wall,.86
            elseif below and below~=Build.air then color,h=stone,.32
            else return end
            block(scene,pos(cell(x,y,z))-origin,color,h)
        end
        if mine.on and client.verified and api and api.IsLoaded and api.GetBlock and api.IsPending then
            local points={}
            local n=#trail
            for i=n,max(1,n-12),-1 do points[#points+1]=trail[i] end
            for i=1,min(#steps,30) do points[#points+1]=steps[i] end
            for _,p in ipairs(points) do sample(p,0,0) end
            for _,p in ipairs(points) do
                for _,d in ipairs(dirs) do sample(p,d[1],d[2]) end
            end
        end
        for i=scene.used+1,last do scene.models[i].Transparency=1 end
    end
    local function bar(scene,x,y,w,h,angle,c,z)
        local i=scene.n+1
        if i>1100 then return end
        scene.n=i
        local f=scene.bars[i]
        if not f then
            f=box(scene.layer,"Segment",0,0,1,1,white)
            f.AnchorPoint=Vector2.new(.5,.5)
            scene.bars[i]=f
        end
        f.BackgroundColor3=c
        f.Rotation=angle
        f.ZIndex=z
        f.Position=UDim2.fromOffset(x,y)
        f.Size=UDim2.fromOffset(w,h)
        f.Visible=true
    end
    local function clip(a,b,low,high,t,u)
        if math.abs(b)<.00001 then
            if a<low or a>high then return 1,0 end
            return t,u
        end
        local s,e=(low-a)/b,(high-a)/b
        return max(t,min(s,e)),min(u,max(s,e))
    end
    local function segment(scene,x,y,x2,y2,c,thick,dash,z)
        local dx,dy=x2-x,y2-y
        local len=math.sqrt(dx*dx+dy*dy)
        if len<.1 then return end
        local t,u=clip(x,dx,5,scene.w-5,0,1)
        t,u=clip(y,dy,5,scene.h-5,t,u)
        if t>=u then return end
        local deg=math.deg(math.atan2(dy,dx))
        local n=dash and max(1,math.ceil((u-t)*len/13)) or 1
        for i=1,n do
            local at=t+(u-t)*(i-.5)/n
            bar(scene,x+dx*at,y+dy*at,max(1,len*(u-t)/n*(dash and .67 or 1)+.3),thick,deg,c,z)
        end
    end
    local function marker(scene,key,caption,x,y,col)
        local f=scene[key]
        if not f then
            f=label(scene.layer,"",0,0,80,24,13,white,true,true)
            f.ZIndex=7
            f.BackgroundTransparency=.12
            make("UICorner",f,{CornerRadius=UDim.new(0,8)})
            stroke(f,col,.3)
            scene[key]=f
        end
        local w=max(42,(utf8.len(caption) or 8)*9+14)
        f.Text=caption
        f.Visible=caption~="" and x>=0 and x<=scene.w and y>=0 and y<=scene.h
        move(f,clamp(x-w/2,2,scene.w-w-2),clamp(y-39,2,scene.h-26),w,24)
    end
    function ui.draw(now)
        local full=ui.page==4
        local scene=full and ui.full or ui.mini
        local s=ui.session
        local trail=s and s.trail or {}
        local me=trail[#trail]
        local prev=scene.n or 0
        scene.n=0
        local steps,cuts,goal=ui.route(s)
        local ore=goal and ids and ids[goal.id]
        local name=mine.seal and "Вода" or mine.collect and "Подбор" or ore and ore.title or ""
        ui.preview.Text=name~="" and name.."   ↗" or "Открыть   ↗"
        ui.mapTarget.Text=(s and s.simplified and "≈  " or "")..(name~="" and name or mine.status)
        scene.hint.Visible=not me
        scene.hint.Text=mine.on and "Ожидание координат" or "Запусти AutoMine для записи пути"
        for _,key in ipairs({"start","here","goal"}) do if scene[key] then scene[key].Visible=false end end
        if me then
            local project,origin=projection(scene,trail,steps,me,goal,full and ui.zoom or 1)
            if scene.session~=s or scene.revision~=s.revision or scene.plan~=mine.path or now>=(scene.refresh or 0) then
                terrain(scene,trail,steps,origin)
                scene.session,scene.revision,scene.plan,scene.refresh=s,s.revision,mine.path,now+1
            end
            local function xy(p) return project(pos(p)-origin) end
            local sx,sy=xy(trail[1])
            local px,py=xy(me)
            local x,y=sx,sy
            for i=2,#trail do
                local u,v=xy(trail[i])
                segment(scene,x,y,u,v,mint,4,false,2)
                x,y=u,v
            end
            for _,q in ipairs(steps) do
                local u,v=xy(q)
                segment(scene,x,y,u,v,white,3,true,3)
                x,y=u,v
            end
            if full and (sx-px)^2+(sy-py)^2>3600 then marker(scene,"start","Старт",sx,sy,mint) end
            for _,cut in ipairs(cuts) do
                local u,v=xy(cut)
                if u>8 and v>8 and u<scene.w-8 and v<scene.h-8 then bar(scene,u,v,10,10,45,gold,4) end
            end
            if goal then
                local u,v=xy(goal)
                if u>10 and v>10 and u<scene.w-10 and v<scene.h-10 then
                    bar(scene,u,v,15,15,45,ore and ore.color or gold,5)
                    if full and (u-px)^2+(v-py)^2>3700 then marker(scene,"goal",name,u,v,mint) end
                end
            end
            local u,v=project(s.facing or Vector3.new(0,0,-1))
            local angle=math.atan2(v-py,u-px)
            for _,a in ipairs({angle+2.52,angle-2.52}) do
                local tx,ty=px+math.cos(angle)*9,py+math.sin(angle)*9
                segment(scene,tx,ty,tx+math.cos(a)*18,ty+math.sin(a)*18,white,5,false,6)
            end
            if full then marker(scene,"here",s.ended and "Финиш" or "Вы",px,py,mint) end
        else
            for i=1,scene.used or 0 do scene.models[i].Transparency=1 end
            scene.used=0
        end
        for i=scene.n+1,prev do scene.bars[i].Visible=false end
    end
end

local function safeInput()
    return alive and enabled and mine.on and pointer.focused and screen.Enabled
        and not GuiService.MenuIsOpen and not Input:GetFocusedTextBox()
        and (player:GetAttribute("OC_CameraMode") or 0)==Build.first
        and client.state and not client.state.IsMenuOpen()
        and not client.state.GameInputBlocked()
end
local function supported()
    local state,inp,reg=client.state,client.input,client.reg
    return client.verified and usable(api)
        and api.GetBlock and api.IsLoaded and api.IsPending and api.Raycast and api.HasCollision
        and state and state.GetHeldStack and state.AimRay and state.IsMenuOpen and state.GameInputBlocked
        and inp and inp.PrimaryPressed and inp.PrimaryReleased
        and reg and reg.CanHarvest and reg.IsFullCube and reg.Breakable and client.tools
        and client.tools.MiningTool
end
-- CameraRig.Rotation uses +Y up, forward -Z, yaw then pitch in radians.
-- CharacterController.frameUpdate consumes TouchLookDelta once per frame on PC and touch.
-- Use the game's own conversion and verify the actual ray before each held click.
local function turnTo(origin,dir,p,dt,point)
    local delta=(point or center(p))-origin
    if delta.Magnitude<0.01 then return false end
    if not client.look or not client.look.Mul or not client.look.TouchDegrees or not client.input.TouchLookDelta then
        mine.status="Наведи на руду"
        return false
    end
    local want=delta.Unit
    local yaw=math.atan2(-want.X,-want.Z)-math.atan2(-dir.X,-dir.Z)
    yaw=math.atan2(math.sin(yaw),math.cos(yaw))
    local pitch=math.asin(clamp(dir.Y,-1,1))
    local dp=math.asin(clamp(want.Y,-1,1))-pitch
    if not point and delta.X^2+delta.Z^2<(.16*B)^2 then yaw=0 end
    local cap=math.rad(1080)*min(.05,dt)
    local st=client.state.Settings or {}
    local m=client.look.Mul(st.lookTouchMul)
    if type(m)~="number" or m~=m or m<=0 or m==math.huge then return false end
    local sx=st.invertMouseX and -1 or 1
    local sy=(st.invertMouseY and -1 or 1)*(client.invertY or 1)
    local dx,dy=-math.deg(clamp(yaw,-cap,cap))/m,-math.deg(clamp(dp,-cap,cap))/m
    local ux,uy=client.look.TouchDegrees(1,dy>=0 and 1 or -1,pitch)
    if ux<=0 or math.abs(uy)<.001 or not safeInput() then return false end
    local input=client.input
    if input.TouchLookDelta.Magnitude>.01 then return false end
    mine.delta=Vector2.new(dx/ux*sx,dy/math.abs(uy)*sy)
    input.TouchLookDelta=mine.delta
    return true
end
local function aimHit(origin,dir,p,id)
    local ray=api.Raycast(origin,dir,Build.reach)
    return ray and ray.hit and ray.vx==p.x and ray.vy==p.y and ray.vz==p.z and ray.blockId==id
end
-- ChunkCollide.rebuild creates physical supports asynchronously. Verify a flat,
-- collidable surface at the destination before trusting an otherwise solid voxel.
local function physicalFloor(root,p)
    if not mine.params or mine.owner~=root then
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={player.Character}
        params.RespectCanCollide=true
        params.CollisionGroup=root.CollisionGroup
        mine.params,mine.owner=params,root
    end
    local hit=workspace:Raycast(center(p),Vector3.new(0,-B*.7,0),mine.params)
    return hit and hit.Instance and hit.Instance.Anchored and hit.Instance.CanCollide
        and hit.Normal.Y>.95 and math.abs(hit.Position.Y-p.y*B)<.10*B
end
local function performDig(a,root,hum,now,dt,tool)
    local p=a.p
    if a.landing then
        brake()
        local fall=a.startY-root.Position.Y
        if fall>B*1.45 or now-a.landing>1.8 then
            avoidTarget(now,"Спуск • нет опоры")
        elseif fall>B*.6 and hum.FloorMaterial~=Enum.Material.Air and math.abs(root.AssemblyLinearVelocity.Y)<B
            and same(where(root),p) and physicalFloor(root,p) then
            table.remove(mine.path)
            mine.origin,mine.action=p,nil
            if same(p,mine.target) then
                if a.pickup then mine.beginPickup(a,now) else cancelRoute("Добыто") end
                return
            end
            return true
        end
        return
    end
    if not a.drop then brake() end
    if api.IsPending(p.x,p.y,p.z) then
        releaseDig() brake()
        mine.status="Жду блок"
        if now-a.since>10 then avoidTarget(now,"Нет ответа") end
        return
    end
    local current=voxel(p.x,p.y,p.z)
    if current~=a.id then
        releaseDig() brake()
        mine.action=nil
        client.dirty=true
        if current==Build.air or current==Build.water then
            ui.broken(a)
            sale.broken(a,now)
            mine.cleared=mine.cleared or {}
            mine.cleared[key3(p.x,p.y,p.z)]=true
            mine.pathRevision=(mine.pathRevision or 0)+1
        end
        mine.nextPlan,mine.nextAim=now,now
        if a.drop then
            if current~=Build.air or not a.startY then cancelRoute("Опора изменилась") return end
            a.landing=now
            mine.action=a
            mine.status="Спуск • жду опору"
            return
        end
        if current==Build.air and a.pickup and a.held and same(p,mine.target) and not mine.collect then
            mine.beginPickup(a,now)
            return
        end
        if a.focus and not a.pickup and current==Build.air then
            mine.lastPickup={text="Нет данных подбора",untilTime=now+2.5}
        end
        return current==Build.air
    end
    if now-a.since>12 then
        warn("[LUCID v8] За 12 с блок не изменился: "..key3(p.x,p.y,p.z).." id="..tostring(a.id))
        avoidTarget(now,"Нет прогресса")
        return
    end
    local below=p.x==a.from.x and p.z==a.from.z and p.y<a.from.y
    if not physicalFloor(root,a.from) or not same(where(root),a.from) or not canDig(readLive,p) or not mine.validDestination(a)
        or (below and not a.drop) or (a.drop and (not below or not transition(readLive,a.from,p,mine.target))) then
        avoidTarget(now,"Опасный блок")
        return
    end
    if a.drop then
        local dest=center(p)
        local d=Vector3.new(dest.X-root.Position.X,0,dest.Z-root.Position.Z)
        if hum.FloorMaterial==Enum.Material.Air or math.abs(root.AssemblyLinearVelocity.Y)>B*2 then
            releaseDig() brake() cancelRoute("Жду опору") return
        end
        if d.Magnitude>B*.13 then
            releaseDig()
            if now-a.since>1.4 then avoidTarget(now,"Не встал над блоком") return end
            if not safeInput() or hum.Health<=0 then brake() return end
            mine.walk=hum
            hum:Move(d.Unit*clamp(d.Magnitude/B*2,.24,.8),false)
            mine.status="Встаю над блоком"
            return
        end
        brake()
        local speed=root.AssemblyLinearVelocity
        if speed.X^2+speed.Z^2>(.5*B)^2 then releaseDig() return end
    end
    if not client.reg.CanHarvest(a.id,tool) then avoidTarget(now,"Смени кирку") return end
    local origin,dir=client.state.AimRay()
    if not origin or not dir or (origin-root.Position).Magnitude>B*2 or (center(p)-origin).Magnitude>B*Build.reach then
        avoidTarget(now,"Вне досягаемости")
        return
    end
    if not aimHit(origin,dir,p,a.id) then
        releaseDig()
        mine.status="Наведение"
        if now-a.since>1.6 then avoidTarget(now,"Не навёлся") return end
        turnTo(origin,dir,p,dt)
        return
    end
    if not safeInput() or hum.Health<=0 or not canDig(readLive,p) or not aimHit(origin,dir,p,a.id)
        or voxel(p.x,p.y,p.z)~=a.id or not mine.validDestination(a) then
        releaseDig()
        return
    end
    local input=client.input
    if input.WandActive or input.SecondaryDown then cancelRoute("Занята рука") mine.nextPlan=now+.25 mine.nextAim=now+.25 return end
    mine.status=ids[a.id] and "Добыча" or "Проход"
    if not mine.down then
        if input.PrimaryDown then stopMine("Ручной ввод") return end
        sale.observe(now,true)
        local track=not a.collect and same(a.p,mine.target)
        a.focus=track==true
        sale.arm(a,tool,track)
        if track and not a.pickup then mine.capturePickup(a) end
        if a.drop then a.startY=root.Position.Y end
        a.held=true
        mine.input=input
        mine.previousSource=input.PrimarySource
        mine.down=true
        input.PrimarySource="mouse"
        input.PrimaryDown=true
        input.PrimaryPressed:Fire()
    elseif not input.PrimaryDown then
        avoidTarget(now,"Ввод прерван")
    end
end
local function performWalk(a,root,hum,now)
    local p=a.p
    local target=center(p)
    local dir=Vector3.new(target.X-root.Position.X,0,target.Z-root.Position.Z)
    local distance=dir.Magnitude/B
    if not a.closest or distance<a.closest-.04 then
        a.closest,a.progress=distance,now
    end
    if now-a.since>2.6 or distance>1.8 or now-a.progress>.85 then
        if distance<=1.8 and same(where(root),a.from) and not mine.blocked then
            mine.blocked={p=p,from=a.from,untilTime=now+2}
            brake()
            mine.action,mine.path=nil,nil
            if a.collect then mine.collect.replan=true else planRoute(a.from) end
        else avoidTarget(now,"Проход закрыт") end
        return
    end
    local base=readLive(a.from.x,a.from.y-1,a.from.z)
    if not base or not base.floor or not standable(readLive,p)
        or not api.HasCollision(target) or not mine.validDestination(a)
        or (not a.collect and not canDig(readLive,mine.target)) then
        avoidTarget(now,"Нет опоры")
        return
    end
    local cost,work=transition(readLive,a.from,p,mine.target)
    if not cost or work then avoidTarget(now,"Путь изменён") return end
    if not physicalFloor(root,p) then
        brake()
        mine.status="Жду опору"
        if now-a.since>0.8 then avoidTarget(now,"Нет пола") end
        return
    end
    local ahead=mine.path[#mine.path-1]
    local straight=ahead and p.y==a.from.y and ahead.y==p.y
        and ahead.x-p.x==p.x-a.from.x and ahead.z-p.z==p.z-a.from.z and #ahead.cuts==0
    -- A planned five-block ray may still be a few pixels short when braking.
    local arrived=distance<(straight and .26 or .14)
    if arrived and not a.collect and not ahead and not goal(p,mine.target) and p.y==a.from.y
        and not mine.inReach(client.state.AimRay(),p,mine.target) then
        local forward=Vector3.new(p.x-a.from.x,0,p.z-a.from.z)
        local remaining=(dir.X*forward.X+dir.Z*forward.Z)/B
        if remaining>0 and now-a.progress<.25 then
            dir=dir+forward*(.08*B)
            arrived=false
        end
    end
    if arrived then
        brake()
        if hum.FloorMaterial~=Enum.Material.Air and same(where(root),p) then
            table.remove(mine.path)
            mine.action=nil
            mine.origin=p
            return true
        end
        return
    end
    if not safeInput() or hum.Health<=0 then brake() return end
    mine.status="Движение"
    if p.y>a.from.y and not a.jumped then
        if hum.FloorMaterial==Enum.Material.Air then brake() return end
        hum.Jump=true
        a.jumped=true
    end
    mine.walk=hum
    hum:Move(dir.Unit*(straight and 1 or clamp(distance*2.7,.34,1)),false)
    local eye,look=client.state.AimRay()
    if eye and look then
        local nextCut=ahead and ahead.cuts[1]
        local aim=nextCut or ahead or mine.target
        turnTo(eye,look,aim,min(.04,perf.dt))
    end
end
-- InventoryOps.Apply/Click accepts split(count), click, swap, select_hotbar.
-- Track confirmed breaks, then match the actual change in inventory to plausible loot.
function sale.validInventory()
    local st,ops=client.state,client.inventoryOps
    return st and st.Inventory and st.Inventory.slots and st.GetHeldStack and st.InvPending
        and st.InvAction and ops and ops.HOTBAR==Build.sale.hotbar and ops.INV==Build.sale.slots
        and client.items and client.items.Get
end
function sale.allowed()
    local st,c=client.state,Build.sale
    if not sale.validInventory() or not st.SmpRun or not client.items.ID or client.items.ID.Diamond~=c.item then return false end
    local def=client.items.Get(c.item)
    if not def or def.key~=c.key or def.maxStack~=c.stack then return false end
    local commands=workspace:GetAttribute("OC_SmpCommands")
    if type(commands)=="string" then
        for cmd in commands:gmatch("%S+") do if cmd=="sell" then return true end end
    end
    return false
end

function sale.plain(stack)
    if not stack or type(stack.id)~="number" or type(stack.count)~="number"
        or stack.count%1~=0 or stack.count<1 or stack.count>Build.sale.stack then return false end
    for k,v in pairs(stack) do
        if k~="id" and k~="count" and v~=nil then return false end
    end
    local def=client.items.Get(stack.id)
    return def and def.maxStack and def.maxStack>1 and stack.count<=def.maxStack
end
function sale.building(stack)
    if not sale.plain(stack) then return nil end
    local def=client.items.Get(stack.id)
    local id=def.blockId
    local b=id and client.reg.Get(id)
    if b and Build.plugs[b.key] and client.reg.IsFullCube(id) and not b.liquid then return id,def.maxStack end
end
function sale.total(slots)
    local out={}
    for i=1,Build.sale.slots do
        local stack=slots[i]
        if sale.plain(stack) then out[stack.id]=(out[stack.id] or 0)+stack.count end
    end
    return out
end
function sale.begin()
    sale.book=nil
    sale.batch=nil
    sale.nextCheck=0
    if not sale.on or not sale.validInventory() then return end
    local st=client.state
    local inv=st.Inventory
    if inv.cursor or st.InvPending()~=0 then return end
    local before=sale.total(inv.slots)
    local originals={}
    for i=1,Build.sale.slots do
        local stack=inv.slots[i]
        if stack then originals[i]={id=stack.id,count=stack.count} end
    end
    sale.book={state=st,base=before,last=before,originals=originals,credit={},focusCredit={},pending={},nextRead=0}
end

-- BlockLoot.Roll determines possible item ids for the actual tool. Never credit
-- a predicted quantity until the corresponding stack grows in the inventory.
function sale.arm(a,tool,track)
    if (not track and (not sale.on or not sale.book)) or a.expected or not client.tools.Level then return end
    a.expected={}
    local id,state=api.GetBlock(a.p.x,a.p.y,a.p.z)
    if id~=a.id or type(state)~="number" then return end
    local held=client.state.GetHeldStack()
    local silk=client.tools.Level(held,"silk_touch")>0
    local fortune=client.tools.Level(held,"fortune")
    local loot=client.loot
    if loot and loot.Roll then
        local data={tool=tool.toolType,tier=tool.tier,player=true,silk=silk,fortune=fortune}
        for _,value in ipairs({0,.999999}) do
            local ok,rows=pcall(loot.Roll,id,state,data,function() return value end)
            if ok and rows then
                for _,row in ipairs(rows) do
                    local item,n=row[1],row[2]
                    if type(item)=="number" and item>0 and type(n)=="number" and n%1==0 and n>0 then
                        a.expected[item]=max(a.expected[item] or 0,n)
                    end
                end
            end
        end
    end
    if not next(a.expected) then
        local fn=silk and client.reg.SelfItemFor or client.reg.DropItemFor
        local item=fn and fn(id,state)
        if type(item)=="number" and item>0 then a.expected[item]=1 end
    end
end
function sale.broken(a,now)
    local book=sale.book
    if not book or not a.expected or not a.held then return end
    for item,n in pairs(a.expected) do
        local entry=book.pending[item]
        local count=(entry and entry.untilTime>=now and entry.count or 0)+n
        local focus=(entry and entry.untilTime>=now and entry.focus or 0) or 0
        book.pending[item]={untilTime=now+12,count=count,focus=focus+(a.focus and n or 0)}
    end
    book.nextRead=0
end
function sale.observe(now,force)
    if not sale.on or sale.job or mine.seal then return end
    if not sale.book then sale.begin() end
    local b=sale.book
    if not b or b.state~=client.state or not sale.validInventory() or (not force and now<b.nextRead) then return end
    local inv=client.state.Inventory
    if inv.cursor or client.state.InvPending()~=0 then return end
    b.nextRead=now+.10
    local total=sale.total(inv.slots)
    for id,n in pairs(total) do
        local gained=n-(b.last[id] or 0)
        local entry=b.pending[id]
        if gained>0 and entry and entry.untilTime>=now and entry.count>0 then
            local amount=min(gained,entry.count)
            b.credit[id]=(b.credit[id] or 0)+amount
            local focus=min(entry.focus or 0,max(0,amount-(entry.count-(entry.focus or 0))))
            b.focusCredit[id]=(b.focusCredit[id] or 0)+focus
            entry.focus=(entry.focus or 0)-focus
            entry.count-=amount
        end
    end
    for id,amount in pairs(b.credit) do
        local lost=max(0,(b.last[id] or 0)-(total[id] or 0))
        b.credit[id]=max(0,min(amount-lost,(total[id] or 0)-(b.base[id] or 0)))
        b.focusCredit[id]=max(0,min((b.focusCredit[id] or 0)-lost,b.credit[id]))
    end
    b.last=total
end

-- Protect the largest complete stack of usable fill. If all stacks are
-- partial, reserve a stack's worth in total, largest slots first.
function sale.reserve(slots)
    local list,keep={},{}
    for i=1,Build.sale.slots do
        local s=slots[i]
        local id,cap=sale.building(s)
        if id then list[#list+1]={i=i,n=s.count,cap=cap} end
    end
    table.sort(list,function(a,b)
        if a.n~=b.n then return a.n>b.n end
        return a.i<b.i
    end)
    local needed=list[1] and list[1].cap or 0
    for _,v in ipairs(list) do
        keep[v.i]=min(needed,v.n)
        needed-=keep[v.i]
        if needed==0 then break end
    end
    return keep
end

function sale.plan(slots,back)
    local b=sale.book
    local reserved=sale.reserve(slots)
    local total=sale.total(slots)
    local empty,choice,priority,needsSpace
    for i=1,Build.sale.slots do if slots[i]==nil then empty=i break end end
    for i=1,Build.sale.slots do
        local stack=slots[i]
        if i~=back and sale.plain(stack) then
            local id=stack.id
            local remaining=min(b.credit[id] or 0,(total[id] or 0)-(b.base[id] or 0))
            local old=b.originals[i]
            local locked=max(reserved[i] or 0,old and old.id==id and old.count or 0)
            local n=min(stack.count-locked,remaining)
            if n>0 and n<stack.count and not empty then needsSpace=true end
            if n>0 and (n==stack.count or empty) then
                local rank=(n==stack.count and 4 or 0)+((b.focusCredit[id] or 0)>0 and 2 or 0)+(i<=Build.sale.hotbar and 1 or 0)
                if not choice or rank>priority then
                    choice={id=id,count=n,source=i,full=stack.count,split=n<stack.count and empty or nil}
                    priority=rank
                end
            end
        end
    end
    return choice,needsSpace
end

function sale.match(stack,id,count)
    return stack and stack.id==id and stack.count==count and sale.plain(stack)
end
function sale.command(st,action,slot,extra)
    local data={action=action,slot=slot}
    if action=="swap" then data.targetSlot=extra elseif action=="split" then data.count=extra end
    local ok,result=pcall(st.InvAction,"InventoryAction",data)
    return ok and result~=false
end
function sale.returnTool(j)
    local st=client.state
    if not j or st~=j.state or not st.Inventory or st.InvPending()~=0 or not pointer.focused
        or GuiService.MenuIsOpen or Input:GetFocusedTextBox() or st.IsMenuOpen() or st.GameInputBlocked()
        or player.Character~=mine.char then return false end
    local inv=st.Inventory
    if inv.cursor then
        if j.phase=="put" and sale.match(inv.cursor,j.id,j.count)
            and sale.match(inv.slots[j.source],j.id,j.full-j.count) then
            return sale.command(st,"click",j.source)
        end
        return false
    end
    if inv.heldSlot~=j.slot then return false end
    local pick=inv.slots[j.bag or j.back]
    if not pick or pick.id~=j.tool then return false end
    if j.bag then
        if inv.slots[j.slot] and (inv.slots[j.slot].id~=j.id or inv.slots[j.slot].count>j.count) then return false end
        return sale.command(st,"swap",j.bag,j.slot)
    end
    return sale.command(st,"select_hotbar",j.back)
end
function sale.cancel()
    local j=sale.job
    sale.job=nil
    sale.batch=nil
    if j then sale.returnTool(j) end
    sale.nextCheck=os.clock()+.3
end
function sale.disable(reason)
    sale.failed=true
    sale.on=false
    sale.note=reason
    sale.cancel()
    sale.paint()
    sale.note=reason
    mine.status=reason
    warn("[LUCID] Автоселл: "..reason)
    return true
end
function sale.progress()
    local n=0
    if sale.book then for _,amount in pairs(sale.book.focusCredit) do n+=amount end end
    return n
end
function sale.step(now)
    local j=sale.job
    if not j and (not sale.on or now<sale.nextCheck) then return false end
    local st=client.state
    local inv=st.Inventory
    local c=Build.sale
    if not j then
        sale.nextCheck=now+.24
        if not sale.allowed() then sale.batch=nil sale.note="Нет /sell SMP" return false end
        if inv.cursor or st.InvPending()~=0 or client.input.PrimaryDown or client.input.SecondaryDown then return false end
        sale.observe(now,true)
        local b=sale.book
        if not b or b.state~=st then sale.note="Жду инвентарь" return false end
        local collected=sale.progress()
        sale.note="Добыто "..collected.."/"..c.threshold
        if not sale.batch and collected<c.threshold then return false end
        local held,back=st.GetHeldStack(),inv.heldSlot
        if not held or type(back)~="number" or back%1~=0 or back<1 or back>c.hotbar
            or not inv.slots[back] or held.id~=inv.slots[back].id then return false end
        local needsSpace
        j,needsSpace=sale.plan(inv.slots,back)
        if not j then
            sale.batch=nil
            if needsSpace then sale.note="Нужен пустой слот" end
            return false
        end
        sale.batch=true
        cancelRoute("Автоселл")
        j.back,j.tool,j.state,j.since,j.ready=back,held.id,st,now,now+.09
        j.slot=j.split or j.source
        if j.slot>c.hotbar then j.bag=j.slot j.slot=back end
        sale.job=j
        if j.split then
            j.phase="put"
            if not sale.command(st,"split",j.source,j.count) then return sale.disable("Не разделил стак") end
        else j.phase="equip" end
        return true
    end
    if not inv or not inv.slots or st~=j.state or client.input.PrimaryDown
        or client.input.SecondaryDown or not safeInput() then return sale.disable("Инвентарь изменён") end
    if now-j.since>5 then return sale.disable("Нет подтверждения") end
    if now<j.ready or st.InvPending()~=0 then return true end
    if j.phase=="put" then
        if inv.heldSlot~=j.back or not sale.match(inv.cursor,j.id,j.count) or inv.slots[j.split]
            or not sale.match(inv.slots[j.source],j.id,j.full-j.count) then return sale.disable("Сбой разделения") end
        if not sale.command(st,"click",j.split) then return sale.disable("Не положил стак") end
        j.phase,j.ready="equip",now+.09
        return true
    end
    if inv.cursor then return sale.disable("Занят курсор") end
    if j.phase=="equip" then
        if inv.heldSlot~=j.back or not inv.slots[j.back] or inv.slots[j.back].id~=j.tool
            or not sale.match(inv.slots[j.bag or j.slot],j.id,j.count) then return sale.disable("Слот изменился") end
        local ok
        if j.bag then ok=sale.command(st,"swap",j.bag,j.slot)
        else ok=sale.command(st,"select_hotbar",j.slot) end
        if not ok then return sale.disable("Не выбрал стак") end
        j.phase,j.ready="send",now+.15
        return true
    end
    local toolSlot=(j.phase~="restore" and j.bag) or j.back
    if not inv.slots[toolSlot] or inv.slots[toolSlot].id~=j.tool then return sale.disable("Проверь кирку") end
    if j.phase=="send" then
        local b=sale.book
        local n=sale.total(inv.slots)[j.id] or 0
        if inv.heldSlot~=j.slot or not sale.match(st.GetHeldStack(),j.id,j.count)
            or not sale.allowed() or not b or (b.credit[j.id] or 0)<j.count
            or n-j.count<(b.base[j.id] or 0) then return sale.disable("Проверь добычу") end
        if sale.building(inv.slots[j.slot]) then
            local left=0
            for i=1,c.slots do
                if i~=j.slot and sale.building(inv.slots[i]) then left+=inv.slots[i].count end
            end
            if left<c.stack then return sale.disable("Резерв блоков") end
        end
        j.phase,j.since,j.ready="wait",now,now+.12
        mine.status="Жду продажу"
        sale.note="Продаю ×"..j.count
        local ok,result=pcall(st.SmpRun,c.command)
        if not ok or result==false then return sale.disable("Ошибка команды") end
    elseif j.phase=="wait" then
        if inv.heldSlot~=j.slot then return sale.disable("Слот изменился") end
        if sale.match(inv.slots[j.slot],j.id,j.count) then return true end
        if inv.slots[j.slot]~=nil or st.GetHeldStack()~=nil then return sale.disable("Проверь стак") end
        if not sale.returnTool(j) then return sale.disable("Верни кирку") end
        j.phase,j.since,j.ready="restore",now,now+.10
    else
        local held=st.GetHeldStack()
        if inv.heldSlot~=j.back or not held or held.id~=j.tool then return sale.disable("Верни кирку") end
        local b=sale.book
        b.credit[j.id]=max(0,(b.credit[j.id] or 0)-j.count)
        b.focusCredit[j.id]=max(0,min((b.focusCredit[j.id] or 0)-j.count,b.credit[j.id]))
        b.last[j.id]=max(0,(b.last[j.id] or 0)-j.count)
        sale.job=nil
        sale.note="Списано "..j.count
        sale.nextCheck=now+.20
        mine.nextPlan=0
        mine.status="Ищу руду"
    end
    return true
end

-- Only ordinary terrain is used as support, so secondary input cannot open a container.
-- InputController p86 and VoxelDDA: a hit on (vx,vy,vz) places against (nx,ny,nz).
do
    local faces={{0,-1,0},{1,0,0},{-1,0,0},{0,0,1},{0,0,-1},{0,1,0}}
    local function wet(p)
        return voxel(p.x,p.y,p.z)==Build.water
    end
    local function faceOK(ray,p)
        return ray and ray.hit and ray.nx and ray.ny and ray.nz
            and math.abs(ray.nx)+math.abs(ray.ny)+math.abs(ray.nz)==1
            and ray.vx+ray.nx==p.x and ray.vy+ray.ny==p.y and ray.vz+ray.nz==p.z
    end
    local function clearOfPlayer(root,p)
        local pos=root.Position/B
        return math.abs(p.x+.5-pos.X)>.90 or math.abs(p.z+.5-pos.Z)>.90
            or p.y>pos.Y+1.35 or p.y+1<pos.Y-1.10
    end
    local function support(p,eye)
        for _,d in ipairs(faces) do
            local q=cell(p.x+d[1],p.y+d[2],p.z+d[3])
            local id=voxel(q.x,q.y,q.z)
            local def=id and client.reg.Get(id)
            if def and (Build.terrain[def.key] or Build.plugs[def.key]) and client.reg.IsFullCube(id) then
                local point=(center(p)+center(q))*.5
                local delta=point-eye
                if delta.Magnitude>.01 and delta.Magnitude<B*Build.reach then
                    local ray=api.Raycast(eye,delta.Unit,Build.reach)
                    if faceOK(ray,p) and ray.vx==q.x and ray.vy==q.y and ray.vz==q.z then
                        return point,q
                    end
                end
            end
        end
    end
    local function findLeak(root,eye)
        local pos=root.Position/B
        local x,y,z=floor(pos.X),floor(pos.Y),floor(pos.Z)
        local nodes,visited={},{}
        local function add(a,b,c,dist)
            local k=key3(a,b,c)
            if visited[k] then return end
            visited[k]=true
            if voxel(a,b,c)~=Build.water then return end
            local id,state=api.GetBlock(a,b,c)
            local w=api.Waterlogging
            local source=w and w.HoldsSource and w.HoldsSource(id,state)
            nodes[#nodes+1]={x=a,y=b,z=c,dist=dist,source=source==true}
        end
        for dy=-1,1 do add(x,y+dy,z,0) end
        if #nodes==0 then return nil,false end
        local fallback
        for i=1,28 do
            local p=nodes[i]
            if not p then break end
            if clearOfPlayer(root,p) and (p.source or not fallback) then
                local aim,base=support(p,eye)
                if aim then
                    local found={p=p,aim=aim,base=base}
                    if p.source then return found,true end
                    fallback=fallback or found
                end
            end
            if p.dist<3 then
                for _,d in ipairs(faces) do
                    if d[2]>=0 then add(p.x+d[1],p.y+d[2],p.z+d[3],p.dist+1) end
                end
            end
        end
        return fallback,true
    end
    local function unpress()
        local inp=mine.placing
        mine.placing=nil
        if inp and inp.SecondaryDown then
            inp.SecondaryDown=false
            pcall(function() inp.SecondaryReleased:Fire() end)
        end
    end
    function mine.stopSeal()
        unpress()
        local j=mine.seal
        mine.seal=nil
        if j and j.phase~="restore" then sale.returnTool(j) end
    end
    local function finish(j,now,msg,delay)
        unpress()
        if j.phase~="restore" then
            if not sale.returnTool(j) then
                stopMine("Проверь слот кирки")
                return true
            end
            j.phase,j.since,j.ready,j.msg,j.delay="restore",now,now+.10,msg,delay
        end
        return true
    end
    local function begin(j,now)
        local st,inp=client.state,client.input
        if not sale.validInventory() or not inp.SecondaryPressed or not inp.SecondaryReleased then
            mine.status="Нет установки блока"
            return
        end
        local inv=st.Inventory
        local held=st.GetHeldStack()
        local tool=client.tools.MiningTool(held)
        if not tool or tool.toolType~="pickaxe" then mine.status="Возьми кирку" return end
        if inv.cursor or st.InvPending()~=0 or inp.PrimaryDown or inp.SecondaryDown then return end
        local chosen,best
        for i=1,Build.sale.slots do
            local stack=inv.slots[i]
            local block=sale.building(stack)
            if block then
                local score=(i<=Build.sale.hotbar and 100 or 0)-stack.count
                if not best or score>best then
                    chosen,best=i,score
                    j.id,j.count,j.block=stack.id,stack.count,block
                end
            end
        end
        if not chosen then mine.status="Нет блоков от воды" return end
        j.state,j.back,j.tool=st,inv.heldSlot,held.id
        j.slot=chosen
        if chosen>Build.sale.hotbar then j.bag=chosen j.slot=j.back end
        j.phase,j.ready,j.since="aim",now+.10,now
        mine.seal=j
        local ok
        if j.bag then ok=sale.command(st,"swap",chosen,j.back)
        else ok=sale.command(st,"select_hotbar",chosen) end
        if not ok then mine.seal=nil mine.status="Не взял блок" end
    end
    function mine.water(root,now,dt)
        local j=mine.seal
        local st,inp=client.state,client.input
        if not j then
            if now<(mine.nextWater or 0) then return mine.flooded==true end
            mine.nextWater=now+.10
            local pos=root.Position/B
            local x,y,z=floor(pos.X),floor(pos.Y),floor(pos.Z)
            if voxel(x,y,z)~=Build.water and voxel(x,y+1,z)~=Build.water and voxel(x,y-1,z)~=Build.water then
                mine.flooded=false
                return false
            end
            mine.flooded=true
            cancelRoute("Вода • ищу опору")
            if now<(mine.retryWater or 0) then return true end
            mine.retryWater=now+.55
            local eye=st.AimRay()
            if not eye then return true end
            local leak=findLeak(root,eye)
            if not leak then mine.status="Вода • нет грани" return true end
            begin(leak,now)
            return true
        end
        if mine.placing then unpress() end
        if now-j.since>4 or st~=j.state or not st.Inventory or st.Inventory.cursor or inp.PrimaryDown
            or inp.SecondaryDown then stopMine("Проверь блок / кирку") return true end
        if now<j.ready or st.InvPending()~=0 then return true end
        local inv=st.Inventory
        if j.phase=="restore" then
            if inv.heldSlot~=j.back or not st.GetHeldStack() or st.GetHeldStack().id~=j.tool then
                stopMine("Верни кирку")
                return true
            end
            mine.seal=nil
            mine.status=j.msg
            mine.nextWater=0
            mine.retryWater=now+j.delay
            mine.nextPlan,mine.nextAim=0,0
            return true
        end
        if inv.heldSlot~=j.slot then stopMine("Слот изменился") return true end
        local p=j.p
        if j.phase=="check" then
            if not api.IsPending(p.x,p.y,p.z) and voxel(p.x,p.y,p.z)==j.block then
                return finish(j,now,"Вода перекрыта",.45)
            end
            if now-j.since>1.3 then return finish(j,now,"Блок не принят",1.4) end
            return true
        end
        if not sale.match(st.GetHeldStack(),j.id,j.count) or not wet(p) or not clearOfPlayer(root,p)
            or now-j.since>2.2 then return finish(j,now,"Проверяю воду",.65) end
        local eye,dir=st.AimRay()
        if not eye or not dir or (eye-root.Position).Magnitude>B*2 or (j.aim-eye).Magnitude>=B*Build.reach then
            return finish(j,now,"Вода вне радиуса",.8)
        end
        local ray=api.Raycast(eye,dir,Build.reach)
        if not faceOK(ray,p) or ray.vx~=j.base.x or ray.vy~=j.base.y or ray.vz~=j.base.z then
            mine.status="Навожу на грань"
            turnTo(eye,dir,p,dt,j.aim)
            return true
        end
        local def=client.reg.Get(ray.blockId)
        if not def or not (Build.terrain[def.key] or Build.plugs[def.key]) or not safeInput()
            or inp.WandActive or not client.reg.IsFullCube(ray.blockId) then
            return finish(j,now,"Опора изменилась",.7)
        end
        mine.status="Перекрываю воду"
        j.phase,j.since,j.ready="check",now,now+.14
        mine.placing=inp
        inp.SecondaryDown=true
        inp.SecondaryPressed:Fire()
        return true
    end
end


-- Only items consistent with the just-mined target are considered. No pickup
-- commands: the game handles normal collection when the player approaches.
do
    local function inventory()
        if not sale.validInventory() then return nil end
        local st=client.state
        if st.Inventory.cursor or st.InvPending()~=0 then return nil end
        return sale.total(st.Inventory.slots)
    end
    local function candidates(job)
        local found={}
        local folder=workspace:FindFirstChild("OpenCraftDrops")
        if not folder then return found end
        local source=center(job.source)
        -- The dump's replicated drops have ItemId, Count and Dimension.
        -- Old drops and distant loot are excluded.
        for _,part in ipairs(folder:GetChildren()) do
            if part:IsA("BasePart") and part.Parent==folder
                and part:GetAttribute("Dimension")==api.Dimension then
                local id,n=part:GetAttribute("ItemId"),part:GetAttribute("Count")
                local pos=part.Position
                if job.expected[id] and type(n)=="number" and n%1==0 and n>0 and n<=Build.sale.stack
                    and (pos-source).Magnitude<=3*B then
                    found[part]={id=id,n=n,pos=pos}
                end
            end
        end
        return found
    end
    local function itemCell(pos)
        return cell(floor(pos.X/B),floor(pos.Y/B),floor(pos.Z/B))
    end
    local function gain(job,total)
        local n=0
        for id,cap in pairs(job.expected) do n+=min(cap,max(0,(total[id] or 0)-(job.before[id] or 0))) end
        return n
    end
    function mine.capturePickup(a)
        local before=inventory()
        if not before or not a.expected or not next(a.expected) then return end
        local j={source=cell(a.p.x,a.p.y,a.p.z),expected=a.expected,before=before,state=client.state,world=api}
        j.previous=candidates(j)
        a.pickup=j
    end
    function mine.beginPickup(a,now)
        local j=a.pickup
        cancelRoute("Проверяю подбор")
        j.started,j.expires,j.nextPoll,j.lastSeen=now,now+9,0,now
        j.destination=j.source
        mine.collect=j
    end

    -- Bounded cost search. Walking has lower cost than cutting a new tunnel.
    -- Stop at a supported cell adjacent to the item; never dig an unsupported floor.
    function mine.pickupRoute(read,start,pos,blocked,pause,closeApproach)
        local target=itemCell(pos)
        local memo={}
        local function cached(x,y,z)
            local k=key3(x,y,z)
            if memo[k]==nil then memo[k]=read(x,y,z) or false end
            return memo[k] or nil
        end
        if not standable(cached,start) or hazard(cached(target.x,target.y,target.z)) then return nil end
        local function near(p)
            local at=center(p)
            local reach=closeApproach and .60 or .92
            return math.abs(at.X-pos.X)<=B*reach and math.abs(at.Z-pos.Z)<=B*reach
                and pos.Y>=p.y*B-.2*B and pos.Y<=(p.y+2)*B
        end
        local nodes={{p=start,g=0,cuts=0,steps=0}}
        local best={[key3(start.x,start.y,start.z)]=0}
        for expansion=1,180 do
            if pause then pause(expansion) end
            if #nodes==0 then return nil end
            local ix=1
            for i=2,#nodes do if nodes[i].g<nodes[ix].g then ix=i end end
            local node=nodes[ix]
            nodes[ix]=nodes[#nodes]
            nodes[#nodes]=nil
            local p=node.p
            if near(p) then
                local path={}
                while node.prev do
                    path[#path+1]=node.p
                    node=node.prev
                end
                return path
            end
            if node.steps<8 then
                for _,d in ipairs(dirs) do
                    for _,dy in ipairs({0,-1,1}) do
                        local b=cell(p.x+d[1],p.y+dy,p.z+d[2])
                        if not (blocked and same(p,start) and b.x==blocked.x and b.z==blocked.z)
                            and math.abs(b.x-start.x)<=6 and math.abs(b.z-start.z)<=6 and math.abs(b.y-start.y)<=3 then
                            local cuts={}
                            local cost=transition(cached,p,b,target,cuts)
                            if cost and node.cuts+#cuts<=4 then
                                -- Prefer any short safe walk around over unnecessary mining.
                                local g=node.g+cost+#cuts*4
                                local k=key3(b.x,b.y,b.z)
                                if not best[k] or g<best[k] then
                                    best[k]=g
                                    b.cuts=cuts
                                    nodes[#nodes+1]={p=b,g=g,cuts=node.cuts+#cuts,steps=node.steps+1,prev=node}
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    local function finish(job,count)
        ui.picked(job,count)
        local reason=count>0 and ("Подобрано +"..count) or "Подбор не подтверждён"
        cancelRoute(reason)
        mine.lastPickup={text=reason,untilTime=os.clock()+2.5}
        mine.nextPlan,mine.nextAim=os.clock(),os.clock()
    end
    function mine.validDestination(a)
        if not a.collect then return liveTarget(mine.target) end
        local j=mine.collect
        if not j or j.state~=client.state or j.world~=api or not j.drop then return false end
        local folder=workspace:FindFirstChild("OpenCraftDrops")
        if not folder or j.drop.Parent~=folder then return false end
        local id=j.drop:GetAttribute("ItemId")
        local count=j.drop:GetAttribute("Count")
        local old=j.previous[j.drop]
        return j.expected[id] and type(count)=="number" and count>0
            and j.drop:GetAttribute("Dimension")==api.Dimension
            and (not old or old.id~=id or count>old.n)
            and same(itemCell(j.drop.Position),j.destination)
    end
    function mine.collectStep(root,hum,now,dt,tool)
        local j=mine.collect
        if not j or j.state~=client.state or j.world~=api then cancelRoute("Данные подбора изменились") return end
        local total=inventory()
        if total then ui.picked(j,gain(j,total)) end
        if now>=j.expires then finish(j,total and gain(j,total) or j.gained or 0) return end
        if not total then
            releaseDig() brake()
            mine.status="Жду инвентарь"
            return
        end
        if now>=j.nextPoll then
            j.nextPoll=now+.10
            j.gained=gain(j,total)
            sale.observe(now,true)
            if sale.on and sale.book and not sale.batch then
                sale.note="Добыто "..sale.progress().."/"..Build.sale.threshold
            end
            local drops=candidates(j)
            local chosen,dist
            for part,v in pairs(drops) do
                local old=j.previous[part]
                if not old or old.id~=v.id or v.n>old.n then
                    local d=(v.pos-root.Position).Magnitude
                    if not dist or d<dist then chosen,dist=part,d end
                end
            end
            if not chosen then
                if j.drop then
                    releaseDig() brake()
                    j.drop=nil
                    j.search=nil
                    j.lastSeen=now
                    mine.action,mine.path=nil,nil
                end
                if now-j.lastSeen>=(j.gained>0 and .25 or 1.5) then finish(j,j.gained) return end
                mine.status="Проверяю подбор"
                return
            end
            if chosen~=j.drop or not same(itemCell(chosen.Position),j.destination) then
                releaseDig() brake()
                j.drop=chosen
                j.destination=itemCell(chosen.Position)
                mine.target=j.destination
                mine.action,mine.path,mine.blocked=nil,nil,nil
                j.search=nil
                j.replan=true
                j.attempt,j.closeApproach=nil,nil
            end
            j.lastSeen=now
        end
        if not j.drop then return end
        if not mine.validDestination({collect=true}) then
            releaseDig() brake()
            mine.action,mine.path=nil,nil
            j.nextPoll=0
            return
        end
        if mine.action then
            if mine.action.walk then performWalk(mine.action,root,hum,now)
            else performDig(mine.action,root,hum,now,dt,tool) end
            return
        end
        if hum.FloorMaterial==Enum.Material.Air or math.abs(root.AssemblyLinearVelocity.Y)>B*2 then
            releaseDig() brake()
            return
        end
        local start=where(root)
        if not start or not physicalFloor(root,start) then finish(j,j.gained or 0) return end
        if j.replan or not mine.path or not same(start,mine.origin) then
            if not j.search or not same(start,j.searchStart) then
                if j.lastPlan and now-j.lastPlan<.18 then return end
                j.lastPlan,j.searchStart=now,start
                local pos=j.drop.Position
                local blocked=mine.blocked and mine.blocked.p
                local closeApproach=j.closeApproach
                j.search=coroutine.create(function()
                    local since=os.clock()
                    return mine.pickupRoute(readLive,start,pos,blocked,function(n)
                        if n%12==0 or os.clock()-since>.0018 then
                            coroutine.yield()
                            since=os.clock()
                        end
                    end,closeApproach)
                end)
            end
            mine.status="Ищу путь к добыче"
            local ok,path=coroutine.resume(j.search)
            if not ok then error(path) end
            if coroutine.status(j.search)~="dead" then return end
            j.search=nil
            if not path then finish(j,j.gained or 0) return end
            mine.path,mine.origin,j.replan=path,start,false
        end
        local nextCell=mine.path[#mine.path]
        if not nextCell then
            -- Within pickup range. Wait briefly for the game's own confirmation.
            brake()
            mine.status="Жду подбор"
            j.attempt=j.attempt or now
            if now-j.attempt>1.3 then
                if j.closeApproach then finish(j,j.gained or 0)
                else
                    j.closeApproach,j.replan,j.attempt=true,true,nil
                    mine.path=nil
                end
            end
            return
        end
        local cost,work=transition(readLive,start,nextCell,j.destination)
        if not cost then
            j.replan=true
            mine.path=nil
            return
        end
        mine.status="Путь к добыче"
        if work then
            mine.action={p=work,id=voxel(work.x,work.y,work.z),from=start,since=now,collect=true}
            performDig(mine.action,root,hum,now,dt,tool)
        else
            mine.action={p=nextCell,from=start,walk=true,since=now,collect=true}
            performWalk(mine.action,root,hum,now)
        end
    end
end

local function stepMine(dt)
    local now=os.clock()
    if not supported() then
        if mine.seal then mine.stopSeal() end
        if sale.job then sale.disable("Нет данных") end
        if mine.action or mine.plan or mine.target then cancelRoute("Жду чанки") end
        releaseDig() brake()
        local why
        if not usable(api) then why="Нет чанков"
        elseif client.constants and client.constants.GAME_VERSION~=Build.version then why="Версия изменилась"
        elseif not client.verified then why="Нет реестра"
        elseif not client.state or not client.state.AimRay then why="Нет прицела"
        elseif not client.input then why="Нет ввода"
        elseif not client.tools then why="Нет данных кирки"
        else why="Нет API добычи" end
        mine.waitApi=true
        if now-mine.started>2 and mine.reported~=why then
            mine.reported=why
            warn("[LUCID v8] "..why.." | "..mode.." | "..tostring(issue or "OpenCraft")..
                " | registry="..tostring(client.verified==true)..
                " | aim="..tostring(client.state and client.state.AimRay~=nil)..
                " | input="..tostring(client.input~=nil))
        end
        mine.status=why
        tryResolve(now)
        return
    end
    mine.waitApi=nil
    if not safeInput() then
        if not pointer.focused or not screen.Enabled then stopMine("Пауза") return end
        if sale.job then stopMine("Продажа прервана") return end
        cancelRoute((player:GetAttribute("OC_CameraMode") or 0)~=Build.first and "Нужен вид от 1-го лица" or "Пауза ввода")
        return
    end
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health<=0
        or (mine.char and mine.char~=char) then stopMine("Нет опоры") return end
    mine.char=char
    if root.Anchored or hum.Sit or not api.HasCollision(root.Position) then
        if sale.job then sale.disable("Пауза продажи") end
        cancelRoute("Жду опору")
        return
    end
    if sale.job then
        if hum.FloorMaterial==Enum.Material.Air or math.abs(root.AssemblyLinearVelocity.Y)>B*2 then
            sale.disable("Нет опоры")
            return
        end
        if sale.step(now) then return end
    end
    if mine.water(root,now,dt) then return end
    if not mine.action then sale.observe(now,false) end
    local tool=client.tools.MiningTool(client.state.GetHeldStack())
    if not tool or tool.toolType~="pickaxe" then cancelRoute("Возьми кирку") return end
    if mine.collect then
        mine.collectStep(root,hum,now,dt,tool)
        return
    end
    if sale.on and not mine.action and not mine.walk and hum.FloorMaterial~=Enum.Material.Air then
        if sale.batch and now<sale.nextCheck then return end
        if sale.step(now) then return end
    end
    if mine.action then
        if mine.action.walk then
            if not performWalk(mine.action,root,hum,now) then return end
        elseif mine.action.drop then
            if not performDig(mine.action,root,hum,now,dt,tool) then return end
        end
    end
    if hum.FloorMaterial==Enum.Material.Air or math.abs(root.AssemblyLinearVelocity.Y)>B*2 then
        cancelRoute("Жду опору") return
    end
    if mine.action and not performDig(mine.action,root,hum,now,dt,tool) then return end
    if sale.on and sale.book and sale.book.nextRead==0 then sale.observe(now,false) end
    if not mine.target and now<mine.nextPlan and now<(mine.nextAim or 0) then return end
    if mine.target and not liveTarget(mine.target) then cancelRoute() end
    if mine.plan and not mine.advancePlan(now) then return end
    local start=where(root)
    if not start or not physicalFloor(root,start) then
        cancelRoute("Лава / нет пола")
        mine.nextPlan,mine.nextAim=now+.2,now+.2
        return
    end
    if mine.origin and not same(start,mine.origin) then cancelRoute() end
    if not mine.target then
        mine.nextAim=now+.04
        local nearby,wrongTool=mine.direct(start,now,tool,now>=mine.nextPlan)
        if nearby then
            mine.target=nearby
            mine.origin=start
            mine.action={p=nearby,id=nearby.id,from=start,since=now}
            performDig(mine.action,root,hum,now,dt,tool)
            return
        end
        if now<mine.nextPlan then return end
        local target,unsuitable=nearestMine(start,now,tool)
        wrongTool=wrongTool or unsuitable
        if not target then
            mine.status=wrongTool and "Смени кирку" or (next(mine.avoid) and mine.lastReject) or "Ищу руду"
            mine.nextPlan=now+.10
            return
        end
        mine.target=target
        planRoute(start)
    end
    if mine.plan and not mine.advancePlan(now) then return end
    local nextCell=mine.path[#mine.path]
    local dig
    local eye=client.state.AimRay()
    if mine.inReach(eye,start,mine.target) then
        mine.path={}
        dig=mine.target
    elseif nextCell then
        local cost,work=transition(readLive,start,nextCell,mine.target)
        if not cost then avoidTarget(now,"Нет обхода") return end
        dig=work
    else
        if not goal(start,mine.target) then
            if mine.noShortcut then avoidTarget(now,"Нет прямой видимости") return end
            mine.noShortcut=true
            planRoute(start)
            return
        end
        dig=mine.target
    end
    if dig then
        if not canDig(readLive,dig) then avoidTarget(now,"Опасный блок") return end
        local drop=nextCell and same(dig,nextCell) and dig.x==start.x and dig.z==start.z and dig.y==start.y-1
        mine.action={p=dig,id=voxel(dig.x,dig.y,dig.z),from=start,since=now,drop=drop}
        performDig(mine.action,root,hum,now,dt,tool)
    else
        mine.action={p=nextCell,from=start,walk=true,since=now}
        performWalk(mine.action,root,hum,now)
    end
end
local function startMine()
    mine.char=nil
    mine.lastPickup=nil
    mine.owner,mine.params=nil,nil
    mine.reported=nil
    mine.started=os.clock()
    ui.begin(mine.started)
    mine.nextWater,mine.retryWater=0,0
    sale.begin()
    mine.nextPlan=0
    mine.nextAim=0
    mine.on=true
    client.dirty=true
    forceRefresh=true
    mine.status="Ищу руду"
    mine.paint()
    setOpen(false)
end
mine.start=startMine
pcall(function()
    client.invertY=UserSettings():GetService("UserGameSettings"):GetCameraYInvertValue()==-1 and -1 or 1
end)
-- After player controls and before OpenCraftCharacter (Camera + 1 in the dump).
mine.stepName=pointer.step.."_Walk"
Run:BindToRenderStep(mine.stepName,Enum.RenderPriority.Camera.Value-1,function(dt)
    if not alive or not mine.on then return end
    if dt>.22 then
        if sale.job then sale.disable("Пауза продажи") end
        cancelRoute("Пауза из-за FPS")
        mine.nextPlan=os.clock()+.12
        return
    end
    local ok,err=pcall(stepMine,dt)
    if not ok then
        stopMine("Ошибка добычи")
        warn("[LUCID] "..tostring(err))
    end
end)

mine.drawName=pointer.step.."_Route"
Run:BindToRenderStep(mine.drawName,Enum.RenderPriority.Camera.Value+5,function()
    if not alive or not mine.on or os.clock()<(mine.drawRetry or 0) then return end
    local ok,err=pcall(mine.updatePath)
    if not ok then
        mine.hidePath(true)
        mine.drawRetry=os.clock()+.5
        warn("[LUCID] Маршрут: "..tostring(err))
    end
end)

local lastDraw,lastQueue,lastStatus,lastPos=-10,-10,-10,nil
local function frameUpdate()
    local character=player.Character
    local rootPart=character and character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        if mine.on then stopMine("Нет персонажа") end
        if anchor or #queue>0 or world then reset() end
        footer.Text="Ожидание персонажа"
        forceRefresh=true
        return
    end
    local position=rootPart.Position
    local x,y,z=position.X/B,position.Y/B,position.Z/B
    if not (math.abs(x)<1e7 and math.abs(y)<1e7 and math.abs(z)<1e7) then
        if mine.on then stopMine("Нет координат") end
        reset()
        return
    end
    local now=os.clock()
    if forceRefresh or (client.rebuild and now-lastQueue>=.075) or now-lastQueue>=(mine.on and .34 or .55) or (lastPos and (position-lastPos).Magnitude>B*4) then
        client.rebuild=false
        lastQueue=now
        refreshQueue(now,x,y,z)
    end
    if mode~="parts" then processJobs(now) end
    scanParts()
    local moved=not lastPos or (position-lastPos).Magnitude>=B*.45
    if forceRefresh or ((client.dirty or moved or now-lastDraw>1.5) and now-lastDraw>=(perf.slow and .32 or .19)) then
        lastDraw,lastPos=now,position
        local hits=gatherParts(x,y,z,gather(cache,x,y,z,radius))
        client.hits=hits
        if mine.on and not mine.target and #hits>0 then mine.nextPlan=min(mine.nextPlan,now+.03) end
        local pick=choose(hits,ores,limit)
        drawBoxes(pick,position,#pick)
        client.visible=#pick
        local confirmed=0
        for _,h in ipairs(hits) do if h.id and h.ore.mine then confirmed+=1 end end
        client.mineable=confirmed
        client.dirty=false
        forceRefresh=false
    end
    if now-lastStatus>=.25 then
        lastStatus=now
        local source=mode=="voxels" and "Чанки" or mode=="direct" and "GetBlock" or "Модели"
        local detail=mode=="parts" and (issue or "Нет чанков") or ("радиус "..(mode=="direct" and min(12,radius) or radius))
        footer.Text=source.."  •  "..(client.visible or 0).."  •  "..detail
        if mode~="parts" and not mine.on then
            footer.Text=source.." • видно "..(client.visible or 0).." • цели "..(client.mineable or 0).." • "..detail
        end
        if api and client.constants and client.constants.GAME_VERSION~=Build.version then
            footer.Text="Другая версия • только подсветка"
        elseif mine.on and sale.on then footer.Text=source.." • "..(client.visible or 0).." • "..sale.note end
        mine.paint()
    end
end
listen(Run.Heartbeat,function(dt)
    if not screen.Parent then cleanup() return end
    if dt and dt>0 then
        perf.dt+=.07*(dt-perf.dt)
        perf.slow=perf.dt>(perf.slow and 1/44 or 1/36)
    end
    ui.tick(os.clock(),dt)
    if not enabled then return end
    local ok,err=pcall(frameUpdate)
    if not ok then
        warn("[LUCID] "..tostring(err))
        toggleEnabled()
        footer.Text="Ошибка сканирования • см. консоль"
    end
end)

-- Enable automatically so the first frame does not depend on clicking a locked cursor.
setFast(true)
syncMouse()
toggleEnabled()
