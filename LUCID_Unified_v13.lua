-- LUCID Unified v23 | OpenCraft 0.2.3 | F6: free camera
-- Based on v22, Git blob 29b0626cadb30b5b1d6ea39c6374476af7dd3acc.
-- G: Aura, J: Focus. Flight uses local character physics. No server state overrides.
-- XRay v12 f1fda1f62a1a120726145262255852db47c7f9481f6affe944532a715643d033
-- Focus 46348fe069fc498747465d4c793bdd1b1e1c06c0d6b5106ac0bdab7ce2b3f67a
-- Base: LUCID_XRay_v11.lua SHA-256 0e9ace48556cb2dbd2b2a73f89c9c862aa09afa941e2fb4028d63e62ddd00235
-- Dump_82093421323837 (2).zip, SHA-256 301fabd09602d3ed9b3ee54fe01071ef478397139d8c716b3f0085d01f207df8
-- Constants.GAME_VERSION identifies the game version, not Roblox PlaceVersion.
-- Mining uses controls.InputState. Optional sale uses the normal SMP command handler.
local Build = {
    place = 82093421323837, version = "0.2.3",
    shared = "OpenCraftShared", client = "OpenCraftClient", world = "OpenCraftWorld",
    -- Movement: Dump_82093421323837 (3).zip, SHA-256 da76659309627e732ddcc270dfb0c4fbbccbe3da0ff4fcbce3a27fb1acc2869e
    -- CharacterController p70 setFlying / p212 stepFlight; client pose and actuator parameters.
    flightPose={torque=1000000,response=30,forceWeight=4,minHorizontalSquared=.25},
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
    -- SettingsSchema. Keep the player’s chunk and horizon settings.
    fast={cloudsMode="off",particlesMode="minimal",smoothLighting=false,entityShadows=false,
        biomeBlend=0},

    ores = {
        {"Алмаз",   "00EAF7", true,  {"diamond_ore","deepslate_diamond_ore"}},
        {"Железо",  "ECCDAA", true,  {"iron_ore","deepslate_iron_ore"}},
        {"Золото",  "FFDC29", true,  {"gold_ore","deepslate_gold_ore","cinder_gold_ore"}},
        {"Уголь",   "626262", false,  {"coal_ore","deepslate_coal_ore"}},
        {"Изумруд", "04F536", true,  {"emerald_ore","deepslate_emerald_ore"}},
        {"Медь",    "EE7320", false,  {"copper_ore","deepslate_copper_ore"}},
        {"Лазурит", "0051FF", true,  {"lapis_ore","deepslate_lapis_ore"}},
        {"Редстоун","FA100C", true,  {"redstone_ore","deepslate_redstone_ore"}},
        {"Кварц",   "FFF1CF", false,  {"quartz_ore"}},
        {"Древние обломки","8B3E20",true,{"ancient_debris"}},
    }
}
-- Dump 301fabd0: Constants, ChunkMath, CharacterController.p187, BlockEntities,
-- ItemRegistry, ui.SmpPanelsModel.AuctionGrid, SmpPanels.p76/p107 and EnchantRules.
-- Visual bindings from the 0.2.3 dump named above. CameraRig, BodyPose, ArmSwing,
-- CharacterController p44/p47/p132, OffhandVisuals p11/p13/p39, ThirdPersonArm, ViewmodelArm,
-- ArmorVisuals.wantedIds, ItemRegistry, ViewmodelPose and ItemModel3D.SpriteGeometry.
Build.visual={
    mode="OC_CameraMode",back=1,front=2,distance=4,duration=.30,height="OC_HeightBlocks",
    roots={{"LowerTorso","Root"},{"HumanoidRootPart","RootJoint"}},
    shoulders={{"RightUpperArm","RightShoulder"},{"Torso","Right Shoulder"}},
    gui="OpenCraftViewmodelGui",view="ViewmodelViewport",main="ViewItem",off="ViewItemOff",
    worldMain="OpenCraftHeldItem",worldOff="OpenCraftOffhandItem",spriteCells=16,
    arm="ViewArm",realArm="RealViewArm",raise=math.pi/10,
    armor={"OC_Armor_Head","OC_Armor_Chest","OC_Armor_Legs","OC_Armor_Feet"},
    right="OC_HeldItem",left="OC_OffhandItem",apple="golden_apple",
    materials={diamond="Алм",iron="Жел",gold="Зол",golden="Зол",leather="Кож",voidite="Войд",chainmail="Кольч"},
    slots={"Шлем","Грудь","Ноги","Боты"},
    swings={"Обычный","Дуга","Резкий","Веер","Раскол","Реверс"},
    styles={"Оригинал","Бирюза","Аметист","Магма"}}
Build.focus={place=Build.place,version=Build.version,first=Build.first,block=Build.block,side=Build.side,
    bytes=Build.bytes,mask=Build.mask,heights=Build.heights,range=106,aimSpeed=1080,
    maxPlayers=96,maxTraces=8,blockRadius=96,lo=6,hi=196,-- User settings and per-frame work limits
    baseMin=5,scanBudget=.0024,scanSlices=36,markerLimit=3072,followRadius=12,
    -- Shared.Constants, CharacterController p135/p136, movement.FlightController
    combatReach=3.5,attackInterval=.14,flightModule="FlightController",shapesModule="BlockShapes",
    silk="silk_touch",tries=3,
    -- ItemRegistry, VoxelRenderer p323, RangedWeapons, Shared projectile rules.
    totemKey="totem_of_undying",drops="OpenCraftDrops",projectiles="OpenCraftProjectiles",
    -- Shared.ShulkerBoxRules.SLOTS / Unpack, BlockRegistry.ID.Cobweb, Client.HitFeedback p3.
    feedback="HitFeedback",webKey="cobweb",boxSlots=27,
    -- Client.EntityFlames, JuiceFX, OffhandVisuals, WeatherFX, PotionFX.
    effects={fire="OpenCraftFireOverlay",hurt="OpenCraftHurtVignette",pop="OpenCraftTotemFX",
        lightning="OpenCraftLightningFlash",rain="OpenCraftRainSheets",weather="OpenCraftWeather",potion="OpenCraftPotionFX"},
    rules={boxes="ShulkerBoxRules",pearl="PearlFlight",throwable="ThrowableRules",weapon="WeaponRules",potion="PotionRules",combat="CombatRules"},
    maxPages=512,maxRows=1024,arcTicks=80, -- local review / simulation budgets
    entities="OpenCraftBlockEntities",modelPrefix="SpawnerMob_",sync="BlockEntitySync",
    panels="OpenCraftSmpPanels",model="SmpPanelsModel",prefix="Slot_",auction="auction",
    filters={
        {"Алмазы","diamond"},{"Алмазный блок","diamond_block"},
        {"Незеритовый блок","voidite_block"},{"Слиток","voidite_ingot"},
        {"Лом","voidite_scrap"},{"Древние обломки","ancient_debris"},
        {"Шлем","voidite_helmet"},{"Нагрудник","voidite_chestplate"},
        {"Поножи","voidite_leggings"},{"Ботинки","voidite_boots"},
        {"Меч","voidite_sword"},{"Кирка","voidite_pickaxe"},
        {"Топор","voidite_axe"},{"Лопата","voidite_shovel"},
        {"Шалкеры","shulker_box"},{"Панцирь шалкера","shulker_shell"},
        {"Спавнеры","spawner"},{"Яйцо дракона","dragon_egg"},
        {"Обсидиан","obsidian"},{"Тотем","totem_of_undying"}
    }}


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
    local out,groups = {},nil
    local base = job.y*LAYER
    for offset = 0, LAYER*S-1 do
        local id = bit32.band(buffer.readu16(job.buf,(base+offset)*BYTES), MASK)
        local ore = ids[id]
        if ore then
            local old=job.hits and job.hits[#out+1]
            local h=old and old.index==base+offset and old.id==id and old.ore==ore and old or {
                x=job.x+offset%S+0.5, y=job.y+floor(offset/LAYER)+0.5,
                z=job.z+floor(offset/S)%S+0.5, ore=ore,
                index=base+offset, id=id,
            }
            out[#out+1]=h
            if not groups then groups={} end
            local bucket=groups[ore]
            if not bucket then bucket={} groups[ore]=bucket end
            bucket[#bucket+1]=h
        end
    end
    job.byOre=groups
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
                            if not job or job.direct or job.height~=height then
                                job = {x=cx*S,y=sy*S,z=cz*S,buf=buf,stamp=-1,height=height}
                            elseif job.buf~=buf then
                                -- Some readers return fresh snapshots of the same column.
                                -- Use the newest data, keeping completed slices in round-robin order.
                                job.buf=buf
                                job.replaced=true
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
        if a.replaced~=b.replaced and a.stamp>=0 and b.stamp>=0 then return a.replaced==true end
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
local function finishChoice(buckets,ores,cap)
    local selected,spares={},{}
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

local function choose(hits,ores,cap)
    local buckets={}
    for _,ore in ipairs(ores) do buckets[ore]={} end
    for _,h in ipairs(hits) do
        if h.ore.on then pushNear(buckets[h.ore],h,cap) end
    end
    return finishChoice(buckets,ores,cap)
end

-- Iterate near shells first. The distance from the eye to the slice's nearest
-- voxel centre is a lower bound for all its hits, even after the player moves.
local function selectBuffered(jobs,ores,x,y,z,r,cap,budget)
    local deadline=budget and os.clock()+budget
    local buckets,targets,rings={},{},{}
    for _,ore in ipairs(ores) do buckets[ore]={} end
    local rr=r*r
    for n,job in ipairs(jobs) do
        if deadline and n%64==0 and os.clock()>=deadline then
            coroutine.yield()
            deadline=os.clock()+budget
        end
        if not job.byOre then continue end
        local dx,dy,dz=axisGap(x,job.x),axisGap(y,job.y),axisGap(z,job.z)
        local d=dx*dx+dy*dy+dz*dz
        if d>rr then continue end
        local i=floor(math.sqrt(d)/S)+1
        local band=rings[i]
        if not band then band={} rings[i]=band end
        job.nearest=d
        band[#band+1]=job
    end
    for i=1,floor(r/S)+1 do
        local band=rings[i]
        if not band then continue end
        for _,job in ipairs(band) do
            if deadline and os.clock()>=deadline then
                coroutine.yield()
                deadline=os.clock()+budget
            end
            if not job.byOre then continue end
            for ore,group in pairs(job.byOre) do
                local heap=buckets[ore]
                local draw=ore.on and (#heap<cap or heap[1].d>=job.nearest)
                if not draw and not ore.mine then continue end
                local buf=job.buf
                for _,h in ipairs(group) do
                    local dx,dy,dz=h.x-x,h.y-y,h.z-z
                    local d=dx*dx+dy*dy+dz*dz
                    if d>rr or (not ore.mine and #heap==cap and d>heap[1].d) then continue end
                    if bit32.band(buffer.readu16(buf,h.index*BYTES),MASK)~=h.id then continue end
                    h.d=d
                    if ore.mine then targets[#targets+1]=h end
                    if draw then pushNear(heap,h,cap) end
                end
            end
        end
    end
    if deadline and os.clock()>=deadline then coroutine.yield() end
    return finishChoice(buckets,ores,cap),targets,#targets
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
        for i=1,340 do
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
do
    local prior=guiRoot:FindFirstChild("LucidFocus_"..Build.place)
    if prior and prior:GetAttribute("LucidFocus")==true then
        local event=prior:FindFirstChild("Unload")
        if event and event:IsA("BindableEvent") then event:Fire() end
    end
end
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
pcall(function() screen.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets end)
screen:SetAttribute("LucidOwner",screenName)
local unload = make("BindableEvent",screen,{Name="Unload"})
local alive, connections, pool, anchor = true, {}, {}, nil
local client={rebuild=true,dirty=true,nextSweep=0,hits={}}
local perf={on=true,slow=false,saved={},dt=1/60}
local sale={on=false,nextCheck=0,note=""}
local mine={on=false,status="Выключен",avoid={},nextPlan=0}
local farm={on=false,candidates={},attempts={}}
local opt={free=true,eat=false,tunnel=true,skin=1,swing=1,sword=1,apple=false,totem=false,spin=false,spinRate=270,through=false,boom=Build.visual.distance}
local ui={page=1,goal=512,zoom=1,follow=false}
local pointer={focused=true,step=screenName.."_Mouse_"..tostring(os.clock())}
-- AutoBase. The entering face is fixed once, one voxel beyond the player.
-- X and Z always refer to world axes, Y starts at foot level and grows up.
local base={size={5,3,7},maxSize={48,12,48},note="Готов к запуску",done=0,total=0}
function base.bounds(p,look,size)
    if not look or not (look.X^2+look.Z^2>.0001) then return nil end
    for i,cap in ipairs(base.maxSize) do
        local n=size[i]
        if type(n)~="number" or n%1~=0 or n<1 or n>cap then return nil end
    end
    local x,y,z=table.unpack(size)
    local x0,z0=p.x-floor((x-1)/2),p.z-floor((z-1)/2)
    if math.abs(look.X)>math.abs(look.Z) then
        x0=p.x+(look.X>0 and 1 or -x)
    else
        z0=p.z+(look.Z>0 and 1 or -z)
    end
    return {entry=p,x=x0,y=p.y,z=z0,x1=x0+x-1,y1=p.y+y-1,z1=z0+z-1,total=x*y*z}
end
function base.inside(j,x,y,z)
    return x>=j.x and x<=j.x1 and y>=j.y and y<=j.y1 and z>=j.z and z<=j.z1
end
function base.allowed(j,p)
    return p and (same(j.entry,p) or base.inside(j,p.x,p.y,p.z))
end
function base.dim(i,n)
    if base.job or type(n)~="number" or n%1~=0 or n<1 or n>base.maxSize[i] then return false end
    if base.size[i]~=n then
        base.size[i]=n
        base.done,base.total=0,0
        base.note="Готов к запуску"
    end
    return true
end
-- Voxel centres are world positions. Roblox projects the adornments for each
-- camera, including the phone's safe area, without a second 2D coordinate space.
do
    local pivot,origin
    local pieces,seen={},{}
    local red=Color3.fromHex("FF393F")
    local bright=Color3.fromHex("FF6862")
    local blue=Color3.fromHex("57ADFF")
    local full=Vector3.new(.96,.96,.96)*B
    local tile=Vector3.new(.92,.045,.92)*B
    local used,refresh=0,0
    local function clear()
        if pivot then pivot:Destroy() end
        pivot,origin=nil,nil
        table.clear(pieces)
        table.clear(seen)
        used,refresh=0,0
    end
    function mine.hidePath(destroy)
        if destroy or not mine.on then clear() return end
        for i=1,used do pieces[i].Visible=false end
        used,refresh=0,0
    end
    local function mark(p,kind)
        if not p or used>=160 then return end
        local k=key3(p.x,p.y,p.z)
        if seen[k] then return end
        if kind=="Cut" and mine.cleared and mine.cleared[k] then return end
        local pos=center(p)
        if kind=="Step" then pos-=Vector3.new(0,.48*B,0) end
        if not pivot then
            origin=pos
            pivot=make("Part",workspace,{Name="LucidRouteBlocks",Anchored=true,CanCollide=false,
                CanTouch=false,CanQuery=false,CastShadow=false,Transparency=1,Size=Vector3.one,CFrame=CFrame.new(origin)})
        end
        seen[k]=true
        used+=1
        local f=pieces[used]
        if not f then
            f=make("BoxHandleAdornment",pivot,{Adornee=pivot,AlwaysOnTop=true,Visible=false})
            pieces[used]=f
        end
        f.Name=kind
        f.Size=kind=="Step" and tile or full
        f.CFrame=CFrame.new(pos-origin)
        f.Color3=kind=="Seal" and blue or kind=="Dig" and bright or red
        f.ZIndex=kind=="Dig" and 6 or kind=="Step" and 3 or 4
        f.Transparency=kind=="Dig" and .32 or kind=="Step" and .42 or .61
        f.Visible=true
    end
    function mine.updatePath()
        if not mine.on or not screen.Enabled then mine.hidePath() return end
        local now=os.clock()
        if now<refresh then return end
        refresh=now+(perf.slow and .12 or .06)
        if pivot and not pivot.Parent then clear() end
        local a,path=mine.action,mine.path
        local goal=(mine.collect and mine.collect.destination) or mine.target
        local first=a and a.p or (path and path[#path]) or goal
        if origin and first and (center(first)-origin).Magnitude>B*64 then clear() end
        local before=used
        used=0
        table.clear(seen)
        if mine.seal then
            mark(mine.seal.p,"Seal")
        elseif not mine.plan and not (mine.collect and mine.collect.search) then
            if a and not a.walk and not a.landing then mark(a.p,"Dig") end
            if goal and not mine.collect then mark(goal,"Cut") end
            if path then
                for i=#path,max(1,#path-159),-1 do
                    local step=path[i]
                    for _,cut in ipairs(step.cuts or {}) do mark(cut,"Cut") end
                    mark(step,"Step")
                    if used>=160 then break end
                end
            end
            if a and a.walk then mark(a.p,"Step") end
        end
        for i=used+1,before do pieces[i].Visible=false end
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
local enabled, radius, alpha, limit = false, 96, 65, Input.TouchEnabled and 64 or 96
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
    if base.job then base.job.search=nil end
    if mine.seal and mine.stopSeal then mine.stopSeal() end
    releaseDig()
    brake()
    mine.action,mine.plan,mine.path,mine.target,mine.origin=nil,nil,nil,nil,nil
    mine.cleared,mine.noShortcut,mine.blocked=nil,nil,nil
    mine.collect=nil
    opt.explore=nil
    mine.hidePath()
    mine.status=reason or "Ожидание"
end
local function stopMine(reason)
    if farm.on then farm.stop(reason) end
    if opt.stop then opt.stop() end
    if base.job then
        base.job=nil
        base.note=reason or "Остановлено"
        base.notice=os.clock()+4
    end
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
    client.selection=nil
    client.hits={} client.dirty=true client.rebuild=true
    if mine.on then cancelRoute() end
    clearMarkers()
end
local function cleanup()
    if not alive then return end
    if ui.stopFocus then ui.stopFocus() end
    if opt.close then opt.close() end
    alive = false
    if ui.image then ui.image:Destroy() ui.image=nil end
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
    if farm.on then farm.picked+=n-(job.recorded or 0) end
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
local accent,white,muted,glass,shade,gold=hex("FAFAFC"),hex("FAFAFC"),hex("B3B3B8"),hex("0B0C0E"),hex("292A2E"),hex("FFCD58")
local surface,rule=hex("16171A"),hex("303135")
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
    local f=box(parent,name,x,y,w,h,surface,9)
    stroke(f,rule,.05)
    f.Active=true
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
    local b=textStyle(rect("TextButton",p,name,x,y,w,h,bg,7),str,size or 16,nil,true,true)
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
-- 1672 x 941 artwork. RGB palette for the ore icons, RLE opacity for text and glyphs.
-- Reuse a single static texture. Restricted clients use native controls and 3D blocks.
local function decodeSkin()
    local height=329
    local sprites={
        {"Logo",1,1,39,38,false},
        {"Wordmark",42,1,96,28,false},
        {"Server",140,1,106,27,false},
        {"Monitor",248,1,24,26,false},
        {"Signal",274,1,26,26,false},
        {"Lens",302,1,28,26,false},
        {"Cross",332,1,24,26,false},
        {"Tab1",358,1,106,30,false},
        {"Tab2",1,41,124,30,false},
        {"Tab5",127,41,119,30,false},
        {"Tab3",248,41,140,30,false},
        {"Title",1,73,175,32,false},
        {"Range",178,73,128,31,false},
        {"Opacity",308,73,161,31,false},
        {"Ore1",1,107,59,61,true},
        {"Name1",62,107,77,32,false},
        {"Ore2",141,107,59,61,true},
        {"Name2",202,107,96,32,false},
        {"Ore3",300,107,59,61,true},
        {"Name3",361,107,91,32,false},
        {"Ore4",1,170,59,61,true},
        {"Name4",62,170,74,32,false},
        {"Ore5",138,170,59,61,true},
        {"Name5",199,170,108,32,false},
        {"Ore6",309,170,59,61,true},
        {"Name6",370,170,66,32,false},
        {"Ore7",438,170,59,61,true},
        {"Name7",1,233,100,32,false},
        {"Ore8",103,233,59,61,true},
        {"Name8",164,233,112,32,false},
        {"Ore9",278,233,59,61,true},
        {"Name9",339,233,76,32,false},
        {"Ore10",417,233,59,61,true},
        {"Name10",1,296,205,32,false},
    }
    local colors={4279044359,4279176460,4279373581,4279570702,4279374096,4279505168,4279570960,4279636496,4279505426,4279571218,4279636753,4279636754,4279636754,4279636754,4279702290,4279702291,4279637010,4279637011,4279702546,4279702547,4279702547,4279702547,4279768082,4279768083,4279702802,4279702803,4279702803,4279768339,4279702804,4279833875,4279768595,4279835666,4279702548,4279768340,4279768340,4279768340,4279768340,4279768340,4279833876,4279833876,4279768596,4279768596,4279834132,4279834132,4279834132,4279834132,4279834132,4279834388,4279768341,4279834133,4279834133,4279834133,4279834133,4279834133,4279834389,4279834389,4279768341,4279834133,4279834389,4279834390,4279768855,4279440672,4279441450,4279573297,4279899667,4279899669,4279899669,4279899669,4279899925,4279899925,4279899925,4279899925,4279899669,4279899926,4279900181,4279899926,4279899926,4279899926,4279965462,4279899927,4279965717,4279900182,4279965718,4279965718,4279900183,4279965718,4279965719,4279965720,4279965974,4280031511,4280031511,4280031512,4280031767,4280031769,4280032026,4280035872,4280228632,4280228890,4280229405,4280426526,4280427043,4280821028,4280756008,4280624686,4280822569,4281216042,4280954160,4281216560,4281152043,4281217587,4281023271,4280906511,4281936932,4281545007,4281479731,4281676595,4281742895,4281808437,4281942063,4282089502,4283771933,4283776810,4286135587,4288824602,4285097510,4290140968,4286098466,4291477537,4279704891,4280164923,4280494141,4280758588,4281479990,4281414459,4281612344,4281547069,4279770189,4280231756,4280626506,4280560980,4280891467,4281482058,4281021786,4281352284,4281874231,4281874491,4282005818,4282202682,4282006589,4282268988,4282203710,4282336573,4282072387,4282466370,4282467139,4282533956,4282204235,4282468940,4282205016,4282404699,4283056961,4283190082,4282992970,4283321418,4283124814,4283453263,4283387730,4283256408,4283519820,4283585363,4283323482,4283782488,4283586640,4283652188,4283587670,4283591757,4284175438,4284111193,4284111453,4284112222,4284438609,4284374367,4284896848,4286993987,4284637531,4284572258,4284770140,4284712786,4286345044,4289293647,4287474000,4292595276,4280231533,4281680234,4281814124,4283060586,4282801005,4283588461,4283850859,4283917684,4284440934,4284966246,4284310640,4284900974,4284705646,4285229932,4285034350,4285036654,4279638923,4281155723,4278915007,4280629439,4282604927,4284508284,4282605712,4281818308,4282872977,4284511364,4285101182,4285102733,4280778946,4284056766,4281771477,4282570995,4285623661,4285691248,4285691256,4285626245,4286018929,4286019966,4286347642,4287330418,4286284156,4286087564,4286677892,4287464574,4286614151,4287663240,4287670403,4292137338,4286154651,4286550432,4287074976,4287862685,4287273386,4286749113,4287669690,4287285470,4288915627,4289049795,4289313741,4289317346,4290496461,4292402376,4292075494,4293981429}
    local symbols=[=[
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
Dw49Dg8LBAAFHw4rTAIQAQAHDw4CQAwPDh8OCkADDQ8OCxoLDg8IgAwPClAKDwsgCB4CAQwPCDAHDwsBIAgPDAKAAQsPCWAFDw0EAAIMDwkAAQABAAELDwkg
CQ8KMAcPDAEAAQsPCpAIDwwCIQQNDwsABB8IMQIRAiABAAcPDgJACw8MAwkPDgcwCg8MAyACDQ8IgAwPCgEwAQsPCiADDQ8DBh4DMAkPCjAIDwwCgAELDwlg
Bg8MAwABCw8LEBEAAg4PCBABDQ8IAAEQBw8MIAkPDBABEAEGAxAJDwxACQ8NAQIODwpQAlAGDw4CQAsPCxAKDw4EIA0PCRABAAEODweADA8MEBEAAw0PBzAK
DwoMDwsBIAIMDwYwCA8MAgABYAEMDwlgBg8MAxAHDw4GMAkPDgUQBg8NAjAGDwwgBg8OCCABCg4MEAkPC0AKDw0QCw8OBjAJDAhABg8OAUALDwsQAQwPDQEA
AQ0PCzAJHweADA8OCDAKHgMwBg4PDg8HMAcODAEwCA8MAYABCw8JYAUPDAMQAgwPDQgFBwoODwkABAsNDw0KKQoMHgsFAAEMDw4KFgsfChAKDw0YFwkODwgQ
Aw4PDQgFBgkfB0AGDg0BQAsOCyACDQ8LAQAKDw4JBQYLLweADC8LFwoODwhAAQwfDQIQAggODw0KOQweCwVwAgwPC2AGDw0DIAMLXwgBAAbPChACCl8JARAL
fwkBAAEABQ1PDgdQBx8BQAwPDDAFHwwAAgtPCQ0PCYAMDwsKTwlgBw4PCCAEDr8KcAEGCAVgAwcGAjABBgkbCAUgBQ8NCRdGBw0OCCABBQgJCggFASAFCEcG
BBABIAIGCRoHA2ADBgVQBQYEQAUXAQACBggKCQYBAwcEgAwPBwAFCQoJBVABAAUODwQAAQAEDQ8JBmcLDwnw0BEgAQAEDwwBcAkOB6ABsAHw8PCgDA8I0AcO
DAEAAQAEDQ8EcAgPCfDwEAEQBQ8NAnALDwrwUBHw8IAB8BALDwigEQQMDwcQAQAFDg8FcAgPCvDQEUADCQcBcAcIBuAh8PDwEAHgDA8IoAgLDQ8NAhABAAMJ
CgNwBAgG8PDw8PDw8PBwDA8IoAsfDARQAfDw8PDw8PDw8EAEBgOgAxUC8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDwQPDw
8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PBQAYQDAvDw8PDw8PAwBJ4I8PDw8PDw8DAEHw4PTg8I8PDw8LAB8PBgBA8MAwARAAILDwfw
8PDw8PDwMAQPDAJACg8IYAITAvDwABFQAgFgAhMBUAEQARMC8PBQBA8MAjABCw8IQAQMDR4NCQFABQ0cDSwNBxACHAOACA0IQAUNC0AHDA0eDQgQAQABAAEK
DR4NCwMQCJwEAAgMCPAQBA8MAjABCw8IMAUODw4LDR8KATAGfwkQAh8EAAFgCQ8LQAUPDTAJDg8ODA4fChABAAINHw4NHw0EAAifBAAKDwvwEAQPDAEwAQsP
CCABDA8LAhEHHwcwBg8LIgMLDwgQAg8OBQABYAgPCkAFDwwgBh8HIQgfByAKHwYRAwwPDRAiBh4EAQIDEAkPCxAB4AQPCwEwAQsPCDAGCAIwCg8KMAcPCjAL
DwkQAg8OA4AIDwpABQ8MIAwPCkALDw4BAAQfCDADDApAAx4BQAoPCvAQBQ8LATABCw8IcAEQCQ8KMAgPCgABAAELDwkQAw8OCwkKCQgGMAkPCkAFDw0QAh8F
AAEAAQAFHwQABx8DQBFABB4BQAoPDRkKGQSwBg8KQAEMDwhABgo8Dg8KMAgPCgABAAEMDwkQA28OCgEQCQ8NCTsNDw0QBA8OA0ADHwUACQ8OAbAEHgFACm8N
BaAHDwlAAQwPCCABCg4PDgsMDR8LMAkPCgABAAEMDwgQAw8OCBQFCR8IEAmPDRAEDw4DQAMfBQAJDw0BsAQeAUAKDw0GFQcNDw4CgAEKDwdAAQsPCCAGDw4I
ARACCg8KMAoPCQABAAEMDwgQAw8OBDAJDw0QCQ8MFCMHDw0QBA8OAkADHwUACQ8NAbAEHgFACQ8LMAUNDwSABB4FAAEAAQACDA8IIAgPCwEwCQ8KIAELDwcA
AQABDA8IEAIPDgUAARAGDw0BAAkPCkAFDw0BAAIfBQAhAAUfAwAIDw4BQAQCQAUeAUAJDwxADQ8FgAYPCmALDwYgCQ8LMAMNDwsgAh4EAAEAAQwPCBACDw4E
MAkPDBAJDwpABQ8NARAMDwwBMAsPDBADDw4IMAUdQAUeAUAJDwswAw0PBGAECgwPCwdGBwwOCwgFAAYPDQgTBw0fCwACBwoPDDABCw4HEAIeCBQFCQ4PBxAI
DwpABQ8NARAFHwsGBAUKHwQgCA8OCBUGDA8NQAQODQFACQ4MJAYLDw0BYAjvCgACCx8dDw0LDwwABi8FMAENDwkQAi8eLwggCg8LQAYfAiAILx4fB0AJHx4f
DQJABh8BQAofHi8NBHAIDwwIGWgJDQ8JEAIJCwwNCQIEDAgABAsKBUABBwgFEAFZCAUwBgoHQAMZATAFCSsJBGAGCgsMCwgDUAMJCFAGOQoJCAOACA8JkAEK
DwgwEQIBEAIBEAHw8LAhoCHw8CAIDwqgCA8IAAHw8PDw8PDACA8JEAFwCQ8IkAHw4AHw8PDwMAIEAqACBALw8PDw8PDw8PDw8PDw8PAB8PDw8PDw8PDw8PDw
8PDw8PDw8PDw8PCg8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDwgCHw8PDw8PDw8PDw8PDw8PDw8PDwsAR7GhsC8PDw8PDw8PDwAAEABr8D8PDw8PDw
8PDwIAUeBgUWJQYNDwPwIAEgAWABIAHw8KAR8BAB8HAB8FAFDg1gAg0PA/CAASAB8PDw8GAB8PDABQ4NAVACDQ8DEAEHBgAGHAsIAVAEChwLCAEAASADCRwL
CQIgAwsEAAcbCgZgBwsMCwkCMAgLAzAFDQgQAhkCMAEaAjACCAsMCwgCAAEwAQcLDAsIAhAEeAkHAAEICQLgBA4NAVACDQ8EEAUODApPDAIQAQAIDk8MAgAB
AAQMTwsBEAcPDAs/DgkBIAIKTw0FEAIMDwUAARAHDwsBAAMeBDACHgQgBQ1PDQQAARAEDU8MAwAIjw4AAg8OBOAEDg0BUAINDwQQBQ4fCBIGDg8KARAFDg8K
EwUNDwsBAAEMDwoEAgYNDwYQBx8OBhIGDQ8HEAEKDwwEAgQLDwwDAAMMDwQAARAGDwsBAAMdAzACDQ4EEAQODwoEAwcNDwwDEAMODwwEAgQKDwwCASUHDw4G
BQYEAAIPDgMAAcAEDg0BUAINDwQQBA0PBzAGDg8FEAsPCgEgBA0PBhAWASAIDwkQBw4PBTAGDw0DAAEZAiADDA8GAAIMDwUAARAGDwsBAAMNDgMAEQACDQ4E
AAEKDwowBA4PCRAIDw0DIAELDQMwAw8NQAIODQLgBA4NAVACDQ8EEAUeAUALDwgABA4PBBABEAkPCnAJDwkQBw8MATABCw8FgAoPCAACDA8GABEABw8LAQAD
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
5OTNlx0AL2FcUlhSMTYxJgEBZrjr7ebg5O/vvrq15+/v77/v7+/oz77v/f3v/f3uysju/f3vv+/v77zg5OjmzZc2AFZWWVk7USoSacnt8+bgyeDk5769vb6/
v7+/v7/v7+ju/f////3v7+3NvO/v77+/f3+96+rk5OTm6OikUGBbWTtbG12p6+3z6uDN4M3gvu/v779/f7+/v77n4e/9/e/977+97u+/v7+/779/veTOzeDk
5Ors6atgYGBbVmEcY7HJseDo6+vkzeHu7+/vv79/f3++4c/o7r/vv7+/f76+v7+/v7/vv7++ycvg5Ort6K2YkmFgYGBbYTtjq+C5srXg5Ovr5ubu7++/v39/
vLrMyeDnvb6+vr6+vry+v7/vv7+/vrzg5uvs5bWdhZSTYWFgYFthUWKl4Lm1ubq44Ojq6uTkvn9/f7++z8zk57y857y+vLy8vLy8vn+/v77n6+zq4rWdmJGW
mpJhYWBgW2E2Y6KxpamxuLi5ueDm5eXnvb9/v77MzO797+u8vLy8vLzk5OS8vLzn6+3sy6qcmIVydZWWdWJgYFtWYR1ioquio6mrsLSzsrXN4efu7u6+vLLD
5vj467a8vLy8vOHk5uTk5uzs2qqYkZKRdnx8l5aRYVtbWUldCmGjtaWpqbC8vLCzs7O1yeTn6+fk4catyMy8ve/v7+++4OTk5Orq5bOahpKUlXZ8f395lJFh
W1xSQVYIW6S5sbOkuu/vvKyzrbOzsrW5zeHo6NrGyOvv/f397+7k5ujo4rOahHKRlJGGfH9/f3mUkV1ZWVAhOwRXorWysqa27+++qLGzs7Ozs7KzueHo6urr
vu/v7+/r5Orq4q2ahG2GkYaGhG18f398cZaQTlBEShMxAlGis7G1qbC+vry0uKuts62ys7OzyeHq7e3nvb2+vObp5bWidXNyhoRthHJtbXR8eWltlnUmLyoo
EzECUaKyq7W5rrS8trS6urCrsq2ys7PMzuLm5ujkvOTo5ciikHNzdW1oZmptbW2EamdmbYaRchwdGxshMQJJorOrsbOqoqi0rLzv7qGpsrGysa3GzODh4eTk
5LmkkHF0dHRtaHB8oWZrbWpqbXWShoSEHBMWGyFWA1aisrOyprrnvLSwvO/956GxsbKrsLS6zc26urqokHJzdHl5dGxwfL58ZWZleXx5dnWEhnMTFh0bIVYD
WaK1rbPr7/3vvrx8v+/usLi4qbru77ywybq5pIZykXV5vr5waXm+fnlmZXx/f3x5dJCRchcWHR02WwdQoquYtO/97+/vv769vby2tLixvO/9v3y4ybOchJGU
cXy+vGlxsL58dGZ5f39/fHaSlJFzHRgdHU5dClmj4Lp8f7+/v++/f768r7i4tKmsvO/vvrS4rZhykZF0eXx0ZGeGoXZ1aXx/f355dpSEhGsvGB0bTl0KV7T4
7758f39/v79/vry0tLSooaGovL68tLGmlnN1kpB2bGZ2sKGQh5RqeX9/eWyGhmpqaVgSHR1SXQZgtO/973x8f39/v39/trGlqLy+vLCstLa4saSWhnWQlZRq
l76/vrx2dXF2fHxpbYRqaoSVXRZERFdhCWGjvO/vfHx8fn5/v3+2qaew7/3vvLy6tLWrpZaEc5CRhXa+v7+/vnl0lXVsaW2GbXJ1m6NeRFtWV2ERW6CwvL58
eXl8eXy+vKunnLbv/e+/t7y6sampmnJth2prvL9/f39+dmx0c4SHh5F1k5WhomJgYFtXXRBcoKiheaGooZeboqOrqqqbfL/vv3+3urixsbGkhmpqany+f39/
vnxweXx5dIeFh5ial5uaYmBgW0lbBVygqKOjoaGhmp2qpqy8vrx8fb+/vby4sLizsaaFZ2l8f39+fn58cHl+f355am2SmJyWlpNhYGBZKFQEW6CpqKWgqOTJ
nJ20vr+/v358vr68vLi0sbGxnWdmfH9/fn58fG55f39/f3xufHx5kZSWk2FYWVYhOwRgoKWlpZm0+POcmLzvv7+/v3x8vLqwqaupoqSHZGW8f358fHZsdHx/
f39/fHl/f355lJaTYFhSUiFJAmGiqaWpoqXr66SavL+/v7+/f3y0sKapoqKbmodnZHZ8eXZsaoN2fn9/fnxufH9/f3yVmZNWSkpEIUkCV5qppKKioKGsqaKw
vr+/f39/fqGlqaSkoqSdh2diXl9oaG1tg3R8f358bm58f39/fpeUkDtEREEbQQMvlamko7y8fKGoqaN8fn9/f79+oaupqaamqaqYaXl8dm5scm2Dcnx8eW5u
fL5/f358oJh1NkpBQSFJAwaSqZy2v79/fKGopaKwvL5/f3ygpqurqbGrppx5vn98cHBpbW2Edm5fbnx/f39+f3x0mHVBUURJIU4DGJqzm3y/v7++oaOjpKas
r7ywoai2tLKysbGrnHy/f3lweXlthYeGbnl+f39/fHx8eXKUkkRYUlIqUgU2obmpoXx/v398oaikoqi2fHx8v7+8qbKrsaaHfL98cHl8fGyFhXZ8f39/f3x8
l3ZybZSSUlFSUkFSHi9xpa2poXx/f3yhqKOovr+/f7+/v3+wtbWxpId2fHlweb18coeFdn5/f39/fHaXdW2EmZBSUlJSSVJcSQ9jkKKpqHx8sKOjoqi+77+/
v7+/v3ywuLCihWZlaGt0dnSFh4eHeX5/fn55dXVykJB1Y1FYUk5WVllZWBIHY5Gkqaijo6Okmry/v7+/v7+/f3y4saSEa2xxbWpmbIWHh4dtdnx8fHaQdXNx
ZDYxXFJSTlZWVllZYGAWDmSToqOjoaGamry/v39/v79/fLa0ooRrcWxodHl8eYaRkZGGdHZ2l4ZsYhxBW1tWVlJOWVZSUlZWWWBYBQ9mk6ChoKCetH+/f39/
f79/fLCjhm2Ga3B8f398dJKQkJKTlpaEZBxKXFlWVlZSRElWVlZOTk5ORFBcJgQIZZOhoaSgfH9/fn5+f398sKiGhG1sfH9/f3lxdXVzkJN0YwgTXFZSUVJS
TklJQVZWVlZWVk5ORCgqKgsBAWSTo6awfHx8fHx8fKG0rIeGhZe+f398cHJyhHVpYgkEMTtJUVFRUlBEREQxVlZWV1ZWTkkxIRsZHDEZAQRllai0sKGgqLa2
uLishoSHdnx8fHBxhIRpYQgFHCghKDFJSVJSUkRERDFRUlZWVlFRMTEoIRwcHBkvEAEIZpmxq6SYorG6uKyGbYeEbHB0dYRqYgkDKCghHCgxMUlJSUlRUUlJ
SVFRUUlJUUo2OzYoKBwhHBkoSigECGWaqaecmKKoqHJrhHJ0dHFmYggCGBwgHCgoMTtBQUFJSUlSSUlJUVFJT0lJSUk7Ozs7SUkxMTY2UVw7EQhlmZ2cmpqa
cmlxcWxmXhEDEhwZHBwoKDExMUlJSURJTk5JSTFRUVFWVlZWVlRUVFRWVklUTztRUVFcXBYWZpqdnZtycXNoXQgEBhMZERwoKCgxOzExREREUERQUEREO0pS
UlZSUlJWVlZWVlRWVFRUVFRWVFRUV1ADJmubpJZpZCgCCRAZGRwcISgxKDA2NjFERERJTkREREQ2UlJSWVlZWVlZW1ZWVlZWVldUVFRUVFRRUVIdA1JrZg4F
CRITERwcMDAmJjExMTY2RERBQU5ORFBJRERYWFhWVlZbW1tbW1ZWVlZXV1RUVFRRUVhSUlJSFgcOEhshHBwZISgoKCEoMTE2SUlJSUlJRERESk5ESVZSUlFS
VlZWVlZWVlZWVlZUVFRUVFFRVlJSUlJRVlJJMTEoKCgqMTExMTExMUFJSVZOTk5BTk5OSUlB8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDwoBIB8PDw8IADHArw
8PDwgAgvAbAh8PDwgAwvBvDw8PBgAw8NCw8L8PBwAZAh8AAIDwoEDw4CUAIJagUQAwkIAVABCAoFMAMIGwoJBEAECQsMCwoG0AENDwYADQ8IAAEQAQADfwcQ
Bx8IUAUfCSAGDA8ODR8NBSADDB8OLwWgAQAFDw4DAAgPDQEgAQAEDg0FBAUECw8HEAYuAUALDg8IEAEODwoEAwULDw0DEAsPCwYEBQsPCwGwCg8LEAQfBEAE
DwwwCw8HEAYeDwkwBQ8ODwgQARgBIAMNDwcQBwkDIAUODwKgAg4PBQABAAwPCkAFDwwwCw8HEAYODQ4PAyAMDwwPCYABDA8IUBIJDwwBoAYPDDAFDw4BMAYP
DDALDwcQBg8KCA8LEAcPCQoPCSABBgkqCw4PCEAHCwwPDgSwDA8MBygKHwUwBg8LMAsPBxAGDgoCDQ8EAQ0OAwgPChABCh8OLQ4PCBABAAIOLw4EoAOfCTAH
DwowCw8HEAYODAAJDwsJDwgACQ8KEAgPDgcDEgMNDwgwAhYHCw8NA5AIDw0JKBcLDw0wCA4JMAsPBxAGDgwAAQ0fDgIACQ8KEA0PCkAMDwdwAgwPBZANDwhQ
AQ4PAyAKDwYwCw8HEAYODBAGHwgQCQ8LAAENDwkwBQ4PBwACCQcwAQwPBYADHwRgCw4JAAMJDg8CMAsOBxAFDgwgCQsBEAgPChAKDw4GEgUNDg8IAAMfCAMC
AwoPDgKACg8NcAUPDgIMHwhADA8IEAYPDVABAAkPCwEAAwwfDQ4PDA0PCBAHDR8NHw4GgAEJCgZwAQkIAgkKB1AHCgUQBAkHcAYLByACCAsMCwkBBgoEIAQJ
CwwLCgTw8PCwAfDw8PCAAfDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDwQCoxMTExQSoqKiohISEoISEhISEmISEhKjExSU5bWzFdW1ZRUlJS
SUlERDFBREQxMTExMTExMTExMTEmQTY2QUFBKioqMSEhIRwoKDAhHBERExMbIShbXiggXQgRW1ZSSVI7MTE7QUQxNjZENjsxSTZERC8qKipERERJREExMTEx
MTEhISEhISEcGRMTEBdPXSEAXbHiomMCFmBJIRMwITExQURJSUlJSUlJNkRERERBQVJSUlBJSUlJSUkxMTExISEZIRkeExxJVgYACpbN5ePiyJUqARdRKBMT
MEFBSUlWVlZJSUlJSUlJSUlEUlBQTk5JSUlJOzY2NjYxMSgoGRtEUQQAKpnN4uPp49XO4rJzBwAGWTAhJkFOTk5OSUlJSUlJSUlERERSSkpRSVFRUVFRUVFR
UVFRSTBPVwcBYZnN5drp9Pv548ji4uCxcQcBMFtPMU5WTk5WVlJSUUlJRDZEL1JQUE5JSVFRUVFUVlZWUVFcXjECYKDh7Onj9Pr7+vHazuLi4uLNq3EWAlZh
W1lbW1tbVlJERElJRERBREREUkRENjZRUVhZVlxhYS8DYJXh7e3p4+n29unVx9Xa2s7Oy+Dg4LFxDgVhYl1bW1tWUkREREREREFERERSREREREpERFtgYUoD
YJng7e3s5c7V2tXVx9v19fDb1drOzcng5uGxcRYmY2NcXFZSRERERC8vKjZEREk2KkRBJjFXYR4CYJXN6u3s7Pb59NXMy9rx+/v39/bx48vN4ODg5ujksXEC
CF1hVlFENjEqKioxNjY2KCgbGxs7VBEAB5Pg7fPs4/L7/v756eLl5en2+/v39unizeDh4eDh5Obm5KxrCQNcYEQxMSYqKkE2NigoHBtEUgkAAmmz6uzl4uPj
8fr69fDj4uLgzeLy9fDayMnJycng5OTJyeDo5s2oZQECWVkxMCYqKkExKBwcUgkABGur2unp2+na49rV2unw8fTy4+Lk5ODp8PDw8OPazeTh4vL29vDIyMnJ
oWMAAioqGSoqQUkxPBEBCGux4uXa2/X39tvVzuXy9vv79/r29Obk7fn7+/b6+fn04Nr2+/v39fDb2/Dp4pthAAIoKi9JSVIwVHO15eXhycjj9fXj1eDq+fv7
+/v79/r06u37+/v7+/r59OPa9vv79/X19fXx49rl5eClYwpKSUlOXQVpyebq6M3N4M3Oy8vl7PT7+/v7+/f18Orm+P77+/v29fDj8Pb7+/f39vXw29XVzeLm
6slpB1JSVFteBXHJtMnq6urm5OTi5eXy+vv7+/f18Onl5ubt9vb29fDp6fb7+/f3+/f128vLzeXq5riVc2QHUlJcXWEJccm4uMnh5uzs7Oro5PL7+/f13fDj
6ubm5ODV29na6ezq9Pv7+/v69vHl5erq5bmgaWmRZANSKlldYQlxzc24uLi44Obq6uro6vL13d3b6enq5uby8trM2uXq6ujl6fT29vLw8vPy5bmicWlphpFk
BSodW11hEWu5tbG1tbCxyc3i6Ojm4tv19fXb5ebo9Pn22s7i4uLo6urm6uLl5uzy6rmidXFpa3KRhGMDKhNbXWIca7WxqbOyq6mxtbnN4ujq9Pv39drm5OX0
9unMytXa4ujq7Orm4ujs7M6jkHWGhm2NjYWGYwIqE1tdYhxptbm1ssvjyqays7K14OLp9PXb4uTk4OHgy9Xw9fb18OXl5ens8NqqkpCUmIaFwtSPhYZiAh0S
VlthEGm5ycmryPDwx6ers7OxuLm5zNrl5OTgzcni9fv7+/np4uPp6dqzmISSlpSRh8LY1I2HkGMCHQ5QVmAGacnJybGx2fHwxqetrbGpsbGxzebo5ubm5Or0
+fbx29rl6c6tlnKQmpaWkJCHxMSNhZGQZANAFkFJWQJpycm5uaW129WqraqkraupqamwuuTo6urq5eLj2tXg4smlknFxkpGRkJKSlIaYh5SRlJBlA1kdQShU
AmW4ubW5q6Wrq6Snw8OkpqWlpaWwtMnk6urq6unj5bmjdGZrdXFth5FydZKSc5CVmZSSkmYIXEQoHDABZLG5srGpo6CgoqTb8MOcqaapqampsbHJ4Ory8uKr
knFpcYRraGuen5hzcWuGmpqbkpKWaAZcRBkRIAFjqbOxqauzyKaiovD12KempaWryszIsrOpyeLIlnJ1knOUhWhrnsPDnGlrnsOfnJiSkZZoBVkqEwkRAWOj
pavj8fX19duq1fXd1aqppcjx9dvFs7W5ppFzk5OSmJ+cZobExMORaZ7Y2MScmJiYlmYFWSYTCxEBY6Wiotv29fX39/DGx9XDqq2rstv19fDGrcyldZWZdZSq
x55php+enHJrxNjUwo2cmJaUZgVSGxILHABl1dWiptnd9d319fDGp6etqamjstv19cqtyKWQk5WQlsXFmGptbWuEa4TU1sKfmJuQcZFmBlIbEAsRAGXb9vHG
p9n19d3d9fDGrbOtra2prdXVxsjIo5KSkpCSmpRqjZ6chYRoa8TWn5h1dXRzlmYFWSoJCQkAadX1+/Wqrcfb9d318Mapq9r28tW1s7LIyMilkJCUkpBpa57W
2NmfbWltnp+HcXF1dZaiaAVZKhAJEQBpxtn18Kqtpq3Z29vZxqWm6fv79NrMzsyysql1dZKSdWue2djW2MNqZmhtcnFzdZKQm6JpBlw2EBEcAWWzxsfHra2t
qavG1dXKq6nj+vf12czOzLKzpZCSkHFtntXY2NjUh2VoamuEhpSRlJidpGkHYFITICgCZbGzyMzMs6ursbLIyLOrqcj29/DV2rW5yK2idXVxaZzZ2NTY2J5m
hJ+fnI2HmJGYmJiaZhZhVioxTgRpsrGryMzIq7CxsbLO48uzstrw8Nvaybm1saJzcYSex9bW2MecaIfU2NjUn42Hh5yYlJZmHWBZRElbCWm1sqmrtcvKqaix
4/b59umpqbPIyMi5taWpomlonNnY1MfDnHGUx9jU1NSejYeNjYeUlGUWYFlOVl0TabW1saux4vHMo7H0+/f39tutq7Krsamlo6WWaWiY1dTDnHJ1kcPW1NTU
n56Nn9TCjZyWZRJgUlZbYBNpuLWxsbDL8eOmqdv39fX19dmnssizpqWkonVraGiYn5hrcZKY1NTUxZ+ckY3W3dSenJZkCVlEW1thHGm5ubGzsamxtbOxstXw
8PX19dWprbKtqaSmlm1taoWHbZB1dZzF1MOdmpGHxNjW1MSclGUFUipWW2EZabi5q7LVsqOpsrGxs8rV29vb1aemq6upo6maZ42fnpiEknOQlqqfnJWUnNTd
2NTUxI2UZAVEIVZbYSBpuLip2vXwramxqavIyMzKxsatraurpamrsZyN1NbCjYaRdZWZmZaUkZ/Z3djUxMSemJZkBUQbUlZhCGWxsaTZ9fXbw6SpqaapprPI
yKumpKmpqa2xmI/Y1I6Fh52adZWVkJjE293Y1J+en5GQlGUFSSFSVl0EZbi4o63Z3fXbp6appKqtqqqtqq2npquxq7OdwtvCg4Wdx6qTk5Oc1dvY1tSfn6KV
dZKaZQVJIUlJVAhiobGlpKTD2dmtqaSk2/bwx8fw9vGtqbKxtZqNn42FkaTFnXWTk53Z2NjYw5ydk3WSmZVjHUQqSTs2OxwOZZmjpKKkp62rqaTb+/f19fX3
9sequbW1om1thIaWlpl1kJWWmJ/E2NSclJKQmZVyY11WUERJSTYvKDACAmWWoqSkqamrqa3b9fX39fXd28XIubKic5CEc5B1c3WRkZSUmJyfnJSSk5NyY09d
W1ZSUVFJNjYhITELAQJklqarqaurqcbb3fX13d318Mq5taJ1koZzhIeNmJSRlJSYlJiYmJBrYjtRXFtbVlJSSkQ2MCEcDhIoBwEBZKKxsamsqcfw29vd3fX1
yrO1opCQhoSN1NjChZGRhJGUmJZrYRkoUVZUVFZSVk5ERDYqKCETEwoKDg4CBGmlsbGjrdnZx9Xb8PDVs7WjlZV1jdbd1o+RhoSGh5RzYgsWL0pRUVRRVlJR
UUFERCoqIRcTEhISEyYmBBdxpbLIyq2txqrFx8aztaKTmZTE2NSejZGGhoRrYxIYKDExKjY2UUlOSVE7MTFBQSomIRsbGxshITBEKgVBcqvLraapqaunsrm1
opWanJ+fnJiYmJJxYR0XL0REKioqNjY2NjY2NjsmJiYmJiodKio2NjEqMURSXEQDW5Gpq6WjqamrsbKik5mYlJGRlJSQZUBKWFJRNkQqKioxKCgoLzExMSEh
JiYqKipERERJSUlJUVJWVlYqBV2SpaWioqWrs6KQk5KSk5FyZDsvXFxYUVFERCoqKiooKiovLypBKioqKioqREREUlJSVFZUVlRRUVFYEAJimamppKSrmpCW
kpJxYigxW1tbWFhSSURERDExMSoxMURELy8qMTExNjY2UVFRVlZRTlZSSVE7OzY2NgkFZJqpqamZlpl1YxwcXFtXVlZYUlJSUUlJSUREKjExQTY2MURERERE
NklRUVFSUlJOT05JUTs2NjY2OzELBWWasqVzZVQZWFFRO1FRUlJOSUlJTlZOSUREREFJQUFBMSoqRDY2O1FKUVJRUVZUVlJRUTs7OztJSVQxBgtpa1cTVFFR
Njs2NkRESUk2RElJSVFJSTYxMTs7NjsxMTFBRERRUURESUlOTlZPTklJSUlJSVFRSVRULyYwUVFSSUlJRDZEMTExMTExSUlJSUlJRERBQTExMTExMUlJRERE
RDZJSUlWUVZWVlZWVlFWVlZXVElRVlFYUlJSUUlJSTs7OztJQUk2OztKUUpEREQ7MTE28PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDwYAYZAkAZBEAH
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
dZJzhNTcjGltjY+ScIbY3tzcjJWWkIRtJmFbKihdAGb3997c3Nzf39/f39zUn6mkm5vE3N7e3ca4qHV1kHWHjYNqjMKPkZOTkdbe3MKQmZl1hoYxYVtOO14D
ZvX3397W1tbe39/f3MKdo6TFxJ7C1NTEs7ShcXNzc5GEao/c3tyMlZN0wtzRg5aWknWWcw9hW1JWXgdp2N7f3tjExMLc3t7cwqKg2fv32I+fqrK1saJtcXNz
kYaP3t/e3tSTlZORjI2YmpaSlqqSB2FbVlleB3DM1Nze3J6fxMLU2MKeoaDw+/ff2J/MuLCso2trc3NpjNze3t7e0ZKVkpaWmJiWlpKdn2sWYFZWW2EOaczZ
1NjYqqakn5+enKChodr339/c2M3JtLGscmtxcYzR3t7e3tzCoZ3Cwp6YmJaYlpiHZhZZSldbYRdls8ytw8OzsaOmpKKwtbB5sN3f3tzYybi6uKhzaWmM3Nzc
3N7cwqKd2N7c1oyUh5SWlIRqBUQoVl1hFmWzyq2qsbi6tKOjyfb39tqhrd3c1sXJuLq4rHVlg9jc3Nzc1p6dntje3NzRjoWMjIeah2YCQSFZW2ELZrPGqqa1
uri0o6Px+9/f392dn9TEpqWxsLGpc2OM3tzc2I+HkY3U3Nzc3MGMwtzWjpiFZgQhGVJgYQppucyzq7jg4Lq0o/Hf39/f39ifn6qppaylrq6QZY3W1o+HbYZy
jNze3NyPjY/c3tzRjYZmAiERUlthBWm5zLOrtrzgybajx97f3t7e3MKfq6uxrKOpqpBlaIeHbW2EhmmD2NzCjIaF1t7c3NyMh2YCGRFSWV4EacnOtaefq7i6
uLSq1Nze3t7cwqqzsbGxrK2tc2eMjIZ0cm1tcW2DjINtaY/e3tzc3I+YaAMoHFJSXQRmyc2qx97dj5+tqamqxNbY3NjErrixtLGzs6qD0d7YbXFqanFxcWlr
a2iM3Nzc3NzBjZhqB0kxRFFbBGW4yaLY39/cwp+nqbS2scrHx62mq7ixsbPIncLe3tZthoyDaXFzcWlnwt7e3NzWwoeRmGomVkEoHigBZLG4qJ/c39/cj5+m
sLa2sLW1xdnHrbWxsrWc0d/cwYTE3J9pc3Fxjdje3tzc0Y+SkJSThEFWRBsRHARho7iwpsLR3NzCp6Wh5/z4zMPd997CtbWzyJyP3NGDc8TYjXCQcXPY397c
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
sZaQa2iZ6PPz8+3t8+3q7e3t7ezs5eXq7M2icWkFBwshEyEFBKDhsam14Ojq6urq4ODq7ers7Oro7Ozq5Lmkoqnq8+3t7ergyeDm7Orq6urt7c2khHKRdQQP
EzEhMQYEmuC1squls83m6urt7e3t7ezJqauyssng5uHm7fPz8+3z4ZZ1lpW15u3z8+KkdZCGkYZ1CBchMRwoCQSTyaurq7GrpbHN6Ort7e3z6qJpkZRykJGU
kpqpzerz7e3suZmUlrXs7eiykoSRlnNykHIJISExKDsRCJbgsaOboqu5tbG54uzz8/PtzZmSlqKlmWlmaGRmse3t7fPtzcno7eKyk5CWmmleZJGWdQ9BMTEx
VigGmeG5talzdaS1ybmyyeXs7fPt4qmkq7mlc3KGa3Oy7O3t6uzt8+aylZKZm5ltHAhjlpR1F05BSUlWKhmj5snJuauQZJm1ubm5tcng6O3z7ebJtbKlknGS
q+bs6urt7ea5mZKampqakGIcYnKalpAxWUkxSVsxIaTmybXJzqlodaWyubm5ucnJzebq7e3q5ujhycni5ujs7ejJmnWWmpaZlpaQZmaQopaUkjFZUTFBWzE7
pejNzc3JtZmZtbm1ubnJzcmxtcnl6uzq6Ors6urs7ei5lnKQlpaWkpKWmZaamqKblJmSSVJEQUFbMTGj4sng4MmzpaSzs6Klycm1ybmxq7K55uzq6Obq7OjJ
lmtykpCGcoaSlpKUlJqZmpqSmZIhQSEmJlcxVKLhyc3JybOlpaKVa5LJ4cm5s7Oysamryejt7erNmWt1lHNramtmZoaUkJSUlpabmpmblQchCxcwTzA7mcm5
taOWlpCUlHJmZprNzbWypZabsrGksuXmpGttlZBpXmNmXQRXa4aGbWuSmpmWm5t1BA4GDhNJIUmazbm1omlmZmhrhmtkZqu5ubmaZGSWsrmpopFrdZSUZhwR
ZmYIBF5rcmpiXmiWmpmWkGgEBgULCzELMKLJqbWpcmRmYl5oaGaWsrKrq6VpXWSauauikJKWkHJmVF5kYjAEYm1oXhEIYpKWlHJrZgIGBQsLIQYcpLJyorKb
ZFdkYmJihLnNs7GrtaZyZJCrubOUlpZ1dXFra2lmaGhycmYRBAFilJmUa3NxAgYFCAgRBAiZo1dmpKWSZF08XhFrucmxq7WyubWipLnNtZSWlJR1cZByamhy
kJJyYgEEBGaUkYaRmpACBgYIBQsCCJq1axFyq7GiaV4wCJDJspKEq7myycnJzeG5mZmZlZKShmtkXmJmlpRkBBFkdZaWlpabkgYKCwYFCwICmeSpPGSxubmx
lmZkmbKka2Jrqc3Jyc3JzbmWmpqSlJBoXRwcCF5zcmhma5CWkpaWmZZ1CRYSCwgRAgSb4smScrW5tbm1q6WpqaV1ZmZysc3Nzc3huZqampmSaF48VDw8ZHJr
aHKSdZSWmpaWmpAQFhsKCAkCApngybKptbnJtbGzq6Wim5BpZmSVzc3NzeHJmpualnJiPGJeD11pa15UZmtzkpSWlJKWkBEbGwsGCwQCmeC5ubOkorK1q5uS
kpCbm3VmaaLN4eHg4s2impuWaGJeXV1jaW1mEQgIXmtyaGZylJqSEB0mCwgJBAGSzbmxsplmpLmplmhlZHGUmXWayeDg4eHizaKamZRmXmJkZnKRZhwIBAFi
cmteXm2ZlJAJFyELCAkCAXO1q6u1omaaubOiaGVlY2WZq8nN4OC5yerhopqWkXJykJWZlnJeCAgEHGmGa15ebZqWkAkXIQsICAIBc6uiorGrkZKpqaSQZGJk
YmurzcnN4KKU4M2WlJBzmZuimZuZa1QRCFRtkmtkXTxibZl1CBcTCwUIAgGZyammpaKkpqmpq6V1YmI8YpLJzeDispKrsXWQkpKampubm5mQZF5mc5aSaGJi
XhFkmZIGDg4LBgsEAprNsbKGYpq5sau1tauWZmNombnJyeDhubGrlHNzcpCZmZqVlpqQdZaakmlkXldePGibkQQOCwsGCwUCmeC5spBXa6u5ubmyubWxqbK1
ubnJyc7JtbWaaGVecqKakpqamZaalpRrZGJiYmaQm6KQCAsGDgsTBQSTubGyomlja6azubm1srWytbWrpKm5tbW5q3NiXTB1mm1olJqZmZmQaWJiPF5rmaKb
lnUICwYTCxMKC5m5oqmrpHJiZpq5ubKppqWkqaSSmquytbmpaTxeZpZyXmJympmQa2ZkXl5eZpqlmZGUkgsHBhMTEzEPaamrsamkonNrpMm5poSQm5uSdWlx
pLWxsrGQZmuZlmZkZnOSknNpYmJeO2SZopaSlJp1BQ4GExMgMEkTXXKjsauppavNzcmpa2uGbWtyaGmas7W1qZmZmpaZkpGRlHWUlnJkYldkkqKWlpmSZjsL
BwcTEyAwJiYgGV1xpbWxsrnN4blzZmZmZWZmYmalubWplpaZkpKUlnNzkpKSlnVmZpaZlJaQZFQJCAYHBxMTEyEhQUkhExFecaW5ubnJzbWQaGhkZGJiYpm5
tauWdZKSlnVmV2SRlZSamZKSmZuSZl0JCAgRCQcHExMTExMTEyE2IQsLW3KrybnJyatmZGZkXV4IZrG5pXVxcXJzYwEBXXKWlpJ1lpuZa2IcCRARCQkLCwsT
ExMTCwsLCwshFxMFBl6QsuHiyXJmm6SWcmJimrmmhG11a2UIAQFkkHVykJWTa2MwGRkmGxMQCwsLCwsLCwsLCQYJCwsTExkLBxdjlbnozau5ybm1q6Kks6Ry
a3VrZAgIZHKQhHVyZmEgCyAmIRsbGRMTExMTCwsLCwgLCwsLEg4TCyEqFwcmY5rN5smytcm5ubW1pZSQkZBrZGZ1lpaQZVcICxMhISEhIRsXFxwcGRcGBgYG
BggLCwsLCwsLDxcmQUETMGSiycmxqauzs7WrlpaWdXVykpmVaV4HCxMhFyEhISEXFxMTExMZIQYJCQgICQkJBwkLCwsPDxcmSVZBCChmormzpaSpubKVkJKQ
lJaUaWILCBAhHCEZGRwhHCETExMSExMXCwsKBgYGBgYGBgsLCwsLDxMhITE7EwQoaaS5squzqZB1lJmWaWIcCQsZERMTExMTExMTExMTExMTExMLCwsLBwoL
CwsLCwkGCwsLEBMTExkoHAUCV3GlucmpkZmZcmQcERcqMRMLCwsOEAsLCwsLEBMTGxMTCwsLCwsLCwsLCwsLCwsIBgkLCwsPExISGyEEBGFyq7macWZUCBEo
MSYTEwsLCw8LCwsLCwsTExMTExEQIBMTEhMQEhMTEwsLCwsJCQsLCwsQEhIWKkkmBQRjcmUwExAxISEcExMTEBAQEAsLCgsLCwsLCw4LDg4TExMLEBIOEhAQ
EAsLCwsLCwsLCwsLEBMXG0EqFwUFBwcmITEbISEXExILCgsSCxAKCgsLCwsLDg4ODhMTEw8TExEODg4TExMSExMSEBAQCwsTExMXFxsmKhIXFxcXFyEXFyAT
Eg4ODg4LCgoKCwsLCwsLDg4O8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8CACFwJgAQYHAvDw8KACDg8JYAcPDgHw8PCwBQ4NAVAMDgbw8PDQDA8GQAUO
DQPw8PDQBg8MATAKDwkQAjMSAwEwAxUEAWACAzITASAS8GAMDwYgAx4EAAIMHh8eDwYQAws/DAUgAQAEDQ4NLg0OBBAGDgwB8FAGDwwBEAcPCxABDA4LCSoM
BAADDg8LGAwfBTAEDQsIKQsNBBAFDgsB8FABDA8HAAEMDwUQAQsOBGALDwkgAQkPDQIgBA0JMAgOBBAFDQzwcAYPDAEFDwsBEAELDgNQBA4MAhABAAIMDwYg
BQ0JMAgOBBAFDQwCMfAgAQ0OBwsPBTALDQNQBg4JUAkPCSAFDQgwCA4EEAUdHB0MB/AgCA8NDgwBMAsOA1AGDghQCA4JIAUNCDAIDgUQBR0cHR8H8BACDQ4P
BkALDgNQBw4HUAgOCSAGDggwCQ4FEAUODAEAEQceAvAQBw8MAUALDgNQBg4IUAkPByAHDgcwCQ4FEAUOCzABDA8E8BAIDwdQCw4DUAQOCwEwAQsOBSAIDwYw
CQ4FEAUOCwEAAQABDA8E8AEEDg0CUAsOA2ALDQgBIAcODAEAAgQMDgMwCQ4FEAUOCwEgBR4D4AkLDQ8HYAsPA2ADDQ4KFwodBAADDA0PCEAJDwUQBR0qCw4P
CPANDg0JcAsPA3ADCg0eDQsEEAMNDggBQAkOBRAFDR4vDgfwABMCgAECoAITAkADAmABAiABUgHw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw
8PDwcDEoKCYoMSEmJjAhJhsdISghISEhExMZGRALCRkZBAQFByZOJiEhKiYdHRcmISEmJiZBQURESUkxMTEqISEmMTExMTExMSoqKioqMTExIRsTExAJCBER
CAEwcmsCAQUxIRcSFxcXFyEhMTExMUFETlJJSUlBREQhISEoMSooKDYoKCgoNjE2MTEvJhsSEBAQBAEBY6LPzJlkAgECHRcPDxMgISYmMTExSUlJSUlJQTFJ
MSEhISEoKDY2NjYxMTE2SUlYUlJKKi82CQECZJvP7OXa4s+jZQUCAx4bExchJjExMTFJSVZWSUlJMUQxFxMTGyEoMTY2NkFBO0lJUllZWVxcWAoGZpvO7Ozs
7OG6z+HOomQCAgYvKioxRElJNklJSUlJSUQxQSoXExMhISEoMTExRERRUVJZWWBhYEoYZJvO6OHOuuj47s+vus/izptkBgISUlFJTklEREREREExMTExRBgZ
EyEhISYxKipEUVFWXGBhYVhQZJjL6cuxrK/o+fO6qK/PzLnh5c6kZQMWUFxQUFJEREQqKipBQTExExkTEyEhMDExNjZRUVxcXB8fY5PM8OnOz+i77v3ul3a7
u7vP6OLh5ezimWIeQFhcSkpELyoxMUExMTEZGRMhISYxMTY2NlZYLwcYZZXI6fDa5e7v776+vn5+vr5+frvP6OXl4ursy5NiDkBQWDFBMTFBRElBQRMhISEx
MURERFhbNgUFZaLi8vDjy+Lu776+fn5+fn5+fn5+d6/o6Ojo5eLl6LVzTg4dKkkmMUFBQUFBISExMVBSWVlcNgMBZKTj8vDj4uXl4b7vvr6+vn5+fn5+fn53
r8/O4OLlzbi65OGqayYHFk5OVk5OTk4xMUREUlldURAEXZna6c/Pz8/i6Ojovr5+fn5+fn5+fn53d3evuM3i4Muvu7u7u8/aqmlBDjFbW1ZWSTFERFFWSQsI
Xpbi8s+7vr5+u7vo4eG7u3d3d3d3d3d3d29vd6/h4OLLubvuvu6+u6/i4rFrVxFUW1hSQURJTklXaaXk8+3Pu+/v779+u8/o6Ojo7u6+d3d3d6+vd3ev7Ozp
6si67v3v7++7d6/g6uWraV1WXFIxMUQ2CJXt8+3m5Lu+7+/vvn67z+ji4Orz+O7Pr7u7z7q7z+jl6enay7Wvvr6+d3d3qM3g4e3trEFWViYhNhEIoujh5ero
u7t3d3d3d7vP4eLi4uLiz8/Pz8zMus/Pz8zhy8vLyayvd3d3d6Gs5Orq5cmjW05WIRwoCQiZ4LnJ4ujou693d6+vusnJzeHo7OzPz7q6urqvr6/Mzs7JzeDh
4M+7u6+vr+Ho5a2RcpJbJk4TERwGBJrlybGrs8/oz8/Pz+Hh4M3g4ujhz7vuvr67u767u7ro4eDg4eHg4c+6r8/h4quRa3OWll0XQQ8LEwgBleLOuamborPO
z8/h5ubm6Obhz+j4/e++vn6+7+++u+Hh5uHNzc3Jyc/PzKeFa4R1hpCSVw8mEgsOBgJytbO5uambmqnMz+Hg5Obo5s7s/f/9fn5+7+/v73676Ojh4c3JzeHh
z6qRamuEdXOGdXVPCxMQCxMFAoSrpKmzsaWboqW5zeHg4ubm4O39/L53d37v7353d7vh4c3g4eLl5cuchYWEhmxubHGQciAJEBMREQQBlcmprK6prKysrLOy
y+Dh5ejl4c+vd3d+fn53b3e7u7rg5Ojo6MunmJGRkWxubnZubIaEMAULExERBAGa4rWrq6moqKiorLm1tcnN4uXl5Lqvd3d3d3d3u7u64ejq5cmmmZiUmJGG
bm9+fm5uhoQwBgsbERwFApnhtbO5taihr6+oqLO1tcjJy+Dl6Oi7u7u7u7u7u+jo4rOimJSWmZSUhmxufn53bm6GhiYGCyohMSAElc2zs7Wsdna+77uXpaut
q6ursrXN4eHou7u76Ojo4rOblJaWmpaWkJCRbHa7d29uboaRQBASKjZSUQiVzbmysc+7u+/vvneopq2tq6urqa2tzujo6Ojo4rObhHWSkpKWdXWRkYaEbm5u
bm6GmJROGShEUVtWEJLNuaSu+P3uvn5+fq+sqquyq6mppqmus+Ls5ciahGtyhGtocXR0dISGcoRtbG5ubYadkVkoRFZWW1cZmeHJp6zu775+fnd3u6+uq62s
z+ivoa6uyMynhGdra2tmbq92X3Z2bYSEhG2EbYaGmJmEWx1EUlZbTgqZ4smrr7t+fn5+d293r66ppK/u7r6vqK6zppFqa2hrZGi77ndub3duZm1rcnKEhIaR
cmtXHVJPT1tWCpDLyK6vfnd+vn53b3evr66dr77u7ruhrrOmloRtaGZjr76+b293d25ohJGUhnKGhGtrhFchREExUSgCkcuto69+d3d+fndvb3evrp2Xu77u
u6+urKSihGpqZmx3d3dvb3dvX2iampSRcm1ra5aWJioqKhkoCQGl88+sr35+d3d+d29vb5evr6F3u7u7r6+srKSUa2hudm9vb29vb25fbqKimoZrbW2Sm5dQ
GygSCREIAKLz7Luvd3d3d3dvb29vdq7Jr6Gvr6+vqKyspJFndru7d29vb29uX19fdpuYbW2EdZmbklYbHggICQQAlujPz693d3d3d29vd292rOjPqKGvoayo
rK6lhmqvvn5+d29vb25ubm5ulZFthpKUlpmRXRYeBgQIBAFzyLOzrqFvb29vb293d3ab5eq6oayxs7Ozq6aEbLu+d293b29vbm5ubmx0aG52lJSUkZFhFyYH
BQgDAXGzpq65r3Zvb293b3d2dqjo6rmztcnIyMiypoSGr3dvb293b29vb25udG53u5d0lJSYlGImKgkGBgUBabGim62zqHZ2b29vd5ubps7OsrW5ucizs7Om
a2x3b29vb3dvb29udnZubr6+b26XlJiHYkFEEwkKBgJrq6SioqeurJd2b5evurqrra2zs7m5tbOzs6RxbHZvb3dvb29vb252dm5+vndvd6+XlJRhQVATEwsG
Amuro5uioqysqK+vr7rMuaaipq2rq6uys7Oyomtxbm9vb29vbm9udnZubn53b293r26HhFtQUBsgHBEEa7Glm5eXl52sr7u7z66ppqmpq6uxq7GxrauacXV2
bm5ubl9udm52dm5vd29vb3dubpSGW0BEISEoKAVysqiv7ruXl6ior7uzqauknZSWm6mmqaSpq5Zzqa52bm5udnaXdnZfb353b29vbm6GlG1AHSohISgoC3Oz
rLvv776XoaioqKuyqZqu7OihdqOkoqmtopqzs5tsbJehl4Z1cV93fndvb29ubpeUbUAbGyohKB4LdbWsu77uvq+hrquryK2su77u/b5ul6i5yciipLKrm3WU
m5eGcpBsd353b29ubm52lIaEFhYWJiEvKhdzs6yhd6+7r6+urrPGru7vfn7vvm9vr+jiuaKms6malJaGcmuQkHR3fm9vb25uboZyhIZBGBsxMUQqHZLIrpuX
l3d3r6Gjsqev7v2+d35+b3ev4c21mpukm5SGhm1rc5J1dW5vb29ubm5ucmuUmFsYHioxUFhAZqS1s6ybl6Gom6Kqw6i+7+93d3d3d3e6yLOZlJSQknJtbYSE
dZCRbG5vb25uaHSGmJhtRBYqMTFEUlhSYWuiyLmkm5uboqLGrHe+fnd3d3dvd6GzqZBydXFsX19rcm1zdZCEbHZvbmyGlIZrY04mKh02MUFJUkQdHWFrorKu
opqapMi1r3d3d3dvd3dvl6yikmxyaF9vd19sbXV1kJCEdnZ2hoZoXSoHFh0dHTExMUFERFlYQB1gaZurq6Wlq7Wvd3d3b293b3Z2m6J1aWhfd353X2xyhnWQ
kYR1l4ZoXR0KFhcXHSYqMTE2REFERDZYUBYOW2mbsbKrqa+vd3d3d29vbnahpXNoX3d+fndubnKQkJCUlnNpYioHF0EmGx0mJiooKigvKioqKiEoRCEHCzto
orWyrKh3d3dvb250l6yikGhud353b25ua4aUlpVrYkEHFh4mIRcbJiYmJiEhISEhISYbGxsTEhcTBARXa6a1q6Svd29udqOps6WSbG5vb29vbmxrhpZyYkQQ
GB4bExMTFxcmJiYqISETExshIRsTEg4OCwsgEwQFYZCpta6ol5uouq6zq5Rtbm5ubm5ubWtpY1QGEh4eExMTExcXISYmKkEZGRISGxsTExMTEREOEwkQKBYD
DmWVqbWxrqyurLOzmYZ2bm5ubm5qYlQGEkQqISEbExMcISEhKjExKhcXEhYSFxMTExMRERMTExIQHkoeB0Fkkqu5qJqis7KWkZKGdG5sZFcPCx4eISEhFxch
ISEhITAxMTExIRsZFhIXEhMTISEhISEXIBkhITZKGQQPZJaspJqrqZSRlJR0ZFELCygZGRkZFxMXExwhISgqKCohISEhISATExMSExMXHCEhHBwTGSEbHSgv
NhkCGWiapbGrlpGGZmEYChMZExkZFxcXFxcTICEhKCooKCEhITEhIBcTExsbGxcZGRscHBshISEdGxsZKEELBGFxoquZaGIWChkdGSATIBcXFxkbGRMTExMT
GxsbGxsXMTEdGx0dGxsbGxMTExsbISEoIRkbGxsdJklJBwdja2ZJBhYvHhwcISEXFxcZGRkZExkTExwbGx0XFxtEMR0qKiohGxsXICATFxsbHSgbHCEhISpB
REFSKgoFDhsxIRwcHBwwISEhIRwgFxcTExcXEyEhGyYmF0QxMSgoKiobGxcgIBMXIRsdKh4hISghKkE2KipBTkE2MSYhHCAXIDAwMCYmJiYXFyEXFxcXJiYo
JiEX8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDwgBKAEfDw8PDw0AMfAmAKDw4B8PDw8PDAAx8CMAEABS8B8PDw8PDAAx8CQAEOHw4B8PDw8PDAAx8CQAoP
Dg8OAUAR8PBwEeAR8KADDw4BMAYPDggPDgEgBAoeDQoDEAgOClAHDgkABA0MAmAIDAkQAgwNAgUODw4MBhABCg4HUAgPCgEABg0cPQ8G4AMPDgEgAg0PBgMP
DgEQBw4PDg0fDgMABg4PAkANDwYABg4PClAFDg8LAQADDQ8MHg0OHwcQCA8OAhABAAEMDwcQB18ODwfgAw8OASAKDwsABQ8OAQACDg8KAgACDA8KEA0PCDAE
Dg0BAAYOHwRACx8KAQACDR8IAQACCh8EAAIMDwUQAQAFDgwBEAYPCiIEDA8H4AMPDgEQBg8NAgAGHgEQBQQwBg8OAQAJDw4BIAoPCRAGDh8MMAUeDwoBAAMN
DwgQAQABDA8IAQAJDwkwCg8HIAcPCDALDwbgAw8OAgADDg8GEAUeAVABAAoPCxAEDg8FEAIODwQQBS4PBSAMDwwPCwEAAw0PBBARAAkPCwEABA0OAhADDA8D
IAcPCCABCw8G4AMfAgALDwsgBQ4NATABCgwNDwowDA8KEAcPDAEQBQ8LCA4NAQAGDwoIDgsBAAMNDwQgAQAHDwwBEAoPBxAHDwsBIAgPCCABCw8G4AMfAgUP
DgMgBQ4NATADDi8MAiAHHgIADA8GAAEABQ4MAgwPBgAMDwMHDwsBAAMNDwRABw8MARAGDgwBAAoPBjAIDwcgAQsPBuADHwUMDwcwBQ4NAUASAwoPCyABDQ8E
Ax4CAAEABg4NAAYPDAgOCwAIDwsBAAMNDwRACA8LIAEMDwMBDA4CMAoPBiABCw8H4AMfDQ8MQAUODQFwAh4BIAkPCQgPChABAAYODQEADC8EAAgPCwEAAw0P
BRABEAoPCDAJDwgHDwkwAgwPBAABAAIMDwfgAy8OAkAFDw0BAAMKBzADHgEgAx4NDwUwBg4NAgAEDg8JEAgPCwEAAw0PCwEgBA0PBTAFLg8EMAYPCkALDwXg
Ay8GUAUODQEAAw8OCAMCBQwPC0ALHw0BMAUODAEQCg4CEAcPCwEAAw0fDQcEBgwPCwFACx8MARACCg4PCwgXBgcNDwsFAcAEHwxgBh8BEAYODy4PDgNABg4P
CEAHDw4BEBEAAQAJDwwBAAMNDwkNDx4PDQJQBg4PByAGvw0DwAIYA2ADCAcwAggLDAsHAlAEDg8DQAQHBQFgBQkHAQADDQ8EAQgLDAgBYAQNDgMAAQAGHgoI
GSgHCw8NAvDwkAEABg8L8FACDQ8DoAEABg8KAQABAAUOCwFgBA4NAvDwoAEMDwbwUAINDwOwAQsPBRABAAUPDAFAAQAEHgLw8IAHCgwPDAHwUAIMDwOQBQkM
DwoBMAIHBgFAAQACGAHw8IAMHw0E8GADDg8DkAkfCwLw8PDAAwUDAfCAAwQBkAIEA/Dw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDwYComJiEh
ISEqKioqLyoqKjExNjY7MTEqLy8vSllJIChRNi9ETk5SVlRJVE9PSUlJSURESUlEREQqKioxKioqKjExMTExREREL0QxNipBREQxKioqRFJAA0BhCwg8UTEv
RFFWVk5WTlZOVlJSUk5JSURERC8vLyovLy8xMTExSTExMTZBNjEoKC8qLyo2SVdUEEBwqLihZQQIVFQeNlRWVlZOUk5WVFZRSUlJMTE2Ly8vKjExRERERDFB
QTExQUEvNjYvLy8qRFtWCQNlobrJzs26m2MECkpRMUlOVlZWTlZWVlZPSUlERDZEQTE2MTExO0Q2Ki8qLy8qKkRESkovSlZcChhwobrP2sfFxcjMupdhAQpX
V0RSVlZOUk5SSUlRSUlJSUExMS8xMTE2NjY2RDYvL0pJUUlRSlhbGQNptOHh2tjY19fX1sTH2s+bYgEwXVlOTk5OTklERERJSUlJQUFBLzYvKjY2NkpKNkpK
WFhWUl1hNgRjoeTo2tnY3d3X19fX1tvZz826mlwAHVtJQUFEKioxMTFBSUlBQUQ2MTEvKDY2NkpKWFhZWFxhXghelbrk4tnV2d33993X19fX2Me4tLrgyZth
BFRdSSEhL0RBQUFBQUFBQTYxKCgoKjZEUlZZWGFiYQhWk7rgz87Z2NvH2dvw3dfd3djZzLq6zrrN5M2SBQAJVDsdREROTk5OTklBQSohJiovSlFWW2BiYAQI
k7rkzszZ3d3d1sStscjFx9vb2cy5zLrJurq64c+zlBgAGV5WRE5SUlJSTk5BIRsbKjZRVFthYQYQkMno4crZ3d3d3dfW1tTDyszMzMzMz8/PzMzMzMzVx8fM
xpQFABhgXFJYVlJSTkQZGyEoNllhWwkJcszj2sPW3d7e3tfX09fT19bVx63GysbMzMfV2dXW3d3d1tTEx7OUXQIcYV1WVlJORBgZGShYOwECccnw8Njd3d7e
3t7e19fX19fX18StxvH39dvZ2djd3d3d3t7d193W2ePMmF4CEVZJSU5EGRMZKAQEc7nl6dvd3d7e3t7e3t7e19fX19fWw6ba9/v38MfZ2NbX3d7X19fX3djH
y+LlzJZeCCZEQUEhEygGZLjl5c7K1d3d3dfX19ze3tfX19fT1tTMus/x8dvHs66fwdPX3tfT09PW2Mzh4szO4rloA0FBMSEcNgGa7OXLyMza2dnW1tbR19/e
09HR0cHCqszPzszMrq+spMLX19fX19PX1tbFuc7Pz8/IqGgHHSomIRlBAprGxuLi4s7O2uPb2db1993R0cLCn5/Kz8/Pz7q6uq7Y3d7X19fX19fWxbnP4ejP
rHJpYxcoKBsoG0ECmMOexczi4uHJzs7j8fb11tHCwcTZ2c/Ozs+6urmzxtjd19fX19fX1sfMz8/PrpZqaoZlFiooGzYxUgKN1MGPnqqtyMnOusnh5drV2/Db
2dvb2s/Pz7q5ubqzxcTW1tbW1tTV1c+5pJiFaoKDh2UdKkEmVFFXA43U0dHCwo2dqbnN4cm64O35+vTZx9rj6drOurq6urOursfHx8fV2cytm4eFg4OBiYqD
ZEAqQSZWVF0EjcTB0dbWwp+Yornh4eHg6PPwxsbGzNrZ1cfFrq6us8zMzMzO4tqtm4eFg4OCiMDAi2plQC9EKllXXgSYx56OwtbW1J+dnaqzzuHo6MetzuXl
1dXd3d3d29nMubm5zuG5m4Vtg4ODP4jA0MCKa2UvRFJEW1deCJzMqpyPwtbUxJ+dnJ2freLp29ra4s/V293e3t3d28azuc/OqIZnZ4NqZGSAwNDAiYOEZS9Q
WERXV14IncjGqoePwsSenZ+djZycn63a29rIyNrw3d3X19bUx8/Ps5doaGpnZ2RkZILAwIGDg4RlUFhYTlZUXgidyLOtnZyfn52brKybnZ2dnKrGzuHo2tvY
1tbW1tnVuqiGaGxsamdmZmZmgYmBg4ODhWhQUllOVlReCJytyKudnaSkm5uhsa6bm52dnZytzujo6dnV2NjZx6R2bGxsbWpth21oZmaBgYKDg4OMZ0BOWERU
O1QImJ3IuZuaysysnZvP2p2SpKmfn6qps87a2vDbx5+GbmxsbW1qhoeNjW1laY2MjINqg4xnFipQRDEcOwiYm6TMx9Td3dvZ2fDbqpOho5/U1J+qpKrK28eY
bG50bYODhm2HnY2NbWyXnZ2dnGqCjGQHKB0dGRkcBJiklcbd3dfd3d3d29jZs6Gbn9TW1sKenKrGm3R0dnSfwoxthY2Pj4dsdqysnZ1tZoOLZAMWGRsJCRwC
nK2bn9bX19fX19bW2N3wzKGd1NfX0dHBnp2VdHZ0bJ/EjIOMwcGOh3R2oayXbGhogos/AxYZGwkJHAGcxcWfwdHX19fX1tHR2NvGl5fU19PX0dHCnXZ0dHR0
jYyMjtHR0YuDdHR2dmxobGqCiz8DFhkbCRAZAp7W3djBwdHX19fT0dHW1Kqhl5/W19fR0cKdkHF0dG2Di8HR09PRwIN0dHRsbG5saoqOgQMSEBgQEB4Dwdfd
3dbBwdHX19PX0dHCpLC4qJ3BwsHBn52QcHR0h4/R0dPT0dDAg3R2dHR0bG2Di4+BBxYSEhEeLxiP0dfX1sLCwtHR0dbRwp6dz+jPs5uYnJ+fnZBxcXKP0dHR
0dHRwIuDbXR0hm2FjIyOj2cWHRcXKDZKH4/R0dTUxcTEwtTR0cKfnJvP6M/PrpudqqeddXFshcHR0dDRwImJiYNqbYeHh42MjI2FZEBBQSo2O1sfnsPDw8TG
s62fxMSfnp2dm67Pz8+vrKyqn51zaWyFwdDQ0cCJiYmKj42NjIyMjY2NhXJlUEpYRFFWXh+dxq2ts7m6zKmurp+dnZuXoc/azK6uqaSqnW1paYzA0MDAiYOC
go/Cj42MjouMjY2HdWVYWFxSVlteUKTIs62puejozK6srK6upJuXobrMrqyqp6qdbWlqi8DAwImCZ2ePwsKHbYPAwMCOjIeHaFxcW1lWW2Fcp8azs6mz7OzM
rKGss9nb2Z+Xl6iiqKaqp5xqaoOLwIuJgmpmbZ+fh2xogtHT09GOjIdoXFxgWVZdYVinxq2zs67MzKysrKyo2fX12J+WlpidpJ2kmGtqg4qJgmdnaGxsbW1s
bGiK0dPQ0MCOjWhcXGBbVlthL6TGra2urqKoqKyoqKGu2d3Yn5yenJycnaeabWeCioJnampmbGhoaGxoZ47R0MCLi4uMaGBcYFlYXGEdm7OqpsTEnZuirKGo
oaGdn5+en5+Pno+eqp1qio6Og2qNmG1sbGxoaIOOwMDAi4qMg4NmXFxbWVJZYRaZqqef1tbCn52hqKGXm5ubnZ+ewcLBjsHEnILC1o+MnZ+fh2lsbGiDwdHA
wImMjINnamZRWFlSUlhdBp2nnMLX19fWwpuhoZeXm52dnp7BwtHBwsedjdbWi4Ofn42FbGxsg8HR0MCLiYODamhtZig2UkRSUl0FncOcwdHR09HBnJehxtjU
1tbW1NTBwcLUx52Hj4yDhY2NjGptbGyP0dDAwImBZ2hmaIZkCShERElJUhJrp5+NjsHR0cGcoaHZ3dfX193d3dHBwtTGm21qbW2Gh4eHhoZ0bo/BwMDAiWdk
ZGxtbGEFHkFBSUREUAdihZycjY6Oj52hoa7Y19fT09fX19HBw6qXdG1tbW1rbYeGdHR0ho7AwIuCZmhoaWQvBiAoKERBQTEoRAQBXnKcnp6eqKihocPW19PR
0dfX0cGfqpt2hm1tbW1qg21xdmxsh4yKioNraWQ8CRYmFygoQUEqKh4YLx4CAWGGnaSjoaihpNTX09HR0dfX0Z+urHZtbWhng4uOjG1sdHRsbYaGbWRcHCg2
MSYoMSZBKiodIRkYEh4WAgJkkKiwsKiowtHT09HR0dHWxK6ol4Ztg4vRwMDAg2xsbYaGhmhcHkpENioxKioxKioqKiobGRkSEhJBFwMHZZe0tKyf0dHR0dHA
0dSfrKF2bWeO0dDAwMCCa2yGhmhiGBk2QTExKioqMTEqMSoqHR0bGxsbGx0mTkEOJnGhtK3C0dHAwcGfrqyvm4Ztg8HRiIjAiYJtbWheERAhKioxKioqQURE
REQ2JiYqHR4bHR0dHSoqTltXC1B0nZ/Cwp+frq6oqKybbW2DjouIi4mCg2hhEAcbHRkbHiomJiYxMUlJQUEmJiEhKioqKioqQURSWVtdVh1baJiutKyoqKyo
rJttg4ODgoKKg2diQBYvLx0dHiooKCgoMDExMTExQSEhITEqMS8vLy9ETlJZVlZbYWFQVGyhqKGhqKGom4Nqg2pqg2diHRZAOy8vHSoqLyooMSgmJiEqKioq
KjExMSoxRERERElSUlZSVlZZW15dHFxxl6Ghl6ibg4JqbWdiGQkoSTY7NkQvLy8vNjYxKioqISoqMUQqQSomKiovRERQUklPT1FRUVZbW1thVyFbcZehnYeC
g2pkOwYKHCg2NjZEREFBKi9BQUEvKioqKioxRCoqKiYqKi9ERFBSUk5PVlFWVlZXV1dbW08PYXSsnYNnXggGFhMhMDE2REk2NkEvLyoqKioxJiYmKio2MTEx
MTExQURERElRSVFJSVRUVFRUT09PO1QPBWZqXgQIGRgZGyEhJjExMTExQURERDExKjExQUFBQUQxMTExMTEqLy9EREQ2UVFRVFZWVEkxMTAcHDAxBwcTOygo
IRsbJiEwKCgxMTFJSUQ2NjEqMTExQUFERDExQUlERDY2MTFENjZRUUlOTklJMTEhIRwcISg2STsxKDEqKioxMTEoISYxMTExMUFJRERERERJSUlO8PDw8PDw
8PDw8PDw8PDw8PDw8PDQAgcIBJAFCAXw8OABAAQfC4AEDg8LAQAB8PCwAQAEDg8OBXAKHwsBAAEAYYAREAHwUAEABB4PC2AEHg8LAQAh8PCQAQAELg8GUAoP
DQ8LAQARAAEEBwgHA1ABFRQVFgIQARUB0AEABA8NCQ8MATAFDwwJDwsBAAEABAs/DgZABg8OTw4EEAIeA9ABAAQPDQQMDwYgAQsPBgUPCwEQAw0PDggHCx8F
MAcPCwgJCAkeBBACHgMAAQABkAEABA8OAgYPDAEQBg8MAgUPCwEAAQkPDAIQAQgPCwEgBw8IIAENDgQQAx4C0AEABA8OAgEODwcAAgwPBwAGDwwCAAMODwRA
DA4EIAgPCCACDQ8FEAMeBgMEEwGAAQADDw4DAAcPDAEGDwwDAAcPCwEABQ8OCBUEAwUMDgcgCA8HIAINDwUQAw4PDi8OCwNwAQADDw4DAAEMDwcLDwYQBg8L
AQAFDo8JIAkPBiACDQ8EEAMODwsaCw4PDAFgAQADDw4CEAUPDg8LIAUPCwEABQ8OCTgHCAkFIAoOBCACDQ8EEAMeBCADDQ8HYAEAAw8OAiAKHwQgBQ8LAQAE
Dw0CkAIMDgMAAQACDQ8FEAIeBDAKDwlgAQADDw4CIAMNCDAFDwsBAAINDwYwAQQDIAQOCzABDQ8EEAIeAzALDwlgAQADDw4CMAFABQ8LARAIDwwEIAYPDQIA
BAoNCDACDQ4GAQACDg0DAAIBBA4PBWABAAQfApAFDwwBEAELDw4LCgsfCQEEDg8ODRssHw0JAAIfPR8JkAMNCwKQBA0JASACCA0vDgcQCA8dHj0cDwwAAgxO
DQigARKwAWACBAUEAiAHDwgBAlEEDgkQQhHw8HARAAcPB3ACDwvwUAHwQEEgBg8IcAMNCRAx8PDQAgQBgAIB8PDw8PDw8GAB8PDw8PDw8PDw8PDw8PDw8PDw
QDExMTExNjYxISEhISEhISghIRwcHCEhHBwwMVRdMQhPXVdRSU9PT09PT1RUSTtJSTFBQUExMTExMTExMTExKCgoNjExMSEoIRwcHBwcHBETFxMgHDFXOwRk
hmQLXFw7KDE7SU9PVFRUUklJNjE2STExMSYhISYxMTExMSgoMTExMSgoKCgcHBkTExMTEyZUKAEwbbXirWkeA0pUMCgxO09UVE5OTklJSUlJSUkxMTExMTEx
QTY2MTY2REk2NjY2KCEeISEhExw7IAIHcbnl5+fn5KtlAgVWUSgwO1FRSVFSVlZWVlZJSUk2QUFEMTFEOzExMUlRUVFRUVE2NjYxKChYUAIDabTk6uvnvb29
5+CiYwIGVFQoNlFSVlZWUVFSUklJSUExNkQqMUQ7MTFJSVFYVlZWVlZWVFFcYEADcLDg5ubkvL19fb29veTNoGAACltUUVJZWVZWUVJSSUlJNjFELyoxQTs7
O0lRUlJWW1tbXFthYVADY5rL4uDg4ObnvX19fX19t+bkuJVhAy9hW1xcW1ZWVlZJSUkxMUQvKjE2NkRKSlJSVltbXWFiYlAdY5rN6urm6vLw8PHtvb19e329
vOTr5smZYQpcYVxWVlZJSUlJOzExMTYvRERRSlBYWFlgYGBhYlwWYpa55723t7297fLx8Orn8/i9e3u84uTm5uS1dVEdXF5WNjZBNjY2SUFJRDE2NjZRWFhc
XGBhY2FQY5nL6Od9e3t9fX19vb29vX298/i9t+fs5ue3vOfnsXEOB1xcNhwoKDExQUExMTE2O1FYUFxhYWBQUHTJ6u3rvXt9ve+9fX17e3t9fX19vb29vevn
57e3t73n4KFlBwdKVCgZKjZEQUExMTZSWFthYlAHYHGp5fLt5ue9fX297/j4vb29vX19fX19fX19vb29vbe3t7zn57igZgQCNl1RRERERDExRFJZYCoFYpWy
4urt5uDn5+e9e3u97fP4+PbtvX19fX19fX19fb23t+fz7b19veTJo2YBAklZTlJOKigqUVEGYZO15ernvb23veft5719e7ft9PPr5729fX19vb3nvefn6+by
8vPtfXt9vObn4KVpByhbUlIoKCgxEZK55ebnvL19vb29fb2957zn5+rrvX19fX19fb349vHq8fHw6+e9fX19fb3g5OTm5uSrYxtgWCEhNhdeueLl5Oe9fX29
vX17e33n6uzktrd9fX19fX19fefq57zr5+e9fX19fX295+Tg4ODi5sllD2FbISE2E2Kxq7nN6uu9fX19fXt7vevq6ubgt7d7fX19fX19e3u3t7e85719fX19
e73nzeDi4rWgk2VOYVshFyYSYauxtbHN5uvnvb29vb3n7evn5+3y7ee3e3t7fX19t7e85+vt6729fX19vM7azLKjk5OgZSZhWSETHAphqamwtLaxzebt7e3t
7evn5729vfP49PPrvXt7e73t8OXq6+vn6+e9veflzK2acHB5oJlkHWBZISghEl6ppaCwtra0tc7p6ezs6+u9e319vb3n7fPz7b17t+Xw8Ozr6+fn5+rp2q2Z
cHBweXmVk2QWW1koKEQZXrGwoHm2tra2sMza4+js7b19fX19fX19veft+O29t+Dl6+fn5+fq48eddXBweHl5eXWRYwpZVjEoVhhisriweXp6t3q2tsjLzuLl
6717fb29fX19fX297b17t7fn5+ft7dqnlpWTeXlweHl5dJFiB1BEMTZWGGO5yba3t3p6enp6trnItcvg5+fn+Pi9fX19fX17e3u3vevt7ea1mpaboaB5eHh4
eaCTkmIDMTAxMVYYY7nJtrznenp6t3q2trW1ubXJ5Orq8/jtvX19fX19vevt7ea1m5Gaqp2ZlXl4eXl5dZOVYgMqMDEoVhBjuMm0tue9t3p7ere2tLK1tbW1
y8za8fPtvX29vevt6uCrlpCVmZudmpV0eba8sZqRlpZjAyohKihREmOxuLiwtufnt3t7ere0q7GztbGxucrV6e3t6+3t7MykhGl0lZOgk5WalXl5trCcnJiU
lGMDISAhKDsOYbG1sbCxsOS9vX19t7axsq2ztLawtLXM4uvt7eKkcmlpdZN5eHmTlZCTeXl5k5OZlpOUYwYoEzEoMAphqbKrpaagsLe9vb17trHGramwtra2
traxzuKzkmlwdHR0cHl4eHmQc3l5eXmgoKCTkJRjByobMSg7GV2ltbGgoKOwerd9e3p6trOxtnp6enp6t7TGn5F0dHRwcHB4eHh4eJWTeXl5eaCVk5N1kGMH
KiY2NlExYaO2tnl5eXl6e3t7e3q3tra3fX17enq3tq2nmpOTcHBweHh4eHp5k3l5eHihlXWTk3VzYxZEQUk7UTFioXh4enp4enp7e3t7ere8t3q97729erfJ
s6SkoHlweHh4eHp7e3lweHh4tsqRcZOTk3NiMFZJVFRWPF6heHh6ere3ent7e3t7t7d6erfn8+28tsjGoqKgeXl5eHp6t7d5cHB5eHnan2ZzlZCTk2MwW1ZX
V1tXV7Z7e3t7erznvXp6e3q3t3p6erfg4s3LxsWnoKCVk6CgoXl5cGVlcHl4eqBkaXWTk6ChZQ5gVltbXV5et319v316eebt6716enq3enp6t7zJuczFxJ2g
lZOVnJRyZWVlcHBweHp4cGVxcHWVo6NkDmBbW1teXmK3fX29vXt6tubq7eu3enp6enu3t7y2ycfEnZeVl5SGaGlwcHp6eHh6enhwcHRwdKCwo2MdYFtXW2Fh
Yra9t319fXp6vODg6+28enp6ere3vLa1xsSdk5OXdWlxcHh6e3t4eHp4eHhwcHh5cKCZYh5hXVdXXGFjtODJt723t3p6uMnJ4Ly3t3p6t7a4sLCyrZuTk5N0
cHh4ent7e3h4eHh4eHh4enhweZViGGBdVFZcYGOpycjJ5La8tnmhsLZ6enq3t7a6tLGooKWqmnWTcHB4erd7e3t6eHh4eXh4eHp6eHh5lWIdXFtEVlxcY6jJ
rbXguLjJtbCwenp6e3p6tsm1raOToKWbdXBwcHm3t7e3enh4eHl5eHh6fXp4ereZXhZSVkRYXFhjqLmxo7a8obHLq3l6e3t7e3p6trWzopOVoZlwcHBwebe3
eXlweXh4eXh4t7d6en17epVeB1JRUFhbUmOwuLSwt723ebSreXp7e3t7enp6ebGpmnSgoHBwcHB5eaB0cZCgeXB4eHq3eHh7fXp5kmIHUklEWGBJZbC4tnq3
vb16eba2ent7fX17enp4ebajk6CVcHBweHlwaWlzopx1cHi3tpNwcHh6eaCUYg5WSU5ZYE9lsLi2t319fX16tsm3t3t97b16enp4era4uaBweHh6enlwcJOd
n6Cgtrd5eHh5eKChoJZjHVdJTllgMWWwtLa3ent7fbd5sOC8t73rvHl6enp6t7jLonB4ere3eXB4cJmnoLC3eHh6erahoZmVlmMdW0lOVl1AY7CxtLZ6e3t7
enmgora3vObOsHi3vb17tsincHi3t3p4eHhwk5N5eXh4eHq3vJqVlpqZZCpbTlZWWy9gk6mrsLZ7e3t7enmTsHl5ycu1t729vXu3yZ1xeXp5cHB4eHBlc3l4
eHp4erCZkZmZmXNhSVtJUlJSUEADYpCksbd7vb3rt3l6enp6tra8vb19e7fJqpigeXBweHl4cGVzeXp4erewkIeYlnVlXVRWVklSUlJEL0oDA2KFo7e3veu8
enp7e3p6ere9e3t9t8mqjaSgcKB5eHhwaWN5enq3tpOGlG1jUERWV1ZSTlJRREQoHhYKAgRjk6O2sLC2t3t9fXt7e3t7e3234KeNnaKgsHl4eHhwa5N5enl0
kHJkHhgvUlRWUlFESUk7MSETCgoHAwAIZJikq7C3e329vX19vX17e7fJpI2RmqCgeXh4eHmZgpN5k21jEQUSHBw2NlFKRElJSTEoHBEJCQgFBAIBC2iZo7C2
vb29t7e9vb29t7aamJSVk6F6enq3to2FlXRlHAgQExEZHCg2REk7OzExMSEZEQkJCAgJCgkCAllpmqu5yeC2trznvb28tpmYlHVweXp4ereWh5JpYRYSISEc
GRkcMTFBQURJMTExISEZGRELERERHCghEgdhcabIyMi1sba8vLy2mpSTk5N5eXl5k4dtY1YvNjEoKCghISoqMTZEREQxMTEoKCgoHBwcHBwoMVFZVkAdZZWr
tbOrq7CwtrCakZOTk5OTk5NyZF1YVlQ7Ozs7MTEmKioqLyoqKioqJigoKCgoKCgoOztUVFddYVsvUmWTpbGxqbCwsJqQkJCTk5NzZWFWW1tXVFRRSTExMSgq
KiovKioxKioqKioqMSg2Ozs7SVRXV11dXWFbTlJllaaxsbComYZ1kJBzZVtOWVtXVlZWVlRJSTExMTExMTExMSYxKioqKiooKCgwOzs7VFZXW1tdXV1dW1JZ
ZZWwtKiWkZKQaV4RNldXV1dUVFRWVlZJSUk2MTExMTExJjExMTExMTExMTs7O1FUVFZWVlZXW1tdYFZZWWWVsaN1ZmETHDtUVFRUVFRUUVFRUlZJSUlJSUlB
QUFBMTEqJjExMTY2NlFRUVRUVFRUVFZWWVZbW1tOQU5pa2EONlRUVDs7UVE7Ozs7UVFRSVFJNkRESUFBRC8xKigoMTFJSUlKUVFRVFRPSUlJSUlRUUlRUVFW
MR0mQU5WTzs7STs7Ozs7OzZESUlOVlFRSUlJQURERDExKDY2NklJNjY7OztUVFRJSUlJNjY2UVFRNklRUlBOSU9JUVFRVFRUVDs7UTtRUVFWVlZJSUlERERS
8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8KADCkkKCQoJAvDw8PDwcAWPDgPw8PDw8HAFDwslFAYdA/Dw8PDwcAUPCkACDg0D8GAB8PDw8AUPCgEA
EQADDg0DMAMHCQoIBQFAAgYYBwQBAAIGBwMAASABBggDAAQIAwAFGAcDQAUGAUAWEAUGdwTABg8KQAMODQMgBA1PCTAEDD8OCAACDg8JAAEgBB8FAAoPDAk/
DQUgAQ8OATAHDw4BAA2PCcAGDwlAAw4NAxADDg8LBQQJDg8HEAINDwkFBAkODwUABg8NAQABEAgPCgABCh8OCQUGCw8OAxABDg0BIAQPHgMABRYHCw8LFwgD
wAcPCUADDg0DEAQMCgIgCA8LEAMKBzAKDwkAAg0OBgABAAINDgUAAQkPDQMgAQoPCxABDg0BEAEMDx4DQAgPBvAABw8JIAEAAw4NAyABQAMPDAJgAgsOBgAB
CA8KAAEABQ8MAQABCQ8KEAEQBA8NAwACDg0BEAkPCw0OAwAhAAkPBwAB4AgPCCABAAMODQQwAgUGBwYJDwwCMAIHCAoPCCAEDw0EAAEJDwgAEQoPCQABIAEN
DgUAAg4NAQAGDwwDDQ4DQAkPB/AACQ8IIAEAAw4NBCAHDh8OLwwDMAYvDgcAAQABDA8IAAMeBAARCg8JQAEMDgYAAg4NAQINDgQAHgNACg8H8AEKDwcAAQAB
AAMeBBAHDw0HFAUJDwwDMAQHBgkODwYgBg8MAAYPCwABAAEKDwkAASABDQ4GAAIPDQEJDwkAAh4DQAoPB9ABAAMNDwYAAQABAAMeBAADDA8GMAIPDANwBw8L
IAMODQUKDwcAAQABCg8KABEQAx4FAAMPDQYPDAEAAh4DQAoPB/AFDw0DAAEAAQADHgQAAx4FMAcPDAMAAgYBMAUPCzAKDwsODQIAARAKDwwBMAgPDQIAAw8u
AxACHgNACg8G0AEECw8JMAEAAx4EAAIMDwkBAAEGDQ8MAwAIDwkCAQACCw8JMAUPDg8KQAofCgIRBA4PCBADDh8HAAEAAh4DQAoPBtAJHwwDUAMODwUQBx8M
CQwPDQ8NAwADDA8OGg0PDAMwAQsPDgUAASAKDw0ODwsMHwsBEAMfCzACHgNACg8H0AgMCQNgAwwLAxABCB0ODQYDGgIQAgkMLQoDUAcPC1AJDwoECx4NCgEA
AQACDAsCAAEQAQsMAkAIDAbQEZARQAETAYABAgMBcAkPB1AJDwkQAgQCUBEAATARUCHw8PCABA8NAlAJDwnw8PDwAAHwIAIEDA8IAAFACg8J8PDw8PAwAw4f
CwFgCg8J8PDw8PAwAQgKCAJwBwwG8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDwsDExKighJioqKCg2NjY2RERRUlJYVFZWUTYoHChWWwkSWFZE
UE5SRERJTkREQUFEREQxMTEoKCYdHR0dNjExKiomISEhKCooNjZERFJSUlJUWVZRL1JbXQsCXV0GNlxSKkRERE5OQUFBREREQUExKioqIRsdHR1EREQvMSom
JjExKigvNkREUlJYVllZWVthYBYDYZOzpmYHAh1WTkAqTkRBREFJSUk7REREMTExMTExQUREKio2NjY2MSoqLy82REpSUllZWVlhYQkCYpW1y8vIs6JlAwEb
WCYqQUREQU5BQTExMTYxMTExMUFBUEQqQURKSkQ2KkQvL0pESk5EUlldYSgIZJq14uLLyMjFxrKZYwICKFhBKkRBREFBMTE7O0FJSUlJSTFQUERERElESU5K
RDYvLzYxNkRdXVcbYZnJ4uLLyMjGw8GOwcOqkV4BAkpYRCpERE5OTklOQUlBMTFBMUlSUVFSSURJTkpQRCoqKDBRXBYDH3C66+fgycnJy9TR09HAwcPGpnU2
AANQUCoqSU5OQUFBREExMUFBSUlKUFBSWFBQUFBEKCpJVgkACoOO0dbVx8zKysfR09PS0tPRwcOztaVxSgIGSkkhISgqNkRERFJSVlRERERQUFJYWVBQUFJY
XEoCB4TU09LS0tLQ0dHR0dLS0tLS0tPRw8a1ycmkawkBCS8vHCgqREpEUlJWVkRESVJSWFhZWWBhYVIIMGum1dfT0tLS0tDT09LS09fX0tLS09PRxci1y8vI
omYIAglUUS8vUFJWVlZPREREUlJYUFxhYVAHW3Wx5enV0dPX19bU4/HW0tLT3t/e0tLS09HDzsvIyMvJsZZlDwEIWFxQRFJSUkkdKkRERFBcXBkGYHa05O3r
4eLb2dXj4eDr6MrA0NLS09fS0tLR1sTK4MvJzcm4urSgaTYCFlZYKjFBLxsXGxshHgUDXXW04tnW1dXG1cfVtbnNzrqsrsPW09LS0tLT18PDxrLN6M3Hx8Wt
y+DJo2kWAgkxMUEqCwsKCwsEO3Gm4drR0tLT193WwcXVy8vOtbmryvT119PS0dbVy8vLy8rW19PS0NDRxcvguaJoEQkmHSELCwoLBGqpzs3OxNDS0tLX3tfW
1dray8vOzrHN7PLd1tHVyrLO4uLp1tDT19PS0tDRxbXIzc2aOwUTEQsKCg4Ipc3Oyc3I1tPS0tPX09bZ2trLybm4uODt8+nVw625ybWyytvW09PX19LS0tHK
ubm5uaNiAhMLCQYKCyCioqa1zeDO1tPT0tLQwdXV1dXaxrWnosvq6enKq7PIq7Otw9TW0dPX19HW1eC6uKNxaF0FGw8JBgkJEaKlmpmmuM3k2tXW1MPDytXZ
1tbW1tTBiYvA1NTKsamrzLOyyMvj49Xa5uS8tqFzZmZrYgUmJhMLCxEJoKukmJiaqbi85+vo6ubi1dvR0NDT09fT0NDQ0MHDyK2tyM7N4ujo5Oe8tqCTaoOF
hHJiCUQxISEwHBygpaKdnZico7S0uuDm5OLp29DQ0NLS09fX19fS0NHb2NnHys7hzeDgtqF2hIyMjINrcmMRUVExMTs7PKClmZidnZ2ao6Orscng4eXb0cDR
09DS0tPX19LS0NfX1tHDysi5uaiTdHWMiomAgWpzYxxWVklJVFQ8orSjlJikp6KgoqWjq7ngzdrb29vb19PS0tLS0tLS0tPQ0MHDtbGXcXF0hIGAgICBhHVj
HFZWVlRWPF6otLSgh42eqqmXlZuopbO5y87l4uPp8NbW09PS0tDQ0NHRwqeidGZoa2tngIiIiIFykGQcWVlZV11UYrS4saWaiovBw5prlKWlqamyyMvO4eDi
5enw8NbR0dbW1MOfh2dmaGpoaGeIiIiIiXV1YwlWTlZbXl1htLiwq6aLwMDAioKHpKOlpKenq7XJyeDg5Ojo6Ozp2p+YhWpnZ2dnZ2Zmg4iIiIiJhHRiCDFJ
UlldXmGjsammqsHQ0MCIio2ko6WkpKenpquwuMngzeDk5LF1ZmZnZ2dnZ2dmZmyDiMDQwIp1dGIEGxtEUltYYaCjpqKkwdDQ0NCIjKKjqKKYmJ2mrrC0sLDg
6OChcWlrbWpngoFnZ2ZpcoPA0NHAanFxYQISEjZKVi9ioKKmoqTB0tLS0tDAn6OjopmHjYyNpLq0sLCok3Fxc2tqZ4GBgWdnaHKEhYyOimdlcW1eAgoSKC9R
L1yioJqopNHS0tLS0tDBpKOioYeLwMCOpKGhoHR0k3NtZ2dngoCAgWdthmuEcmZlamhmZ1QDEhIZGyYeUJiNjZyfwdPe3tPS0sCnpaOjntDS0tCOoKGgk5OQ
cWpnZ4GAiIiIgIOFbWtsbGtraj8/VwMSEhAQIBkfjsDQwMHB0dfe19PS0MGpo6HD09LS0sCjoZOTdHRrZ2dngIjQ0IiAgIJta2tya2qBiMA9Ax4ZCQkREAPA
0tLS0MDAwNPT0tLTwaeoocbW0tLQwaWhk3VxcWtqZ4CI0NLQiIiAgW1tcXJyaIjS0D0DLyoJCAgJAsDS0tLS0MOewdDS0tPAjqSostXW0MDDoqCVcXFpZoKA
iNDS0tCIiIiAgnJxa2xqwNDAV0BKUQkICAgCwNLS19PAtbi0ntHQ0NDAjq25ycrFw6qooZVxaWlogsDQ0tLQiICAiIiJbXFxbIWLwIhiQFxZEQkIERiNwNDX
18GrtrSxwtDQwMCIp8m4tbWxpaOjk3FpaWaAwNLT0oiAgIjQ0MCChG1rbYqLimNAW1whEyAcHZmcisDRw7WwsK7EwNDQ0MDCybi0sbGppaOVcWlqaIGAwNCI
gIGA0NLQiIKDhYSGhYWFY1BcWyEhMDscpLOdjY2drrCorMHA0NLT0MCruLCwq6mjo5prZ2dnZz8/Pj+DZ4nT0sCIgoJqbYRtaoRkUmBbMUlPVzyks6adnZyl
sayon9HT09PT0ae0tLClqaijm4RnZ2c/PmRqkZSEjsCIiIKCgoKBgYKDhWRUYFZJVlteV6azpKKnnKWoo6yfwNPT09PTwaOwqKCjpaibamdnPmdnhJGUhISF
gYGCgoKAiIiIiIGFZDZbUlJbXWJXprWjop+epqOjrKqPwdHT09fCprCjk5GaqZ2CPz8/g4eRhoSGhYODgoODidDS0tLQiIVkL1xSUlthYleksqKdwsGPoqij
opyNio7AwZ6ko7CZZ22djYA/iIiDh5GEcnKFaoKDgoGI09LS0tCIbWMoWERWW2FhV6KropzR09GOnZuZnJiFjYyNjZ2isaSEZ56OiMDQwIqHhoaEhISFg4GB
iMDQ0NCIiINyYy9SQVdbYGFdmKSijdDS0tCOlJaZmIWFhYWEkZmlpaakwcDQ0tLQgYWRhISEa21qiNHT0NDAiImFcXFiHE4mVllbWGKcnJuN0NLS0sCYoqKn
wY6JgoVth62nqs7DiNDS08CCkZFzdYRraoHR09LQwIiIhXFpcWIcSSFJSVYdXqKcnZ7A0tLSwKKoo57A09PAiYjB28OYtKmJwNDAiYWEcnNya21ogdDQ0NCI
iINraWlxYhBJITE2RB0wkKKprsLA0NDDsKihnsDT19fQ0NPd0YywsIeBgYJqhIVya3FpaWuCiNDQwIiCamlxaWlhGUQxKiodHRYLYnWhq8PDw7CooKCnwNDT
19LS0tPSwbGwkGpoampraoJnaWlxdYaFi4uCZ2lpcWhjWyg2REQqHRYWBwcBAmFxl6KioaCZpLLB0NLS0tLS0tLRs6h1bWtraGeIwIhnbHR0dZCQdXFpaWlk
XSEbKjZERCYdFhIKBgUCAQNgaZOgmZmmq7LB0NLS0tLS0tCeoYZta2lngNDS0IFpcXNzcXFxcWlkXRMXRCoxLzExJiEYEgoKBwYFAwIJY3SgpaaxyMOO0NDS
0tLS0JyilG1ta4HQ0tLQiGlxcnFzc3FmXhEKFipEMTExMTEhIRsWEgoKBwoKCggCQGWVprmyrZ6OwdHQ0NCOmqGUhG1rgtDS0IiBZWhpcXFpYyELGR0qGx0x
MTExJiEhGxsbFhISDgsLEwoSAx1lmbG5pqKnqsPDw6mjpZaEbW2CwNCIgGZoZmZlY0QSG0REKhsbGyoqKioqGxsbGxsZEhMOEhATGRsWHQkJaKKrq6Olo6Wr
sLCwmYSEhIOIiIBqcWljXUQeHkREREQqKiomGyoqKkEbGRsbEhMbFhISExkZGR4qKCgIPGiaqbCioqOpq7GZc4SGbYKDhYZoXjYvLy9EREQvRCoqKioqKiZB
QRMbGxsSGxsbGxsbIRkhKCgoNigcCCBooKWkmaKpq5ZydXOEhnVrYxwcNi9EKkRBMSpBMUQxMSomJiYmKCoqKhsbGyodGxsoGR4oKCgoKDYoMAk8a6Kim5up
mXKEkJByZFccKDZKSi8vKioqKkQ2RDExMTEhKiExISoqISEhKioqKiooKCgqKDEoMTE7OygcYpOloqWUa4SEZl5RRDY2Ly82Ni8xNjY2REREQTExMTExKigo
KjEwKCgxKjEvRCovLyoxNjZBRElJVCESIWaZqZpxaGJUNlJKNkovLyovKC82NjZENi9BMTY2NjYqJjExMTExMTExREREQUQxMTExREFBSTExMUELEVRpcWQ7
NkpRSkpKREREQTExLzY2REREQUFEREFBREEqKjFERERESUFBMTExNjY2LyovMTE2MTExMTEhBQYbHB1ENjtRUVBJSUkxNjEvKioqQTExSUlJMTFJQSEqKioq
MURENjE2NjY2Ki8vLy8vLyg2MSoqKiooGxIbKkREO1FRRElJSTExMTExQSo2MTZJSUk2MUFE8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PBA
AQUGFSYFBAHw8PDw8PBAAw5/CQLw8PDw8PAwAgwPCwkaCwwODwrwEAEAIfDw8PDAAgwPBjABCB4G8PDw8PDwAAEAAgwPBkABDA8KMAEDFQNgYgMCUAECAwIB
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
/P7+/P78+vr6+fz//////v76+fv7+cpnAQAbUSYqFxwXFwg8nPD6+/n5/v///////////////vr6+v7////////8+fr8//////////78+vn7+/njhTxEUkQx
MUlBEdr6/vr5+vz+/v7//////////vz6+vr8/////////vz6/P7////////+/Pr6+vn5/P70agJgRElJWzBi8/T2/Pz6+fn5+vz+/v///vz6+vr6/P//////
/Pz8+vz+//7+/v78/Pn5+fn6/Pz56dVrA2BOSUlbV2Dy9PL2+fz6+fn29vn+/////vr6+/r+///////+/vz8+vz//////vz6+vr6/Pz58cbFx2sDYFJJVltX
YPP29PLy9Pn6/Pr6+v7//////Pn5/P/////+/v7+/Pr6+vz+/////vz8/Pz58crDxdXVawNgTkRSW15c8vT09PTy8fL4/Pz+/v///vz6+vr8/v78+vn5+fn6
+vr6+fr8/vz8/vz58MfFxcfHx8dpA1tBNklXW1Dy9PL09PT08fHx9Pn+/vz5+fn6+vn2+fn6+vv6+vr6+fn6+vn6/Pz58MfFx9XHx8fHx2gCRCEbKDtPL+zy
8fL09PT09PHx8PT5+/v6+vr6+vr6/P7+/v7+/Pr5+fb5+vz68MfExcfHx8fHxsfHZgEXBxAQITAZ8fLx8vT08vT09PT08fH2+fv6+fn6+vr////////++vb5
+fz89tXFx8fF2uPHxcXFx8VkAAsFCQYLCwnx8vD08fj58vL08fH09PT09vr8+vn5+f7////+/Pr5+fr89trFxdXVxcXs8+nV1cbFxWQACQQFBQYGCfH08fHx
/P/58fL29PT09PT09Pn6/Pr6+fz8/Pr5+vr69tnDxMfVx8fFx+3z8/jzzMXFZAAFAgUFCAUE8PH08vb+//709PT08vHy9PT09Pb5+vz6/Pr6+vz89tmfw8XH
x8fHx8Ta8/Pz+OzKxcVkAAUCBgUGBQTw9PT2/v7//vz+/PHx8vL09PT09PT2+fz8/P789tmfn8XFxcXHx8fHx+z48/PlxsXHxWQABQIJBgsFAvD09Pn+/v7+
/v/+8vHy9PLy9Pjy9PLy9Pn8+dvEw8XFxsbHx8fHx8Ta8/Pz88rFxcXFYgAFAgsLIAYE8Pbx8vz+/vz8/vz08fL09PT5/vnx8vTx9PHHxMXFxcXa2sra8uPH
1fP4+PPlx9XFxcViAAUCCwsTCwTw8PDy9vz8/Pz8+vT09PT0+f3///jp8vT028XFx8XFxfP4yvD56cTj+Pjz89rH1cXFw2IABQITEBMTAenw+fz09vz8/Pr5
9vT0+Pz+/v3//vT09vTbx8fHx8XV8/np8PLVxen48/Ps2tXVxcXGZAAGAhMRExcE6fn+/vny9vr59vb08fT8/v/+/v7++fL29NvVx8fHx+nz+Pjz48fH1ezz
7dra1ceq2ulnABIEExMXMATp+f7+/PT09vb28vDx8fz+/v7+/P789PT028fHx8fj+Pjz+PDVx9XH2unj2tnVx8bx8moAHQUTEyEwBOn0/P788vH08vHx8fHx
9P7+/f78+fn09PTbx8fH1ez4+O3jysfHx8fH1dXZ1cfV1enwagBECxERITAI6fT4/vz08fTx9Pr+/PT0+fz8/vn09PT09NvHx8fa8/P47NrHx8XHx8fHx9XH
1ePK1dpqAVgbEREhKAjb8PT5+fbx8vr+/v7++vT0+fz59vTx8fTx2cXFxeXz8+3s2sXK6ezVxcfHxdXy48bV1WoDW0QQESExCdvw9PT29vb8/v7+/P7+9vT2
9vb09vLx9PHZxMXFzOzs7OnV2vP5+enHx8XK8vjs1dnVaANgUhASJkER2/Dx9Pb0+f7+/f7+/vz08vb09vTy8PDx8dXDw8XGysza1cbs+PPz8dXFxen48/Pi
ytVoB2FSEhMxKhzb8fHy9vj5/v79/v78/Pny9PT29PTx8PL01cPDxcXGxsfH2vP48vLp1cfa8/jz+PLax2gDYVITEzEqHOnw8fHy+Pj5/P78/v78/Pjy9PTy
9Pn69vLVw6rDrcbHxcXs8/Py6dXFx+nz8/j489XHZwNhUhchOzYc6fHw8fL4+Pj6/Pz8/Pz8+fT09PHy+fz59NnDn8bKxsfF1fPz8/Lj1cXa8/jz8/jszMdo
A2FOGyhJRBzb8fDy/P78+PL5+fT09vb29PHx8fDx9Pb02cPF8vTaxcXj8/Py2srFxezz7fLp6ePKx2oDYVIZITtJCdvx8fz////++PT08fH09vL09PH5+fDw
9PTbxNr0+PDHxezz8uPHxcXp+Pn47OPa2tXHagNgUhMbKkEE4/Hx+f78/v/89PTx8fDx9PTx9P7+9Nv09NvE2/j46cXG8vPjxsXF6fn4+PPj1drKx8doB2BS
FxsqKgHp8PDy+fr6/Pnw8fTx8vj8/Pj5/v728fT26cXa9PDax9Xp2sbFxdXz8/Pz6drVysbHx2oDW04XHSpOAen06eP0+fz69PDw8PT8/v7//v7+/vn09vTb
x9XZ1dXH1dXHxcfFxfHz7PLjysXFxdXVaAJZQSYmGyoHY6fw8vHy+PTy8PDw9P7//v7//v7+/Pn49tvHx9XV2dXj49XHx8fF6fj47MrDw8fVxm0TFiohJiEX
FhYDAWSz8fDp6fDw8Nvx/P39/v7+/v78+PT228fH1cfV8vn41cfHx8fV8vPMqsXGqm1BAhIWExcmJhsXFhcCAQBmyvDw29vw8PD8/fz8/Pz8+fn09PTbx8fV
1fL4+Pjp1cfHx8fV1crHn2oIAQIGEAsXDxcXFxcSCxMOAgACa8zx8dvb2/T8/Pz5+fj5/Pjy9NvFx8fp+Pjz+PDV1cfFxcfKxYUIAQECCAkHDg4OGxsbEhIL
BgULBgEABG3V8fHw8Pj8/Pn48/n++fLy2sXF1fP5+PP46dXHxcfHxphiAgIFCQUGBgoKChIeGxsSEgoGBQUFBgUBABGH2/Tx8fT4+PPw8/n08vLaxcTp+PPw
8uzVysfVxphkCAUKCxEGBgcHBwoKEBsbGxMSCwgGBQUFBhASAgJendvx8fHx8fDw8vHx8trFw+nz6draysrVypxkIQcWMTETCw4HBwcKCgoSGxsSEg4LBwcH
BwcKCxEhHgMEZJ/b8fDw8PHx8fHy2sTF2trHw8XKyp1nMAsmTk4xISETDgsLCw4OEhISEhIKCgoODgsSCwsLExk7VEQHMGfD8PHx8PH08vLaxcXHw8PGyp1n
EQUhUlRJMTExIRMTCwsQEgsOEhIOCgoODg4OCxITEhMTITE7VmBQFlRtxfD09PHx8trDxMXFx6pqPAQIMTYwMTExMCEhGRMTDw4OCwoLCwsLDgsLEREQExMT
EyEhMUFOUmBgUA5ehcfx9vLx2sPGx6qFXgIEERwgISEhISEhGRkbHCAODgcHBw4LCwsLCwsRExMTGRkbISgoMUFETllgYEAFXYTK8vbpx8WHYgQCEhMJCw8T
ExchISEhExMTEw4LCwsLCw4LCwsODhMTEyEhISgoISgxMUFBTkRSW1kWAjCEysqYYgQCGyoTExETExMTExMTExMTEwsLCxERExMTDg4OCw4OExMTISEhKCgo
KCYhJh0mQUEqKk5BAwAPXQgBByoqGyETExMTExMTExMTExMTCwsLCxISEhMODg4ODg4WFxMTISEmMSoqJiYhIRcmJioWEhdBFwIBBhsoGxsmJiEcHCEXExMO
Dg4LEBMTExMOExMSFvDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDAAQkKA1AGCQbw8PDgAg4PBUAHDw4G8PDw4AIMDwQwBQ4NBPDw8PACDA8EIAMMDgfw
8PDwAAIMDwQQAgsPCEAEBQQlBAJgBAcIBwQBMAIHAwADFgUCQBQBMAEUsAIMDgQQCQ8KUAlvBzABCU8JASAHDwkGDS8NBSACDg8DAAEQAx8CoAIMDgQACA8L
AVAIDwomCQ4PBSAJDwwGBAcODwkgBw8dCQQFCg8NAxABDA0CMAIODQGgAgwOBwgPDQNgCQ8GMAYPChABCgwDIAQeAxAHDw4GMAoPCRABDA0CMAIODQGgAgwO
DR4NBmAJDwcwCA8JkAsPBRAGDwpABA4MAQACDA0CMAIODQGgAgwPCQUKDwwDAAEwCQ8JBBUIDgoBQAMVBAYNDgYQBw8JQAEMDQMAAQwNAjACDg0BoAIMDwUA
AgwPCQEAERAJDw0OPwgwBQxPHgYQBw8JQAELDQQAAgwNAjACDw0BoAIMDwUQBA4PBxABEAkPCQUGBQYNDwkQBR4IBQQDBQ0OBhAHDwlQCw0EAAIMDQIwAg8O
AqACDA8FIAcPDQUAARAJDwYwAw8OAwAJDwgwAQwOBhAHDwpAAR0EAAIdAzADDw4CoAINDwUAAQABCQ8LAiAJDwYwAQwOBAALDwcwBA4NBhAHDwsBMAUODAEA
Ah0DMAMPDgIAAYACDQ8FABEAAgwPCCAJDwYAIQUdAgAJDwoBEAQLDg0GEAcPDgoDEAQMDwcQAh0EARIBBQ4NBAGQAw0PBgABIAQODwcQCg88DQ8OBhADDQ8M
CgwOHQ8GEAcPHA4aDQ8LARACDQ8dPg8eCwGAAwsMBFAFDQsBAAkMCywLCQUwAwoOHwsDBwwEEAcPCAIJLQgBIAELDTwNHA0PDPDwcAESYAYPCBAR8AMNC/Dw
8BAGDwjwMAINDPDw8BAGDgjwMAMNCvDw8BAHDwjw8PDwgAUMB/Dw8PDw8PDw8PDw8PDw8PDw8PDwsCoqKh4bHR4qISomKCoxKipBRERSUlZWVldOUlBEFgYK
Fi8qHR0qRERERCpBKiYmJiEhMCYoISgbGxsTMSoqISEhIRchISEhISgqNkRESVJSWVtbYGBgRDxng4E8Bx5QMSoqKioqKiomJiYmJioqKioqKiYmIR0xMTEh
ISETExMhGxsbKjY2SVFOUlZZXGBgUCZkgo/CwYpkCQdARComJkEmJiYXJiYmKiomJiomQSomJjExMSEhIRsbGxsbGx0qKjZETk5WWWBgUDtigo7BjomLjo6C
XgIDHhwZExsmJiYmJiYqKiomKiZBKiYhKjExISEqHR0dKigbGx4oKipERFBZQAo8P4zBwY/BwsKPj8GOPwgCBh4hGxsmQTEqHioqJkFBQUEmJjExMTAhKioq
KioqHRsWGw4TG0BAAwMRZIyPwcPa6fLy8unZno6Pij4IBRc2UURBKioqKiomJiYmMTExMTExMTEqQSoqKh4bGxIQCgoKAgABPYrBwdTy+Pny49Xb8PLw2p6L
joI9PBwoUlhKREREQSomJiZBQUFEREREREREMSodHRsZEAsYAwEEZ57CwY7C4/Ppw4uIgIiJwdXw6cGIjo+FZjwbUFlWVElELyoqKkFBQTZBRERSREREKjEq
Gx4bBwMBPcPb8dXDwcOPiYiIiIuOi4mJgInC1I6OwsOfjWdXJkRYVkQvKi9ERERERDFERFJRUUlOTlBQQAcCCGfF8ePV49vDiYiJjsPH4+ny8NWPioCOwsHW
1sPDw41nDwdALzYvRERETk5EMUREUlJWVllcUEAgPYCKwsfV6fDDi4iIi8Pq+Pjy4/P8/Pjjn4yLjsHW29XDw5+MPggWQFhSUFBOTkRERERQUllcUFBPPoKL
wY6P1fPHi4uLi8Pw+fjz48OOwcfy+fz4456OjsHZ9OnKw8LBij0LFlBQUFBSTkFERFBYUEo2YorBwcGOwenzxY6LjsPp+Pjz1cGOjsHBjo/D2/j588eOwcHH
8vjpw8HBwYo+ESpSUlBEQUFEUFgcPYLB1NHBwdXt+NmOi4vH8/jpx8GOjo7BjsHBwYuOj9X0+NXBjo7F6fjpj47BwsKKP1dUUC8hMUFEEGeP1NTCwcHV+Pja
i4uOi8Lp2o+LjsHCwY+Oj46Ojo6Li57V1cGOjo6O4/THwcHBwtTCgSFQQSEhJlICjcPBwsLBwsTj8/LDi4mLiY7Vx4+OwcLD1dnUjo6Li47BwsGOj46Ljsby
2cHBwcLBjoo/QUBEExITKAKHnp7DxMHBwcHj+fzwnouLjtXx8MOKjsHC1MKOi4qO2vLbwo+Pi4HK+NqPj8HBj4I/Pz5BQEELCwsTApjKyqeewcLBwsPV+Pz5
8NXCwdT0+OnDjIqKi4ue2vj488ePjo6f4/PawdTDj4qBP4GCPxdAJgkGCAkBhcPMy8aejo+Pj8LC1fL5+fPp1MPp/Pzyyp/F6fn5+enDj4+Ojsf01cPZ1II+
Pz8/gYE+CxYbBggICQGFjp7KysOfjo6PwY/BwcPV8/nwwY7H+Pz8+vz5+OPDwY6Oj46Ljo6P1MKAPj+Bg4yKgj4LFhcGCAUJAIOOio6ensPBj4uJjo+OwcLH
1cOLiYmOwcXHxMGOjo7BwY6KiouJgYmJi4+KioqMjIKBPwsWGwsGCRACg46OiYuKj8GPiYmJi47B1NTBi4iAiImIiYmLjsHBwY6Li4qKjImCgILBwoqAPz4+
PoE/IBYbERERHAOCi4mLi4mKiYmJiYmJiY6OjouPwcPDwY6Ojo7BwYuJiYrCxI+BgYE/gYI/Pj4+Pz8/gD8wFg4bGyg7BoyLiImJjZ6CgICJiYqKiomBgo7U
8PD08NvHw8PV29vb2sWPgT+BgT8/gYKBgYKBP4CBPzxAFyoqSVYKjIuJiYLa+OnDjIE/gYmJgYCAiomOwdXw8uny8/jz6caNgoE/Pz8+Pj+ex8Ofyqc/P4GA
PEAdRElWXB6Mi4uJiuLz8vPz456BP4GMn42JiYuLj8HDx9rp2p6DgYqCPz4/Pj4/gsPVw57Gn4A/iYFXQCZJVltgHoyLiYmNxsbDyuPz+OONP4HH8MOJi46O
jo+Pnp6MgYKCgT49PT6BjIyNno2MgpycgYCBP15QKklWW2AojI6JiZ/Dno/Dn8Xj8/LDgYrb8p6Ji46Oj46OioKCgj49PT0/mKrDjYKCgoKBjY2BgIE/V1Aq
SVZbXRGDi4mBw8aeiouPwcLF4/DVnoza8Z6Ai46KjI+OjIE+PT09g6rKp4M/Pz8/Pz6DnIE/gD48UERESVZcNoGBiYLDzMOKioqOjsGexdrVw4/V8J+Ji4uK
j42MgT89Po3GrY0/Pj4+Pj0+PoOKgIA/PTxOKioxSUQZZ4CAgY3Dw42KgYGJjo6PnsXHw4/V24+Bi4qKgj8/gWecrZ6CPj4+Pj0+Pz0+P4E/Pz49MEREIRwh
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
kAIF8PDw8PAgAUIzAvDw8PDw8JADBQkfAfDw8PDwEAqPCvDw8PDw8GABCA0vDgzw8PDw8BABCg9dDg8J8PDw8PDwUAIMDw4MCgkGAvDw8PDwEAEKDwYAEQAB
CQ8J8PDw8PDwUAsPDAPw8PDw8GABCw8GABEQCA8JgBGQEfDw8BAh8IAFDgwB8KAB8PDwkAEAAgsPBgAREAkPCSACCwkBBg0PDgoDUAQLDg8NBwEgAQoMSwcB
IAYOCEAFDgkQAg0LQAMMCwEwBQwODw0JAbAGCx0MBwEwCg8EAAYYBFABC00MDgUwAQgNDg0MBjADCwwEYAgNCQEAAgsNAyABCA4IEAkMAzABCQ0FoAEAAgwP
BgAREAkPCQABAAMeDQ8NDA4PDQQwBw8OHQ4PDAEQAg5vCiAHDwpABw8LEAMPDQEwDA8OAyAJHw4NDg8NAoACCx8cDg8MAiANDgYMPwsCEAEAAw5vBiAEDQ8O
DA0ODwkgBQ0PCzABAAQNDwwCAAIMDwQgCg8NBAABCw8FMAgfB6ABAAMNDwYAERAJDwkgAw0PDgYQAgsPCwEQBA8OCBADDA8JEAINDgYBEgYPDgUQBw8JAAEg
Bw8LEAMPDQEgBg8eAxAGDw4HEAMMDwuACw8NBBAEDQ8LEAENHw4JBggODwwBIAIeAwESDA8GEAINDwoCAAEHDQ8FEAQNDg8FQAofDAIAAgwPBBAJDw4DIAoP
BQABAAQOHwegAQADDQ8FAAEgCQ8JAAEAAw4PBzACDQ4GAAEKDwgwAw4NBAACDQ4EMAsPCBAHDwoAASAHDwsQAw8NARADDy4DAAENDgYwAw8OAmAFHwMwBh8E
AAIODw0DIAMNDwYgAw4MMAsPBhAIDwxACQ8LAQAEHQ4MAiAFHg8MAgACDA8EAAgfBSABCw8FEAELDw4PB8ADHgQAASAJDwkAAQADDg0DQAgPCQADDw4FQAoP
BgACDQ4GAAEAAx4GEAcPCkAHDwsQAw8NAgABDA4IDw4DAAMPDFAMDgVgCg8LAAEAAQABDQ8IAAIODwZACA8MIAMODDALDwYQCw8HQAQNDgMABA0MCw8GIAsP
Cw4MAgACDA8DBA4PBxABAAELDwUQCA8JCg8HwAQODQMAASAJDwgAAQADDwwCQAYPCgAEDx4NPA4PCQACDQ8ODQwNHwggCA8NCwwrDQ8MEAQPDgIACg8IAg8O
AwAGDw49DA0eB2ALDwkwAQALDwoAAg4PAkAEHgEQBA4LMAsPBgABDA8FQAINDwQABA0MBh0CAAQOCwYNDAIAAgwPDA4PCgEQAQABCw8GAAQODAIIDwfABQ8M
AkAJDwgAAQADDwwCQAYPCwAED14tCAACDW8JARAIjwwQBA8NAQQPDQACDw4CAAYPbg0OBmALDwkwAQAKDwoAAh4BQAMeARAEDgswCw8GAAENDwRAAg0PBAAE
DQ4CCA8IAAkPFA4MAgACDD8KATABCw8FAAsPBQAJDwfABw8KAUAIDwgAAQADDw0DQAcPCwAEDw0FgAINDgcBAwIFDQ8JEAgPCwIDIggPCxAEDw0CDQ8FAAMP
DgIABg8NAVABcAsPCjABAAsPCQACDg8CQAQODSAFDgkwCw8GAAENDwUgAQADDQ8EAAQeEh4GHQAFDwwCAAIMDwUGDg8HEAEAAQsPBQcPCRAKDwewAQsPB1AI
DwgAAQADDg0EAAEgCQ8KAAMPDgVQARACHgYwBw8LEAgPCkAHDwsQBA8OCw8IEAIPDgIABA8OAeAJDwwAIQABDQ8HAAENDwVABw4MIAcPCDAKDwYQCw8IEBEA
Bg4PAwAEHgMACg8ODwUABg8MAgACDA8DAAgfBTALDwsNDAIQCQ8HsAUPDAJQCA8IIAMODwgwBQ8OBwABCg8KASAEDQsBAAIeBTAGDwwQBw8KQAcPCxAEDw4P
DCACDw4DAAENDgowBAwKcAQfBTAJDw4CEAoPDAIgAgwPCCALDwUwCg8GEAceBCACDA8KAQAFHgMAAw0PCBAGDwwCAAIMDwQQCg8NAxABCw8eBSAJDweQBAwN
Dg0KKQobDQ8NCwUAAw4fDAUECQ4PCwEQAw4PCwUDBgwPChACDQ4JJQcNDwoQBw8KQAcPCxAEHw4DIAEODQMQBR8LBAIFDQ8MgAkPDgkVCg4PBwABAAIODwwH
BAYMDg0CAAcLDg0BMAoPBSALDw4IBQYMHwQQBA4NAhAGCgIQBg4MAgABCw8DEAELDwoBAAELHwgwCA8HkAbvCAADDw0JDg8OHwwDMAYODx4fCgEQAg5vCwIQ
CA8LQAcPDBADDw4HMAEPDgQgBg4fDh8LApAJXwhAAw0fDh8NBAACDh8FQAsPBiACC08OBQABAAUODwJAAQAGDw0CAAIMDwQgBA0PCgEACw8LAjAJDwiQBQ8O
CSY1FgcMDwcABA8MEgkKCAUBUAIHGgkFMAE3GAcEASADBwRABAkGEAEHBVAWAjACBwoLCgbAAwcaCANgAQUJCgkGASAFBwRQBAYDQAUJGgcCEAEAAhYBYAMG
BQEAAQYHATADFwEABAcCQAMHBJAFDwsBkAkPBwAEDwwC8PDw8PDw8PDw8PBgBg8LAYABCg8IAAMODALw8PDw8PDw8PDw8GAFDQkBkAcMBgADDgwB8PDw8PDw
8PDw8PDwgAQPDQLw8PDw8PDw8PDw8PCQFPDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PDw
8PDw8PDw8PDw8PDw8PDw8PDw8PDw8PAQ
]=]

    local code={}
    local abc="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    for i=1,64 do code[abc:byte(i)]=i-1 end
    local bytes=buffer.create(#symbols)
    local n,bits,carry=0,0,0
    for i=1,#symbols do
        local v=code[symbols:byte(i)]
        if v then
            carry=carry*64+v
            bits+=6
            if bits>=8 then
                bits-=8
                buffer.writeu8(bytes,n,bit32.rshift(carry,bits))
                carry=bit32.band(carry,2^bits-1)
                n+=1
            end
        end
    end
    local pixels=buffer.create(512*height*4)
    local index,rects=0,{}
    for _,r in ipairs(sprites) do
        local key,x,y,w,h,rgb=table.unpack(r)
        rects[key]=r
        local pos=0
        while pos<w*h do
            local value=buffer.readu8(bytes,index)
            index+=1
            local length=rgb and 1 or floor(value/16)+1
            local color=rgb and colors[value+1] or 16777215+(value%16)*17*16777216
            for j=pos,pos+length-1 do
                buffer.writeu32(pixels,4*((y+floor(j/w))*512+x+j%w),color)
            end
            pos+=length
        end
        assert(pos==w*h)
    end
    assert(index==n)
    return rects,pixels,Vector2.new(512,height)
end
local function loadSkin()
    local image,probe
    local ok,skin=pcall(function()
        local service=game:GetService("AssetService")
        if not (service.CreateEditableImage and Content and Content.fromObject) then return end
        local rects,pixels,size=decodeSkin()
        image=service:CreateEditableImage({Size=size})
        if not image then return end
        image:WritePixelsBuffer(Vector2.zero,size,pixels)
        local texture=Content.fromObject(image)
        probe=Instance.new("ImageLabel")
        probe.ImageContent=texture
        return {rects=rects,texture=texture}
    end)
    if probe then probe:Destroy() end
    if ok and skin then
        ui.image=image
        return skin
    end
    if image then image:Destroy() end
end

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
    local skin=loadSkin()
    local function sprite(p,k,x,y,tint)
        if not skin then return end
        local r=skin.rects[k]
        local f=rect("ImageLabel",p,k,x,y,r[4],r[5])
        f.ImageContent=skin.texture
        f.ImageRectOffset=Vector2.new(r[2],r[3])
        f.ImageRectSize=Vector2.new(r[4],r[5])
        if tint then f.ImageColor3=tint end
        return f
    end
    ui.hudLogo=logo
    local function tint(f,c)
        if f.ClassName=="ImageLabel" then f.ImageColor3=c else f.TextColor3=c end
    end
    local function toggle(p,x,y)
        local rail=box(p,"Track",x,y,47,26,shade,13)
        local dot=box(rail,"Thumb",3,3,20,20,white,10)
        local last
        return function(on)
            on=not not on
            if on==last then return end
            rail.BackgroundColor3=on and white or hex("2C2D31")
            dot.BackgroundColor3=on and glass or hex("77777A")
            local pos=UDim2.fromOffset(on and 24 or 3,3)
            if last==nil then dot.Position=pos else Tween:Create(dot,TweenInfo.new(.12),{Position=pos}):Play() end
            last=on
        end
    end
    local root=box(screen,"Bounds",0,0,1,1)
    root.Size=UDim2.fromScale(1,1)
    local badge=box(root,"Watermark",25,19,496,40,glass,12)
    badge.BackgroundTransparency=.05
    badge.ZIndex=4
    local badgeScale=make("UIScale",badge,{Scale=1})
    if skin then
        sprite(badge,"Wordmark",12,6)
        sprite(badge,"Server",144,7)
        sprite(badge,"Monitor",285,7)
        sprite(badge,"Signal",408,7)
    else
        logo(badge,15,9,25)
        label(badge,"LUCID",50,0,69,40,18,white,false,true)
        for i=0,2 do stroke(box(badge,"Server",148,11+i*7,16,4,nil,2),white,.08) end
        label(badge,"OpenCraft",174,0,89,40,16)
        stroke(box(badge,"Monitor",289,13,16,11,nil,2),white,0)
        box(badge,"Stand",293,26,8,2,white)
        for i=0,3 do box(badge,"Signal",412+i*5,25-i*4,3,4+i*4,white,1) end
    end
    for _,x in ipairs({125,266,390}) do box(badge,"Divider",x,10,1,20,hex("67676A")) end
    local fps=label(badge,"— FPS",314,0,74,40,16,white)
    local ping=label(badge,"— ms",440,0,55,40,16,white)
    fps.Font=Enum.Font.Arial
    ping.Font=Enum.Font.Arial
    local badgeGrip=box(badge,"Open",0,0,496,40)
    badgeGrip.Active=true
    local stopBadge=button(badge,"Stop","",0,48,310,52,function() stopMine("Ручной стоп") end,hex("742D35"),16)
    local openRoute
    local mapBadge=button(badge,"Route","Маршрут",318,48,178,52,function() openRoute() end,surface,17)
    sale.line=label(badge,"",0,108,496,40,16,accent,true)
    sale.line.BackgroundTransparency=.04
    make("UICorner",sale.line,{CornerRadius=UDim.new(0,7)})
    panel=box(root,"Panel",0,0,1091,705,glass,18)
    panel.Active=true
    panel.BackgroundTransparency=.025
    stroke(panel,hex("55565A"),.11)
    local scale=make("UIScale",panel,{Scale=1})
    local head=box(panel,"Grip",0,0,97,76)
    head.Active=true
    if skin then sprite(head,"Logo",31,19) else logo(head,34,22,35) end
    local dock=box(panel,"Navigation",97,0,700,76)
    local header=box(panel,"Header",20,81,1051,69,surface,8)
    stroke(header,rule,0)
    local title=label(header,"",20,0,260,69,23,white,false,false)
    local powerTitle=sprite(header,"Title",16,19)
    local count=label(header,"",230,0,440,69,17,muted)
    local power=box(header,"Power",0,0,1051,69)
    local powerSwitch=toggle(power,984,21)
    local searchBox=box(panel,"SearchBox",799,16,223,44,surface,9)
    stroke(searchBox,rule,0)
    if skin then sprite(searchBox,"Lens",12,9) else
        stroke(box(searchBox,"Lens",17,13,13,13,nil,7),muted,0).Thickness=2
        line(searchBox,28,24,35,31,muted,2)
    end
    local search=textStyle(rect("TextBox",searchBox,"Search",51,0,160,44),"",18,white)
    search.ClearTextOnFocus=false
    search.PlaceholderText="Поиск..."
    search.PlaceholderColor3=muted
    local pages=rect("ScrollingFrame",panel,"Pages",20,169,1051,518)
    pages.CanvasSize=UDim2.fromOffset(0,518)
    pages.ScrollBarThickness=3
    pages.ScrollBarImageColor3=accent
    pages.ScrollingDirection=Enum.ScrollingDirection.Y
    pages.ClipsDescendants=true
    pages.ElasticBehavior=Enum.ElasticBehavior.Never
    local children,tabs,lights={},{},{}
    for i,name in ipairs({"Ores","AutoMine","Settings","Route","AutoSellPage","AutoBase","Focus"}) do children[i]=box(pages,name,0,0,1051,518) end
    local orePage,minePage,settings,detail,sellPage=table.unpack(children)
    local footLine=box(panel,"Rule",20,656,1051,1,rule)
    footer=label(panel,"",20,657,870,44,15,muted)
    local overlay=box(panel,"Overlay",0,0,1091,705,hex("06070B"),18)
    overlay.ZIndex=9
    overlay.BackgroundTransparency=.15
    overlay.Active=true
    overlay.Visible=false
    local popup=pane(overlay,"Palette",0,0,442,298)
    stroke(popup,rule,0)
    popup.AnchorPoint=Vector2.new(.5,.5)
    popup.Position=UDim2.fromScale(.5,.5)
    local popupTitle=label(popup,"",20,4,340,50,19,white,false,true)
    local picked,capture,slide
    local bindingButtons={}
    local function cancelBind()
        capture=nil
        for key,b in pairs(bindingButtons) do b.Text=binds[key].Name end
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
        pages.ScrollingEnabled=true
        if not value and search:IsFocused() then search:ReleaseFocus() end
        panel.Visible=value
        badge.Visible=not (ui.compact and value)
        if mine.paint then mine.paint() end
        if not value and layout and mine.on then layout() end
        if value then ui.nextMap=0 end
        syncMouse()
    end
    local tabOrder={1,2,6,5,7,3}
    local captions={"X-Ray","AutoMine","Настройки","Маршрут","AutoSell","AutoBase","Focus"}
    local function setTab(n)
        cancelBind()
        overlay.Visible=false
        slide=nil
        pages.ScrollingEnabled=true
        ui.page=n
        if n~=1 and search.Text~="" then search.Text="" end
        pages.CanvasPosition=Vector2.zero
        title.Text=n==1 and "Подсветка руд" or captions[n]
        title.Visible=n~=1 or not powerTitle
        if powerTitle then powerTitle.Visible=n==1 end
        power.Visible=n==1
        for i,page in ipairs(children) do
            page.Visible=n==i
            if tabs[i] then
                local active=i==(n==4 and (ui.baseRoute and 6 or 2) or n)
                tint(tabs[i].caption,active and white or hex("CACACD"))
                lights[i].Visible=active
            end
        end
        ui.nextMap=0
        if layout then layout() end
        if mine.paint then mine.paint() end
    end
    ui.focusPage=children[7]
    ui.showFocus=function() setTab(7) setOpen(true) end
    openRoute=function() ui.baseRoute=base.job~=nil or (not mine.on and ui.page==6) setTab(4) setOpen(true) end
    local function navIcon(b,i)
        local c=hex("CCCCCF")
        if i==1 then
            local eye=box(b,"Eye",11,12,24,15,nil,9)
            stroke(eye,c,0).Thickness=2
            box(eye,"Dot",8,4,8,8,c,4)
        elseif i==2 then
            line(b,13,30,30,13,c,3)
            line(b,17,10,27,13,c,3)
            line(b,27,13,32,22,c,3)
        elseif i==6 then
            line(b,11,19,22,10,c,2)
            line(b,22,10,33,19,c,2)
            line(b,14,17,14,29,c,2)
            line(b,30,17,30,29,c,2)
            line(b,14,29,30,29,c,2)
        elseif i==5 then
            for j=0,2 do stroke(box(b,"Coin",12,11+5*j,19,8,nil,5),c,0).Thickness=2 end
        else
            stroke(box(b,"Settings",14,12,16,16,nil,8),c,0).Thickness=2
            for a=0,7 do
                local t=a*math.pi/4
                line(b,22+8*math.cos(t),20+8*math.sin(t),22+11*math.cos(t),20+11*math.sin(t),c,3)
            end
        end
    end
    for _,i in ipairs(tabOrder) do
        local b=button(dock,"Nav"..i,"",0,0,156,76,function() setTab(i) end)
        local glyph=box(b,"Caption",0,18,150,40)
        local caption=i~=6 and i~=7 and sprite(glyph,"Tab"..i,0,5)
        if caption then glyph.Size=UDim2.fromOffset(caption.Size.X.Offset,40)
        else
            if i==7 then stroke(box(glyph,"Sight",12,9,22,22,nil,11),white,0).Thickness=2 box(glyph,"Dot",21,18,4,4,white,2) else navIcon(glyph,i) end
            local wid=({105,129,148,0,124,134,96})[i]
            glyph.Size=UDim2.fromOffset(wid,40)
            caption=label(glyph,captions[i],44,0,wid-44,40,18)
            caption.Font=Enum.Font.Arial
        end
        glyph.AnchorPoint=Vector2.new(.5,.5)
        glyph.Position=UDim2.fromScale(.5,.5)
        tabs[i]={obj=b,caption=caption,glyph=glyph,divider=box(b,"Rule",0,24,1,28,rule)}
        lights[i]=box(b,"Active",20,62,120,3,white,2)
    end
    local exit=button(panel,"Unload","Выгрузить",927,655,144,44,close,nil,15)
    exit.TextColor3=muted
    local back=button(header,"Back","‹",0,4,50,59,function() setTab(ui.baseRoute and 6 or 2) end,nil,32)
    pointer.modal=button(panel,"Minimize",skin and "" or "×",1030,12,54,52,function() setOpen(false) end,nil,26)
    sprite(pointer.modal,"Cross",15,13)
    toggleEnabled=function()
        enabled=not enabled
        powerSwitch(enabled)
        forceRefresh=true
        if not enabled then stopMine() reset() end
        footer.Text=enabled and "Поиск руды…" or "Подсветка выключена"
    end
    local powerHit=button(power,"Toggle","",0,0,1051,69,toggleEnabled)
    local rows,swatches={},{}
    local function lower(s)
        local t={}
        for _,c in utf8.codes(s) do
            if c>=1040 and c<=1071 then c+=32 elseif c==1025 then c=1105 end
            t[#t+1]=utf8.char(c)
        end
        return string.lower(table.concat(t))
    end
    local query=""
    local empty=label(orePage,"Руда не найдена",0,1,510,72,20,muted,true)
    listen(search:GetPropertyChangedSignal("Text"),function()
        local s=search.Text
        if #s>120 then search.Text="" return end
        query=lower(s):match("^%s*(.-)%s*$")
        pages.CanvasPosition=Vector2.zero
        if query~="" and ui.page~=1 then setTab(1) elseif layout then layout() end
    end)
    for i,ore in ipairs(ores) do
        local row=box(orePage,"Ore"..i,0,0,517,72,surface,8)
        stroke(row,rule,.05)
        local holder=box(row,"Switch",438,0,79,72)
        local flip=toggle(holder,12,23)
        if not sprite(row,"Ore"..i,i>5 and 20 or 17,6) then cube(row,i,17,5,62) end
        local name=sprite(row,"Name"..i,i>5 and 95 or 90,20) or label(row,ore.title,95,0,274,72,22)
        local function paint()
            flip(ore.on)
            tint(name,ore.on and white or muted)
            row.BackgroundColor3=ore.on and surface or hex("131417")
        end
        local function change()
            ore.on=not ore.on
            paint()
            forceRefresh=true
        end
        local filter=button(row,"Filter","",0,0,368,72,change)
        button(holder,"ToggleRow","",0,0,79,72,change)
        local choose=button(row,"ChooseColor","",368,0,70,72,function()
            picked=i
            popupTitle.Text="Цвет • "..ore.title
            overlay.Visible=true
        end)
        swatches[i]=box(choose,"Swatch",21,23,26,26,ore.color,13)
        stroke(swatches[i],white,.02).Thickness=1.5
        ore.paintRow=paint
        rows[i]={row=row,switch=holder,filter=filter,color=choose,keywords=lower(ore.title.." "..table.concat(Build.ores[i][4]," "))}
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
    local mineButton=button(header,"Start","",712,6,242,50,function()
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
    mineButton.BackgroundTransparency=0
    local picker=pane(minePage,"Targets",1,1,503,442)
    label(picker,"Руды для добычи",20,4,300,58,20,white,false,true)
    local pickedCount=label(picker,"",366,5,114,54,17,muted,true)
    for i,ore in ipairs(ores) do
        ore.mine=i==1
        local b=button(picker,"Pick"..i,"",15+floor((i-1)/5)*241,65+(i-1)%5*74,231,65,function()
            if mine.on then stopMine("Выбор изменён") end
            ore.mine=not ore.mine
            forceRefresh=true
            ore.repaint()
        end,shade)
        -- One viewport per ore on the filter page. Compact swatches here.
        local chip=box(b,"Color",17,24,17,17,ore.color,5)
        local name=label(b,ore.title,45,0,145,65,i==10 and 15 or 17,white,false,false)
        name.TextWrapped=true
        local tick=label(b,"",194,19,26,26,17,glass,true,true)
        make("UICorner",tick,{CornerRadius=UDim.new(0,6)})
        stroke(tick,nil,.4)
        function ore.repaint()
            chip.BackgroundColor3=ore.color
            b.BackgroundColor3=ore.mine and hex("343539") or hex("202125")
            b.BackgroundTransparency=0
            tick.Text=ore.mine and "✓" or ""
            tick.BackgroundColor3=accent
            tick.BackgroundTransparency=ore.mine and 0 or 1
            local n=0
            for _,o in ipairs(ores) do if o.mine then n+=1 end end
            pickedCount.Text=n.." / "..#ores
        end
        ore.repaint()
    end
    do
        local extra=pane(minePage,"Options",1,500,503,302)
        ui.extra=extra
        local refreshRows={}
        ui.paintStyle=function() for _,fn in ipairs(refreshRows) do fn() end end
        local function row(i,name,key,options)
            local y=10+(i-1)*55
            label(extra,name,18,y,254,46,17,white)
            local b
            local function paint()
                local value=opt[key]
                b.Text=options and options[value] or (value and "Вкл" or "Выкл")
                b.TextColor3=(value==true or (options and value>1)) and hex("83E7C3") or muted
            end
            b=button(extra,key,"",282,y,201,45,function()
                if options then opt[key]=opt[key]%#options+1 else opt[key]=not opt[key] end
                if key=="eat" and not opt.eat then opt.cancelMeal() end
                if key=="tunnel" and opt.explore then cancelRoute("Поиск выключен") end
                paint()
            end,shade,16)
            refreshRows[i]=paint
            paint()
        end
        row(1,"Свободная камера","free")
        row(2,"AutoEat • с 50%","eat")
        row(3,"Тоннель для обломков","tunnel")
        row(4,"Взмах предмета","swing",Build.visual.swings)
        row(5,"Кирка","skin",Build.visual.styles)
        ui.foodLine=label(extra,"",18,278,467,22,14,muted)
    end

    local preview=pane(minePage,"RoutePreview",518,1,435,234)
    label(preview,"Маршрут",18,0,182,50,21,white,false,true)
    local previewStatus=label(preview,"",183,0,230,50,14,accent)
    previewStatus.TextXAlignment=Enum.TextXAlignment.Right
    ui.preview=previewStatus
    local auto=pane(minePage,"SalePanel",518,249,435,194)
    label(auto,"Автоселл",19,2,205,50,21,white,false,true)
    local sellFlip=toggle(auto,363,15)
    local saleTrack=box(auto,"Progress",21,64,318,12,shade,6)
    local saleFill=box(saleTrack,"Fill",0,0,0,12,accent,6)
    local amount=label(auto,"",344,46,80,46,17,white,true)
    label(auto,"Только добыча",20,87,222,38,16)
    label(auto,"Резерв блоков",20,121,222,38,16)
    label(auto,tostring(Build.sale.stack),351,121,70,38,17,white,true,true)
    local saleNote=label(auto,"",20,156,396,28,14,muted)
    local function changeSale()
        if mine.on then stopMine("Настройки продажи изменены") end
        sale.failed=false
        sale.on=not sale.on
        sale.nextCheck=0
        sale.note=sale.on and "Жду добычу" or ""
        sale.paint()
    end
    sale.button=button(auto,"AutoSell","",0,0,435,88,changeSale)
    local sellStats=pane(sellPage,"Sales",1,1,503,442)
    label(sellStats,"Автопродажа",20,0,350,68,23,white,false,true)
    local sellState=label(sellStats,"",20,66,463,52,19,muted)
    local mainSellFlip=toggle(sellStats,431,78)
    button(sellStats,"SaleToggle","",0,60,503,62,changeSale)
    box(sellStats,"Rule",20,126,463,1,rule)
    label(sellStats,"Предметы с выбранных целей",20,141,452,42,18)
    local saleTotal=label(sellStats,"",20,184,462,56,32,white,false,true)
    local totalRail=box(sellStats,"Progress",20,250,463,10,shade,5)
    local totalFill=box(totalRail,"Fill",0,0,0,10,white,5)
    local saleStatus=label(sellStats,"",20,282,455,64,17,muted)
    saleStatus.TextWrapped=true
    button(sellStats,"GoMine","Выбрать руды в AutoMine",20,362,463,56,function() setTab(2) end,shade,17)
    local sellTerms=pane(sellPage,"SaleRules",518,1,435,442)
    label(sellTerms,"Условия продажи",20,0,387,68,22,white,false,true)
    for i,desc in ipairs({
        {"Порог продажи",tostring(Build.sale.threshold).." предметов"},
        {"Резерв блоков",tostring(Build.sale.stack)},
        {"Команда",Build.sale.command},
        {"Инвентарь до запуска","Сохраняется"}
    }) do
        local y=70+(i-1)*67
        box(sellTerms,"Rule",20,y,395,1,rule)
        label(sellTerms,desc[1],20,y,220,67,16)
        local val=label(sellTerms,desc[2],240,y,175,67,16,muted)
        val.TextXAlignment=Enum.TextXAlignment.Right
    end
    local hint=label(sellTerms,"Продаётся только учтённая добыча текущей сессии AutoMine.",20,346,390,72,16,muted)
    hint.TextWrapped=true
    function sale.paint()
        mainSellFlip(sale.on)
        sellState.Text=sale.on and "Включено" or "Выключено"
        sellFlip(sale.on)
        local n=sale.progress and sale.progress() or 0
        amount.Text=n.." / "..Build.sale.threshold
        saleFill.Size=UDim2.fromScale(min(1,n/Build.sale.threshold),1)
        saleNote.Text=sale.note
        saleTotal.Text=amount.Text
        totalFill.Size=saleFill.Size
        saleStatus.Text=sale.note~="" and sale.note or (sale.on and "Ожидание добычи" or "Автопродажа выключена")
    end
    local mapCard=pane(detail,"FullRoute",1,1,652,442)
    label(mapCard,"Весь маршрут",18,0,238,54,21,white,false,true)
    ui.mapTarget=label(mapCard,"",260,0,367,54,16,accent)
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
    for i=0,2 do box(mapCard,"Past",18+i*10,403,6,6,accent,1) end
    label(mapCard,"Пройдено",53,384,100,44,15)
    for i=0,2 do box(mapCard,"Next",157+i*10,403,6,6,hex("FF393F"),1) end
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
    local gainLabel,gainTitle=metric(133,"Подобрано с целей",accent)
    local blocksLabel=metric(210,"Вскопано блоков",white)
    local oreLabel=label(stats,"",20,280,252,28,14,muted)
    local goalTitle=label(stats,"Цель",20,311,60,44,16,white,false,true)

    local function adjust(n) ui.goal=clamp(ui.goal+n,1,999999) mine.paint() end
    local lessGoal=button(stats,"Less","−",78,311,44,44,function() adjust(-1) end,shade,21)
    local moreGoal=button(stats,"More","+",217,311,46,44,function() adjust(1) end,shade,21)
    local target=rect("TextBox",stats,"Goal",123,311,92,44)
    textStyle(target,"512",18,accent,true,true)
    target.ClearTextOnFocus=true

    listen(target.FocusLost,function()
        if ui.session and ui.session.volume then return end
        local n=tonumber(target.Text)
        if n and n%1==0 and n>=1 and n<=999999 then ui.goal=n end
        target.Text=tostring(ui.goal)
        mine.paint()
    end)
    local progress=box(stats,"Track",19,375,247,13,shade,7)
    local filled=box(progress,"Fill",0,0,0,13,accent,7)
    local ratio=label(stats,"",20,393,173,39,16)
    local percent=label(stats,"",198,393,75,39,16,accent,true,true)
    local basePanel=pane(children[6],"Dimensions",1,1,503,442)
    local baseInfo=pane(children[6],"Excavation",518,1,435,442)
    do
        label(basePanel,"Размеры в блоках",20,0,456,62,22,white,false,true)
        local fields={}
        local function set(i,n)
            base.dim(i,n)
            fields[i].Text=tostring(base.size[i])
            if base.paint then base.paint() end
        end
        for i,k in ipairs({"X","Y","Z"}) do
            local y=70+(i-1)*90
            box(basePanel,"Divider",20,y,463,1,rule)
            label(basePanel,k.."   "..({"Ширина","Высота","Длина"})[i],20,y+8,218,40,19)
            label(basePanel,"1 – "..base.maxSize[i],20,y+45,218,31,15,muted)
            button(basePanel,"Less"..k,"−",241,y+17,58,56,function() set(i,base.size[i]-1) end,shade,25)
            local f=rect("TextBox",basePanel,"Size"..k,305,y+17,113,56,glass,7)
            textStyle(f,tostring(base.size[i]),21,white,true,true)
            fields[i]=f
            f.ClearTextOnFocus=true
            listen(f.FocusLost,function() set(i,tonumber(f.Text)) end)
            button(basePanel,"More"..k,"+",425,y+17,58,56,function() set(i,base.size[i]+1) end,shade,25)
        end
        local volume=label(basePanel,"",20,349,460,69,18,muted)
        label(baseInfo,"Раскопка",20,0,390,62,22,white,false,true)
        for i,str in ipairs({"Встань перед стеной с киркой.","Начало — перед тобой, по центру.","X и Z по осям мира, Y от ног вверх.","Пол остаётся на месте."}) do
            label(baseInfo,str,20,61+(i-1)*28,392,28,17,muted)
        end
        local amount=label(baseInfo,"",20,189,390,47,22,white,false,true)
        local track=box(baseInfo,"Progress",20,248,395,10,shade,5)
        local fill=box(track,"Fill",0,0,0,10,white,5)
        local status=label(baseInfo,"",20,269,394,67,17,muted)
        status.TextWrapped=true
        local start=button(header,"BaseToggle","",0,9,218,50,function()
            local ok,err=pcall(base.start)
            if not ok then
                if base.job then stopMine("Ошибка запуска") end
                base.note="Ошибка запуска"
                warn("[LUCID AutoBase] "..tostring(err))
            end
            base.paint()
        end,white,17)
        base.button=start
        button(baseInfo,"BaseRoute","Маршрут",20,358,395,60,openRoute,shade,17)
        function base.paint()
            start.Visible=ui.page==6 or (ui.page==4 and ui.baseRoute==true)
            start.Text=base.retryUntil and "Отмена" or mine.on and (base.job and "Стоп   [H]" or "Стоп AutoMine") or "Запустить"
            start.BackgroundColor3=mine.on and hex("853540") or white
            start.TextColor3=mine.on and white or glass
            for _,f in ipairs(fields) do f.TextEditable=not base.job end
            local d=base.size
            local total=d[1]*d[2]*d[3]
            volume.Text=table.concat(d," × ").."   •   "..total.." блоков"
            amount.Text="Свободно   "..base.done.." / "..total
            fill.Size=UDim2.fromScale(clamp(base.done/total,0,1),1)
            status.Text=base.job and mine.status or base.note
        end
    end
    function mine.paint()
        ui.foodLine.Text=opt.eat and (opt.meal and "Еда • жду подтверждения" or opt.foodNote or "До полной шкалы") or ""
        base.paint()
        local m=mine.on
        local n=ui.page
        mineButton.Visible=n==2 or (n==4 and not ui.baseRoute)
        mineButton.Text=m and "Стоп   [H]" or "Запустить"
        mineButton.BackgroundColor3=m and hex("853540") or accent
        mineButton.TextColor3=m and white or glass
        stopBadge.Visible=m and not panel.Visible
        mapBadge.Visible=m and not panel.Visible
        stopBadge.Text="Стоп  •  "..mine.status
        local pickup=mine.lastPickup
        sale.line.Text=(sale.on or sale.failed) and sale.note or (pickup and os.clock()<pickup.untilTime and pickup.text or "")
        sale.line.Visible=m and not panel.Visible and sale.line.Text~=""
        if base.job then
            sale.line.Text="AutoBase  •  "..base.done.." / "..base.total
            sale.line.Visible=not panel.Visible
        elseif not m and base.notice and os.clock()<base.notice then
            sale.line.Text="AutoBase  •  "..base.note
            sale.line.Visible=not panel.Visible
        end
        sale.paint()
        count.Text=count.Visible and mine.status or ""
        if not count.Visible and (n==2 or n==4) then footer.Text=mine.status end
        local s=ui.session
        local blocks=s and s.blocks or 0
        local t=s and floor((s.ended or os.clock())-s.started) or 0
        clockLabel.Text=string.format("%02d:%02d:%02d",floor(t/3600),floor(t/60)%60,t%60)
        gainLabel.Text=s and s.untracked and "≥ "..s.items or tostring(s and s.items or 0)
        gainTitle.Text=s and s.items>0 and s.items==s.diamonds and "Подобрано алмазов" or "Подобрано с целей"
        blocksLabel.Text=tostring(blocks)
        oreLabel.Text="Из них руды  •  "..(s and s.ores or 0)
        local volume=s and s.volume
        local done=volume and s.empty or blocks
        local goal=volume or ui.goal
        if volume then
            gainLabel.Text=tostring(done)
            gainTitle.Text="Свободно ячеек"
        end
        goalTitle.Text=volume and "Объём" or "Цель"
        lessGoal.Visible=not volume
        moreGoal.Visible=not volume
        target.TextEditable=not volume
        if not target:IsFocused() then target.Text=tostring(goal) end
        local k=min(1,done/goal)
        filled.Size=UDim2.fromScale(k,1)
        ratio.Text=done.." / "..goal
        percent.Text=floor(100*k).."%"
    end
    local sliders={}
    local function adjuster(i,key,titleText,lo,hi,step,get,set,unit)
        local card=box(orePage,key,1,422,517,95,surface,8)
        stroke(card,rule,0)
        if not sprite(card,key,18,16) then label(card,titleText,21,0,270,59,22) end
        local value=label(card,"",300,0,195,59,21,white)
        value.TextXAlignment=Enum.TextXAlignment.Right
        local rail=box(card,"Slider",22,62,473,5,hex("414246"),3)
        local fill=box(rail,"Fill",0,0,1,5,white,3)
        local dot=box(rail,"Thumb",0,-4,13,13,white,7)
        dot.AnchorPoint=Vector2.new(.5,0)
        box(dot,"Center",3,3,7,7,glass,4)
        local function refresh()
            local t=(get()-lo)/(hi-lo)
            fill.Size=UDim2.fromScale(t,1)
            dot.Position=UDim2.new(t,0,0,-4)
            local n=get()
            local suffix=unit
            if i==1 and (n%100<11 or n%100>14) then
                if n%10==1 then suffix=" блок" elseif n%10>=2 and n%10<=4 then suffix=" блока" end
            end
            value.Text=tostring(n)..suffix
        end
        local hit=box(card,"Drag",0,32,517,63)
        hit.Active=true
        listen(hit.InputBegan,function(input)
            if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
            pages.ScrollingEnabled=false
            slide={input=input,update=function(pos)
                local t=clamp((pos.X-rail.AbsolutePosition.X)/max(1,rail.AbsoluteSize.X),0,1)
                local n=clamp(lo+math.round(t*(hi-lo)/step)*step,lo,hi)
                if n~=get() then set(n) sliders[i].refresh() forceRefresh=true end
            end}
            slide.update(input.Position)
        end)
        sliders[i]={card=card,refresh=refresh}
        refresh()
    end
    adjuster(1,"Range","Дальность",12,128,4,function() return radius end,function(n) radius=n end," блоков")
    adjuster(2,"Opacity","Прозрачность",0,100,1,function() return alpha end,function(n) alpha=n end,"%")
    local view=pane(settings,"Display",1,1,503,442)
    label(view,"Подсветка",20,0,350,68,23,white,false,true)
    local function stepper(y,name,lo,hi,step,get,set,unit)
        local f=box(view,"Setting",20,y,463,114)
        label(f,name,0,0,314,40,18)
        local value=label(f,"",343,0,120,40,18,accent)
        value.TextXAlignment=Enum.TextXAlignment.Right
        local rail=box(f,"Slider",66,64,331,7,shade,4)
        local fill=box(rail,"Fill",0,0,1,7,accent,4)
        local dot=box(rail,"Thumb",0,-7,21,21,white,11)
        dot.AnchorPoint=Vector2.new(.5,0)
        local function apply(x)
            set(clamp(lo+math.round((x-lo)/step)*step,lo,hi))
            local t=(get()-lo)/(hi-lo)
            fill.Size=UDim2.fromScale(t,1)
            dot.Position=UDim2.new(t,0,0,-7)
            value.Text=tostring(get())..unit
            for _,s in ipairs(sliders) do s.refresh() end
            forceRefresh=true
        end
        if y==309 then ui.paintLimit=function() apply(get()) end end
        local slider=y==75 and sliders[1] or y==192 and sliders[2]
        if slider then
            local update=slider.refresh
            slider.refresh=function()
                update()
                local t=(get()-lo)/(hi-lo)
                fill.Size=UDim2.fromScale(t,1)
                dot.Position=UDim2.new(t,0,0,-7)
                value.Text=tostring(get())..unit
            end
        end
        local hit=box(f,"Drag",53,43,357,50)
        hit.Active=true
        listen(hit.InputBegan,function(input)
            if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
            pages.ScrollingEnabled=false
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
    stepper(75,"Радиус в блоках",12,128,4,function() return radius end,function(n) radius=n end,"")
    stepper(192,"Прозрачность",0,100,1,function() return alpha end,function(n) alpha=n end,"%")
    stepper(309,"Лимит блоков",32,256,32,function() return limit end,function(n) limit=n end,"")
    local keyboard=pane(settings,"Binds",518,1,435,234)
    label(keyboard,"Клавиши",20,0,300,58,22,white,false,true)
    for i,k in ipairs({"menu","power","stop"}) do
        local y=60+(i-1)*55
        label(keyboard,({"Меню","Подсветка","Стоп добычи"})[i],20,y,220,47,17)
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
    ui.repaintSaved=function()
        for i,o in ipairs(ores) do
            o.paintRow() o.repaint() swatches[i].BackgroundColor3=o.color
        end
        ui.paintLimit()
        fast(ui.loadedFast)
    end
    function perf.paintLight() bright(perf.bright) end
    ui.paintBoost=function() fast(perf.on) end
    fast(perf.on)
    perf.paintLight()
    button(graphics,"Fast","",0,56,435,60,function() setFast(not perf.on) fast(perf.on) end)
    button(graphics,"Light","",0,118,435,62,function() perf.setBright(not perf.bright) end)
    local moving,movedPanel,movedBadge
    local W,H=1091,705
    local function place(obj,x,y)
        local area=root.AbsoluteSize
        local onBadge=obj==badge
        local s=onBadge and badgeScale.Scale or scale.Scale
        local w,h=onBadge and 496 or W,onBadge and (mine.on and 148 or 40) or H
        obj.Position=UDim2.fromOffset(clamp(x,0,max(0,area.X-w*s)),clamp(y,0,max(0,area.Y-h*s)))
    end
    local groups={}
    local function fit(f,x,y,s)
        if not groups[f] then groups[f]=make("UIScale",f,{Scale=1}) end
        groups[f].Scale=s
        f.Position=UDim2.fromOffset(x,y)
    end
    -- Landscape uses the 1672 x 941 reference. Phones in portrait keep the
    -- same control sizes and scroll the ore rows in one column.
    function ui.metrics(x,y,touch)
        local narrow=x<.99*y or (x<655 and y>480)
        local w=narrow and 560 or 1091
        local s=clamp(min(x/1672,y/941),.78,1.3)
        if touch then
            local width=narrow and .88 or .74
            s=min(.87,x*width/w,y*(narrow and .81/850 or .76/515))
        end
        local minH=narrow and 600 or 398
        s=max(.05,min(s,(x-18)/w,(y-55)/minH))
        local b=max(.05,min(touch and min(.65,x*(narrow and .58 or .30)/496) or clamp(x/1672,.87,1.25),(x-22)/496,(y-6)/148))
        local top=touch and 6 or math.ceil(40*b)+27
        local h=max(1,min(narrow and 1300 or 705,floor((y-top-8)/s)))
        if touch then h=min(h,floor(y*(narrow and .83 or .76)/s)) end
        return narrow,w,h,s,b,top
    end
    layout=function()
        local a=root.AbsoluteSize
        if a.X<64 or a.Y<120 then return end
        local touch=Input.TouchEnabled and (not Input.KeyboardEnabled or a.X<920)
        ui.compact=touch
        badge.Visible=not (touch and panel.Visible)
        local narrow,w,h,s,b,top=ui.metrics(a.X,a.Y,touch)
        W,H=w,h
        badgeScale.Scale=b
        scale.Scale=s
        panel.Size=UDim2.fromOffset(w,h)
        overlay.Size=panel.Size
        local inner=w-40
        local navY=narrow and 70 or 0
        local navH=narrow and 60 or 76
        local headerY=navY+navH+5
        move(dock,narrow and 12 or 97,navY,narrow and 536 or 778,navH)
        local starts=narrow and {0,79,177,278,372,440,536} or {0,113,250,391,522,624,778}
        for j,i in ipairs(tabOrder) do
            local tab=tabs[i]
            local tw=starts[j+1]-starts[j]
            tab.glyph.Position=UDim2.fromOffset(floor(tw/2),navH/2)
            move(tab.obj,starts[j],0,tw,navH)
            move(tab.divider,0,(navH-28)/2,1,28)
            tab.divider.Visible=j~=1 or not narrow
            move(lights[i],narrow and 9 or 26,navH-14,tw-(narrow and 18 or 40),3)
            if not groups[tab.glyph] then groups[tab.glyph]=make("UIScale",tab.glyph,{Scale=1}) end
            groups[tab.glyph].Scale=min(narrow and .69 or 1,(tw-5)/max(1,tab.glyph.Size.X.Offset))
        end
        move(head,0,0,narrow and 185 or 97,76)
        move(searchBox,narrow and 248 or 880,16,narrow and 223 or 142,44)
        move(search,51,0,narrow and 160 or 86,44)
        move(pointer.modal,w-61,12,54,52)
        move(header,20,headerY,inner,69)
        move(power,0,0,inner,69)
        move(power:FindFirstChild("Track"),inner-66,21,47,26)
        move(powerHit,0,0,inner,69)
        back.Visible=ui.page==4
        move(title,back.Visible and 56 or 20,0,narrow and 236 or 275,69)
        count.Visible=not narrow and (ui.page==2 or ui.page==4)
        move(mineButton,inner-235,9,218,50)
        move(base.button,inner-235,9,218,50)
        local start=headerY+88
        if touch and ui.page==7 then
            header.Visible=false
            start=headerY+4
        else
            header.Visible=true
        end
        local filter=ui.page==1
        footLine.Visible=not filter
        footer.Visible=not filter
        exit.Visible=ui.page==3
        move(pages,20,start,inner,H-start-(filter and 18 or 54))
        move(footLine,20,H-47,inner,1)
        move(footer,20,H-46,inner-(exit.Visible and 150 or 0),43)
        move(exit,w-164,H-46,144,43)
        local found={}
        for i,r in ipairs(rows) do
            r.row.Visible=query=="" or string.find(r.keywords,query,1,true)~=nil
            if r.row.Visible then found[#found+1]=r end
        end
        empty.Visible=#found==0
        move(empty,0,0,inner,72)
        local perCol=max(1,narrow and #found or math.ceil(#found/2))
        for i,r in ipairs(found) do
            local idx=i-1
            move(r.row,1+floor(idx/perCol)*533,1+(idx%perCol)*82,517,72)
        end
        local after=perCol*82+12
        for i,slider in ipairs(sliders) do
            move(slider.card,narrow and 1 or 1+(i-1)*533,after+(narrow and (i-1)*106 or 0),517,95)
        end
        local heights=narrow and {after+202,1318,995,817,1000,1000} or {after+96,838,487,487,487,487}
        heights[7]=narrow and 988 or 489
        if ui.layoutFocus then ui.layoutFocus(narrow) end
        ui.narrow=narrow
        fit(ui.extra,1,narrow and 995 or 503,narrow and 1.02 or 1.09)
        pages.CanvasSize=UDim2.fromOffset(0,heights[ui.page])
        pages.ScrollBarThickness=heights[ui.page]>pages.Size.Y.Offset and 3 or 0
        for i,c in ipairs(children) do c.Size=UDim2.fromOffset(inner,heights[i]) end
        for _,f in ipairs({picker,view,sellStats,basePanel}) do fit(f,1,1,narrow and 1.02 or 1.09) end
        for _,f in ipairs({preview,keyboard,sellTerms,baseInfo}) do fit(f,narrow and 1 or 568,narrow and 466 or 1,narrow and 1.18 or 1.1) end
        for _,f in ipairs({auto,graphics}) do fit(f,narrow and 1 or 568,narrow and 753 or 269,narrow and 1.18 or 1.1) end
        fit(mapCard,1,1,narrow and .79 or 1.09)
        fit(stats,narrow and 1 or 734,narrow and 364 or 1,narrow and 1 or 1.09)
        stats.Size=UDim2.fromOffset(narrow and 514 or 285,442)
        for _,f in ipairs({clockLabel,gainLabel,blocksLabel}) do
            f.TextXAlignment=narrow and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
            f.Size=UDim2.fromOffset(narrow and 472 or 245,43)
        end
        progress.Size=UDim2.fromOffset(narrow and 472 or 247,13)
        move(percent,narrow and 424 or 198,393,75,39)
        place(panel,movedPanel and panel.Position.X.Offset or math.round((a.X-w*s)/2),
            movedPanel and panel.Position.Y.Offset or math.round(max(top,(a.Y-h*s)/2+4*s)))
        local bx,by=touch and 9 or math.round(25*b),touch and math.round(min(58,a.Y*.14)) or math.round(19*b)
        if not movedBadge and not touch then
            local ok,inset=pcall(function() return GuiService:GetGuiInset() end)
            if ok and inset and inset.Y>by then
                if inset.Y+44*b+6<panel.Position.Y.Offset then by=inset.Y+5 else bx=math.min(320,a.X-496*b) end
            end
        end
        place(badge,movedBadge and badge.Position.X.Offset or bx,movedBadge and badge.Position.Y.Offset or by)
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
    drag(header,panel)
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
        if slide and input==slide.input then slide=nil pages.ScrollingEnabled=true end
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
        if key==Enum.KeyCode.H and not Input:GetFocusedTextBox() and (opt.meal or base.retryUntil) then opt.cancelMeal() base.retryUntil=nil end
        if mine.on and ((key==Enum.KeyCode.H and not Input:GetFocusedTextBox()) or ((key==Enum.KeyCode.W or key==Enum.KeyCode.S
            or key==Enum.KeyCode.A or key==Enum.KeyCode.D or key==Enum.KeyCode.Space) and not Input:GetFocusedTextBox())
            or (press(input) and not (opt.free and not base.job and input.UserInputType==Enum.UserInputType.Touch) and not overUI(input.Position))) then
            stopMine("Ручной стоп")
            return
        end
        if not pointer.focused or GuiService.MenuIsOpen or not screen.Enabled or Input:GetFocusedTextBox()
            or input.UserInputType~=Enum.UserInputType.Keyboard then return end
        if capture then
            if key==Enum.KeyCode.Escape then cancelBind() return end
            if key==Enum.KeyCode.Unknown or key==Enum.KeyCode.H or key==Enum.KeyCode.J or key==Enum.KeyCode.G then return end
            local other=capture=="power" and "menu" or "power"
            if binds[other]==key then bindingButtons[capture].Text="Уже занято" return end
            binds[capture]=key
            cancelBind()
        elseif key==Enum.KeyCode.J and not processed then
            if panel.Visible and ui.page==7 then setOpen(false) else ui.showFocus() end
        elseif key==Enum.KeyCode.G and not processed and ui.toggleAim then ui.toggleAim()
        elseif key==binds.menu then setOpen(not panel.Visible)
        elseif key==binds.power and (not processed or panel.Visible) then toggleEnabled() end
    end)
    local frames,elapsed,lastNet=0,0,-10
    function ui.tick(now,dt)
        if base.notice and now>=base.notice then base.notice=nil mine.paint() end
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
        pages.ScrollingEnabled=true
        pointer.focused=false
        if opt.cancelMeal then opt.cancelMeal() end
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
    listen(Input:GetPropertyChangedSignal("KeyboardEnabled"),layout)
    listen(Input:GetPropertyChangedSignal("TouchEnabled"),layout)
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
            local j=base.job
            if j and base.inside(j,x,y,z) then j.revision+=1 end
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
    if cfg and cfg.BLOCK_SIZE~=B then client.verified=false return "Изменён размер блока" end
    local versionOK=cfg and cfg.GAME_VERSION==Build.version
    if cm and (cm.CHUNK_SIZE~=S or cm.ID_MASK~=MASK or cm.BYTES_PER_VOXEL~=BYTES
        or (cm.index and cm.index(1,2,3)~=1+3*S+2*LAYER)) then client.verified=false return "Формат изменился" end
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
        if different then cache,queue,cursor={},{},1 client.selection=nil client.rebuild=true client.dirty=true end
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
    client.flight=module(folder and folder:FindFirstChild("movement"),Build.focus.flightModule)
    client.shapes=module(sharedFolder,Build.focus.shapesModule)
    client.tools=module(sharedFolder,"EnchantRules")
    for key,mod in pairs(Build.focus.rules) do client[key]=module(sharedFolder,mod) end
    client.feedback=module(folder,Build.focus.feedback)
    client.pose=module(folder,"ViewmodelPose")
    client.heldDisplay=module(folder,"HeldDisplay")
    client.shieldPose=module(folder,"ShieldPose")
    client.verified=versionOK and cm~=nil and cfg.REACH_BLOCKS==Build.reach and reg and reg.ID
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
    if mode=="voxels" and client.verified then
        if world then forgetParts() end
    else refreshParts(now) end
    if #queue~=#jobs then client.dirty=true end
    for k,j in pairs(cache) do if near[k]~=j then client.dirty=true break end end
    queue,cache,cursor=jobs,near,1
end
local function processJobs(now)
    local t=os.clock()
    local budget=(perf.slow or Input.TouchEnabled) and 1 or 2
    for _=1,budget do
        local job=queue[cursor]
        if not job or (not job.replaced and job.stamp>=0 and now-job.stamp<(mine.on and 3.5 or (changed and 20 or 6))) then break end
        local previous=job.hits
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
                job.hits,job.byOre=nil,nil client.rebuild=true client.dirty=true
                cursor+=1
                return
            end
            job.buf,job.replaced=current,nil
            job.hits=scanSlice(job,ids)
        end
        cursor+=1
        job.stamp=now
        if (previous and #previous>0) or #job.hits>0 then client.dirty=true end
        if os.clock()-t>0.0008 then break end
    end
end

-- SmpBarrier p27 and ui.SmpBarrierView.WorldSeams. Coordinates are in blocks.
-- The local strip is conservative. H15 is a label, never a fixed coordinate.
function opt.region()
    local tile=workspace:GetAttribute("OC_SmpTile")
    local grid=workspace:GetAttribute("OC_SmpGrid")
    local dim=api and api.Dimension
    local td=workspace:GetAttribute("OC_SmpTileDim")
    local shift=workspace:GetAttribute("OC_SmpTileShift")
    local prev=opt.bounds
    if tile==nil and grid==nil and not workspace:GetAttribute("OC_SmpBarrier") and not workspace:GetAttribute("OC_SmpCommands") then
        opt.bounds=nil
        return true
    end
    if not dim or type(tile)~="string" or type(grid)~="string" then return false end
    if type(td)~="string" then shift=nil end
    if prev and prev.tile==tile and prev.grid==grid and prev.dim==dim and prev.td==td and prev.shift==shift then return true end
    local x,z=tile:match("^(%-?%d+),(%-?%d+)$")
    local size,strip=grid:match("^[^,]+,[^,]+,[^,]+,[^,]+,([^,]+),([^,]+)")
    x,z,size,strip=tonumber(x),tonumber(z),tonumber(size),tonumber(strip)
    if not x or not z or not size or not strip or math.abs(x)>1e7 or math.abs(z)>1e7
        or size<16 or size>1e8 or strip<0 or strip>=size/2 then return false end
    local scale=dim=="overworld" and 1 or (dim=="volcanic" and client.constants and client.constants.VOLCANIC_COORD_SCALE)
    if type(td)=="string" then
        if td~=dim then return false end
        scale=1
    else
        shift=nil
    end
    if type(scale)~="number" or not (scale>0 and scale<=size) then return false end
    if shift~=nil and (type(shift)~="number" or not (math.abs(shift)<1e7)) then return false end
    local w=size/scale
    local margin=max(2,math.ceil(strip))
    if w<=2*margin then return false end
    local x0,z0=x*w-(shift or 0),z*w-(shift or 0)
    opt.bounds={left=x0,back=z0,width=w,tile=tile,dim=dim,td=td,grid=grid,shift=shift,x=x0+margin,z=z0+margin,
        x1=x0+w-margin,z1=z0+w-margin}
    if prev and mine.on then
        if base.job or farm.on then stopMine("Смена региона") else cancelRoute("Смена региона") end
        return false
    end
    return true
end
function opt.inside(x,z)
    local r=opt.bounds
    return not r or (x>=r.x and z>=r.z and x+1<=r.x1 and z+1<=r.z1)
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
-- Uses the same path planner, primary input, block confirmation and pickup
-- accounting as AutoMine. Farm targets never depend on the marker budget.
function farm.pick(stack,silk)
    if type(stack)~="table" or type(stack.id)~="number" or stack.count~=1 then return false end
    local rules=client.tools
    local tool=rules.MiningTool(stack)
    if not tool or tool.toolType~="pickaxe" then return false end
    local lvl=rules.Level(stack,Build.focus.silk)
    if type(lvl)~="number" or lvl<0 or (silk and lvl<1) or (not silk and lvl~=0) then return false end
    return not silk or client.reg.CanHarvest(farm.id,tool)==true
end
function farm.find(inv,silk)
    if farm.pick(inv.slots[inv.heldSlot],silk) then return inv.heldSlot end
    for i=1,Build.sale.slots do
        if farm.pick(inv.slots[i],silk) then return i end
    end
end
function farm.stop(why)
    farm.note=why or "Остановлено"
    farm.on=false
    farm.pending,farm.waiting,farm.world,farm.state=nil,nil,nil,nil
    farm.attempts={}
end
function farm.begin()
    if mine.on then
        if farm.on then stopMine("Остановлено") else farm.note="Сначала останови AutoMine / AutoBase" end
        return
    end
    if not enabled then toggleEnabled() end
    if not client.verified or not api or not api.IsPending or not client.tools or not client.tools.Level
        or not client.tools.MiningTool or not sale.validInventory() or not client.reg.CanHarvest then
        farm.note="Жду мир, реестр и инвентарь" return
    end
    if sale.on or sale.job or opt.meal or base.retryUntil then farm.note="Сначала выключи AutoSell и заверши другие действия" return end
    local id=client.reg.ID.MobSpawner
    local def=type(id)=="number" and id>0 and id<=MASK and client.reg.Get(id)
    if not def or def.key~="spawner" then farm.note="Не подтверждён MobSpawner" return end
    farm.id=id
    local st=client.state
    local inv=st.Inventory
    if inv.cursor or st.InvPending()~=0 or type(inv.heldSlot)~="number" or inv.heldSlot<1 or inv.heldSlot>Build.sale.hotbar then
        farm.note="Жду свободный инвентарь" return
    end
    if not farm.pick(st.GetHeldStack(),false) then farm.note="Возьми обычную кирку без Silk Touch" return end
    if not farm.find(inv,true) then farm.note="Нет подходящей кирки с Silk Touch" return end
    farm.world,farm.state,farm.dim,farm.seed=api,st,api.Dimension,api.Seed
    farm.on=true farm.note="Поиск" farm.scanned=false farm.candidates={}
    farm.attempts={} farm.total=0 farm.picked=0
    mine.start(false)
end
function farm.nearest(start)
    local best,distance=nil,math.huge
    for _,v in ipairs(farm.candidates) do
        local d=(v.x-start.x)^2+(v.z-start.z)^2+2*(v.y-start.y)^2
        if d<distance and v.id==farm.id and not mine.avoid[key3(v.x,v.y,v.z)] and opt.inside(v.x,v.z)
            and voxel(v.x,v.y,v.z)==v.id then
            best=cell(v.x,v.y,v.z) best.id=v.id distance=d
        end
    end
    return best,false
end
function farm.equip(silk,now)
    local st=client.state
    local inv=st.Inventory
    if farm.pending or inv.cursor or st.InvPending()~=0 then releaseDig() brake() return false end
    if farm.pick(st.GetHeldStack(),silk) then return true end
    releaseDig() brake()
    local slot=farm.find(inv,silk)
    if not slot then stopMine(silk and "Нужна кирка с Silk Touch" or "Нужна обычная кирка") return false end
    local back=inv.heldSlot
    if type(back)~="number" or back<1 or back>Build.sale.hotbar or slot==back or not pointer.focused then
        stopMine("Проверь активный слот") return false
    end
    local bag=slot>Build.sale.hotbar
    local j={silk=silk,slot=bag and back or slot,id=inv.slots[slot].id,since=now}
    if not sale.command(st,bag and "swap" or "select_hotbar",slot,bag and back or nil) then
        stopMine("Смена кирки отклонена") return false
    end
    farm.pending=j
    mine.status=silk and "Беру Silk Touch" or "Возвращаю обычную кирку"
    return false
end
function farm.tick(now)
    local st=client.state
    if farm.world~=api or farm.state~=st or farm.dim~=api.Dimension or farm.seed~=api.Seed or not sale.validInventory()
        or st.Inventory.cursor or farm.id~=client.reg.ID.MobSpawner then stopMine("Мир или инвентарь изменился") return false end
    local pending=farm.pending
    if st.InvPending()~=0 or pending then
        releaseDig() brake()
        farm.waiting=farm.waiting or now
        if now-(pending and pending.since or farm.waiting)>3 then stopMine("Нет подтверждения слота") return false end
        if st.InvPending()~=0 or not pending then return false end
        local held=st.GetHeldStack()
        if st.Inventory.heldSlot~=pending.slot or not held or held.id~=pending.id or not farm.pick(held,pending.silk) then return false end
        farm.pending=nil
        if mine.action then mine.action.since=now end
    end
    farm.waiting=nil
    local a=mine.action
    if not a or a.id~=farm.id then
        if not farm.find(st.Inventory,true) then stopMine("Кирка с Silk Touch недоступна") return false end
        return farm.equip(false,now)
    end
    return true
end
function farm.retry(a,now)
    releaseDig() brake()
    local k=key3(a.p.x,a.p.y,a.p.z)
    if (farm.attempts[k] or 0)>=Build.focus.tries then stopMine("Спавнер остался после 3 попыток") return end
    a.retryAt=now+.45 a.pressed=nil a.aimSince=nil a.since=now
    mine.status="Спавнер остался • повтор"
end
function farm.checkBlock(a,id,now)
    if id~=a.id then
        releaseDig() brake()
        if id~=Build.air or not a.held then cancelRoute("Блок изменился") return false end
        if not a.airAt then a.airAt=now mine.status="Проверяю разрушение" return false end
        if now-a.airAt<.4 then return false end
        farm.total+=1
        farm.attempts[key3(a.p.x,a.p.y,a.p.z)]=nil
        return true
    end
    if a.airAt or (a.pressed and now-a.pressed>7) then
        a.airAt=nil farm.retry(a,now) return false
    end
    return not a.retryAt or now>=a.retryAt
end
function farm.ready(a,now)
    local silk=a.id==farm.id
    local st=client.state
    if st.InvPending()~=0 or st.Inventory.cursor or not farm.pick(st.GetHeldStack(),silk) then
        releaseDig() brake() return false
    end
    if silk and not mine.down then
        local k=key3(a.p.x,a.p.y,a.p.z)
        local n=(farm.attempts[k] or 0)+1
        if n>Build.focus.tries then stopMine("Лимит попыток • проверь спавнер") return false end
        farm.attempts[k]=n a.pressed=now
    end
    return true
end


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
    local dig=full and opt.inside(x,z) and (Build.terrain[k] or (ids[id] and (base.job~=nil or ids[id].mine))) and reg.Breakable(id,false)
    if not opt.inside(x,z) then full=false end
    if farm.on then
        dig=(full and Build.terrain[k] or id==farm.id) and not danger and not falling and opt.inside(x,z) and reg.Breakable(id,false)
    end
    if base.job and not base.inside(base.job,x,y,z) then dig=false end
    return {id=id,danger=danger,falling=falling,floor=full,dig=dig}
end
local function liveTarget(t)
    if farm.on then return t and t.id==farm.id and voxel(t.x,t.y,t.z)==t.id end
    return t and ids[t.id] and ids[t.id].mine and voxel(t.x,t.y,t.z)==t.id
end
local function avoidTarget(now,reason)
    if base.job then stopMine(reason) return end
    local t=mine.target
    if opt.explore then opt.denied[key3(opt.explore.x,opt.explore.y,opt.explore.z)]=now+20 end
    if t then mine.avoid[key3(t.x,t.y,t.z)]=now+2.5 end
    mine.lastReject=reason
    cancelRoute(reason)
    mine.nextPlan,mine.nextAim=now+.03,now+.03
end
local function nearestMine(start,now,tool)
    if farm.on then return farm.nearest(start) end
    local best,distance=nil,math.huge
    local unsuitable=false
    for _,hit in ipairs(client.hits) do
        if hit.id and hit.ore.mine then
            local x,y,z=floor(hit.x),floor(hit.y),floor(hit.z)
            local d=(x-start.x)^2+(z-start.z)^2+2*(y-start.y)^2
            if opt.inside(x,z) and d<distance and not mine.avoid[key3(x,y,z)] and voxel(x,y,z)==hit.id then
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
    if farm.on then return nil end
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

-- Only the live action samples faces. Never multiply the planner's ray budget.
function mine.point(eye,p,id,cached)
    if not eye or not id then return nil end
    local c=center(p)
    local delta=eye-c
    if delta.Magnitude>Build.reach*B then return nil end
    local function hit(v)
        local d=v-eye
        if d.Magnitude<.01 then return nil end
        local r=api.Raycast(eye,d.Unit,Build.reach)
        if r and r.hit and r.vx==p.x and r.vy==p.y and r.vz==p.z and r.blockId==id then return v end
        return nil,r
    end
    if cached and hit(cached) then return cached end
    local point,obstacle=hit(c)
    if point then return point end
    local x,z=clamp(delta.X,-.43*B,.43*B),clamp(delta.Z,-.43*B,.43*B)
    for _,h in ipairs({-.34,0,.34}) do
        point=hit(c+Vector3.new(x,h*B,z))
        if point then return point end
    end
    for _,d in ipairs(dirs) do
        point=hit(c+Vector3.new(d[1]*.4*B,-.32*B,d[2]*.4*B))
        if point then return point end
    end
    return nil,obstacle
end
function mine.firstCut(cuts,eye)
    for _,p in ipairs(cuts) do
        if mine.point(eye,p,voxel(p.x,p.y,p.z)) then return p end
    end
end
function mine.uncover(a,eye,r,tool,now)
    local t=mine.target
    if not t or t.uncovered or not r or not r.hit or r.vx~=t.x or r.vz~=t.z or r.vy~=t.y+1 then return end
    local p=cell(r.vx,r.vy,r.vz)
    if p.x==a.from.x and p.z==a.from.z then return end
    local id=voxel(p.x,p.y,p.z)
    local def=id and client.reg.Get(id)
    if not def or id~=r.blockId or not Build.terrain[def.key] or not canDig(readLive,p)
        or not client.reg.CanHarvest(id,tool) or not mine.point(eye,p,id) then return end
    t.uncovered=true
    mine.path=mine.path or {}
    mine.action={p=p,id=id,from=a.from,cover=true,since=now}
    mine.status="Убираю верхний блок"
    return true
end

function mine.inReach(eye,p,t,faces)
    if not eye or (t.x==p.x and t.z==p.z and t.y<p.y) then return false end
    if faces then return mine.point(eye,t,t.id)~=nil end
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
            local k=key3(x,y,z)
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
        local steps,cuts,goal={},{},nil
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
        local name=base.job and "AutoBase" or mine.seal and "Вода" or mine.collect and "Подбор" or ore and ore.title or ""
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
            local function square(p,size,color,z)
                local u,v=xy(p)
                if u>4 and v>4 and u<scene.w-4 and v<scene.h-4 then bar(scene,u,v,size,size,0,color,z) end
            end
            for _,q in ipairs(trail) do square(q,4,accent,2) end
            for _,q in ipairs(steps) do square(q,7,hex("FF393F"),3) end
            if full and (sx-px)^2+(sy-py)^2>3600 then marker(scene,"start","Старт",sx,sy,accent) end
            for _,cut in ipairs(cuts) do
                local u,v=xy(cut)
                if u>8 and v>8 and u<scene.w-8 and v<scene.h-8 then bar(scene,u,v,10,10,0,hex("FF6862"),4) end
            end
            if goal then
                local u,v=xy(goal)
                if u>10 and v>10 and u<scene.w-10 and v<scene.h-10 then
                    bar(scene,u,v,15,15,0,ore and ore.color or gold,5)
                    if full and (u-px)^2+(v-py)^2>3700 then marker(scene,"goal",name,u,v,accent) end
                end
            end
            local u,v=project(s.facing or Vector3.new(0,0,-1))
            local angle=math.atan2(v-py,u-px)
            for _,a in ipairs({angle+2.52,angle-2.52}) do
                local tx,ty=px+math.cos(angle)*9,py+math.sin(angle)*9
                segment(scene,tx,ty,tx+math.cos(a)*18,ty+math.sin(a)*18,white,5,false,6)
            end
            if full then marker(scene,"here",s.ended and "Финиш" or "Вы",px,py,accent) end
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
    if hit then
        return hit.Instance and hit.Instance.Anchored and hit.Instance.CanCollide
            and hit.Normal.Y>.95 and math.abs(hit.Position.Y-p.y*B)<.10*B
    end
    -- ChunkCollide uses non-queryable boxes. Only the occupied cell can
    -- additionally be verified from an actual grounded character.
    local pos=root.Position
    if floor(pos.X/B)~=p.x or floor(pos.Z/B)~=p.z or not api.HasCollision(pos) then return false end
    local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    return hum and hum.FloorMaterial~=Enum.Material.Air and math.abs(root.AssemblyLinearVelocity.Y)<.15*B
        and same(where(root),p) and standable(readLive,p)
end
local function performDig(a,root,hum,now,dt,tool)
    local p=a.p
    if farm.on and a.id==farm.id and (not same(p,mine.target) or a.explore or a.collect) then stopMine("Посторонний спавнер на пути") return end
    if not opt.inside(p.x,p.z) then avoidTarget(now,"Граница региона") return end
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
    if current==nil then
        releaseDig() brake()
        mine.status="Жду данные блока"
        if now-a.since>12 then avoidTarget(now,"Нет данных о блоке") end
        return
    end
    if farm.on and a.id==farm.id and not farm.checkBlock(a,current,now) then return end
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
        warn("[LUCID v12] За 12 с блок не изменился: "..key3(p.x,p.y,p.z).." id="..tostring(a.id))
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
    if farm.on and a.id==farm.id then
        if not farm.equip(true,now) then return end
        tool=client.tools.MiningTool(client.state.GetHeldStack())
    end
    if not tool or not client.reg.CanHarvest(a.id,tool) then avoidTarget(now,"Смени кирку") return end
    local origin,dir=client.state.AimRay()
    if not origin or not dir or (origin-root.Position).Magnitude>B*2 or (center(p)-origin).Magnitude>B*Build.reach then
        avoidTarget(now,"Вне досягаемости")
        return
    end
    if not aimHit(origin,dir,p,a.id) then
        releaseDig()
        mine.status="Наведение"
        a.aimSince=a.aimSince or now
        if now-a.aimSince>1.6 then avoidTarget(now,"Не навёлся") return end
        if not a.drop and not a.collect then
            local point,hit=mine.point(origin,p,a.id,a.point)
            a.point=point
            if not point and not a.excavate and same(p,mine.target) and not a.cover and mine.uncover(a,origin,hit,tool,now) then return end
        end
        turnTo(origin,dir,p,dt,a.point)
        return
    end
    a.aimSince=nil
    if not safeInput() or hum.Health<=0 or not canDig(readLive,p) or not aimHit(origin,dir,p,a.id)
        or voxel(p.x,p.y,p.z)~=a.id or not mine.validDestination(a) then
        releaseDig()
        return
    end
    local input=client.input
    if input.WandActive or input.SecondaryDown then cancelRoute("Занята рука") mine.nextPlan=now+.25 mine.nextAim=now+.25 return end
    if farm.on and not farm.ready(a,now) then return end
    mine.status=farm.on and a.id==farm.id and "Спавнер • Silk Touch" or (ids[a.id] and "Добыча" or "Проход")
    if not mine.down then
        if input.PrimaryDown then stopMine("Ручной ввод") return end
        if not a.excavate then
            sale.observe(now,true)
            local track=not a.collect and not a.explore and same(a.p,mine.target)
            a.focus=track==true
            if farm.on and track and a.id==farm.id then
                local item=client.items.ID and client.items.ID.MobSpawner
                if item then a.expected={[item]=1} end
            else sale.arm(a,tool,track) end
            if track and not a.pickup then mine.capturePickup(a) end
        end
        if a.drop then a.startY=root.Position.Y end
        a.held=true
        mine.input=input
        mine.previousSource=input.PrimarySource
        mine.down=true
        input.PrimarySource="mouse"
        input.PrimaryDown=true
        input.PrimaryPressed:Fire()
    elseif not input.PrimaryDown then
        if farm.on and a.id==farm.id then farm.retry(a,now) return end
        avoidTarget(now,"Ввод прерван")
    end
end
local function performWalk(a,root,hum,now)
    local p=a.p
    if not opt.inside(p.x,p.z) then avoidTarget(now,"Граница региона") return end
    local target=center(p)
    local dir=Vector3.new(target.X-root.Position.X,0,target.Z-root.Position.Z)
    local distance=dir.Magnitude/B
    if not a.closest or distance<a.closest-.04 then
        a.closest,a.progress=distance,now
    end
    if now-a.since>2.6 or distance>1.8 or now-a.progress>.85 then
        if not a.excavate and not a.explore and distance<=1.8 and same(where(root),a.from) and not mine.blocked then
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
        or (not a.collect and not a.explore and not a.stair and not canDig(readLive,mine.target)) then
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
    if arrived and not a.collect and not a.explore and not a.excavate and not ahead and not goal(p,mine.target) and p.y==a.from.y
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
        -- Align with the current grid edge. Do not pan to the next turn or
        -- the distant ore until the walk ends. Digging has its own live ray.
        local heading=Vector3.new(p.x-a.from.x,0,p.z-a.from.z)
        if heading.Magnitude>.01 then
            turnTo(eye,look,p,min(.04,perf.dt),eye+heading*B)
        end
    end
end
-- Continue on the chosen horizontal heading, one verified step at a time.
function opt.heading()
    if opt.forward or (not farm.on and (not opt.tunnel or not keys.ancient_debris.mine)) then return end
    local _,v=client.state.AimRay()
    if not v or v.X^2+v.Z^2<.0001 then return end
    if math.abs(v.X)>math.abs(v.Z) then opt.forward={math.sign(v.X),0}
    else opt.forward={0,math.sign(v.Z)} end
end
function opt.checkExplore(a)
    local p=a.explore
    if not p or not opt.inside(p.x,p.z) or (not farm.on and (not opt.tunnel or not keys.ancient_debris.mine
        or api.Dimension~="volcanic")) or not same(mine.target,p) then return false end
    local cuts={}
    if not transition(readLive,a.from,p,a.from,cuts) then return false end
    if a.walk then return #cuts==0 end
    for _,q in ipairs(cuts) do if same(q,a.p) then return true end end
    return false
end
function opt.exploreStep(start,root,hum,now,dt,tool)
    local f=opt.forward
    if not f or (not farm.on and (not opt.tunnel or not keys.ancient_debris.mine or api.Dimension~="volcanic")) then return false end
    if farm.on and not farm.scanned then mine.status="Проверяю чанки" return true end
    local x,z=f[1],f[2]
    local eye=client.state.AimRay()
    local order={{x,z},{-z,x},{z,-x}}
    for _,d in ipairs(order) do
        local p=cell(start.x+d[1],start.y,start.z+d[2])
        local k=key3(p.x,p.y,p.z)
        if opt.inside(p.x,p.z) and now>=(opt.denied[k] or 0) then
            local cuts={}
            local ok=transition(readLive,start,p,start,cuts)
            for _,q in ipairs(cuts) do
                local id=voxel(q.x,q.y,q.z)
                local def=id and client.reg.Get(id)
                if not def or not Build.terrain[def.key] or not client.reg.CanHarvest(id,tool) then ok=false break end
            end
            local cut=ok and mine.firstCut(cuts,eye)
            if ok and (cut or #cuts==0) then
                p.cuts=cuts
                opt.forward,opt.explore=d,p
                mine.origin,mine.target,mine.path=start,p,{p}
                mine.action={p=cut or p,id=cut and voxel(cut.x,cut.y,cut.z),walk=not cut,
                    explore=p,from=start,since=now}
                if cut then performDig(mine.action,root,hum,now,dt,tool)
                else performWalk(mine.action,root,hum,now) end
                mine.status=(farm.on and "Поиск спавнера • " or "Поиск обломков • ")..mine.status
                return true
            end
        end
    end
    mine.status="Нет безопасного прохода"
    mine.nextPlan,mine.nextAim=now+.25,now+.25
    return true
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
        local focus=entry and entry.untilTime>=now and entry.focus or 0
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
        if farm.on then
            -- A spawner can carry mob metadata. sale.plain deliberately ignores such stacks.
            local id=client.items.ID and client.items.ID.MobSpawner
            if not id then return end
            local count=0
            for i=1,Build.sale.slots do
                local s=st.Inventory.slots[i]
                if s and s.id==id and type(s.count)=="number" and s.count%1==0 and s.count>=1 and s.count<=Build.sale.stack then
                    count+=s.count
                end
            end
            return {[id]=count}
        end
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
        if a.explore then return opt.explore==a.explore and opt.checkExplore(a) end
        if a.excavate then
            local j,t=base.job,mine.target
            if not base.valid(j) or not t or not base.inside(j,t.x,t.y,t.z)
                or voxel(t.x,t.y,t.z)~=t.id or not base.allowed(j,a.from) then return false end
            if a.walk then return base.allowed(j,a.p) end
            return same(a.p,t) and a.id==t.id and (not a.drop or t.y==j.level-1 and t.y>=j.y)
        end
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

-- Build a narrow rising passage out of solid material in the selection.
-- Keep its supports until the upper level is clear, then mine down one layer.
do
    local function ramp(j,p)
        local rise=j.y1-j.y-Build.reach
        if rise<=0 then return {} end
        local route,used={},{}
        local budget=128
        local function extend(a,i)
            if i>rise+1 then return true end
            if budget<=0 then return false end
            budget-=1
            for _,d in ipairs(dirs) do
                local b=cell(a.x+d[1],j.y+i-1,a.z+d[2])
                local k=key3(b.x,0,b.z)
                if base.inside(j,b.x,b.y,b.z) and not used[k] then
                    local ground=readLive(b.x,b.y-1,b.z)
                    if ground and ground.floor and not ground.danger and not ground.falling then
                        local ok=true
                        for h=0,2 do
                            local q=cell(b.x,b.y+h,b.z)
                            local v=readLive(q.x,q.y,q.z)
                            if not v or not safeSpace(readLive,q.x,q.y,q.z) or (not v.air and not canDig(readLive,q)) then ok=false break end
                        end
                        if ok then
                            used[k],route[i]=true,b
                            if extend(b,i+1) then return true end
                            used[k],route[i]=nil,nil
                        end
                    end
                end
            end
            return false
        end
        if extend(p,1) then return route end
        return {}
    end
    function base.climb(j,p,root,hum,now,dt,tool)
        if not j.ramp then j.ramp,j.rampIndex=ramp(j,p),1 end
        local b=j.ramp[j.rampIndex]
        if not b then return false end
        local cuts={}
        local ok=transition(readLive,p,b,{x=j.entry.x,y=j.y-2,z=j.entry.z},cuts)
        if not ok then stopMine("Нет опоры для ступени") return true end
        local eye=client.state.AimRay()
        if #cuts>0 then
            local q=mine.firstCut(cuts,eye)
            if not q or not base.inside(j,q.x,q.y,q.z) then stopMine("Ступень закрыта") return true end
            q.id=voxel(q.x,q.y,q.z)
            mine.target,mine.origin,mine.path=q,p,{}
            mine.action={p=q,id=q.id,excavate=true,from=p,since=now}
            performDig(mine.action,root,hum,now,dt,tool)
        else
            b.id,b.cuts=Build.air,{}
            mine.target,mine.origin,mine.path=b,p,{b}
            mine.action={p=b,walk=true,stair=true,excavate=true,from=p,since=now}
            performWalk(mine.action,root,hum,now)
        end
        return true
    end
    function base.descend(j,p,root,hum,now,dt,tool)
        local q=cell(p.x,p.y-1,p.z)
        if not base.inside(j,q.x,q.y,q.z) or not transition(readLive,p,q,q) then return false end
        q.id=voxel(q.x,q.y,q.z)
        q.cuts={}
        mine.target,mine.origin,mine.path=q,p,{q}
        mine.action={p=q,id=q.id,excavate=true,from=p,since=now,drop=true,tool=tool}
        performDig(mine.action,root,hum,now,dt,tool)
        return true
    end
end

-- Visit open cells on the active level. Plan from the nearest reachable
-- stance. Never ask the general tunnel planner to dig towards a base target.
do
    local function survey(j,pause)
        local empty=0
        local revision=j.revision
        for z=j.z,j.z1 do
            for x=j.x,j.x1 do
                for y=j.y,j.y1 do
                    local id=voxel(x,y,z)
                    if id==nil then return nil,"Нет данных о блоках" end
                    if id==Build.air then empty+=1 end
                    pause()
                end
            end
        end
        if j.revision~=revision then return nil,"Область меняется" end
        base.done=empty
        ui.session.empty=empty
        return empty==j.total
    end
    local function search(j,start,eye,tool)
        local stamp,ops=os.clock(),0
        local function pause()
            ops+=1
            if ops>=120 or os.clock()-stamp>.0014 then
                coroutine.yield()
                ops,stamp=0,os.clock()
            end
        end
        if not j.scanned or base.done>=j.total then
            local empty,why=survey(j,pause)
            if empty==nil then return nil,why end
            j.scanned=true
            if empty then return nil,"Проверка",true end
        end
        local memo={}
        local function read(x,y,z)
            local key=key3(x,y,z)
            if memo[key]==nil then
                memo[key]=readLive(x,y,z) or false
                pause()
            end
            return memo[key] or nil
        end
        local queue={{p=start}}
        local seen={[key3(start.x,start.y,start.z)]=true}
        local reason="Нет безопасного прохода"
        local offset=eye.Y-start.y*B
        local index=1
        while index<=#queue and index<=j.total+1 do
            local node=queue[index]
            local p=node.p
            local from=index==1 and eye or Vector3.new((p.x+.5)*B,p.y*B+offset,(p.z+.5)*B)
            index+=1
            -- Check adjacent columns before working straight overhead.
            for d=1,#dirs+1 do
                local dir=dirs[d]
                local x,z=p.x+(dir and dir[1] or 0),p.z+(dir and dir[2] or 0)
                if base.inside(j,x,j.y,z) then
                    for y=min(j.y1,p.y+Build.reach+1),j.level,-1 do
                        local v=read(x,y,z)
                        if v and not v.air then
                            local t=cell(x,y,z)
                            t.id=v.id
                            if not v.dig or not canDig(read,t) then
                                reason="Опасный или защищённый блок"
                            elseif not client.reg.CanHarvest(v.id,tool) then
                                reason="Нужна другая кирка"
                            elseif mine.inReach(from,p,t,same(p,start)) then
                                local path={}
                                while node.prev do
                                    local step=node.p
                                    step.cuts={}
                                    path[#path+1]=step
                                    node=node.prev
                                end
                                return {path=path,target=t}
                            end
                            pause()
                        end
                    end
                end
                if dir then
                    local nextPos=cell(x,j.level,z)
                    local k=key3(x,j.level,z)
                    if not seen[k] and base.allowed(j,nextPos) and standable(read,nextPos) then
                        seen[k]=true
                        queue[#queue+1]={p=nextPos,prev=node}
                    end
                end
            end
            pause()
        end
        local empty,why=survey(j,pause)
        if empty==false and j.level==j.y and j.y1-j.level>Build.reach then
            reason="Верх недоступен • нужны ступени внутри области"
        end
        return nil,why or reason,empty
    end
    function base.valid(j)
        return j and j.api==api and j.dimension==api.Dimension and j.seed==api.Seed
            and j.char==player.Character and j.state==client.state and j.input==client.input
    end
    function base.start(retry)
        if not retry and base.retryUntil then base.retryUntil=nil base.note="Отменено" return end
        if mine.on then stopMine("Ручной стоп") return end
        if not supported() then
            tryResolve(os.clock())
            if not supported() then base.note="Жду данные мира и реестр" return end
        end
        if mine.on or not alive then return end
        local char=player.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        local p
        if not opt.region() then base.note="Жду границы региона" return end
        if not root or not hum or hum.Health<=0 then base.note="Жду персонажа" return end
        p=where(root)
        if not p then
            if not opt.inside(floor(root.Position.X/B),floor(root.Position.Z/B)) then
                base.retryUntil=nil base.note="Отойди от границы региона" return
            end
            base.retryUntil=base.retryUntil or os.clock()+2
            base.note="Проверяю пол и свободное место"
            return
        end
        if hum.FloorMaterial==Enum.Material.Air or not physicalFloor(root,p) then
            base.note="Жду подтверждения опоры"
            base.retryUntil=base.retryUntil or os.clock()+2
            return
        end
        base.retryUntil=nil
        local eye,look=client.state.AimRay()
        local j=eye and base.bounds(p,look,base.size)
        if not j then base.note="Посмотри прямо перед собой" return end
        if not opt.inside(j.x,j.z) or not opt.inside(j.x1,j.z1) then base.note="Область пересекает границу региона" return end
        if j.y<1 or j.y1>=Build.tallHeight-1 then base.note="За границей мира" return end
        local tool=client.tools.MiningTool(client.state.GetHeldStack())
        if not tool or tool.toolType~="pickaxe" then base.note="Возьми кирку" return end
        if not enabled then toggleEnabled() end
        j.api,j.dimension,j.seed,j.char,j.state,j.input=api,api.Dimension,api.Seed,char,client.state,client.input
        j.revision=0
        j.level=j.y
        base.job,base.done,base.total=j,0,j.total
        base.note="Проверяю область"
        mine.start(true)
    end
    function base.step(root,hum,now,dt)
        local j=base.job
        if not base.valid(j) then stopMine("Мир или персонаж изменился") return end
        local active=mine.action
        if active and active.drop and (active.landing or api.IsPending(active.p.x,active.p.y,active.p.z)
            or voxel(active.p.x,active.p.y,active.p.z)~=active.id) then
            performDig(active,root,hum,now,dt,active.tool)
            if active.landing and not mine.action and mine.on then
                j.level=active.p.y
                j.scanned=false
                cancelRoute("Следующий слой")
            end
            return
        end
        if active and active.stair and active.jumped and hum.FloorMaterial==Enum.Material.Air then
            if now-active.since>2 then stopMine("Не удалось подняться") return end
            local d=center(active.p)-root.Position
            local v=Vector3.new(d.X,0,d.Z)
            if v.Magnitude>.07*B and standable(readLive,active.p) and safeInput() then
                mine.walk=hum hum:Move(v.Unit*min(1,v.Magnitude/B*3),false)
            else brake() end
            return
        end
        if hum.FloorMaterial==Enum.Material.Air or math.abs(root.AssemblyLinearVelocity.Y)>B*2 then
            releaseDig() brake()
            j.airSince=j.airSince or now
            mine.status="Жду приземления"
            if now-j.airSince>1.5 then stopMine("Потеря опоры") end
            return
        end
        j.airSince=nil
        local tool=client.tools.MiningTool(client.state.GetHeldStack())
        if not tool or tool.toolType~="pickaxe" then stopMine("Возьми кирку") return end
        local p=where(root)
        if not base.allowed(j,p) or not physicalFloor(root,p) then
            releaseDig() brake()
            j.floorSince=j.floorSince or now
            mine.status="Жду опору"
            if now-j.floorSince>2 then stopMine("Нет безопасной опоры") end
            return
        end
        j.floorSince=nil
        if mine.action then
            local a=mine.action
            if a.walk then
                if not performWalk(a,root,hum,now) then return end
                if a.stair then
                    j.level=p.y
                    j.rampIndex+=1
                    cancelRoute("Подъём")
                    return
                end
            else
                performDig(a,root,hum,now,dt,tool)
                if not mine.on or mine.action then return end
                if voxel(a.p.x,a.p.y,a.p.z)==Build.air then
                    base.done=min(j.total,base.done+1)
                    ui.session.empty=base.done
                end
                cancelRoute("Проверяю область")
                return
            end
        end
        if not mine.target then
            if base.climb(j,p,root,hum,now,dt,tool) then return end
            if now<(j.nextSurvey or 0) then return end
            if not j.search then
                local eye=client.state.AimRay()
                if not eye then stopMine("Нет прицела") return end
                j.origin=p
                j.search=coroutine.create(function() return search(j,p,eye,tool) end)
                mine.status="Проверяю область"
            end
            if not same(p,j.origin) then j.search=nil return end
            local ok,result,why,empty=coroutine.resume(j.search)
            if not ok then error(result) end
            if coroutine.status(j.search)~="dead" then return end
            j.search=nil
            if not result then
                if why=="Нет данных о блоках" or why=="Область меняется" then
                    j.waitUntil=j.waitUntil or now+6
                    if now<j.waitUntil then j.nextSurvey=now+.2 mine.status=why return end
                end
                if empty then
                    if j.confirmed==j.revision then stopMine("Раскопка завершена") return end
                    j.confirmed=j.revision
                    return
                end
                if j.level>j.y and empty==false and base.descend(j,p,root,hum,now,dt,tool) then return end
                stopMine(why or "Область недоступна")
                return
            end
            j.confirmed,j.waitUntil=nil,nil
            mine.target,mine.path,mine.origin=result.target,result.path,p
        end
        local t=mine.target
        if not same(p,mine.origin) or not base.inside(j,t.x,t.y,t.z) or voxel(t.x,t.y,t.z)~=t.id then
            cancelRoute("Путь изменён") return
        end
        local step=mine.path[#mine.path]
        if step then
            if not base.allowed(j,step) then stopMine("Граница раскопки") return end
            mine.action={p=step,from=p,walk=true,since=now,excavate=true}
            performWalk(mine.action,root,hum,now)
        elseif mine.inReach(client.state.AimRay(),p,t,true) and canDig(readLive,t) then
            j.missed=0
            mine.action={p=t,id=t.id,from=p,since=now,excavate=true}
            performDig(mine.action,root,hum,now,dt,tool)
        else
            j.missed=(j.missed or 0)+1
            if j.missed>=3 then stopMine("Нет прямой видимости") return end
            cancelRoute("Проверяю видимость")
        end
    end
end

local function stepMine(dt)
    local now=os.clock()
    if not opt.region() then
        if farm.on then stopMine("Проверь границы региона") return end
        if base.job then stopMine("Проверь границы региона") else cancelRoute("Жду границы региона") end
        return
    end
    if not supported() then
        if base.job then stopMine("Данные мира недоступны") return end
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
            warn("[LUCID v12] "..why.." | "..mode.." | "..tostring(issue or "OpenCraft")..
                " | registry="..tostring(client.verified==true)..
                " | aim="..tostring(client.state and client.state.AimRay~=nil)..
                " | input="..tostring(client.input~=nil))
        end
        mine.status=why
        tryResolve(now)
        return
    end
    mine.waitApi=nil
    if farm.on and (panel.Visible or sale.on) then stopMine("Остановлено • меню или AutoSell") return end
    if not safeInput() then
        if base.job and (player:GetAttribute("OC_CameraMode") or 0)~=Build.first then stopMine("Нужен вид от 1-го лица") return end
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
        if base.job then stopMine("Нет опоры") return end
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
    if base.job then base.step(root,hum,now,dt) return end
    if farm.on and not mine.seal and not farm.tick(now) then return end
    if not farm.on and mine.water(root,now,dt) then return end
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
    opt.heading()
    if opt.explore and not mine.action then cancelRoute() end
    if mine.target and not liveTarget(mine.target) then cancelRoute() end
    if mine.plan and not mine.advancePlan(now) then return end
    local start=where(root)
    if not start or not physicalFloor(root,start) then
        if not opt.inside(floor(root.Position.X/B),floor(root.Position.Z/B)) then
            cancelRoute("Край региона • отойди от границы")
        else cancelRoute("Лава / нет пола") end
        mine.nextPlan,mine.nextAim=now+.2,now+.2
        return
    end
    if mine.origin and not same(start,mine.origin) then cancelRoute() end
    if mine.target and not opt.inside(mine.target.x,mine.target.z) then cancelRoute("Граница региона") end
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
            if not wrongTool and opt.exploreStep(start,root,hum,now,dt,tool) then return end
            mine.status=wrongTool and "Смени кирку" or (next(mine.avoid) and mine.lastReject) or (farm.on and "Посмотри вдоль тоннеля" or "Ищу руду")
            mine.nextPlan=now+.10
            return
        end
        mine.target=target
        if farm.on and mine.inReach(client.state.AimRay(),start,target,true) then
            mine.origin=start mine.path={}
        else planRoute(start) end
    end
    if mine.plan and not mine.advancePlan(now) then return end
    local nextCell=mine.path[#mine.path]
    local dig
    local eye=client.state.AimRay()
    if mine.inReach(eye,start,mine.target,true) then
        mine.path={}
        dig=mine.target
    elseif nextCell then
        local cuts={}
        local cost,work=transition(readLive,start,nextCell,mine.target,cuts)
        if not cost then avoidTarget(now,"Нет обхода") return end
        dig=work and (mine.firstCut(cuts,eye) or work)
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
-- ClientState.UseStack and Stats; use the same local input and inventory
-- actions as the water and sale jobs. Only plain, ordinary food is eligible.
do
    local foods={apple=true,bread=true,cooked_beef=true,cooked_pork=true,cooked_chicken=true,
        cooked_mutton=true,cooked_rabbit=true,cooked_salmon=true,cooked_cod=true,carrot=true,
        baked_potato=true,melon_slice=true,cookie=true}
    local function release(j)
        if j and j.pressed then
            j.pressed=false
            j.input.SecondaryDown=false
            j.input.SecondaryReleased:Fire()
        end
    end
    local function clear(now,msg)
        local j=opt.meal
        if j then
            release(j)
            local a=mine.action
            if a and a==j.action then
                local t=now-j.started
                a.since+=t
                if a.progress then a.progress+=t end
                if a.aimSince then a.aimSince+=t end
            end
        end
        opt.meal=nil
        opt.foodNote=msg
        opt.checkFood=now+(msg and 3 or .2)
        if msg then opt.filling=nil end
    end
    local function back(j,now,msg)
        release(j)
        if j.slot==j.back and not j.bag then clear(now,msg) return end
        j.phase,j.untilTime,j.message="back",now+4,msg
    end
    function opt.cancelMeal()
        opt.filling=nil
        local j=opt.meal
        if j and j.phase~="restore" and j.phase~="back" then back(j,os.clock(),"Пауза") end
    end
    local function ready(st)
        return alive and pointer.focused and screen.Enabled and not GuiService.MenuIsOpen and not Input:GetFocusedTextBox()
            and not st.IsMenuOpen() and not st.GameInputBlocked()
    end
    function opt.food(now)
        local st,inp,j=client.state,client.input,opt.meal
        if not j and (not opt.eat or now<(opt.checkFood or 0) or sale.job or mine.seal or mine.collect
            or (mine.action and (mine.action.drop or mine.action.stair or mine.action.walk)) or base.retryUntil) then return end
        if not sale.validInventory() or not inp or not client.verified or not api or not api.Raycast or not st.AimRay or not st.IsMenuOpen or not st.GameInputBlocked
            or not inp.SecondaryReleased or not inp.SecondaryPressed or not st.Stats then
            if j then clear(now,"Нет данных еды") else opt.checkFood=now+1 opt.foodNote="Жду данные еды" end
            return
        end
        local inv,stats=st.Inventory,st.Stats
        local n,cap=stats.hunger,stats.maxHunger
        local char=player.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        if j and (st~=j.state or char~=j.char or inp~=j.input) then clear(now,"Смена персонажа") return end
        if not hum or hum.Health<=0 or stats.dead or type(n)~="number" or type(cap)~="number" or
            not (n>=0 and n<=cap and cap>0 and cap<math.huge) or not ready(st) then
            opt.cancelMeal()
            return false
        end
        if not j then
            opt.checkFood=now+.2
            if mine.on and (not enabled or mine.flooded) then return end
            if n>=cap then opt.filling=nil opt.foodNote=nil return end
            if not opt.filling and n>cap*.5 then return end
            if st.InvPending()~=0 or inv.cursor or inp.SecondaryDown or (inp.PrimaryDown and not mine.down)
                or inp.WandActive or hum.FloorMaterial==Enum.Material.Air or panel.Visible then return end
            local best,score
            for i=1,Build.sale.slots do
                local item=inv.slots[i]
                local d=sale.plain(item) and client.items.Get(item.id)
                if d and foods[d.key] and d.category=="food" and type(d.hunger)=="number" and d.hunger>0 then
                    local rank=min(cap-n,d.hunger)*100-math.abs(cap-n-d.hunger)+(i<=Build.sale.hotbar and 10 or 0)
                    if not score or rank>score then best,score=i,rank end
                end
            end
            if not best then opt.foodNote="Нет подходящей еды" opt.checkFood=now+2 return end
            local old=inv.heldSlot
            if type(old)~="number" or old<1 or old>Build.sale.hotbar or old%1~=0 then return end
            local stack=inv.slots[best]
            local bag=best>Build.sale.hotbar and best or nil
            j={started=now,action=mine.action,char=char,state=st,input=inp,slot=bag and old or best,
                back=old,bag=bag,tool=inv.slots[old] and inv.slots[old].id,id=stack.id,count=stack.count,
                phase="equip",untilTime=now+3,ready=now+.12}
            releaseDig() brake()
            opt.meal,opt.filling,opt.foodNote=j,true,nil
            if best~=old and not sale.command(st,bag and "swap" or "select_hotbar",best,bag and old) then
                clear(now,"Не выбрал еду") return
            end
            return true
        end
        mine.status="Еда • "..n.." / "..cap
        if not opt.eat then opt.cancelMeal() if not opt.meal then return end end
        if now>j.untilTime then
            if j.phase=="back" or j.phase=="restore" then clear(now,"Проверь слот") return end
            back(j,now,"Нет подтверждения еды")
            return true
        end
        if inv.cursor or st.InvPending()~=0 or now<j.ready then return true end
        local active=inv.slots[j.slot]
        local function original(slot) return (inv.slots[slot] and inv.slots[slot].id)==j.tool end
        if j.phase=="restore" or j.phase=="back" then
            if inv.heldSlot==j.back and original(j.back) and (not j.bag or not active or active.id~=j.id) then
                clear(now,j.message) return true
            end
            if j.phase=="restore" then return true end
            if inv.heldSlot~=j.slot or not original(j.bag or j.back) or (active and (active.id~=j.id or active.count>j.count)) then
                clear(now,"Слот изменён") return true
            end
            if sale.command(st,j.bag and "swap" or "select_hotbar",j.bag or j.back,j.slot) then
                j.phase,j.ready="restore",now+.12
            else clear(now,"Проверь слот") end
            return true
        end
        if inv.heldSlot~=j.slot or (active and active.id~=j.id) then clear(now,"Слот изменён") return true end
        if j.phase=="use" then
            if n>j.before or not active or active.count<j.count or not inp.SecondaryDown then
                release(j)
                j.phase,j.ready,j.untilTime="confirm",now+.12,now+2
            end
            return true
        end
        if j.phase=="confirm" then
            if n>j.before then
                if n>=cap then opt.filling=nil end
                back(j,now)
            end
            return true
        end
        if n>=cap or not sale.match(st.GetHeldStack(),j.id,j.count) or inp.PrimaryDown or inp.SecondaryDown or inp.WandActive then
            back(j,now) return true
        end
        local eye,dir=st.AimRay()
        local ray=eye and dir and api.Raycast(eye,dir,Build.reach)
        if not ray or (ray.hit and not Build.terrain[(client.reg.Get(ray.blockId) or {}).key] and not ids[ray.blockId]) then
            back(j,now,"Отведи прицел от предмета") return true
        end
        j.phase,j.before,j.untilTime,j.pressed="use",n,now+4,true
        inp.SecondaryDown=true
        inp.SecondaryPressed:Fire()
        return true
    end
end

local function startMine(excavate)
    base.notice=nil
    mine.char=nil
    opt.forward,opt.explore,opt.denied=nil,nil,{}
    mine.lastPickup=nil
    mine.owner,mine.params=nil,nil
    mine.reported=nil
    mine.started=os.clock()
    ui.begin(mine.started)
    if excavate then ui.session.volume=base.total ui.session.empty=0 end
    mine.nextWater,mine.retryWater=0,0
    if not excavate and not farm.on then sale.begin() end
    mine.nextPlan=0
    mine.nextAim=0
    mine.on=true
    client.dirty=true
    forceRefresh=true
    mine.status=excavate and "Проверяю область" or farm.on and "Поиск спавнеров" or "Ищу руду"
    mine.paint()
    setOpen(false)
end
mine.start=startMine
pcall(function()
    client.invertY=UserSettings():GetService("UserGameSettings"):GetCameraYInvertValue()==-1 and -1 or 1
end)
-- Local display only. Restore the controller's pose before it handles the
-- next input. Mining still depends on the real ClientState.AimRay.
do
    local v={}
    local early,late=pointer.step.."_Restore",pointer.step.."_Present"
    local function restore()
        if v.cam and v.cam.Parent and v.cam.CFrame==v.shown then v.cam.CFrame=v.original end
        v.cam,v.shown,v.original=nil,nil,nil
        if v.item and v.item.Parent and v.item:GetPivot()==v.written then v.item:PivotTo(v.before) end
        v.item,v.before,v.written=nil,nil,nil
    end
    local function remove()
        if v.reset then v.reset() end
    end
    function opt.stop()
        restore()
        v.yaw,v.pitch,v.camera=nil,nil,nil
        base.retryUntil=nil
        opt.cancelMeal()
    end
    function opt.close()
        Run:UnbindFromRenderStep(early)
        Run:UnbindFromRenderStep(late)
        opt.stop()
        if opt.meal and opt.meal.phase=="back" then
            opt.meal.ready=0
            opt.food(os.clock())
        end
        remove()
    end
    local function free()
        return ui.auraFree or opt.free and mine.on and not base.job and not panel.Visible and safeInput()
    end
    function ui.endAuraView()
        v.yaw,v.pitch,v.camera=nil,nil,nil
    end
    function opt.capture()
        if not free() then v.yaw,v.camera=nil,nil return end
        local c=workspace.CurrentCamera
        local look=client.look
        if not c or not look or not look.Mul then v.yaw=nil return end
        if v.camera~=c or not v.yaw then
            local d=c.CFrame.LookVector
            v.yaw,v.pitch,v.camera=math.atan2(-d.X,-d.Z),math.asin(clamp(d.Y,-1,1)),c
        end
        local settings=client.state.Settings or {}
        local x,y=0,0
        if Input.MouseEnabled and look.MouseDegrees then
            local m=Input:GetMouseDelta()
            local dx,dy=look.MouseDegrees(m.X,m.Y)
            local k=look.Mul(settings.lookMouseMul)
            x,y=dx*k,dy*k
        end
        local touch=client.input and client.input.TouchLookDelta
        if touch and touch.Magnitude>0 and touch~=mine.delta and touch~=ui.auraDelta and look.TouchDegrees then
            local dx,dy=look.TouchDegrees(touch.X,touch.Y,v.pitch)
            local k=look.Mul(settings.lookTouchMul)
            x,y=x+dx*k,y+dy*k
        end
        v.yaw-=math.rad(x)*(settings.invertMouseX and -1 or 1)
        v.pitch=clamp(v.pitch-math.rad(y)*(settings.invertMouseY and -1 or 1)*(client.invertY or 1),-1.566,1.566)
    end
    local designs={
        pick1={
            "000000000000000000000000","000000001111100000000000","000000115554411000000000",
            "000001443333344110100000","000014332222233541710000","000141111122222234661000",
            "001510000011122759410000","000100000000018275341000","000000000000017827251000",
            "000000000000176682234100","000000000001266112234100","000000000017621001223410",
            "000000000176610001223410","000000001266100001223510","000000017621000000123510",
            "000000176610000000123510","000001266100000000134100","000017621000000000134100",
            "000176610000000000141000","011266100000000001410000","185621000000000015100000",
            "168510000000000001000000","016810000000000000000000","001100000000000000000000",
        },
        pick2={
            "000000000000000000000000","000000001111100000000000","000000115554411000000000",
            "000001443333344110100000","000014332222233541710000","000143112222222234661000",
            "001531001133122759410000","001310000011018275341000","014100000000017827251000",
            "001000000000176682234100","000000000001266112234100","000000000017621001223410",
            "000000000176610013223410","000000001266100013223510","000000017621000001223510",
            "000000176610000001223510","000001266100000000134100","000017621000000000134100",
            "000176610000000001341000","011266100000000013410000","185621000000000135100000",
            "168510000000001411000000","016810000000000100000000","001100000000000000000000",
        },
        pick3={
            "000000000000000000000000","000000001111100000000000","000000115554411000000000",
            "000111443333344110100000","001454332222233541710000","015141111222222234661000",
            "001510001311122759410000","000100000100138275341000","000000000000147827251000",
            "000000000000176682234100","000000000001266432234100","000000000017621111223410",
            "000000000176610001223410","000000001266100001223510","000000017621000013223510",
            "000000176610000001123510","000001266100000000134100","000017621000000000134100",
            "000176610000000000141000","011266100000000001451000","185621000000000015141000",
            "168510000000000001510000","016810000000000000100000","001100000000000000000000",
        },
        sword={
            "000000000000000000001110","000000000000000000015451","000000000000000000154521",
            "000000000000000001543241","000000000000000015452410","000000000000000154324100",
            "000000000000001543241000","000000000000015432410000","000001000000154524100000",
            "000014100001543241000000","000141000015432410000000","001228100154324100000000",
            "000122811545241000000000","000012235432410000000000","000001333924100000000000",
            "000000135311000000000000","000001263331000000000000","000017621328101000000000",
            "000176610122814100000000","011266100012241000000000","185621000001210000000000",
            "168510000000100000000000","016810000000000000000000","001100000000000000000000",
        },
        apple={
            "000000000000010000000000","000000000000161000011000","000000000001668101144100",
            "000000000001668114441000","000000000016681344110000","000011111016833311110000",
            "000188888116861777771000","001888888866618757777100","001888888888888775777100",
            "001888555588888777577100","018885558888888777757710","018885558888888577777710",
            "018855588888885757666610","018855588888888577666610","018885888888888777666610",
            "018887888888888777666610","001888788888888777666100","001777777777777777666100",
            "001777778888887777666100","000166666666666666661000","000016666661166666610000",
            "000001666610016666100000","000000111100001111000000","000000000000000000000000",
        },
        totem={
            "000000000000000000000000","000000000000000000000000","000000001111111100000000",
            "000000016858858610000000","010000165885588561000010","171100166888888661001171",
            "147711162228822261117741","144477163538835361774441","134544776888888677445431",
            "133245446888888644542331","132333456888888654333231","013332336888888633233310",
            "001323336684486633323100","000133326855558623331000","000013236444444632310000",
            "000001336833338633100000","000000136773377631000000","000000016777777610000000",
            "000000001777777100000000","000000001777777100000000","000000001777777100000000",
            "000000001777777100000000","000000000111111000000000","000000000000000000000000",
        },
    }
    local viewCfg=Build.visual
    local dyes={
        {"0D1829","19445A","138D99","54E8E3","ECFFFD","693D35","BE7947","FFD68A","FF80B0"},
        {"18112B","402269","7D42CD","CA85FF","FFF1FF","362143","A96E8B","FFD3A1","64FCFF"},
        {"240F22","7E1B35","CE383B","FF8754","FFF4BC","3B1A2E","946052","FFCC65","FDE5FF"}}
    local gold={"271529","13515C","0C958F","4BE6C0","FFFBCB","96382A","E88A29","FFD55A","FF8D4F"}
    local thickness={1.6,2,2.4,2.8,3,1.8,2.2,2.6,3.2}
    local function mesh(name,style,side)
        local pixels=designs[name]
        local colors=(name=="apple" or name=="totem") and gold or dyes[style-1]
        local m=Instance.new("Model")
        m.Name="Lucid_"..name
        local u=side/#pixels
        local runs={}
        for y,line in ipairs(pixels) do
            local x=1
            while x<=#line do
                local ch=line:sub(x,x)
                local stop=x+1
                while stop<=#line and line:sub(stop,stop)==ch do stop+=1 end
                if ch~="0" then
                    local key=x..":"..stop..":"..ch
                    local prior=runs[key]
                    if prior and prior.bottom==y-1 then
                        prior.bottom=y
                    else
                        local n=tonumber(ch)
                        prior={bottom=y,top=y,part=make("Part",m,{Name="Facet",Anchored=true,Massless=true,CanCollide=false,
                            CanQuery=false,CanTouch=false,CastShadow=false,Material=Enum.Material.SmoothPlastic,Color=hex(colors[n])})}
                        runs[key]=prior
                    end
                    local t=prior.top
                    prior.part.Size=Vector3.new((stop-x)*u,(y-t+1)*u,thickness[tonumber(ch)]*u)
                    prior.part.CFrame=CFrame.new(((x+stop-2)*.5-#line*.5)*u,(#pixels*.5-(y+t-1)*.5)*u,0)
                end
                x=stop
            end
        end
        m.WorldPivot=CFrame.identity
        return m
    end
    local function shape(def)
        if not def then return end
        if def.toolType=="pickaxe" then return "pick"..(opt.skin-1),opt.skin end
        if def.toolType=="sword" then return "sword",opt.sword end
        if def.key==viewCfg.apple then return "apple",opt.apple and 2 or 1 end
        if def.key==Build.focus.totemKey then return "totem",opt.totem and 2 or 1 end
    end
    local function sideFor(id,third,ch)
        local held,pose,shield=client.heldDisplay,client.pose,client.shieldPose
        if not held or not pose or not pose.SPRITE_UNIT then return end
        local scale
        if third then
            if not shield then return end
            local family=held.Family(id,false,false)
            if not family then return end
            scale=held.ThirdScale(family,shield.PlayerPx(ch:GetAttribute(viewCfg.height)))
        else
            scale=pose.ScaleFor("tool")*held.FirstScale(id)
        end
        local side=viewCfg.spriteCells*pose.SPRITE_UNIT*scale
        if side==side and side>.05 and side<8*B then return side end
    end
    local spare={}
    local function takeMesh(key,style,side)
        for i=#spare,1,-1 do
            local r=spare[i]
            if r.key==key and r.style==style and r.side==side then
                table.remove(spare,i)
                return r.model
            end
        end
        return mesh(key,style,side)
    end
    local function release(slot)
        local rec=v[slot]
        if not rec then return end
        v[slot]=nil
        if rec.added then rec.added:Disconnect() end
        if rec.model and rec.model.Parent then
            rec.model.Parent=nil
            if #spare==2 then table.remove(spare,1).model:Destroy() end
            spare[#spare+1]={key=rec.key,style=rec.style,side=rec.side,model=rec.model}
        elseif rec.model then rec.model:Destroy() end
        for obj,value in pairs(rec.hidden) do
            if obj.Parent and obj.LocalTransparencyModifier==1 then obj.LocalTransparencyModifier=value end
        end
    end
    local function cover(rec,obj)
        if (obj:IsA("BasePart") or obj:IsA("Decal")) and rec.hidden[obj]==nil then
            rec.hidden[obj]=obj.LocalTransparencyModifier
            obj.LocalTransparencyModifier=1
        end
    end
    local function skin(slot,source,container,def,id,third,ch,now)
        local key,style=shape(def)
        if not style or style==1 or not source or not source:IsA("Model") or not source.PrimaryPart then
            release(slot) return
        end
        local rec=v[slot]
        if rec and (rec.source~=source or rec.id~=id or rec.style~=style or rec.model.Parent~=container
            or rec.height~=ch:GetAttribute(viewCfg.height)) then release(slot) rec=nil end
        if not rec then
            local side=sideFor(id,third,ch)
            if not side then return end
            local m=takeMesh(key,style,side)
            rec={model=m,key=key,side=side,source=source,id=id,style=style,hidden={},check=now+.2,height=ch:GetAttribute(viewCfg.height)}
            v[slot]=rec
            rec.pose=source:GetPivot()
            m:PivotTo(rec.pose)
            m.Parent=container
            for _,obj in ipairs(source:GetDescendants()) do cover(rec,obj) end
            rec.added=source.DescendantAdded:Connect(function(obj) if v[slot]==rec then cover(rec,obj) end end)
        end
        if now>=rec.check then
            rec.check=now+.2
            for part in pairs(rec.hidden) do
                if not part.Parent then rec.hidden[part]=nil
                elseif part.LocalTransparencyModifier~=1 then
                    rec.hidden[part]=part.LocalTransparencyModifier
                    part.LocalTransparencyModifier=1
                end
            end
        end
        return rec
    end
    local function moveSkin(rec,cf)
        if rec.pose~=cf then rec.model:PivotTo(cf) rec.pose=cf end
    end
    local function viewPart(view,key)
        local item=v[key]
        if item and item.Parent and item.Name==key and item:IsDescendantOf(view) then return item end
        item=view:FindFirstChild(key,true)
        v[key]=item
        return item
    end
    local function curve(style,t)
        if style<=1 or t<=0 or t>=1 then return 0,0,0,0,0,0 end
        local f=math.sin(math.pi*t)
        local w=f*f
        local across=math.sin(2*math.pi*t)*w
        if style==2 then return -.18*w,-.14*w,-.11*w,-.6*w,0,.64*w end
        if style==3 then
            local a=math.sin(w*math.pi*.5)
            return -.18*a,-.14*a,-.11*a,-.6*a,0,1.05*a
        end
        if style==4 then return -.28*w+.17*across,.04*w+.13*across,-.17*w,-.42*w,.7*w,-1.02*w end
        if style==5 then return -.12*w,.19*across-.08*w,-.29*w,-1.27*w+.31*across,-.22*w,.34*w end
        return -.21*w,-.035*w+.07*across,-.37*w,-.48*w,.43*across,1.45*across-.14*w
    end
    local function phase(now)
        if not v.started then return 0 end
        local t=(now-v.started)/viewCfg.duration
        if t>=1 and t<2 and v.queued then
            v.started+=viewCfg.duration
            v.queued=nil
            t-=1
        end
        if t>=1 then v.started,v.queued=nil,nil return 0 end
        return max(0,t)
    end
    local function swingBegin()
        if opt.swing==1 or panel.Visible or not pointer.focused or not screen.Enabled then return end
        local now=os.clock()
        if not v.started or now-v.started>=viewCfg.duration then
            v.started,v.queued=now,nil
        elseif now-v.started>=viewCfg.duration*.5 then v.queued=true end
    end
    local function trackInput(inp,now)
        if v.inp~=inp then
            if v.press then v.press:Disconnect() v.press=nil end
            v.inp,v.started,v.queued=inp,nil,nil
            local event=inp and inp.PrimaryPressed
            if event and event.Connect then v.press=event:Connect(swingBegin) end
        end
        if not inp or inp.SecondaryDown or panel.Visible or opt.swing==1 or opt.meal then v.started,v.queued=nil,nil return end
        if inp.PrimaryDown and (not v.started or now-v.started>=viewCfg.duration) then swingBegin() end
    end
    local function resetJoint(rec)
        local joint=rec and rec.joint
        if joint and joint.Parent and joint.Transform==rec.shown then joint.Transform=rec.original end
    end
    local function undoRig()
        resetJoint(v.spin) resetJoint(v.arm)
        v.spin,v.arm=nil,nil
    end
    local function poseJoint(ch,paths,rotation,replace)
        for _,path in ipairs(paths) do
            local link=ch:FindFirstChild(path[1])
            local j=link and link:FindFirstChild(path[2])
            if not j then continue end
            local pivot
            if j:IsA("Motor6D") then pivot=j.C0
            elseif j:IsA("AnimationConstraint") and j.Attachment0 then pivot=j.Attachment0.CFrame end
            if pivot then
                local orient=pivot-pivot.Position
                local orig=j.Transform
                local basePose=replace and CFrame.new(orig.Position) or orig
                j.Transform=orient:Inverse()*rotation*orient*basePose
                return {joint=j,original=orig,shown=j.Transform}
            end
        end
    end
    local function thirdPerson(mode)
        return mode==viewCfg.back or mode==viewCfg.front
    end
    local function rigStep(dt)
        undoRig()
        if not v.third or v.rigFailed or v.owner~=player.Character or not v.owner.Parent or not pointer.focused or not screen.Enabled then return end
        if opt.spin then
            v.angle=((v.angle or 0)+math.rad(opt.spinRate)*min(dt,.1))%(2*math.pi)
            v.spin=poseJoint(v.owner,viewCfg.roots,CFrame.Angles(0,v.angle,0))
        else v.angle=0 end
        if v.swingable and opt.swing>1 and v.started then
            local t=phase(os.clock())
            if t>0 then
                local _,_,_,rx,ry,rz=curve(opt.swing,t)
                local raise=v.empty and 0 or viewCfg.raise
                v.arm=poseJoint(v.owner,viewCfg.shoulders,CFrame.Angles(raise-rx,ry,rz),true)
            end
        end
    end
    listen(Run.PreAnimation,undoRig)
    listen(Run.PreSimulation,function(dt)
        if alive and (v.third or v.spin or v.arm) then
            local ok,err=pcall(rigStep,dt)
            if not ok then
                undoRig() opt.spin=false v.rigFailed=true
                warn("[LUCID] Анимация F5 • "..tostring(err))
            end
        end
    end)
    local function clearWalls(keep)
        if not v.walls then return end
        for obj,before in pairs(v.walls) do
            if not keep or not keep[obj] then
                if obj.Parent and obj.LocalTransparencyModifier==1 then obj.LocalTransparencyModifier=before end
                v.walls[obj]=nil
            end
        end
        if not keep then v.walls,v.nextWall,v.wallFrame,v.wallRoot,v.wallRefresh=nil,nil,nil,nil,nil end
    end
    local function cutaway(cam,ch,eye,root,now)
        if now<(v.nextWall or 0) then return end
        v.nextWall=now+1/(perf.slow and 18 or 30)
        if v.wallFrame==cam.CFrame and v.wallRoot==root.Position and now<(v.wallRefresh or 0) then return end
        v.wallFrame,v.wallRoot,v.wallRefresh=cam.CFrame,root.Position,now+.20
        local folder=workspace:FindFirstChild(Build.world)
        if not folder then clearWalls() return end
        local side=cam.CFrame.RightVector*(B*.35)
        local obscuring=cam:GetPartsObscuringTarget({eye,root.Position,root.Position+side,root.Position-side,root.Position-Vector3.new(0,B*.7,0)},{ch,cam})
        local keep=v.keepWalls or {}
        v.keepWalls=keep
        table.clear(keep)
        v.walls=v.walls or {}
        local function fade(x)
            keep[x]=true
            local current=x.LocalTransparencyModifier
            if v.walls[x]==nil or current~=1 then v.walls[x]=current end
            if current~=1 then x.LocalTransparencyModifier=1 end
        end
        for i,p in ipairs(obscuring) do
            if i>128 then break end
            if p:IsA("BasePart") and p:IsDescendantOf(folder) then
                fade(p)
                for _,obj in ipairs(p:GetChildren()) do if obj:IsA("Decal") then fade(obj) end end
            end
        end
        clearWalls(keep)
    end
    local function cameraPose(cam,ch,mode,now)
        local third=thirdPerson(mode)
        local independent=v.yaw and v.camera==cam and free()
        if not (third and opt.through) then clearWalls() end
        if not independent and not (third and opt.through) then return end
        local original=cam.CFrame
        local rot=independent and CFrame.Angles(0,v.yaw,0)*CFrame.Angles(v.pitch,0,0) or original-original.Position
        local point=original.Position
        local root,eye
        if third then
            root=ch:FindFirstChild("HumanoidRootPart")
            local head=ch:FindFirstChild("Head")
            if not root or not head then clearWalls() return end
            eye=head.Position
            if client.state and client.state.AimRay then
                local from=client.state.AimRay()
                if typeof(from)=="Vector3" and (from-eye).Magnitude<B*.8 then eye=from end
            end
            local distance=opt.through and opt.boom*B or (original.Position-eye).Magnitude
            point=eye-rot.LookVector*distance
        end
        v.cam,v.original=cam,original
        cam.CFrame=CFrame.new(point)*rot
        v.shown=cam.CFrame
        if third and opt.through then cutaway(cam,ch,eye,root,now) end
    end
    local function resetPresentation()
        release("main") release("off") clearWalls() undoRig()
        for _,r in ipairs(spare) do r.model:Destroy() end
        table.clear(spare)
        v[viewCfg.main],v[viewCfg.off],v[viewCfg.arm],v[viewCfg.realArm]=nil,nil,nil,nil
        v.owner,v.third,v.started,v.lastId,v.angle=nil,false,nil,nil,0
        if v.press then v.press:Disconnect() v.press=nil end
        v.inp,v.queued,v.armSource,v.rest=nil,nil,nil,nil
    end
    v.reset=resetPresentation
    local function present(dt)
        if not (opt.spin or opt.through or opt.skin>1 or opt.sword>1 or opt.apple or opt.totem or opt.swing>1 or v.yaw) then
            if v.owner then resetPresentation() end
            return
        end
        local cam=workspace.CurrentCamera
        local ch=player.Character
        local hum=ch and ch:FindFirstChildOfClass("Humanoid")
        local mode=player:GetAttribute(viewCfg.mode) or Build.first
        if not cam or not ch or not ch.Parent or not hum or hum.Health<=0 or not screen.Enabled or not pointer.focused
            or ui.freeCamActive or not client.verified then
            if v.owner then resetPresentation() end
            return
        end
        if mode~=Build.first and not thirdPerson(mode) then resetPresentation() return end
        if v.owner~=ch or v.mode~=mode then
            resetPresentation()
            v.owner,v.mode=ch,mode
            if v.lastCameraMode and v.lastCameraMode~=mode then ui.endAuraView() end
            v.lastCameraMode=mode
        end
        local now=os.clock()
        cameraPose(cam,ch,mode,now)
        local third=thirdPerson(mode)
        v.third=third and not v.rigFailed
        local st,inp=client.state,client.input
        v.swingable=false
        if not st or not st.GetHeldStack or not client.items or not client.items.Get or
            (opt.skin==1 and opt.sword==1 and not opt.apple and not opt.totem and opt.swing==1) then
            release("main") release("off") trackInput(nil,now) v.armSource,v.rest=nil,nil return
        end
        local main=st.GetHeldStack()
        local off=st.GetOffhandStack and st.GetOffhandStack()
        local id=main and main.id
        if v.lastId~=id then v.started,v.queued=nil,nil v.lastId=id end
        trackInput(inp,now)
        local def=id and client.items.Get(id)
        local secondary=off and off.id and client.items.Get(off.id)
        local mainModel,otherModel,container
        if third then
            container=cam
            mainModel=ch:FindFirstChild(viewCfg.worldMain)
            otherModel=ch:FindFirstChild(viewCfg.worldOff)
        else
            local gui=guiRoot:FindFirstChild(viewCfg.gui)
            local view=gui and gui.Enabled and gui:FindFirstChild(viewCfg.view)
            if not view or not view.Visible or not view.CurrentCamera then release("main") release("off") return end
            container=view
            mainModel=id and id>0 and viewPart(view,viewCfg.main) or nil
            otherModel=secondary and viewPart(view,viewCfg.off) or nil
        end
        local right=skin("main",mainModel,container,def,id,third,ch,now)
        local left=skin("off",otherModel,container,secondary,off and off.id,third,ch,now)
        if left then moveSkin(left,otherModel:GetPivot()) end
        v.empty=not id or id==0
        v.swingable=v.empty or def and (def.toolType=="pickaxe" or def.toolType=="sword" or def.toolType=="axe"
            or def.toolType=="shovel" or def.toolType=="hoe" or def.key==viewCfg.apple or def.key==Build.focus.totemKey
            or def.category=="block")
        local t=phase(now)
        if not third and v.empty and opt.swing>1 then
            mainModel=viewPart(container,viewCfg.realArm) or viewPart(container,viewCfg.arm)
            if mainModel and (v.armSource~=mainModel or t==0) then
                if t==0 then
                    v.armSource=mainModel
                    v.rest=container.CurrentCamera.CFrame:ToObjectSpace(mainModel:GetPivot())
                else v.rest=nil end
            end
        else
            v.armSource,v.rest=nil,nil
        end
        if not right and (third or t<=0) then return end
        if not mainModel or not (mainModel:IsA("Model") or mainModel:IsA("BasePart")) then return end
        local cf=mainModel:GetPivot()
        if not third and v.swingable and client.pose and opt.swing>1 and t>0 and (not v.empty or v.rest) then
            local x,y,z,rx,ry,rz=curve(opt.swing,t)
            local rest=v.empty and v.rest or client.pose.ItemCFrame(def.category=="block" and "block" or "tool",0,0)
            local pose=CFrame.new(x,y,z)*CFrame.Angles(rx,ry,rz)*rest
            if not v.empty and st.Settings and st.Settings.mainHand=="left" then
                local px,py,pz,a,b,c,d,e,f,g,h,i=pose:GetComponents()
                pose=CFrame.new(-px,py,pz,a,-b,-c,-d,e,f,-g,h,i)
            end
            local desired=container.CurrentCamera.CFrame*pose
            local blend=min(1,t*12,(1-t)*12)
            cf=cf:Lerp(desired,blend*blend*(3-2*blend))
            if not right then
                v.item,v.before=mainModel,mainModel:GetPivot()
                mainModel:PivotTo(cf)
                v.written=mainModel:GetPivot()
            end
        end
        if right then moveSkin(right,cf) end
    end
    Run:BindToRenderStep(early,Enum.RenderPriority.Input.Value-1,restore)
    Run:BindToRenderStep(late,Enum.RenderPriority.Last.Value-1,function(dt)
        if not alive then return end
        local ok,err=pcall(present,dt)
        if not ok then
            restore() remove()
            opt.skin,opt.swing,opt.sword=1,1,1
            opt.apple,opt.totem,opt.spin,opt.through=false,false,false,false
            if ui.paintStyle then ui.paintStyle() end
            warn("[LUCID] Вид от первого лица: "..tostring(err))
        end
    end)
end

-- After player controls and before OpenCraftCharacter (Camera + 1 in the dump).
mine.stepName=pointer.step.."_Walk"
Run:BindToRenderStep(mine.stepName,Enum.RenderPriority.Camera.Value-1,function(dt)
    if not alive then return end
    local now=os.clock()
    if base.retryUntil and not mine.on then
        if now>=base.retryUntil or not pointer.focused or not panel.Visible then
            base.retryUntil=nil base.note="Нет опоры • проверь пол и место над головой" base.paint()
        elseif now>=(base.retryAt or 0) then
            base.retryAt=now+.10
            base.start(true) base.paint()
        end
    end
    if not mine.on and not opt.eat and not opt.meal then return end
    if dt>.22 then
        opt.cancelMeal()
        if not mine.on then return end
        if sale.job then sale.disable("Пауза продажи") end
        cancelRoute("Пауза из-за FPS")
        mine.nextPlan=os.clock()+.12
        return
    end
    local ok,err=pcall(function()
        if not ui.auraFree then opt.capture() end
        if (not farm.on and opt.food(now)) or not mine.on then return end
        stepMine(dt)
    end)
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
        if anchor or #queue>0 or world or client.selection then reset() end
        footer.Text="Ожидание персонажа"
        forceRefresh=true
        return
    end
    local position=rootPart.Position
    if not mine.on then
        local needed=false
        for _,ore in ipairs(ores) do if ore.on then needed=true break end end
        if not needed then
            client.selection=nil
            if #queue>0 or anchor or world then reset() end
            if not api or os.clock()-lastResolve>=12 then tryResolve(os.clock()) end
            client.visible=0 footer.Text="Выбери руду для подсветки" forceRefresh=true
            return
        end
    end
    local x,y,z=position.X/B,position.Y/B,position.Z/B
    if not (math.abs(x)<1e7 and math.abs(y)<1e7 and math.abs(z)<1e7) then
        if mine.on then stopMine("Нет координат") end
        reset()
        return
    end
    local now=os.clock()
    if forceRefresh or (client.rebuild and now-lastQueue>=(mine.on and .10 or .24)) or now-lastQueue>=(mine.on and .34 or .55) or (client.queueOrigin and (position-client.queueOrigin).Magnitude>B*4 and now-lastQueue>=.15) then
        client.queueOrigin=position
        client.rebuild=false
        lastQueue=now
        refreshQueue(now,x,y,z)
    end
    if mode~="parts" then processJobs(now) end
    scanParts()
    local moved=not lastPos or (position-lastPos).Magnitude>=B*.45
    if forceRefresh or client.selection or ((client.dirty or moved or now-lastDraw>1.5) and now-lastDraw>=(perf.slow and .32 or .19)) then
        local buffered=mode=="voxels" and client.verified and api.IsLoaded and api.GetBlock and api.IsPending
        if forceRefresh or not buffered then client.selection=nil end
        if not client.selection then
            lastDraw,lastPos=now,position
            client.dirty,forceRefresh=false,false
        end
        local pick,hits,confirmed
        if buffered then
            if not client.selection then
                local jobs,range,cap=queue,radius,limit
                local budget=perf.slow and .00055 or Input.TouchEnabled and .00075 or .001
                client.selection=coroutine.create(function()
                    return selectBuffered(jobs,ores,x,y,z,range,cap,budget)
                end)
            end
            local ok
            ok,pick,hits,confirmed=coroutine.resume(client.selection)
            if not ok then client.selection=nil error(pick) end
            if not pick then return end
            client.selection=nil
        else
            hits=gatherParts(x,y,z,gather(cache,x,y,z,radius))
            pick=choose(hits,ores,limit)
            confirmed=0
            for _,h in ipairs(hits) do if h.id and h.ore.mine then confirmed+=1 end end
        end
        client.hits=hits
        if mine.on and not mine.target and #hits>0 then mine.nextPlan=min(mine.nextPlan,now+.03) end
        -- The player or world may have changed while selecting markers.
        if buffered then
            local n=0
            for _,hit in ipairs(pick) do
                local d=(hit.x-x)^2+(hit.y-y)^2+(hit.z-z)^2
                if d<=radius*radius and voxel(floor(hit.x),floor(hit.y),floor(hit.z))==hit.id then n+=1 pick[n]=hit end
            end
            for i=#pick,n+1,-1 do pick[i]=nil end
        end
        drawBoxes(pick,position,#pick)
        client.visible=#pick
        client.mineable=confirmed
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

function ui.installFocus()
local cfg=Build.focus
local me,GS,RS,gui=player,GuiService,Replicated,guiRoot
local name=pointer.step.."_Focus"
local colors={"FF5869","FF9945","FFD45A","71E89E","3CDBE6","599DFF","A18AFF","ED82CE","F0F1F7"}
local kinds={
    {name="Спаунеры",color=1},{name="Сундуки",color=3},{name="Шалкеры",color=8},
    {name="Эндер-сундуки",color=5},{name="Бочки",color=2},{name="Обсидиан",color=7}}
for _,k in ipairs(kinds) do k.on=true k.trace=false k.found=0 end
local function finite(n)
    return type(n)=="number" and n==n and math.abs(n)<1e9
end
local function validPos(p)
    return p and finite(p.X) and finite(p.Y) and finite(p.Z)
end
local function classify(key)
    if type(key)~="string" then return end
    local k=key:lower():gsub("^.-:",""):gsub("[^a-z0-9]","")
    if k:find("spawner",1,true) and not k:find("egg",1,true) then return 1 end
    if k:find("enderchest",1,true) or k=="voidchest" then return 4 end
    if k:find("shulker",1,true) then return 3 end
    if k=="chest" or k:match("chest$") or k:match("^chestleft") or k:match("^chestright") then return 2 end
    if k=="barrel" or k:match("barrel$") then return 5 end
    if k=="obsidian" then return 6 end
end
local function identify(reg)
    local map,counts,aliases={},{},{}
    if type(reg.ID)=="table" then
        for key,id in pairs(reg.ID) do
            if type(id)=="number" and classify(key) then aliases[id]=classify(key) end
        end
    end
    for id=1,cfg.mask do
        local ok,def=pcall(reg.Get,id)
        local k=ok and type(def)=="table" and (classify(def.key) or aliases[id])
        if k then map[id]=k counts[k]=(counts[k] or 0)+1 end
    end
    for i,k in ipairs(kinds) do k.found=counts[i] or 0 end
    return map
end
local function height(buf)
    if typeof(buf)~="buffer" then return end
    local h=buffer.len(buf)/(cfg.bytes*S*S)
    if cfg.heights[h] then return h end
end
local function allowed(info,now)
    return info~=nil and info.friend==false and now<info.expires
end
local function angles(look,delta,dt)
    local v=delta.Unit
    local y=math.atan2(-v.X,-v.Z)-math.atan2(-look.X,-look.Z)
    local p=math.asin(clamp(look.Y,-1,1))
    local limit=math.rad(cfg.aimSpeed)*clamp(dt,0,.05)
    return clamp(math.atan2(math.sin(y),math.cos(y)),-limit,limit),clamp(math.asin(clamp(v.Y,-1,1))-p,-limit,limit),p
end
local function readHealth(h)
    if not h then return end
    local n,cap=h.Health,h.MaxHealth
    if finite(n) and finite(cap) and cap>0 and n>=0 then return n,cap end
end
local live,focused=true,true
local links={}
local function connect(s,f)
    links[#links+1]=s:Connect(f)
end
local function new(kind,parent,t)
    local o=Instance.new(kind)
    for k,v in pairs(t or {}) do o[k]=v end
    o.Parent=parent
    return o
end
local rgb=Color3.fromHex
local white,muted,base,surface,green=rgb("F2F4F7"),rgb("ACB2BF"),rgb("101116"),rgb("20222B"),rgb("5CF591")
local swatches={}
for i,v in ipairs(colors) do swatches[i]=rgb(v) end
local display=new("ScreenGui",gui,{Name=name,DisplayOrder=308,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,ScreenInsets=Enum.ScreenInsets.None})
local dropAim,resetBlocks
local layer=new("Frame",display,{Name="Overlay",Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
local app={players=false,blocks=false,baseChunk=false,aim=false,silent=true,follow=true,chase=cfg.followRadius,range=cfg.range,labels=true,aimState="Выкл"}
local active={ready=false}
local function round(o,n) new("UICorner",o,{CornerRadius=UDim.new(0,n)}) return o end
local function area(p,x,y,w,h,c)
    return new("Frame",p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=c,BorderSizePixel=0})
end
local function txt(p,x,y,w,h,str,size,col,center)
    return new("TextLabel",p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Text=str,
        TextColor3=col or white,TextSize=size,BackgroundTransparency=1,Font=Enum.Font.GothamMedium,
        TextXAlignment=center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function btn(p,x,y,w,h,str,fn)
    local b=round(new("TextButton",p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        Text=str,TextColor3=white,TextSize=14,Font=Enum.Font.GothamBold,BackgroundColor3=surface,BorderSizePixel=0}),7)
    connect(b.Activated,fn)
    return b
end
local ext={bases={},camNote="F6 • включить / выйти",trapNote="Первое лицо • одна коробка",totemNote="Ищу тотем после включения"}
app.aspect=1 app.hudScale=100 app.preview=true app.noRender=false
app.fire=true app.hurt=true app.pop=false app.rain=true app.lightning=true app.potion=true
app.byHit=true app.web=false app.totem=false app.trap=false app.anyBlock=true app.radar=false app.items=false
app.itemRadius=64 app.targetHud=true app.arcs=false app.camSpeed=12
-- SmpPanels p106/p107, SmpPanelsModel.AuctionGrid. Only browse controls
-- are available to the scanner. All prices are compared per item by default.
local market={filters={},marks={},status="Открой /ah",pages={},winners={}}
for _,row in ipairs(cfg.filters) do market.filters[row[2]]=true end
app.otherLots=true app.discount=15
function market.classify(key)
    if type(key)~="string" then return nil end
    key=key:lower():gsub("^.-:","")
    if key:match("_shulker_box$") then return "shulker_box" end
    return key
end
function market.positive(v)
    local n=tonumber(v)
    if n and n>0 and n%1==0 and n<=9007199254740991 then return n end
end
-- Stable structural identity, including damage, enchants and nested stack data.
function market.identity(value,depth,budget)
    budget[1]-=1
    if depth>7 or budget[1]<0 then return end
    local typ=type(value)
    if typ=="string" then if #value<=1024 then return string.format("%q",value) end return end
    if typ=="boolean" or typ=="number" then return tostring(value) end
    if typ~="table" then return end
    local a={}
    for k,v in pairs(value) do
        if depth==0 and k=="count" then continue end
        local key=market.identity(k,depth+1,budget)
        local entry=market.identity(v,depth+1,budget)
        if not key or not entry then return end
        a[#a+1]=key.."="..entry
    end
    table.sort(a)
    return "{"..table.concat(a,",").."}"
end
function market.row(r,page)
    if type(r)~="table" or (type(r.id)~="number" and type(r.id)~="string") or tostring(r.id)=="" then return end
    local cost=market.positive(r.cost) or market.positive(r.price)
    local count=market.positive(r.count)
    if not cost or not count or count>1000000 or (r.left~=nil and (tonumber(r.left) or 0)<=0) then return end
    local item=market.positive(r.item)
    local def=item and client.items and client.items.Get(item)
    local key=def and def.key or r.key or r.item
    if key==nil then return end
    key=tostring(key)
    local kind=market.classify(key)
    if not kind or kind=="" then return end
    if r.special==true and type(r.st)~="table" then return end
    if r.enchanted==true and (not r.ench or r.ench=="") and not r.st then return end
    local st=r.st
    if st and type(st)~="table" then return end
    if st and st.id and item and st.id~=item then return end
    local sig=market.identity(st or {id=item},0,{160})
    local enchant=market.identity(r.ench or "",0,{80})
    if not sig or not enchant then return end
    return {id="ah_"..tostring(r.id),key=key.."/"..sig.."/"..enchant,kind=kind,cost=cost,count=count,page=page,
        title=tostring(r.name or (def and def.name) or key)}
end
function market.rank(pages,unit,threshold)
    local groups,ids={},{}
    local total=0
    for page,rows in ipairs(pages) do
        for _,r in ipairs(rows) do
            if ids[r.id] then continue end
            ids[r.id]=true total+=1
            local eligible=market.filters[r.kind]
            if eligible==nil then eligible=app.otherLots end
            if not eligible then continue end
            local groupKey=r.key..(unit and "" or "/"..r.count)
            local group=groups[groupKey] or {}
            groups[groupKey]=group
            r.value=unit and r.cost/r.count or r.cost
            group[#group+1]=r
        end
    end
    local winners,best={},nil
    for _,g in pairs(groups) do
        if #g<3 then continue end
        table.sort(g,function(a,b) if a.value==b.value then return a.id<b.id end return a.value<b.value end)
        local r=g[1]
        if g[2].value<=r.value then continue end
        local median=(g[floor((#g+2)/2)].value+g[math.ceil((#g+2)/2)].value)*.5
        local discount=100*(median-r.value)/median
        if discount+1e-8<threshold then continue end
        local v={lot=r,discount=discount,median=median}
        local function better(old)
            return not old or discount>old.discount or (discount==old.discount and r.id<old.lot.id)
        end
        if better(winners[r.page]) then winners[r.page]=v end
        if better(best) then best=v end
    end
    return winners,best,total
end
function market.clear()
    for _,obj in pairs(market.marks) do obj:Destroy() end
    table.clear(market.marks)
end
function market.reset(note)
    market.clear()
    market.pages,market.winners,market.best={},{},nil
    market.phase,market.await,market.frame,market.open,market.back=nil,nil,nil,nil,nil
    market.status=note or "Открой /ah"
    market.details=""
end
function market.stop(note)
    market.clear()
    market.phase,market.await,market.status,market.details="stop",nil,note,""
end
function market.page(panelId,data,grid,options)
    market.frame=nil
    if panelId~=cfg.auction or type(grid)~="table" or type(data)~="table" then return end
    local sub=options and type(options.sub)=="table" and options.sub or {}
    if sub.view=="tx" or sub.view=="mine" or sub.fav or not grid.serverPage then
        market.reset("Открой общий аукцион") return
    end
    if (data.search or "")~="" or (sub.search or "")~="" then market.stop("Очисти поиск и запусти заново") return end
    if type(data.rows)~="table" or data.partial==true then market.clear() return end
    local page=market.positive(grid.serverPage)
    if not page or page>cfg.maxPages or #data.rows>cfg.maxRows then market.stop("Превышен лимит обзора") return end
    local rows,by={},{}
    for _,r in ipairs(data.rows) do
        local row=market.row(r,page)
        if row and not by[row.id] then rows[#rows+1]=row by[row.id]=row end
    end
    if market.frame and page~=market.frame.number then market.clear() end
    market.frame={number=page,more=grid.more==true,rows=rows,by=by,sort=data.sort or sub.sort or "new"}
end
function market.disconnect()
    if market.model and market.model.Grid==market.decorate then market.model.Grid=market.original end
    market.model,market.original,market.decorate=nil,nil,nil
    market.reset()
end
function market.attach(model)
    if not live or not model or type(model.Grid)~="function" or table.isfrozen(model) then return end
    if market.model==model and model.Grid==market.decorate then return end
    market.disconnect()
    local original=model.Grid
    local function decorate(id,data,options)
        local grid=original(id,data,options)
        if live and app.auction then
            local ok,err=pcall(market.page,id,data,grid,options)
            if not ok then market.stop("Ошибка данных • F9") warn(err) end
        end
        return grid
    end
    market.original,market.decorate,market.model=original,decorate,model
    model.Grid=decorate
end
function market.tap(st,slots,key,num,now)
    if key~="nav_next" and key~="nav_prev" and key~="ah_refresh" then return end
    if now<(market.nextTap or 0) then return end
    local s=slots[key]
    if not s or s.spends or s.act then market.stop("Нет кнопки перелистывания") return end
    market.await,market.deadline,market.frame=num,now+9,nil
    market.nextTap=now+.65
    local ok,accepted=pcall(st.SmpPanelTap,key)
    if not ok or not accepted then market.stop("Страница не открылась") end
end
function market.draw()
    if not app.auction then market.status="Выключено" return end
    if not client.verified then market.reset("Жду проверку версии") return end
    if not market.model then market.status="Жду модель аукциона" return end
    local st=client.state
    local view=st and st.SmpPanelGrid and st.SmpPanelGrid()
    local root=gui:FindFirstChild(cfg.panels)
    if not root or not root.Enabled or not view or not view.open or view.panel~=cfg.auction or type(view.slots)~="table" then
        if market.open then market.reset() end
        return
    end
    local now=os.clock()
    if not market.open then
        market.open=true
        if market.phase=="stop" then return end
        market.phase="first" market.deadline=now+9 market.nextTap=now+.35
        market.status="Подготовка обзора"
    end
    if market.phase=="stop" then return end
    if view.confirm or not focused or panel.Visible or GS.MenuIsOpen or Input:GetFocusedTextBox() then
        market.clear() market.deadline=now+9 return
    end
    if type(st.SmpPanelTap)~="function" then market.stop("Нет управления страницами") return end
    local slots={}
    for _,s in ipairs(view.slots) do if s.id then slots[s.id]=s end end
    local f=market.frame
    if not f or (market.await and market.await~=f.number) then
        market.clear()
        if now>market.deadline then market.stop("Нет ответа • повтори обзор")
        elseif not market.await and market.phase=="first" and slots.ah_refresh and now>=market.nextTap then
            market.phase="refresh"
            market.tap(st,slots,"ah_refresh",nil,now)
        end
        return
    end
    local p=f.number
    market.await=nil market.deadline=now+9
    if market.phase=="first" or market.phase=="refresh" then
        if p>1 then
            market.status="К началу • стр. "..p
            market.tap(st,slots,"nav_prev",p-1,now) return
        end
        market.sort=f.sort market.phase="collect"
    end
    if f.sort~=market.sort then market.stop("Сортировка изменилась • повтори обзор") return end
    if market.phase=="collect" then
        if p>#market.pages+1 or p<#market.pages then market.stop("Пропуск страницы • повтори обзор") return end
        market.pages[p]=f.rows
        market.status="Проверяю страницу "..p
        if f.more then
            if p>=cfg.maxPages then market.stop("Слишком много страниц") return end
            market.tap(st,slots,"nav_next",p+1,now) return
        end
        market.winners,market.best,market.total=market.rank(market.pages,app.unit,app.discount)
        market.back=market.best and market.best.lot.page or 1
        market.phase="back"
    end
    if market.phase=="back" then
        if p>market.back then
            market.status="К результату • стр. "..market.back
            market.tap(st,slots,"nav_prev",p-1,now) return
        end
        market.phase="done"
    end
    local best=market.best
    market.status=("Стр. %d/%d  ·  Лотов %d"):format(p,#market.pages,market.total)
    market.details=best and ("Лучший • стр. %d • −%d%% • %s"):format(best.lot.page,floor(best.discount),best.lot.title)
        or "Выгодных лотов нет"
    local hit=market.winners[p]
    local row=hit and f.by[hit.lot.id]
    local slot=row and slots[row.id]
    if not hit then market.clear() return end
    if not row or row.key~=hit.lot.key or row.count~=hit.lot.count or row.cost~=hit.lot.cost then
        market.stop("Лот изменился • повтори обзор") return
    end
    if not slot or slot.act~="ah" then market.clear() return end
    local obj=root:FindFirstChild(cfg.prefix..row.id,true)
    if not obj or not obj:IsA("GuiObject") or not obj.Visible then market.clear() return end
    if not market.marks[obj] or not market.marks[obj].Parent then
        market.clear()
        local tint=round(new("Frame",obj,{Name="LucidPrice",Size=UDim2.fromScale(1,1),BorderSizePixel=0,
            BackgroundColor3=green,BackgroundTransparency=.80,ZIndex=obj.ZIndex+1,Active=false,Selectable=false}),4)
        new("UIStroke",tint,{Color=green,Thickness=2,Transparency=.1})
        local t=txt(tint,0,0,55,18,"−"..floor(hit.discount).."%",12,green,true)
        t.ZIndex=tint.ZIndex+1 t.BackgroundColor3=base t.BackgroundTransparency=.12
        market.marks[obj]=tint
    end
end

app.blockRange=cfg.blockRadius app.distances=true app.unit=true app.auction=false
-- User-observed working setting in v21. Not a verified server limit.
app.speed=8 app.noclip=false
app.run=false app.runSpeed=14 app.strafe=false app.orbit=3 app.reverse=false
app.survey=false
local survey={rows={},shown={},page=1,status="Сканер выключен",points={},segments={}}
-- Local physics, in blocks/sec. Never change server flags or shared movement constants.
local flight={on=false,note="Готов к запуску",axis={},velocity=Vector3.zero}
-- Only the current character is modified. Save values once per part, including
-- parts inserted or removed during flight. No edits to world collision geometry.
function flight.releasePart(part)
    local clip=flight.clip
    if not clip then return end
    local before=clip.parts[part]
    if before==nil then return end
    clip.parts[part]=nil
    if before and not part.CanCollide then part.CanCollide=true end
end
function flight.restoreClip()
    local clip=flight.clip
    if not clip then return end
    if clip.add then clip.add:Disconnect() end
    if clip.remove then clip.remove:Disconnect() end
    for part in pairs(clip.parts) do flight.releasePart(part) end
    flight.clip=nil
end
function flight.syncClip(ch)
    if not flight.on or not app.noclip or ch~=me.Character or flight.root.Parent~=ch then
        flight.restoreClip() return
    end
    if flight.clip and flight.clip.owner~=ch then flight.restoreClip() end
    if not flight.clip then
        local clip={owner=ch,parts={}}
        flight.clip=clip
        local function track(part)
            if flight.clip~=clip or not part:IsA("BasePart") or clip.parts[part]~=nil then return end
            clip.parts[part]=part.CanCollide
            if part.CanCollide then part.CanCollide=false end
        end
        clip.add=ch.DescendantAdded:Connect(track)
        clip.remove=ch.DescendantRemoving:Connect(function(part)
            if flight.clip==clip then flight.releasePart(part) end
        end)
        for _,part in ipairs(ch:GetDescendants()) do track(part) end
    end
    for part in pairs(flight.clip.parts) do
        if part.CanCollide then
            part.CanCollide=false
        end
    end
end
function flight.releasePose()
    if flight.align then flight.align:Destroy() flight.align=nil end
    local h=flight.hum
    if flight.poseOwned and h and h.Parent and h.PlatformStand then h.PlatformStand=flight.wasStanding end
    flight.hum,flight.poseOwned,flight.wasStanding,flight.heading=nil,nil,nil,nil
end
function flight.stop(note)
    local wasOn=flight.on
    flight.on=false
    flight.restoreClip()
    if flight.death then flight.death:Disconnect() flight.death=nil end
    flight.sample=nil
    if flight.motor then flight.motor:Destroy() flight.motor=nil end
    flight.releasePose()
    if flight.attachment then flight.attachment:Destroy() flight.attachment=nil end
    flight.origin,flight.leaving,flight.missing,flight.blocked=nil,nil,nil,nil
    flight.root,flight.previous,flight.world,flight.seed,flight.dim=nil,nil,nil,nil,nil
    flight.velocity,flight.probe=Vector3.zero,nil
    flight.since,flight.speedLimit,flight.dt,flight.notice=nil,nil,nil,nil
    table.clear(flight.axis)
    if wasOn then flight.note=note or "Полёт отключён" end
    if flight.pad then flight.pad.Visible=false end
end
function flight.toggle()
    if flight.on then flight.requestExit("fly") return end
    if mine.on then flight.note="Сначала останови добычу" return end
    local motion,shapes=client.flight,client.shapes
    local c=client.constants
    if not c or not finite(c.FLY_ACCEL_K) or not finite(c.FLY_BRAKE_K) or not finite(c.FLY_VERTICAL_K)
        or not finite(c.FLY_SPEED_BLOCKS) or not finite(c.FLY_VERTICAL_BLOCKS)
        or min(c.FLY_ACCEL_K,c.FLY_BRAKE_K,c.FLY_VERTICAL_K,c.FLY_SPEED_BLOCKS,c.FLY_VERTICAL_BLOCKS)<=0 then
        flight.note="Жду параметры FlightController" return
    end
    if not client.verified or not active.ready or not client.input or not motion or not motion.Sweep
        or not motion.Smooth or not shapes or not shapes.GetBoxes or not shapes.IsShaped then
        flight.note="Жду мир, ввод и FlightController" tryResolve(os.clock()) return
    end
    local ch=me.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health<=0 or hum.SeatPart or hum.Sit or hum.PlatformStand
        or not validPos(root.Position) or root.Anchored or root:FindFirstChild("OpenCraftFly") then
        flight.note="Персонаж занят или уже в полёте" return
    end
    flight.restoreRun()
    flight.last,flight.lastCorrection=nil,nil
    flight.hum,flight.wasStanding,flight.origin=hum,hum.PlatformStand,root.Position/B
    flight.root,flight.world,flight.seed,flight.dim=root,active.api,active.seed,active.dim
    flight.death=hum.Died:Connect(function()
        if flight.root==root then flight.stop("Персонаж погиб") end
    end)
    flight.on=true flight.note="Запуск полёта"
    setOpen(false)
end
flight.pad=area(display,0,0,44,142,base)
flight.pad.BackgroundTransparency=1
flight.pad.Position=UDim2.new(1,-58,.36,0)
flight.pad.Visible=false
for i,dir in ipairs({1,-1}) do
    local key=btn(flight.pad,0,(i-1)*49,44,44,dir==1 and "+" or "−",function() end)
    key.TextSize=23
    connect(key.InputBegan,function(input)
        if input.UserInputType==Enum.UserInputType.Touch then flight.axis[input]=dir end
    end)
    connect(key.InputEnded,function(input) flight.axis[input]=nil end)
end
connect(Input.InputEnded,function(input) flight.axis[input]=nil end)
btn(flight.pad,0,98,44,40,"OFF",function() flight.requestExit("fly") end)
function flight.buttons()
    flight.pad.Visible=flight.on and Input.TouchEnabled and not panel.Visible and screen.Enabled
    if not flight.pad.Visible then table.clear(flight.axis) end
end
function flight.solid(x,y,z)
    local a=flight.world
    if not a.IsLoaded(x,z) or (a.IsPending and a.IsPending(x,y,z)) then return -1 end
    local b=a.ChunkBuffer and a.ChunkBuffer(floor(x/S),floor(z/S))
    local tall=height(b)
    if not tall or y<0 or y>=tall then return -1 end
    return buffer.readu16(b,((y*S+z%S)*S+x%S)*cfg.bytes)
end
function flight.read(x,y,z)
    local value=flight.solid(x,y,z)
    if value>=0 and flight.on and app.noclip and flight.clip then return Build.air end
    return value
end
function flight.boxes(id,state,x,y,z)
    local shapes=client.shapes
    if shapes.IsShaped(id) then return shapes.GetBoxes(id,state,"collision",flight.solid,x,y,z) end
end
-- Real collision geometry is still needed when leaving Noclip.
function flight.intersects(feet)
    return client.flight.Penetrates(flight.solid,flight.boxes,feet)
end
function flight.requestExit(kind)
    if flight.on and flight.clip and flight.leaving~=kind and flight.root and flight.root.Parent
        and flight.hum and flight.hum.Parent and client.flight and client.flight.Penetrates then
        local ok,inside=pcall(function()
            local y=ext.feet(flight.root,flight.hum)
            local p=flight.root.Position/B
            return y and flight.intersects(Vector3.new(p.X,y,p.Z))
        end)
        if ok and inside then
            flight.leaving=kind
            app.noclip=true
            flight.note="Выйди из блока  ·  повторное нажатие отключит сразу"
            return
        end
    end
    flight.leaving=nil
    if kind=="fly" then flight.stop() else app.noclip=false flight.restoreClip() end
end
-- Match the local flight rig from CharacterController p70 and p212.
function flight.drive(root,hum,velocity)
    local pose=Build.flightPose
    local force=root.AssemblyMass*workspace.Gravity*pose.forceWeight
    if not flight.motor then
        local facing=root.CFrame.LookVector
        flight.heading=math.atan2(-facing.X,-facing.Z)
        flight.attachment=new("Attachment",root,{Name="LucidFlightAnchor"})
        flight.motor=new("LinearVelocity",root,{Name="LucidFlight",Attachment0=flight.attachment,
            RelativeTo=Enum.ActuatorRelativeTo.World,VelocityConstraintMode=Enum.VelocityConstraintMode.Vector,
            ForceLimitsEnabled=true,ForceLimitMode=Enum.ForceLimitMode.Magnitude,
            MaxForce=force,VectorVelocity=velocity*B})
        flight.align=new("AlignOrientation",root,{Name="LucidFlightAlign",Attachment0=flight.attachment,
            Mode=Enum.OrientationAlignmentMode.OneAttachment,MaxTorque=pose.torque,Responsiveness=pose.response,
            RigidityEnabled=false,CFrame=CFrame.Angles(0,flight.heading,0)})
    end
    if flight.motor.Parent~=root or flight.attachment.Parent~=root or flight.align.Parent~=root then return false end
    if not hum.PlatformStand then
        flight.poseOwned=true
        hum.PlatformStand=true
    end
    if velocity.X^2+velocity.Z^2>pose.minHorizontalSquared then
        local heading=math.atan2(-velocity.X,-velocity.Z)
        if heading~=flight.heading then
            flight.heading=heading
            flight.align.CFrame=CFrame.Angles(0,heading,0)
        end
    end
    if flight.motor.MaxForce~=force then flight.motor.MaxForce=force end
    flight.motor.VectorVelocity=velocity*B
    return true
end

-- FlightController.Sweep may push out of a solid. Only retain requested velocity.
function flight.keep(wanted,actual)
    return math.sign(wanted)*clamp(actual*math.sign(wanted),0,math.abs(wanted))
end
function flight.observe(delta,v,dt,now)
    local d=delta.Magnitude
    local jump=d>max(4,v.Magnitude*dt*2+2)
    local back=v.Magnitude>1 and d>.8 and delta:Dot(v.Unit)<-max(.8,dt*v.Magnitude)
    if jump or back then
        if d>16 or (flight.since and now-flight.since<4) then return "stop" end
        return "brake"
    end
end
-- Only X/Z are driven. The Humanoid owns vertical velocity, jumping and gravity.
function flight.restoreRun()
    if flight.runMotor then flight.runMotor:Destroy() flight.runMotor=nil end
    if flight.runAnchor then flight.runAnchor:Destroy() flight.runAnchor=nil end
    flight.runRoot,flight.runWorld,flight.runSeed,flight.runDim=nil,nil,nil,nil
    flight.runSample=nil
end
function flight.measure(sample,pos,now,horizontal)
    if not sample then return {at=now,pos=pos,distance=0} end
    local d=pos-sample.pos
    sample.pos=pos
    if horizontal then d=Vector3.new(d.X,0,d.Z) end
    local elapsed=now-sample.at
    if d.Magnitude>4 or elapsed>1 then return {at=now,pos=pos,distance=0} end
    sample.distance+=d.Magnitude
    if elapsed>=.35 then
        local speed=math.round(10*sample.distance/elapsed)/10
        sample.at,sample.distance=now,0
        return sample,speed
    end
    return sample
end
function flight.run(dt)
    local st=client.state
    if not live or not focused or not screen.Enabled or not app.run or flight.on or not finite(dt) or dt<0 or dt>.35
        or panel.Visible or GS.MenuIsOpen or Input:GetFocusedTextBox() or mine.on or ext.cam or ext.job or ext.restore or opt.meal
        or not active.ready or not client.verified or not api or active.api~=api or active.dim~=api.Dimension
        or active.seed~=api.Seed or not st or st.Mounted or st.Sleeping or st.Gliding or st.Swimming or st.Climbing
        or st.IsMenuOpen() or st.GameInputBlocked() then
        flight.restoreRun() return
    end
    local ch=me.Character
    local h=ch and ch:FindFirstChildOfClass("Humanoid")
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    if not root or not h or h.Health<=0 or h.SeatPart or h.Sit or h.PlatformStand or root.Anchored or root:FindFirstChild("OpenCraftFly")
        or not validPos(root.Position) or not validPos(h.MoveDirection) or not finite(root.AssemblyMass) or root.AssemblyMass<=0 then
        flight.restoreRun() return
    end
    if flight.runRoot and (flight.runRoot~=root or flight.runWorld~=api or flight.runSeed~=api.Seed or flight.runDim~=api.Dimension
        or flight.runMotor.Parent~=root or flight.runAnchor.Parent~=root) then
        flight.restoreRun() return
    end
    local move=Vector3.new(h.MoveDirection.X,0,h.MoveDirection.Z)
    -- Keep one planar constraint through jumping, freefall and brief input gaps.
    if move.Magnitude<.01 or dt==0 then
        if flight.runMotor then flight.runMotor.Enabled=false end
        flight.runSample=nil
        return
    end
    if move.Magnitude>1 then move=move.Unit end
    local speed=clamp(app.runSpeed,1,22)
    local pos=root.Position/B
    local ahead=pos+move*max(1,speed*dt)
    if not api.IsLoaded(floor(pos.X),floor(pos.Z)) or not api.IsLoaded(floor(ahead.X),floor(ahead.Z)) then
        flight.restoreRun() return
    end
    local desired=Vector2.new(move.X,move.Z)*(speed*B)
    if not flight.runMotor then
        flight.runAnchor=new("Attachment",root,{Name="LucidRunAnchor"})
        flight.runMotor=new("LinearVelocity",root,{Name="LucidRun",Attachment0=flight.runAnchor,
            RelativeTo=Enum.ActuatorRelativeTo.World,VelocityConstraintMode=Enum.VelocityConstraintMode.Plane,
            PrimaryTangentAxis=Vector3.new(1,0,0),SecondaryTangentAxis=Vector3.new(0,0,1),
            ForceLimitsEnabled=true,ForceLimitMode=Enum.ForceLimitMode.Magnitude,
            MaxForce=root.AssemblyMass*820,PlaneVelocity=desired})
        flight.runRoot,flight.runWorld,flight.runSeed,flight.runDim=root,api,api.Seed,api.Dimension
    else
        flight.runMotor.PlaneVelocity=desired
        if not flight.runMotor.Enabled then flight.runMotor.Enabled=true end
    end
    local sample,measured=flight.measure(flight.runSample,pos,os.clock(),true)
    flight.runSample=sample
    if measured then flight.runLast=measured end
end

function flight.step(dt)
    local ch,root=me.Character,flight.root
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if not live or not focused or not screen.Enabled or not ch or not hum or hum~=flight.hum or hum.Health<=0 or hum.SeatPart or hum.Sit
        or not root or root.Parent~=ch or root.Anchored or root:FindFirstChild("OpenCraftFly")
        or not active.ready or not client.verified or not client.input or not client.state or mine.on
        or client.state.Mounted or client.state.Sleeping or client.state.Gliding
        or not finite(root.AssemblyMass) or root.AssemblyMass<=0 or not validPos(hum.MoveDirection)
        or active.api~=flight.world or active.dim~=flight.dim or active.seed~=flight.seed
        or flight.world.Seed~=flight.seed or flight.world.Dimension~=flight.dim then
        flight.stop("Остановлен • персонаж или мир изменился") return
    end
    if dt==0 then return end
    if not finite(dt) or dt<0 then flight.stop("Нет шага физики") return end
    local pos=root.Position/B
    if not validPos(pos) or dt>.35 then flight.stop("Остановлен • координаты или пауза") return end
    local now=os.clock()
    if flight.previous then
        local delta=pos-flight.previous
        local state=flight.observe(delta,flight.velocity,flight.dt,now)
        local dist=(pos-flight.origin).Magnitude
        -- A stopped or sideways player can also snap back near the starting point.
        if not state and dist<=.5 and (flight.previous-flight.origin).Magnitude>=1.5
            and delta.Magnitude>max(1,flight.velocity.Magnitude*flight.dt*2+.5) then
            state=flight.since and now-flight.since<4 and "stop" or "brake"
        end
        if state then
            flight.lastCorrection=string.format("Скачок %.1f бл.  ·  до старта %.1f бл.",delta.Magnitude,dist)
            if state=="stop" then flight.stop(flight.lastCorrection.."  ·  стоп") return end
            flight.velocity,flight.probe=Vector3.zero,nil
            flight.speedLimit=min(app.speed,8)
            flight.sample,flight.last=nil,nil
            flight.since,flight.notice=now,now+3
        end
    end
    flight.previous,flight.dt=pos,dt
    local input,st,c=client.input,client.state,client.constants
    local paused=panel.Visible or GS.MenuIsOpen or Input:GetFocusedTextBox() or st.IsMenuOpen() or st.GameInputBlocked()
    local footY=ext.feet(root,hum)
    if not footY then flight.stop("Нет данных о высоте ног") return end
    local feet=Vector3.new(pos.X,footY,pos.Z)
    if not height(flight.world.ChunkBuffer and flight.world.ChunkBuffer(floor(pos.X/S),floor(pos.Z/S))) then
        if not flight.motor or (flight.missing and now-flight.missing>.7) then flight.stop("Чанк недоступен") return end
        flight.missing=flight.missing or now
        flight.velocity,flight.probe,flight.sample=Vector3.zero,nil,nil
        flight.motor.VectorVelocity=Vector3.zero
        flight.note="Жду загрузку чанка"
        return
    end
    flight.missing=nil
    if flight.leaving and not flight.intersects(feet) then
        local exit=flight.leaving
        flight.leaving=nil
        if exit=="fly" then flight.stop() return end
        app.noclip=false
    end
    flight.syncClip(ch)
    local want=Vector3.zero
    local speed=min(app.speed,flight.speedLimit or app.speed)
    local hover=flight.since and now-flight.since<.24
    if not paused and not hover then
        local move=hum.MoveDirection
        local up=input.JumpHeld or Input:IsKeyDown(Enum.KeyCode.Space)
        local down=input.SneakHeld or input.SneakToggle or Input:IsKeyDown(Enum.KeyCode.LeftShift)
        local vertical=(up and 1 or 0)-(down and 1 or 0)
        for _,value in pairs(flight.axis) do vertical+=value end
        local flat=Vector3.new(move.X,0,move.Z)
        if flat.Magnitude>1 then flat=flat.Unit end
        want=flat*speed+Vector3.new(0,clamp(vertical,-1,1)*min(speed,c.FLY_VERTICAL_BLOCKS),0)
        if want.Magnitude>speed then want=want.Unit*speed end
    end
    local motion=client.flight
    -- Do not carry momentum farther into a wall when the user reverses.
    local previous=flight.velocity
    if flight.clip then
        previous=Vector3.new(previous.X*want.X>0 and previous.X or 0,
            previous.Y*want.Y>0 and previous.Y or 0,previous.Z*want.Z>0 and previous.Z or 0)
        if want:Dot(flight.velocity)<0 then flight.blocked=nil end
    end
    local smooth=motion.Smooth(previous,want,min(dt,.08),c.FLY_ACCEL_K,c.FLY_BRAKE_K,c.FLY_VERTICAL_K)
    if hover then smooth=Vector3.zero end
    if want.X==0 and want.Z==0 then smooth=Vector3.new(0,smooth.Y,0) end
    if paused or (want.Magnitude==0 and smooth.Magnitude<.025) then smooth=Vector3.zero end
    if smooth.Magnitude>speed then smooth=smooth.Unit*speed end
    local clipped=motion.Sweep(flight.read,flight.boxes,feet,smooth,dt,nil,nil,nil,root.AssemblyLinearVelocity/B)
    if not validPos(clipped) or clipped.Magnitude>app.speed*2+5 then flight.stop("Не удалось проверить траекторию") return end
    -- A live actuator alone does not establish movement. Observe actual displacement
    -- only during sustained, unobstructed travel in one direction.
    if paused or want.Magnitude<.8 or clipped.Magnitude<.65*want.Magnitude then
        flight.probe=nil
    elseif not flight.probe or flight.probe.dir:Dot(want.Unit)<.9 then
        flight.probe={start=pos,dir=want.Unit,t=os.clock()}
    elseif os.clock()-flight.probe.t>=1.15 then
        if (pos-flight.probe.start):Dot(flight.probe.dir)<.15 then
            if flight.clip then
                flight.blocked=now+3
                flight.velocity,flight.sample=Vector3.zero,nil
                clipped=Vector3.zero
            else
                flight.stop("Нет перемещения • полёт остановлен") return
            end
        end
        flight.probe=nil
    end
    -- Sweep may add a depenetration impulse. Don't feed that impulse back into Smooth.
    flight.velocity=Vector3.new(flight.keep(smooth.X,clipped.X),flight.keep(smooth.Y,clipped.Y),flight.keep(smooth.Z,clipped.Z))
    if not flight.drive(root,hum,clipped) then flight.stop("Потерян контроллер") return end
    if paused or hover or want.Magnitude<.1 then
        flight.sample=nil
    else
        local sample,measured=flight.measure(flight.sample,pos,now,false)
        flight.sample=sample
        if measured then flight.last=measured end
    end
    if flight.leaving then flight.note="Выйди из блока  ·  повторное нажатие отключит сразу" return end
    if flight.lastCorrection and (paused or now<flight.notice) then
        flight.note=flight.lastCorrection.."  ·  ≤ "..speed return
    end
    if flight.blocked and now<flight.blocked then flight.note="Нет перемещения  ·  смени направление" return end
    local caption=flight.clip and "Fly + Noclip" or "Fly"
    flight.note=caption.."  ·  "..(flight.last or "—").." бл/с  ·  "..
        (flight.speedLimit and "после отката ≤ "..speed or paused and "пауза" or "задано "..speed)
end

local paints={}
local function refresh() for _,fn in ipairs(paints) do fn() end end
local function paint(b,on)
    b.BackgroundColor3=on and rgb("204936") or surface
    b.TextColor3=on and green or muted
end
local function toggleRow(parent,y,title,id)
    txt(parent,18,y,315,38,title,17)
    local b=btn(parent,380,y,110,38,"",function()
        app[id]=not app[id]
        if id=="aim" or id=="silent" or id=="follow" or id=="strafe" then dropAim() end
        if id=="survey" then survey.reset() end
        if id=="run" then flight.restoreRun() flight.runLast=nil end
        if id=="noclip" and not app.noclip then flight.requestExit("clip") end
        if id=="blocks" or id=="baseChunk" or id=="radar" then app.replan=true end
        if id=="trap" or id=="web" then
            local on=app[id]
            if ext.job then app.trap=false ext.finish("Остановлен") end
            ext.hit=nil
            if on then
                app.web=id=="web" app.trap=id=="trap" dropAim()
                ext.trapNote=(app.web or app.byHit) and "Ударь игрока и отпусти кнопку" or "Закрой меню для запуска"
                ext.noticeUntil=os.clock()+3
            else ext.finish("Отключён") end
        end
        if id=="totem" then ext.totemCheck=nil ext.totemNote=app.totem and "Жду свободный инвентарь" or "Отключён" end
        if id=="otherLots" then market.reset() end
        if id=="auction" and not app.auction then market.disconnect() end
        refresh()
    end)
    table.insert(paints,function() paint(b,app[id]) b.Text=app[id] and "Вкл" or "Выкл" end)
end
local function adjust(p,y,title,id,lo,hi,suffix)
    txt(p,18,y,240,38,title,16)
    local num=txt(p,325,y,98,38,"",16,white,true)
    local function add(d) app[id]=clamp(app[id]+d,lo,hi) refresh() end
    for i,step in ipairs({-10,-1,1,10}) do
        btn(p,({252,290,424,462})[i],y,34,38,step>0 and "+"..step or tostring(step),function()
            add(step)
            if id=="blockRange" then app.replan=true end
            if id=="discount" then market.reset() end
        end)
    end
    table.insert(paints,function() num.Text=app[id]..suffix end)
end
local function card()
    local p=round(area(ui.focusPage,1,55,509,429,rgb("16181E")),12)
    new("UIStroke",p,{Color=rgb("32343F"),Thickness=1})
    return p
end
local people,blocks,helpers,auctions=card(),card(),card(),card()
local flying,options=card(),card()
local combat,visuals=card(),card()
local gfx,hide=card(),card()
local lookCard,handCard=card(),card()
survey.left,survey.right=card(),card()
app.gear=true
local group=1
local nav={}
for i,title in ipairs({"Игроки","Фарм","Аукцион","Модули","Вид","Стиль","Поиск"}) do
    local b=btn(ui.focusPage,0,1,160,40,title,function() group=i refresh() end)
    nav[i]=b
    table.insert(paints,function() paint(b,group==i) end)
end
ui.layoutFocus=function(narrow)
    local width=narrow and 514 or 1044
    local w=floor((width-2-7*(#nav-1))/#nav)
    for i,b in ipairs(nav) do b.Size=UDim2.fromOffset(w,40) b.Position=UDim2.fromOffset(1+(w+7)*(i-1),1) end
    blocks.Position=UDim2.fromOffset(narrow and 1 or 533,narrow and 500 or 55)
    flying.Position=blocks.Position
    options.Position=blocks.Position
    visuals.Position=blocks.Position
    hide.Position=blocks.Position
    handCard.Position=blocks.Position
    survey.right.Position=blocks.Position
end
ui.layoutFocus(ui.narrow)
local function caption(p,y,s) return txt(p,18,y,474,27,s,14,muted) end
local function styleRow(card,y,title,key,values,lo,hi,step,suffix)
    txt(card,18,y,254,38,title,16)
    local b
    if step then
        local function change(n) opt[key]=clamp(opt[key]+n,lo,hi) refresh() end
        btn(card,281,y,44,38,"−",function() change(-step) end)
        btn(card,446,y,44,38,"+",function() change(step) end)
        b=txt(card,326,y,119,38,"",15,white,true)
    else
        b=btn(card,281,y,209,38,"",function()
            if values then opt[key]=opt[key]%#values+1 else opt[key]=not opt[key] end
            if ui.paintStyle then ui.paintStyle() end
            refresh()
        end)
    end
    table.insert(paints,function()
        local value=opt[key]
        if step then b.Text=value..suffix return end
        b.Text=values and values[value] or (value and "Вкл" or "Выкл")
        paint(b,value==true or (values~=nil and value>1))
    end)
end
txt(lookCard,18,8,470,34,"Персонаж   /   F5",20)
styleRow(lookCard,54,"Крутилка","spin")
styleRow(lookCard,102,"Скорость","spinRate",nil,45,720,45,"°/с")
styleRow(lookCard,150,"Камера сквозь блоки","through")
styleRow(lookCard,198,"Дистанция F5","boom",nil,1,10,1," бл.")
toggleRow(lookCard,246,"Экипировка в неймтегах","gear")
caption(lookCard,297,"Включи Player ESP и имена. П / Л — правая и левая рука.")
caption(lookCard,329,"F5 — вид со спины или спереди. F6 — свободная камера.")
caption(lookCard,376,"Вращение и модели видны только тебе.")
txt(handCard,18,8,470,34,"Модели   /   Взмахи",20)
styleRow(handCard,54,"Взмах","swing",Build.visual.swings)
styleRow(handCard,102,"Кирка","skin",Build.visual.styles)
styleRow(handCard,150,"Меч","sword",Build.visual.styles)
styleRow(handCard,198,"Золотое яблоко","apple")
styleRow(handCard,246,"Тотем","totem")
caption(handCard,297,"Модели следуют за предметом в каждой руке.")
caption(handCard,329,"Новые взмахи — Веер, Раскол и Реверс.")
caption(handCard,376,"Еда, щит и натяжение лука сохраняют свои анимации.")
txt(people,18,10,470,34,"Игроки",20)
toggleRow(people,54,"Player ESP","players")
toggleRow(people,102,"Имя, здоровье и дистанция","labels")
toggleRow(people,149,"KillAura 360°   [G]","aim")
toggleRow(people,196,"Silent Aim  ·  свободный обзор","silent")
toggleRow(people,243,"Следовать за целью","follow")
adjust(people,290,"Поиск цели","chase",4,32," бл.")
adjust(people,337,"Радиус Player ESP","range",cfg.lo,cfg.hi," бл.")
local aimLine=caption(people,383,"")
toggleRow(blocks,5,"Block ESP  ·  v23","blocks")
adjust(blocks,48,"Радиус по XZ","blockRange",cfg.lo,cfg.hi," бл.")
toggleRow(blocks,91,"Дистанции по XZ","distances")
toggleRow(blocks,134,"Base Chunk  ·  5+ сундуков","baseChunk")
caption(blocks,171,"Тип  /  ID                                              Цвет      Линия        ESP")
for i,k in ipairs(kinds) do
    local y=198+(i-1)*32
    local t=txt(blocks,18,y,242,31,"",15)
    local c=btn(blocks,276,y,54,30,"",function() k.color=k.color%#colors+1 refresh() end)
    local l=btn(blocks,339,y,70,30,"",function() k.trace=not k.trace refresh() end)
    local e=btn(blocks,419,y,71,30,"",function() k.on=not k.on refresh() end)
    table.insert(paints,function()
        t.Text=k.name.."  ·  "..k.found
        c.BackgroundColor3=swatches[k.color]
        paint(l,k.trace) paint(e,k.on)
        l.Text=k.trace and "Вкл" or "Выкл" e.Text=k.on and "Вкл" or "Выкл"
    end)
end
local scanLine=caption(blocks,393,"")
txt(helpers,18,10,470,34,"Автофарм спавнеров",20)
local start=btn(helpers,18,55,472,42,"",function()
    local ok,err=pcall(farm.begin)
    if not ok then stopMine("Ошибка запуска") farm.note="Ошибка запуска" warn(err) end
    refresh()
end)
caption(helpers,106,"В руке обычная кирка, в инвентаре вторая с Silk Touch.")
caption(helpers,133,"Встань лицом вдоль тоннеля. Поиск идёт в радиусе Block ESP.")
caption(helpers,160,"H — стоп. При смене региона фарм остановится.")
local farmLine=caption(helpers,193,"")
local totals=caption(helpers,220,"")
adjust(helpers,265,"Радиус поиска","blockRange",cfg.lo,cfg.hi," бл.")
caption(helpers,322,"Радиус общий с Block ESP. Отрисовку можно отключить.")
caption(helpers,352,"До трёх попыток. Открытие меню останавливает фарм.")
caption(helpers,382,"Подбор подтверждается приростом предметов в инвентаре.")
local fly=btn(flying,18,8,472,38,"Fly",flight.toggle)
adjust(flying,49,"Скорость Fly","speed",1,40," бл/с")
toggleRow(flying,90,"Noclip  ·  только с Fly","noclip")
local flyLine=caption(flying,129,"")
toggleRow(flying,159,"Speed  ·  бег и прыжки","run")
adjust(flying,201,"Скорость бега","runSpeed",1,22," бл/с")
flight.runLine=caption(flying,240,"")
toggleRow(flying,270,"Target Strafe","strafe")
adjust(flying,312,"Радиус круга","orbit",2,6," бл.")
toggleRow(flying,354,"Обратное направление","reverse")
caption(flying,395,"Вверх / вниз  ·  прыжок / присед или + / −")
do
    local left,right=survey.left,survey.right
    toggleRow(left,12,"Поиск по региону","survey")
    survey.scope=caption(left,61,"")
    survey.progress=caption(left,93,"")
    survey.note=caption(left,125,"")
    toggleRow(left,169,"Маршрут и метка","guide")
    app.guide=true
    survey.goal=caption(left,221,"")
    survey.pathNote=caption(left,252,"")
    btn(left,18,295,226,40,"Ближайшая",function() survey.choose(1) end)
    btn(left,254,295,236,40,"Снять метку",function() survey.choose() end)
    caption(left,350,"Верхний мир  ·  от 6 сундуков в чанке. Ад  ·  спавнеры.")
    caption(left,382,"Архив — точка вне загрузки. Линия — маршрут полёта.")
    survey.title=txt(right,18,9,472,32,"Координаты",18)
    for i=1,7 do
        local row=btn(right,18,49+(i-1)*45,472,39,"",function() survey.choose(survey.shown[i]) end)
        row.TextSize=15
        survey.rows[i]=row
    end
    btn(right,18,372,136,40,"‹ Назад",function() survey.page=max(1,survey.page-1) refresh() end)
    survey.pages=txt(right,157,372,190,40,"",16,white,true)
    btn(right,350,372,140,40,"Далее ›",function() survey.page+=1 refresh() end)
end


toggleRow(auctions,12,"Auction Sniper","auction")
local price=btn(auctions,18,57,472,34,"",function() app.unit=not app.unit market.reset() refresh() end)
for i,row in ipairs(cfg.filters) do
    local key=row[2]
    local b=btn(auctions,18+((i-1)%2)*240,100+floor((i-1)/2)*28,232,25,row[1],function()
        market.filters[key]=not market.filters[key] market.reset() refresh()
    end)
    table.insert(paints,function() paint(b,market.filters[key]) end)
end
local marketLine=caption(auctions,388,"")
txt(options,18,10,470,34,"Фильтры страницы",20)
local summary=caption(options,49,"")
for i,preset in ipairs({"Выбрать всё","Снять всё","Только незерит","Только броня"}) do
    btn(options,18+((i-1)%2)*240,90+floor((i-1)/2)*54,232,44,preset,function()
        app.otherLots=i==1 market.reset()
        for key in pairs(market.filters) do
            market.filters[key]=i==1 or (i==3 and key:match("^voidite_")~=nil)
                or (i==4 and (key=="voidite_helmet" or key=="voidite_chestplate" or key=="voidite_leggings" or key=="voidite_boots"))
        end
        refresh()
    end)
end
toggleRow(options,193,"Другие предметы","otherLots")
adjust(options,238,"Мин. скидка","discount",1,90,"%")
btn(options,18,286,472,40,"Повторить обзор",function() market.reset() refresh() end)
local extraNote=caption(options,333,"")
caption(options,363,"Сравнение с медианой минимум двух других лотов.")
caption(options,389,"Открой /ah без поиска. Покупка только вручную.")
toggleRow(combat,10,"Auto Totem","totem")
local totemLine=caption(combat,50,"")
toggleRow(combat,87,"Auto Trap  ·  2×2×2","trap")
toggleRow(combat,134,"Другие блоки без обсидиана","anyBlock")
toggleRow(combat,181,"Auto Web  ·  после удара","web")
local trapLine=caption(combat,226,"")
local trigger=btn(combat,18,255,472,34,"",function()
    app.byHit=not app.byHit ext.hit=nil refresh()
end)
table.insert(paints,function()
    trigger.Text=app.byHit and "Auto Trap    /    После удара" or "Auto Trap    /    Ближайший игрок • один раз"
end)
caption(combat,292,"Первое лицо. Отпусти удар. Для крыши возможен прыжок.")
toggleRow(combat,324,"Target HUD","targetHud")
caption(combat,374,"Приоритет у цели ловушки, удара и KillAura.")
toggleRow(visuals,9,"Base Radar  ·  5+ сундуков","radar")
caption(visuals,53,"Радиус как у Block ESP. Север сверху.")
toggleRow(visuals,94,"Item ESP","items")
adjust(visuals,140,"Радиус предметов","itemRadius",6,196," бл.")
toggleRow(visuals,187,"Trajectories","arcs")
caption(visuals,231,"Зелёный — прогноз броска. Жёлтый — след снаряда.")
btn(visuals,18,276,472,40,"Freecam   [F6]",function() ext.startCamera() end)
adjust(visuals,326,"Скорость камеры","camSpeed",1,50," бл/с")
local camLine=caption(visuals,378,"")
toggleRow(gfx,10,"Shulker Preview","preview")
caption(gfx,51,"Выбери шалкер в руке или на курсоре инвентаря.")
adjust(gfx,94,"Размер HUD","hudScale",60,130,"%")
local aspect=btn(gfx,18,151,472,41,"",function()
    app.aspect=app.aspect%#ext.ratios+1 refresh()
end)
caption(gfx,197,"Кадрирование по центру без растяжения и изменения FOV.")
local light=btn(gfx,18,247,472,41,"",function() perf.setBright(not perf.bright) refresh() end)
local boost=btn(gfx,18,300,472,41,"",function() setFast(not perf.on) if ui.paintBoost then ui.paintBoost() end refresh() end)
caption(gfx,358,"Общие настройки с вкладкой «Графика».")
table.insert(paints,function()
    aspect.Text="Aspect Ratio    /    "..ext.ratios[app.aspect][1]
    light.Text="FullBright    /    "..(perf.bright and "Вкл" or "Выкл") paint(light,perf.bright)
    boost.Text="FPS Boost    /    "..(perf.on and "Вкл" or "Выкл") paint(boost,perf.on)
end)
toggleRow(hide,10,"No Render","noRender")
for i,pair in ipairs({{"Огонь на экране","fire"},{"Вспышка урона","hurt"},{"Анимация тотема","pop"},
    {"Дождь и снег","rain"},{"Вспышка молнии","lightning"},{"Частицы зелий","potion"}}) do
    toggleRow(hide,22+i*47,pair[1],pair[2])
end
caption(hide,362,"Вкл — скрывать эффект при активном No Render.")
caption(hide,389,"При отключении настройки отображения вернутся.")

table.insert(paints,function()
    combat.Visible=group==4 visuals.Visible=group==4
    gfx.Visible=group==5 hide.Visible=group==5
    lookCard.Visible=group==6 handCard.Visible=group==6
    survey.left.Visible=group==7 survey.right.Visible=group==7
    if group==7 then survey.paint() end
    extraNote.Text=market.details or ""
    totemLine.Text=ext.totemNote trapLine.Text=ext.trapNote camLine.Text=ext.camNote
    people.Visible=group==1 blocks.Visible=group==1
    helpers.Visible=group==2 flying.Visible=group==2
    auctions.Visible=group==3 options.Visible=group==3
    local n=0
    for _,on in pairs(market.filters) do if on then n+=1 end end
    summary.Text="Выбрано  "..n.." из "..#cfg.filters
    aimLine.Text=app.aim and app.aimState or "G • Aura 360°     Друзья исключены"
    scanLine.Text=app.scanState or "Поиск только по загруженным чанкам"
    paint(start,not farm.on) start.Text=farm.on and "Стоп   [H]" or "Начать поиск"
    farmLine.Text=farm.on and mine.status or farm.note or "Готов к запуску"
    totals.Text="Сломано  "..(farm.total or 0).."       Подобрано  "..(farm.picked or 0)
    fly.Text=flight.on and "Fly v23  ·  выключить" or "Fly v23  ·  включить"
    flyLine.Text=flight.note
    flight.runLine.Text=not app.run and "Speed выключен" or flight.on and "Speed на паузе во время Fly" or
        "Последний замер бега  ·  "..(flight.runLast or "—").." бл/с"
    price.Text=app.unit and "Сравнивать за штуку" or "Сравнивать за лот"
    marketLine.Text=market.status
end)
ui.toggleAim=function() app.aim=not app.aim dropAim() refresh() end


local friends,widgets={},{}
local pending,checkAfter=0,0
local lock
local function requestStatus(p,now)
    local f=friends[p]
    if not f then f={expires=0,retry=0} friends[p]=f end
    if f.loading or now<f.retry or pending>=3 or now<checkAfter then return end
    checkAfter=now+.06
    f.loading=true pending+=1
    task.spawn(function()
        local ok,isFriend=pcall(function() return me:IsFriendsWithAsync(p.UserId) end)
        pending-=1
        if not live or p.Parent~=Players or friends[p]~=f then return end
        local t=os.clock()
        f.loading=nil
        if ok and type(isFriend)=="boolean" then
            f.friend=isFriend
            f.expires=t+65 f.retry=t+55
        else
            f.friend=nil f.expires=0 f.retry=t+8
        end
    end)
end
local function forget(p)
    local w=widgets[p]
    if w then w.frame:Destroy() widgets[p]=nil end
    friends[p]=nil
    if lock==p then dropAim() end
end
connect(Players.PlayerRemoving,forget)
local function target(p)
    if p==me or p.Parent~=Players or p.UserId<=0 then return end
    local ch=p.Character
    if not ch or not ch.Parent then return end
    local root=ch:FindFirstChild("HumanoidRootPart")
    local head=ch:FindFirstChild("Head")
    local hum=ch:FindFirstChildOfClass("Humanoid")
    if not root or not root:IsA("BasePart") or not validPos(root.Position) then return end
    if not head or not head:IsA("BasePart") or not validPos(head.Position) then return end
    local hp,cap=readHealth(hum)
    if hp and hp<=0 then return end
    local length=(head.Position-root.Position).Magnitude
    if not finite(length) or length>4*B then return end
    return ch,root,head,hp,cap,hum
end
local function gearName(id,armor)
    if not finite(id) or id<=0 or id%1~=0 then return end
    local get=client.items and client.items.Get
    local ok,def=false,nil
    if type(get)=="function" then ok,def=pcall(get,id) end
    if not ok or type(def)~="table" then return "#"..id end
    local key=type(def.key)=="string" and def.key or ""
    if armor then
        local material=key:match("^([%w]+)_")
        local short=material and Build.visual.materials[material]
        if short then return short end
    end
    local label=type(def.name)=="string" and def.name or key:gsub("_"," ")
    if label=="" then return "#"..id end
    return label
end
local function gearText(p)
    local armor={}
    for i,attr in ipairs(Build.visual.armor) do
        local name=gearName(p:GetAttribute(attr),true)
        if name then table.insert(armor,Build.visual.slots[i].." "..name) end
    end
    local function hand(attr)
        local id=p:GetAttribute(attr)
        if id==0 then return "—" end
        return gearName(id,false) or "?"
    end
    return table.concat(armor,"   ·   "),"П  "..hand(Build.visual.right).."     /     Л  "..hand(Build.visual.left)
end
local function updateGear(w,p,now)
    local on=app.labels and app.gear
    if on and (w.char~=p.Character or now>=(w.gearTime or 0)) then
        local armor,hands=gearText(p)
        w.char,w.gearTime=p.Character,now+.20
        if w.armor.Text~=armor then w.armor.Text=armor end
        if w.hands.Text~=hands then w.hands.Text=hands end
    end
    local armored=on and w.armor.Text~=""
    if w.armor.Visible~=armored then w.armor.Visible=armored end
    if w.hands.Visible~=on then w.hands.Visible=on end
end
local function buildWidget(p)
    local frame=area(layer,0,0,0,0,base)
    frame.BackgroundTransparency=1
    local edge=new("UIStroke",frame,{Thickness=1.6,Color=white})
    local tag=txt(frame,0,-28,245,23,"",13,white,true)
    tag.AnchorPoint=Vector2.new(.5,0)
    tag.Position=UDim2.new(.5,0,0,-28)
    tag.BackgroundColor3=base tag.BackgroundTransparency=.13
    round(tag,5)
    local bar=area(frame,-6,0,4,0,base)
    bar.Size=UDim2.new(0,4,1,0)
    local fill=area(bar,0,0,4,0,green)
    fill.AnchorPoint=Vector2.new(0,1)
    fill.Position=UDim2.fromScale(0,1)
    local function equipmentLine(y,c)
        local row=txt(frame,0,0,338,20,"",12,c,true)
        row.AnchorPoint=Vector2.new(.5,0)
        row.Position=UDim2.new(.5,0,0,y)
        row.BackgroundColor3=base row.BackgroundTransparency=.12
        round(row,5)
        return row
    end
    local w={frame=frame,edge=edge,tag=tag,bar=bar,fill=fill,hands=equipmentLine(-50,white),armor=equipmentLine(-72,swatches[5])}
    widgets[p]=w
    return w
end
local pass=0
-- Camera:WorldToScreenPoint and AbsolutePosition share the GUI origin. Cache
-- the live origin after rotation/layout, never guess a notch or top-bar size.
function ext.project(camera,point)
    local p,on=camera:WorldToScreenPoint(point)
    local o=ext.origin
    return Vector3.new(p.X-o.X,p.Y-o.Y,p.Z),on and p.Z>.01
end
function ext.frame(parent,w,h,r)
    local f=round(area(parent,0,0,w,h,rgb("0B0C0E")),r or 10)
    f.BackgroundTransparency=.08
    new("UIStroke",f,{Thickness=1,Color=rgb("494A50"),Transparency=.38})
    return f
end
function ext.head(f,title,width)
    ui.hudLogo(f,12,10,17)
    local t=txt(f,36,3,width-46,28,title,12,white)
    t.Font=Enum.Font.GothamBold
    area(f,12,33,width-24,1,rgb("323336"))
    return t
end
-- Explicit mattes with an exact central aperture. No edits to camera, aim or FOV.
ext.ratios={{"Экран",0},{"4:3",4/3},{"5:4",5/4},{"16:9",16/9},{"16:10",16/10},{"21:9",21/9}}
ext.mask={}
for i=1,4 do
    local f=area(layer,0,0,1,1,rgb("000000"))
    f.ZIndex=6 f.Visible=false f.Active=false ext.mask[i]=f
end
function ext.aspectSize(w,h,r)
    if r==0 or w<1 or h<1 then return 0,0 end
    return math.round(max(0,(w-h*r)*.5)),math.round(max(0,(h-w/r)*.5))
end
function ext.layout()
    local a=layer.AbsoluteSize
    ext.origin=layer.AbsolutePosition
    local index=screen.Enabled and not panel.Visible and not ext.cam and app.aspect or 1
    if a==ext.size and index==ext.ratio and ext.oldScale==app.hudScale then return end
    ext.oldScale=app.hudScale
    ext.size,ext.ratio=a,index
    local w,h=a.X,a.Y
    local x,y=ext.aspectSize(w,h,ext.ratios[index][2])
    for i,b in ipairs(ext.mask) do
        local vertical=i<=2
        b.Visible=vertical and x>0 or not vertical and y>0
        b.Size=UDim2.fromOffset(vertical and x or w,vertical and h or y)
        b.Position=UDim2.fromOffset(i==2 and w-x or 0,i==4 and h-y or 0)
    end
    local inset=screen.AbsolutePosition-ext.origin
    local left,top=max(x,inset.X),max(y,inset.Y)
    local innerW,innerH=w-2*x,h-2*y
    local scale=min(Input.TouchEnabled and .76 or 1,innerW/330,innerH/370)*app.hudScale/100
    scale=max(.25,min(scale,innerW/300,innerH/240))
    for _,obj in ipairs({ext.hud,ext.radar,ext.tape,ext.report}) do obj.UIScale.Scale=scale end
    ext.radar.Position=UDim2.fromOffset(left+12,top+max(8,(innerH-202*scale)*.29))
    ext.hud.Position=UDim2.fromOffset((w-270*scale)*.5,y+innerH*.62)
    ext.report.Position=UDim2.fromOffset((w-300*scale)*.5,y+innerH*.18)
    ext.tape.UIScale.Scale=min(scale,innerW/435)
    ext.tape.Position=UDim2.fromOffset((w-420*ext.tape.UIScale.Scale)*.5,y+innerH*.88)
    local zoom=max(.2,min(1,(innerW-16)/470,innerH*.50/224))
    ext.preview.UIScale.Scale=zoom
    ext.preview.Position=UDim2.fromOffset(w*.5-235*zoom,y+innerH*.20)
end

-- Effects are owned by the place. Only override local drawing properties.
-- Disconnect before restoring to avoid a write loop on unload.
ext.fx={}
function ext.releaseEffect(record)
    if record.add then record.add:Disconnect() end
    if record.remove then record.remove:Disconnect() end
    for o,t in pairs(record.refs) do
        t.link:Disconnect()
        if o.Parent and o[t.key]==t.value then o[t.key]=t.before end
    end
end
function ext.mute(record,o)
    if record.refs[o] then return end
    local k,value
    if o:IsA("ScreenGui") or o:IsA("ParticleEmitter") or o:IsA("Beam") or o:IsA("Trail") or o:IsA("Light")
        or o:IsA("BillboardGui") or o:IsA("SurfaceGui") then k,value="Enabled",false
    elseif o:IsA("BasePart") or o:IsA("Decal") then k,value="LocalTransparencyModifier",1
    else return end
    local t={before=o[k],key=k,value=value}
    record.refs[o]=t
    t.link=o:GetPropertyChangedSignal(k):Connect(function()
        if live and record.refs[o]==t and o[k]~=value then t.before=o[k] o[k]=value end
    end)
    if t.before~=value then o[k]=value end
end
function ext.effects()
    for id,name in pairs(cfg.effects) do
        local scene=id=="potion" or id=="weather" or id=="rain"
        local on=app.noRender and app[id=="weather" and "rain" or id] and screen.Enabled and client.verified
        local obj=on and (scene and workspace or gui):FindFirstChild(name)
        local old=ext.fx[id]
        if old and old.obj~=obj then ext.releaseEffect(old) ext.fx[id]=nil end
        if obj and not ext.fx[id] then
            local record={obj=obj,refs={}}
            ext.fx[id]=record
            ext.mute(record,obj)
            if scene then
                record.add=obj.DescendantAdded:Connect(function(o) ext.mute(record,o) end)
                record.remove=obj.DescendantRemoving:Connect(function(o)
                    local t=record.refs[o]
                    if t then
                        t.link:Disconnect() record.refs[o]=nil
                        if o[t.key]==t.value then o[t.key]=t.before end
                    end
                end)
                for _,o in ipairs(obj:GetDescendants()) do ext.mute(record,o) end
            end
        end
    end
end
-- Shared.ShulkerBoxRules.DropStack stores packed rows under stack.data.box.
function ext.unpackBox(stack)
    local rules=client.boxes
    if not rules or rules.SLOTS~=cfg.boxSlots or type(stack)~="table" or not finite(stack.id)
        or not rules.IsBoxItem(stack.id) then return end
    local box=type(stack.data)=="table" and stack.data.box
    if type(box)~="table" then return {},"Нет данных о содержимом" end
    local slots,count={},0
    for _,row in pairs(box) do
        count+=1
        if count>cfg.boxSlots or type(row)~="table" or not finite(row.s) or row.s%1~=0
            or row.s<1 or row.s>cfg.boxSlots or slots[row.s] or not finite(row.id) or row.id<=0 or row.id%1~=0
            or not finite(row.count) or row.count%1~=0 or row.count<1 or not rules.CanHold(row.id) then
            return {},"Неполные данные шалкера"
        end
        local item=client.items.Get(row.id)
        if not item or not finite(item.maxStack) or row.count>item.maxStack then return {},"Неизвестный предмет" end
        slots[row.s]={name=tostring(item.name or item.key or row.id),count=row.count,id=row.id}
    end
    return slots,("%d / %d"):format(count,cfg.boxSlots)
end
ext.preview=ext.frame(layer,470,224,12)
ext.preview.Visible=false ext.preview.ZIndex=8
new("UIScale",ext.preview,{Scale=1})
ext.boxTitle=ext.head(ext.preview,"SHULKER",470)
ext.boxLine=txt(ext.preview,10,190,450,28,"",14,muted,true)
ext.tiles={}
for i=1,cfg.boxSlots do
    local b=btn(ext.preview,12+(i-1)%9*50,41+floor((i-1)/9)*49,46,45,"",function()
        ext.selected=i ext.showSlot()
    end)
    b.TextSize=11
    b.TextWrapped=true
    connect(b.MouseEnter,function() if not Input.TouchEnabled then ext.selected=i ext.showSlot() end end)
    ext.tiles[i]=b
end
function ext.showSlot()
    local row=ext.content and ext.content[ext.selected]
    ext.boxLine.Text=row and ("#%d   %s   ×%d"):format(ext.selected,row.name,row.count) or "Наведи или нажми на ячейку"
end
function ext.boxView()
    local st=client.state
    local inv=st and st.Inventory
    if not app.preview or not client.verified or not client.items or not inv or panel.Visible or not screen.Enabled
        or not focused or GS.MenuIsOpen or ext.cam or not st.GetHeldStack then ext.preview.Visible=false return end
    local stack=inv.cursor or st.GetHeldStack()
    local items,info=ext.unpackBox(stack)
    if not items then ext.preview.Visible=false return end
    if ext.stack~=stack then ext.selected=nil ext.stack=stack end
    ext.content=items
    ext.boxTitle.Text="SHULKER    /    "..info
    for i,b in ipairs(ext.tiles) do
        local item=items[i]
        local name=item and item.name or ""
        local boundary=utf8.offset(name,6)
        local short=boundary and name:sub(1,boundary-1) or name
        local t=item and short.."\n×"..item.count or ""
        if b.Text~=t then b.Text=t end
        b.BackgroundColor3=ext.selected==i and rgb("24543D") or item and surface or rgb("16171A")
        b.TextColor3=white
    end
    ext.showSlot()
    ext.preview.Visible=true
end

local function drawPlayer(camera,p,root,head,hp,cap,dist,now,hum)
    local mid,visible=ext.project(camera,root.Position)
    if not visible or mid.Z<.05 then return end
    local h=head.Position.Y+head.Size.Y*.52
    local feet=hum and ext.feet(root,hum)
    local low=feet and feet*B or root.Position.Y-max(root.Size.Y*.65,h-root.Position.Y)
    local top=ext.project(camera,Vector3.new(head.Position.X,h,head.Position.Z))
    local bottom=ext.project(camera,Vector3.new(root.Position.X,low,root.Position.Z))
    if top.Z<.05 or bottom.Z<.05 then return end
    local height=clamp(math.abs(bottom.Y-top.Y),14,camera.ViewportSize.Y*1.6)
    local width=max(9,height*.5)
    local w=widgets[p] or buildWidget(p)
    local f=friends[p]
    local color=f and f.friend==true and green or allowed(f,now) and swatches[1] or muted
    local x=math.round((max(top.X,bottom.X,mid.X)+min(top.X,bottom.X,mid.X)-width)*.5)
    local y=math.round((top.Y+bottom.Y-height)*.5)
    local sx,sy=math.round(width),math.round(height)
    if w.x~=x or w.y~=y then w.x,w.y=x,y w.frame.Position=UDim2.fromOffset(x,y) end
    if w.sx~=sx or w.sy~=sy then w.sx,w.sy=sx,sy w.frame.Size=UDim2.fromOffset(sx,sy) end
    if w.color~=color then w.color=color w.edge.Color=color w.tag.TextColor3=color end
    if w.tag.Visible~=app.labels then w.tag.Visible=app.labels end
    local meters,health=math.round(dist),hp and math.ceil(hp)
    if app.labels and (w.dist~=meters or w.hp~=health) then
        w.dist,w.hp=meters,health
        w.tag.Text=p.Name.."   "..meters.." бл.   "..(health and health.." HP" or "HP ?")
    end
    if w.gearOn~=(app.labels and app.gear) or (w.gearOn and (w.char~=p.Character or now>=(w.gearTime or 0))) then
        w.gearOn=app.labels and app.gear
        updateGear(w,p,now)
    end
    local bar=app.labels and hp~=nil
    if w.bar.Visible~=bar then w.bar.Visible=bar end
    if bar then
        local ratio=clamp(hp/cap,0,1)
        if w.ratio~=ratio then
            w.ratio=ratio
            w.fill.Size=UDim2.fromScale(1,ratio)
            w.fill.BackgroundColor3=ratio>.5 and green or ratio>.25 and swatches[3] or swatches[1]
        end
    end
    w.pass=pass
    if not w.frame.Visible then w.frame.Visible=true end
end
local function hidePlayers()
    if ext.espHidden then return end
    for _,w in pairs(widgets) do w.frame.Visible=false end
    ext.espHidden=true
end
local list={}
local nextList=0
local function updatePlayers(cam,localPos,now)
    if not app.players and not app.aim and not app.strafe and not app.trap and not app.web and not app.targetHud then hidePlayers() return end
    pass+=1
    if now>=nextList then
        list=Players:GetPlayers()
        nextList=now+.3
    end
    if not app.players and not app.aim and not app.strafe and not app.trap and not app.web then hidePlayers() return end
    local poll=now>=(ext.nextFriends or 0)
    if not app.players then
        hidePlayers()
        if not poll then return end
    else
        ext.espHidden=false
    end
    if poll then ext.nextFriends=now+.10 end
    if poll or not ext.espList then
        local selected=ext.espList or {}
        table.clear(selected)
        for _,p in ipairs(list) do
            if p==me or p.Parent~=Players or p.UserId<=0 then continue end
            local ch=p.Character
            local root=ch and ch:FindFirstChild("HumanoidRootPart")
            if root and root:IsA("BasePart") and validPos(root.Position) then
                local dist=(root.Position-localPos).Magnitude/B
                if dist<=max(app.range,app.chase) then requestStatus(p,now) end
                if dist<=app.range+4 then selected[#selected+1]=p end
            end
        end
        ext.espList=selected
    end
    if not app.players then return end
    local shown=0
    for _,p in ipairs(ext.espList) do
        if shown>=cfg.maxPlayers then break end
        local _,root,head,hp,cap,hum=target(p)
        if root then
            local dist=(root.Position-localPos).Magnitude/B
            if dist<=app.range then
                drawPlayer(cam,p,root,head,hp,cap,dist,now,hum)
                shown+=1
            end
        end
    end
    for _,w in pairs(widgets) do if w.pass~=pass and w.frame.Visible then w.frame.Visible=false end end
end
local function safe(orbitOnly)
    if not live or not focused or not screen.Enabled or panel.Visible or GS.MenuIsOpen or Input:GetFocusedTextBox()
        or ext.cam or ext.job or ext.restore or not (app.aim or (orbitOnly and app.strafe)) then return false end
    local mode=me:GetAttribute(Build.visual.mode) or cfg.first
    if mode~=cfg.first and mode~=Build.visual.back and mode~=Build.visual.front then return false end
    if not active.ready or not client.verified or not active.input or not active.state or not active.look
        or active.api~=api or active.api.Seed~=active.seed or active.api.Dimension~=active.dim then return false end
    local st=active.state
    if not st.AimRay or not st.IsMenuOpen or not st.GameInputBlocked or st.IsMenuOpen() or st.GameInputBlocked() then return false end
    if active.input.SecondaryDown or active.input.WandActive then return false end
    return not mine.on and not opt.meal
end
local aura={nextPress=0,nextPick=0}
function aura.brake()
    local h=aura.walk
    aura.walk=nil
    if h and h.Parent then h:Move(Vector3.zero,false) end
    local input=aura.sprint
    aura.sprint=nil
    if input and input.SprintHeld==true then input.SprintHeld=aura.beforeSprint end
end
function aura.resetDelta()
    if aura.owner and aura.owner.TouchLookDelta==ui.auraDelta then aura.owner.TouchLookDelta=Vector2.zero end
    aura.owner,ui.auraDelta=nil,nil
end
dropAim=function()
    if ui.auraFree and ui.endAuraView then ui.endAuraView() end
    lock,aura.model,aura.localChar,ui.auraFree=nil,nil,nil,false
    aura.resetDelta()
    aura.brake()
end
local function aimPoint(eye,p,now)
    if not allowed(friends[p],now) then return end
    local ch,root,head,hp=target(p)
    if not ch or not hp or hp<=0 then return end
    local pt=head.Position*.65+root.Position*.35
    local d=(pt-eye).Magnitude
    if not validPos(pt) or not finite(d) or d<.01 or d>app.chase*B then return end
    return pt,ch,root,d
end

local function clearRay(eye,pt)
    local a=active.api
    if not a then return false end
    local d=pt-eye
    if a.Raycast then
        local r=a.Raycast(eye,d.Unit,max(.01,d.Magnitude/B-.02))
        if r and r.hit~=nil then return r.hit==false end
    end
    -- Some readers return nil on a miss. Traverse only known empty voxels.
    if not active.air or not a.GetBlock or not a.IsLoaded then return false end
    local x,y,z=floor(eye.X/B),floor(eye.Y/B),floor(eye.Z/B)
    local function edge(v,origin,dir)
        if math.abs(dir)<1e-8 then return math.huge end
        return ((v+(dir>0 and 1 or 0))*B-origin)/dir
    end
    for _=1,3*app.range+4 do
        if not a.IsLoaded(x,z) or (a.IsPending and a.IsPending(x,y,z)) or a.GetBlock(x,y,z)~=active.air then return false end
        local tx,ty,tz=edge(x,eye.X,d.X),edge(y,eye.Y,d.Y),edge(z,eye.Z,d.Z)
        if min(tx,ty,tz)>=1 then return true end
        if tx<=ty and tx<=tz then x+=math.sign(d.X)
        elseif ty<=tz then y+=math.sign(d.Y) else z+=math.sign(d.Z) end
    end
    return false
end
-- Retain a visible opponent while chasing. No angular filter and no forced
-- facing packets: OpenCraft moves its own view via the usual look input.
function aura.pick(eye,now)
    if lock then
        local point,ch,root=aimPoint(eye,lock,now)
        if point and ch==aura.model and clearRay(eye,point) then return point,root end
        aura.brake()
        lock,aura.model=nil,nil
        aura.nextPick=0
    end
    if now<aura.nextPick then return end
    aura.nextPick=now+.09
    local order={}
    for _,p in ipairs(list) do
        local pt,ch,root,d=aimPoint(eye,p,now)
        if pt then order[#order+1]={point=pt,p=p,ch=ch,root=root,d=d} end
    end
    table.sort(order,function(a,b)
        if a.d==b.d then return a.p.UserId<b.p.UserId end
        return a.d<b.d
    end)
    for i=1,min(#order,cfg.maxPlayers) do
        local c=order[i]
        if clearRay(eye,c.point) then
            lock,aura.model,aura.localChar=c.p,c.ch,me.Character
            return c.point,c.root
        end
    end
end
-- Target-relative motion in XZ. A radial correction converges to the selected radius.
function aura.tangent(flat,radius,sign)
    local dist=flat.Magnitude
    if dist<.001 then return Vector3.new(sign,0,0) end
    local dir=flat.Unit
    local radial=clamp((dist-radius)*.82,-1,1)
    return dir*radial+Vector3.new(-dir.Z,0,dir.X)*(math.sqrt(max(0,1-radial*radial))*sign)
end
function aura.room(root,hum,move)
    local feet=ext.feet(root,hum)
    if not feet then return false end
    local y=floor(feet+.08)
    if flight.on and flight.clip and app.noclip then return true end
    local reach=flight.on and min(app.speed,flight.speedLimit or app.speed) or app.run and app.runSpeed or hum.WalkSpeed/B
    local steps=clamp(math.ceil((.65+reach*.08)*2),2,8)
    for i=1,steps do
        local p=root.Position/B+move*(i*.5)
        local x,z=floor(p.X),floor(p.Z)
        if voxel(x,y,z)~=active.air or voxel(x,y+1,z)~=active.air then return false end
        if not flight.on then
            local id=voxel(x,y-1,z)
            if not id or id==Build.lava or not active.reg.IsSolid(id) then return false end
        end
    end
    return true
end
function aura.orbit(hum,root,other)
    if hum.SeatPart or root.Anchored or not other.Parent or not active.air then aura.brake() return end
    local delta=(other.Position-root.Position)/B
    local flat=Vector3.new(delta.X,0,delta.Z)
    local sign=app.reverse and -1 or 1
    if aura.flipUntil and os.clock()<aura.flipUntil then sign=-sign end
    local move=aura.tangent(flat,app.orbit,sign)
    if not aura.room(root,hum,move) then
        local alt=aura.tangent(flat,app.orbit,-sign)
        if not aura.room(root,hum,alt) then aura.brake() return end
        aura.flipUntil=sign==(app.reverse and -1 or 1) and os.clock()+1.2 or nil
        move=alt
    end
    if aura.walk~=hum or aura.sprint then aura.brake() end
    aura.walk=hum
    hum:Move(move,false)
end
function aura.strafeStep(dt)
    if dt<=0 or dt>.18 or not safe(true) then dropAim() return end
    local ch=me.Character
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    if not root or not hum or hum.Health<=0 or not validPos(root.Position) or (aura.localChar and aura.localChar~=ch) then
        dropAim() return
    end
    local eye=active.state.AimRay()
    if not validPos(eye) or (eye-root.Position).Magnitude>B*2 then dropAim() return end
    local point,other=aura.pick(eye,os.clock())
    if not point or not safe(true) or lock.Character~=aura.model then dropAim() return end
    aura.orbit(hum,root,other)
end

function aura.follow(hum,root,other,input)
    if app.strafe then aura.orbit(hum,root,other) return end
    if not app.follow or hum.SeatPart then aura.brake() return end
    local d=other.Position-root.Position
    local flat=Vector3.new(d.X,0,d.Z)
    if flat.Magnitude<=B*1.65 then aura.brake() return end
    local move=flat.Unit
    local nextPos=(root.Position+move*B*.75)/B
    local x,y,z=floor(nextPos.X),floor(nextPos.Y),floor(nextPos.Z)
    local a=active.api
    if not a.IsLoaded(x,z) then aura.brake() return end
    if not flight.on then
        local floorFound=false
        for n=0,3 do
            local id=a.GetBlock(x,y-n,z)
            if not finite(id) or id==Build.lava then aura.brake() return end
            if id~=Build.air and active.reg.IsSolid(id) then floorFound=true break end
        end
        if not floorFound then aura.brake() return end
    end
    if aura.walk and aura.walk~=hum then aura.brake() end
    if not aura.sprint and input.SprintHeld==false then
        aura.sprint,aura.beforeSprint=input,input.SprintHeld
        input.SprintHeld=true
    end
    aura.walk=hum
    hum:Move(move*clamp((flat.Magnitude/B-1.6)*1.6,.15,1),false)
end
function aura.steer(inp,look,settings,forward,delta,dt)
    local yaw,dp,pitch=angles(forward,delta,dt)
    if math.abs(yaw)+math.abs(dp)<.0008 then return end
    local m=look.Mul(settings.lookTouchMul)
    if not finite(m) or m<=0 then return end
    local sy=(settings.invertMouseY and -1 or 1)*(active.invert or 1)
    local dx=-math.deg(yaw)/m*(settings.invertMouseX and -1 or 1)
    local dy=-math.deg(dp)/m*sy
    local ux,uy=look.TouchDegrees(1,dy>=0 and 1 or -1,pitch)
    if not finite(ux) or ux<=0 or not finite(uy) or math.abs(uy)<.001 then return end
    aura.owner=inp
    ui.auraDelta=Vector2.new(dx/ux,dy/math.abs(uy))
    inp.TouchLookDelta=ui.auraDelta
end
local function approach(dt)
    aura.resetDelta()
    if not app.aim then return end
    if dt<=0 or dt>.18 or not safe() then
        dropAim()
        app.aimState=active.ready and "Пауза  ·  меню, камера или добыча" or "Жду данные OpenCraft"
        return
    end
    local ch=me.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    local st,inp,look=active.state,active.input,active.look
    local c=client.constants
    if not (c and c.COMBAT_REACH_BLOCKS==cfg.combatReach and c.PVP_MIN_ATTACK_INTERVAL==cfg.attackInterval
        and st.AttackCharge and inp.PrimaryPressed and inp.PrimaryReleased and inp.TouchLookDelta and look.TouchDegrees and look.Mul) then
        dropAim() app.aimState="Несовместимый ввод или версия" return
    end
    if not root or not hum or hum.Health<=0 or inp.PrimaryDown or (aura.localChar and aura.localChar~=ch) then
        dropAim() app.aimState="Пауза  ·  персонаж или ручной ввод" return
    end
    local eye,forward=st.AimRay()
    if not validPos(eye) or not validPos(forward) or (eye-root.Position).Magnitude>B*2 or math.abs(forward.Magnitude-1)>.02 then
        dropAim() app.aimState="Жду луч прицела" return
    end
    local now=os.clock()
    local point,other=aura.pick(eye,now)
    if not point then dropAim() app.aimState="Нет видимой цели  ·  "..app.chase.." бл." return end
    if not safe() or me.Character~=ch or lock.Character~=aura.model then dropAim() return end
    ui.auraFree=app.silent
    if ui.auraFree then opt.capture() end
    aura.follow(hum,root,other,inp)
    app.aimState="Цель  ·  "..lock.Name
    if app.silent or inp.TouchLookDelta.Magnitude<=.01 then
        aura.steer(inp,look,st.Settings or {},forward,point-eye,dt)
    end
end
-- Camera + 1 consumes look input. Re-read the actual ray afterwards. The
-- ordinary PrimaryPressed handler performs its own entity pick and cooldown.
function aura.press()
    if not lock or not safe() then return end
    local now=os.clock()
    if now<aura.nextPress then return end
    local st,inp=active.state,active.input
    local char=me.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if char~=aura.localChar or not root or not hum or hum.Health<=0 or inp.PrimaryDown then return end
    local eye,dir=st.AimRay()
    if not validPos(eye) or not validPos(dir) or (eye-root.Position).Magnitude>B*2 or math.abs(dir.Magnitude-1)>.02 then return end
    local point,ch,_,distance=aimPoint(eye,lock,now)
    if not point or ch~=aura.model or distance>B*cfg.combatReach then return end
    local delta=point-eye
    local along=delta:Dot(dir)
    if along<=0 or (delta-dir*along).Magnitude>B*.14 or not clearRay(eye,point) then return end
    local charge=st.AttackCharge()
    if charge~=nil and (not finite(charge) or charge<.99 or charge>1) then return end
    if not safe() or inp~=client.input or st~=client.state or lock.Character~=ch or not allowed(friends[lock],now)
        or inp.PrimaryDown or not live or not app.aim then return end
    aura.nextPress=now+cfg.attackInterval
    local previous=inp.PrimarySource
    inp.PrimarySource="mouse"
    inp.PrimaryDown=true
    local ok,err=pcall(function() inp.PrimaryPressed:Fire() end)
    if inp.PrimarySource=="mouse" then
        inp.PrimaryDown=false
        inp.PrimarySource=previous
        local released,why=pcall(function() inp.PrimaryReleased:Fire() end)
        if not released then error(why) end
    end
    if not ok then error(err) end
end

-- InventoryOps.Apply "swap_offhand" (2073–2164) exchanges the selected
-- inventory slot with offhand[1], preserving the previously held stack.
function ext.ready()
    local st=client.state
    local ch=me.Character
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    return live and active.ready and client.verified and st and st==active.state and focused and screen.Enabled
        and not panel.Visible and not GS.MenuIsOpen and not Input:GetFocusedTextBox() and not ext.cam
        and hum and hum.Health>0 and not hum.SeatPart and not st.IsMenuOpen() and not st.GameInputBlocked()
        and active.api==api and api.Dimension==active.dim and api.Seed==active.seed
end
function ext.inv()
    if not ext.ready() or not sale.validInventory() or opt.meal or sale.job or mine.seal or farm.pending then return end
    local st,inp=client.state,client.input
    local inv=st.Inventory
    if not inp or inp.WandActive or inp.PrimaryDown or inp.SecondaryDown or inv.cursor or st.InvPending()~=0
        or not finite(inv.heldSlot) or inv.heldSlot%1~=0 or inv.heldSlot<1 or inv.heldSlot>Build.sale.hotbar then return end
    return inv,st,inp
end
function ext.isTotem(stack)
    if type(stack)~="table" or stack.count~=1 or not finite(stack.id) then return false end
    local def=client.items.Get(stack.id)
    return def and def.totem==true and def.key==cfg.totemKey
end
function ext.totem(now)
    if not app.totem or now<(ext.nextTotem or 0) or ext.restore or ext.job then return end
    ext.nextTotem=now+.10
    local inv,st=ext.inv()
    if not inv or type(inv.offhand)~="table" then return end
    if ext.isTotem(inv.offhand[1]) then
        ext.totemNote="Тотем во второй руке" ext.totemCheck=nil return
    end
    if ext.totemCheck then
        if now<ext.totemCheck then return end
        ext.totemCheck=nil ext.totemNote="Смена не подтверждена" ext.nextTotem=now+1 return
    end
    for i=Build.sale.slots,1,-1 do
        if ext.isTotem(inv.slots[i]) then
            if sale.command(st,"swap_offhand",i) then
                ext.totemCheck=now+.75 ext.totemNote="Проверяю вторую руку"
            else ext.nextTotem=now+1 ext.totemNote="Отказ смены слота" end
            return
        end
    end
    ext.totemNote="В инвентаре нет тотемов"
end
function ext.material(inv,web)
    local best,score
    for i=1,Build.sale.slots do
        local stack=inv.slots[i]
        if type(stack)=="table" and finite(stack.id) and stack.id%1==0 and stack.id>0 and finite(stack.count)
            and stack.count%1==0 and stack.count>0 then
            local item=client.items.Get(stack.id)
            local id=item and item.blockId
            if not finite(id) or not finite(item.maxStack) or stack.count>item.maxStack then continue end
            local def=client.reg.Get(id)
            if web then
                if def and id==client.reg.ID.Cobweb and def.key==cfg.webKey then
                    return {slot=i,id=stack.id,block=id,count=stack.count}
                end
            elseif def and not def.liquid and client.reg.IsFullCube(id) and client.reg.IsSolid(id) then
                local obs=def.key=="obsidian"
                local ok=obs or (app.anyBlock and (Build.terrain[def.key] or Build.plugs[def.key]
                    or (not def.interactive and not def.falling and not classify(def.key)
                    and not string.find(def.key or "","ore",1,true))))
                if ok then
                    local n=(obs and 1000 or 0)+(i==inv.heldSlot and 240 or i<=Build.sale.hotbar and 100 or 0)+stack.count
                    if not score or n>score then best={slot=i,id=stack.id,block=id,count=stack.count} score=n end
                end
            end
        end
    end
    return best
end
function ext.equip(inv,st,m)
    local i=inv.heldSlot
    m.back,m.state,m.char=i,st,me.Character
    m.original=inv.slots[i] and inv.slots[i].id
    if m.slot==i then return true end
    if m.slot>Build.sale.hotbar then
        m.bag,m.slot=m.slot,i
        return sale.command(st,"swap",m.bag,i)
    end
    return sale.command(st,"select_hotbar",m.slot)
end
function ext.returnSlot(now)
    local m=ext.restore
    if not m then return end
    if now>m.untilAt or m.char~=me.Character or m.state~=client.state then
        ext.restore=nil ext.trapNote="Проверь выбранный слот" return
    end
    local inv,st=ext.inv()
    if not inv or mine.on then return end
    if inv.heldSlot~=m.slot then ext.restore=nil return end
    local prev=inv.slots[m.bag or m.back]
    local cur=inv.slots[m.slot]
    if (prev and prev.id)~=m.original or (cur and (cur.id~=m.id or cur.count>m.count)) then
        ext.restore=nil return
    end
    local ok
    if m.bag then ok=sale.command(st,"swap",m.bag,m.back)
    elseif m.back~=m.slot then ok=sale.command(st,"select_hotbar",m.back) end
    if not ok then
        ext.trapNote="Не удалось вернуть предмет • проверь слот" ext.noticeUntil=now+3
    else
        local held=st.GetHeldStack()
        if inv.heldSlot~=m.back or (held and held.id)~=m.original then
            ext.verifyBack={slot=m.back,id=m.original,at=now+.65,state=st,char=me.Character}
        end
    end
    ext.restore=nil
end
function ext.finish(reason)
    local j=ext.job
    local keep=app.trap and app.byHit and j~=nil and not j.web
    ext.job=nil app.trap=keep ext.hit=nil
    if app.web and not j then app.web=false end
    ext.noticeUntil=os.clock()+2.5
    ext.nextTrap=os.clock()+.4
    ext.trapNote=reason or "Остановлен"
    if j and j.mat and (j.mat.bag or j.mat.back~=j.mat.slot) then
        ext.restore=j.mat ext.restore.untilAt=os.clock()+4
    end
    dropAim()
end
function ext.feet(root,hum)
    local h=root.Size.Y*.5+hum.HipHeight
    if hum.RigType~=Enum.HumanoidRigType.R15 then
        local leg=root.Parent:FindFirstChild("Right Leg")
        if not leg then return end
        h+=leg.Size.Y
    end
    return (root.Position.Y-h)/B
end
-- 2x2x2 clear space: four floor cells, sixteen side cells and four lid cells.
-- Diagonal corner pillars are unnecessary for a sealed block face.
function ext.shell(x,y,z)
    local cells={}
    local function add(a,b,c,phase)
        cells[#cells+1]={x=x+a,y=y+b,z=z+c,phase=phase}
    end
    for i=0,1 do
        for k=0,1 do
            add(i,-1,k,0)
            add(-1,k,i,1+k) add(2,k,i,1+k)
            add(i,k,-1,1+k) add(i,k,2,1+k)
            add(i,2,k,3)
        end
    end
    return cells
end
function ext.occupied(p,root,hum)
    local feet=ext.feet(root,hum)
    if not finite(feet) then return true end
    return math.abs(root.Position.X/B-p.x-.5)<.81 and math.abs(root.Position.Z/B-p.z-.5)<.81
        and p.y<feet+1.79 and p.y+1>feet+.01
end
function ext.face(ray,p)
    return ray and ray.hit and finite(ray.nx) and finite(ray.ny) and finite(ray.nz)
        and math.abs(ray.nx)+math.abs(ray.ny)+math.abs(ray.nz)==1
        and ray.vx+ray.nx==p.x and ray.vy+ray.ny==p.y and ray.vz+ray.nz==p.z
end
ext.faces={{0,-1,0},{1,0,0},{-1,0,0},{0,0,1},{0,0,-1},{0,1,0}}
function ext.support(p,eye)
    for _,f in ipairs(ext.faces) do
        local q=cell(p.x+f[1],p.y+f[2],p.z+f[3])
        local id=voxel(q.x,q.y,q.z)
        if not id or not client.reg.IsFullCube(id) or not client.reg.IsSolid(id) then continue end
        local def=client.reg.Get(id)
        if not def or def.interactive or (classify(def.key) and def.key~="obsidian") then continue end
        local mid=(center(p)+center(q))*.5
        for pass=1,2 do
            local point=mid
            if pass==2 then
                local d=eye-mid
                local e=B*.40
                point+=Vector3.new(f[1]==0 and clamp(d.X,-e,e) or 0,f[2]==0 and clamp(d.Y,-e,e) or 0,
                    f[3]==0 and clamp(d.Z,-e,e) or 0)
            end
            local delta=point-eye
            if delta.Magnitude>.01 and delta.Magnitude<B*Build.reach then
                local hit=api.Raycast(eye,delta.Unit,Build.reach)
                if ext.face(hit,p) and hit.vx==q.x and hit.vy==q.y and hit.vz==q.z then return point end
            end
        end
    end
end
function ext.nearest(eye,now,radius,requireEnemy)
    local best,near
    for _,p in ipairs(list) do
        if requireEnemy and not allowed(friends[p],now) then continue end
        local ch,root,head,hp=target(p)
        if not ch or not hp then continue end
        local pt=head.Position*.65+root.Position*.35
        local dist=(pt-eye).Magnitude
        if dist<=radius*B and (not near or dist<near) and clearRay(eye,pt) then best,near=p,dist end
    end
    return best
end
-- HitFeedback.p3 emits a local prediction (PlayerHitFX consumes UserId).
-- Keep a short-lived target through PrimaryDown. Never write the user's PrimaryDown.
function ext.remember(p,now,predicted)
    if not live or not (app.web or app.trap or app.targetHud) or panel.Visible or not focused or ext.cam
        or not active.ready or not p or p==me or not p.Character or not me.Character then return end
    if not predicted and ext.hit and ext.hit.predicted and now-ext.hit.at<.15 then return end
    ext.hit={player=p,char=p.Character,owner=me.Character,world=active.api,dim=active.dim,seed=active.seed,
        at=now,predicted=predicted}
    if app.web or app.trap then requestStatus(p,now) end
end
function ext.lastHit(now)
    local t=ext.hit
    if not t then return end
    if client.input and client.input.PrimaryDown and now-t.at<4 and not panel.Visible and focused then t.held=now end
    if now-(t.held or t.at)>2.2 or t.owner~=me.Character or t.char~=t.player.Character or t.world~=active.api
        or t.dim~=active.dim or t.seed~=active.seed or t.player.Parent~=Players then ext.hit=nil return end
    return t.player
end
function ext.bindHits()
    local h=client.feedback and client.feedback.PlayerHit
    if ext.source==h then return end
    if ext.hitLink then ext.hitLink:Disconnect() ext.hitLink=nil end
    ext.source=h
    if h and h.Connect then
        ext.hitLink=h:Connect(function(id)
            if type(id)=="number" and id>0 then ext.remember(Players:GetPlayerByUserId(id),os.clock(),true) end
        end)
    end
end
function ext.manual(now)
    local down=client.input and client.input.PrimaryDown
    local pressed=down and not ext.down
    ext.down=down
    if panel.Visible or not focused or GS.MenuIsOpen then ext.hit=nil return end
    if not pressed or not ext.ready() or not active.state.AimRay then return end
    local eye,dir=active.state.AimRay()
    if not validPos(eye) or not validPos(dir) then return end
    local best,distance
    for _,p in ipairs(list) do
        local _,root,head,hp=target(p)
        if not hp then continue end
        local d=(root.Position+head.Position)*.5-eye
        local ahead=d:Dot(dir)
        if ahead>0 and ahead<=cfg.combatReach*B and (not distance or ahead<distance)
            and (d-dir*ahead).Magnitude<=B*.34 and clearRay(eye,eye+d) then best,distance=p,ahead end
    end
    if best then ext.remember(best,now,false) end
end
function ext.webCell(r,h,own)
    local y=ext.feet(r,h)
    if not finite(y) then return end
    local p=cell(floor(r.Position.X/B),floor(y+.08),floor(r.Position.Z/B))
    if ext.occupied(p,own,me.Character:FindFirstChildOfClass("Humanoid")) then return end
    return p
end
function ext.blocked(p)
    return api.IsPlaceBlocked and api.IsPlaceBlocked(p.x,p.y,p.z)
end
function ext.beginTrap(inv,st,eye,now)
    local p=ext.lastHit(now)
    if not p and not app.web and not app.byHit then p=ext.nearest(eye,now,Build.reach,true) end
    if not p then ext.trapNote=app.web and "Жду удар по игроку" or "Ищу цель в радиусе 5 блоков" return end
    if not allowed(friends[p],now) then ext.trapNote="Проверяю цель • друзья исключены" return end
    local ch,r,head,hp=target(p)
    local h=ch and ch:FindFirstChildOfClass("Humanoid")
    local feet=h and ext.feet(r,h)
    local own=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
    if not hp or not finite(feet) or not own or (r.Position-eye).Magnitude>B*Build.reach
        or not clearRay(eye,(head.Position+r.Position)*.5) then ext.trapNote="Цель вне видимости" return end
    local x,y,z=floor(r.Position.X/B+.5)-1,floor(feet+.15),floor(r.Position.Z/B+.5)-1
    local cells
    if app.web then
        local q=ext.webCell(r,h,own)
        if not q or voxel(q.x,q.y,q.z)~=Build.air or ext.blocked(q) or not ext.support(q,eye) then
            ext.trapNote="Нет свободной клетки или опоры" return
        end
        cells={q}
    else
        if y<1 or (math.abs(own.Position.X/B-x-1)<1.31 and math.abs(own.Position.Z/B-z-1)<1.31) then
            ext.trapNote="Отойди за границу коробки" return
        end
        if math.abs(feet-y)>.45 or not voxel(x,y-1,z) then ext.trapNote="Жду ровную поверхность" return end
        cells=ext.shell(x,y,z)
    end
    local m=ext.material(inv,app.web)
    if not m then ext.finish(app.web and "Нет паутины" or "Нет подходящих блоков") return end
    dropAim()
    if not ext.equip(inv,st,m) then ext.finish("Не удалось выбрать блок") return end
    ext.hit=nil
    ext.job={player=p,char=ch,mat=m,owner=me.Character,world=active.api,dim=active.dim,seed=active.seed,
        x=x,y=y,z=z,cells=cells,web=app.web,start=now,ready=now+.04,equipping=now+1.25,last=now,cool={},placed=0}
    ext.trapNote="Выбираю слот • "..p.Name
end

-- One ledge above a wall gives the lid an exposed side face. Index zero
-- is a temporary target, never counted among the 24 required shell cells.
function ext.ledge(j,eye,own,hum,now)
    if now<(j.cool[0] or 0) then return end
    local point,slot,score
    for _,p in ipairs(j.cells) do
        if p.phase~=2 or p.y<=0 then continue end
        local x=clamp(p.x,j.x,j.x+1)
        local z=clamp(p.z,j.z,j.z+1)
        if voxel(x,p.y+1,z)~=Build.air or voxel(p.x,p.y+1,p.z)~=Build.air then continue end
        local under=voxel(p.x,p.y,p.z)
        if not under or not client.reg.IsFullCube(under) or not client.reg.IsSolid(under) then continue end
        local ledge=cell(p.x,p.y+1,p.z)
        if ext.occupied(ledge,own,hum) then continue end
        local face=ext.support(ledge,eye)
        if not face then continue end
        local distance=(center(cell(x,p.y+1,z))-eye).Magnitude
        if not score or distance>score then slot,point,score=ledge,face,distance end
    end
    if slot then j.cells[0]=slot return point end
end
function ext.candidate(j,eye,own,hum,r,h,now)
    local best,score,aim
    local done,roof,reachable=0,0,false
    for index,p in ipairs(j.cells) do
        local id=voxel(p.x,p.y,p.z)
        if id and client.reg.IsFullCube(id) and client.reg.IsSolid(id) then
            done+=1
            if p.phase==3 then roof+=1 end
            continue
        end
        if id~=Build.air or now<(j.cool[index] or 0) or ext.occupied(p,own,hum) or ext.occupied(p,r,h) then continue end
        local point=ext.support(p,eye)
        if point then
            if p.phase==3 then reachable=true end
            local distance=(point-eye).Magnitude/B
            local rank=p.phase*5-distance
            -- Leave the wall facing the builder open until the lid is reachable.
            if p.phase>0 and p.phase<3 then
                local dx,dz=p.x+.5-j.x-1,p.z+.5-j.z-1
                if dx*(eye.X/B-j.x-1)+dz*(eye.Z/B-j.z-1)>0 then rank+=15 end
            end
            if not best or rank<score then best,score,aim=index,rank,point end
        end
    end
    if roof<4 and not reachable and (not best or score>14) then
        local face=ext.ledge(j,eye,own,hum,now)
        if face then return 0,face,done end
        if eye.Y/B<j.y+2.01 and done>=6 and not flight.on and hum.FloorMaterial~=Enum.Material.Air
            and not hum.SeatPart and now>=(j.nextJump or 0) then
            local x,z=floor(own.Position.X/B),floor(own.Position.Z/B)
            local y=floor(eye.Y/B)
            if voxel(x,y+1,z)==Build.air and voxel(x,y+2,z)==Build.air then
                hum.Jump=true j.nextJump=now+.8 j.jumpUntil=now+.34
            end
        end
        if now<(j.jumpUntil or 0) then return nil,nil,done end
    end
    return best,aim,done
end
function ext.build(dt,now)
    local j=ext.job
    if mine.on or ext.cam or not ext.ready() then
        if j then ext.finish("Остановлен • меню или мир")
        elseif mine.on then ext.trapNote="Останови добычу перед установкой"
        elseif not active.ready then ext.trapNote="Жду мир OpenCraft" end
        return
    end
    if (me:GetAttribute("OC_CameraMode") or 0)~=cfg.first then
        if j then ext.finish("Смена камеры") else ext.trapNote="Включи первое лицо" end
        return
    end
    if dt<=0 or dt>.18 then return end
    if j and now-j.last>4 then ext.finish("Нет доступной грани • смени позицию") return end
    if ext.restore or ext.verifyBack or (j and now<j.ready) then return end
    local inv,st,inp=ext.inv()
    if not inv then
        if client.input and client.input.PrimaryDown then ext.trapNote="Отпусти удар для смены слота"
        else ext.trapNote="Жду свободный инвентарь" end
        return
    end
    if not inp.SecondaryPressed or not inp.SecondaryReleased or not st.AimRay then ext.finish("Нет управления установкой") return end
    if not api.Raycast or not api.IsPending or not active.look then ext.finish("Нет данных установки") return end
    local eye,dir=st.AimRay()
    local own=me.Character:FindFirstChild("HumanoidRootPart")
    if not own or not validPos(eye) or not validPos(dir) or (eye-own.Position).Magnitude>B*2
        or math.abs(dir.Magnitude-1)>.02 then return end
    if not j then
        if now>=(ext.nextTrap or 0) then ext.nextTrap=now+.12 ext.beginTrap(inv,st,eye,now) end
        return
    end
    local m=j.mat
    if j.world~=active.api or j.dim~=active.dim or j.seed~=active.seed then ext.finish("Смена мира") return end
    local ch,r,_,hp=target(j.player)
    if not hp or ch~=j.char or me.Character~=j.owner or not allowed(friends[j.player],now) or (m and (m.char~=me.Character or st~=m.state))
        or now-j.start>15 then ext.finish("Цель потеряна") return end
    local h=ch:FindFirstChildOfClass("Humanoid")
    local feet=ext.feet(r,h)
    if not feet or (not j.web and (math.abs(r.Position.X/B-j.x-1)>.75 or math.abs(r.Position.Z/B-j.z-1)>.75
        or math.abs(feet-j.y)>.45)) then ext.finish("Цель вышла из коробки") return end
    if j.refill then
        if inv.heldSlot~=j.refill.slot or (inv.slots[j.refill.slot] and inv.slots[j.refill.slot].id)~=j.refill.id then
            ext.finish("Не подтверждён возврат слота") return
        end
        local fresh=ext.material(inv)
        if not fresh or not ext.equip(inv,st,fresh) then ext.finish("Блоки закончились") return end
        j.mat,j.refill,j.ready,j.depleted,j.equipping=fresh,nil,now+.08,nil,now+1.25
        return
    end
    if j.equipping then
        local held=st.GetHeldStack()
        if inv.heldSlot~=m.slot or not held or held.id~=m.id or held.count<1 then
            if now>=j.equipping then ext.finish("Смена слота не подтверждена") end
            return
        end
        j.equipping=nil
    end
    if j.wait then
        local p=j.cells[j.wait]
        if voxel(p.x,p.y,p.z)==m.block then
            j.placed+=1 j.last=now j.wait=nil
            if j.web then ext.finish("Паутина установлена") return end
        elseif now-j.sent>.65 then j.cool[j.wait]=now+.25 j.wait=nil
        else return end
    end
    if inv.heldSlot~=m.slot then ext.finish("Смена слота") return end
    local idx,aim,done
    if j.web then
        local p=ext.webCell(r,h,own)
        if not p or now-j.start>2.3 or voxel(p.x,p.y,p.z)~=Build.air or ext.blocked(p) then
            ext.finish("Клетка недоступна") return
        end
        if (j.cool[1] or 0)>now then return end
        j.cells[1]=p idx,aim,done=1,ext.support(p,eye),0
        if not aim then ext.finish("Нет опоры для паутины") return end
    else
        idx,aim,done=ext.candidate(j,eye,own,me.Character:FindFirstChildOfClass("Humanoid"),r,h,now)
    end
    if done==#j.cells then ext.finish("Готово • установлено "..j.placed) return end
    if not idx then j.ready=now+.055 ext.trapNote="Нужна видимая грань • "..done.."/24" return end
    local held=st.GetHeldStack()
    if not held then
        if not j.depleted then j.depleted=now return end
        if now-j.depleted<.18 or inv.slots[m.slot] then return end
        local original=m.original
        if m.back==m.slot and not m.bag then original=nil end
        j.refill={slot=m.back,id=original}
        if m.bag or m.back~=m.slot then
            ext.restore=m m.untilAt=now+3
        end
        j.mat=nil j.ready=now+.06
        return
    end
    j.depleted=nil
    if held.id~=m.id or held.count<1 then ext.finish("Предмет изменился") return end
    ext.trapNote=j.web and "Паутина • "..j.player.Name or "Коробка 2×2×2 • "..done.."/24"
    local p=j.cells[idx]
    local hit=api.Raycast(eye,dir,Build.reach)
    if not ext.face(hit,p) then
        if active.look and inp.TouchLookDelta and inp.TouchLookDelta.Magnitude<.01 then
            aura.steer(inp,active.look,st.Settings or {},dir,aim-eye,dt)
        end
        return
    end
    local supportId=voxel(hit.vx,hit.vy,hit.vz)
    local def=supportId and client.reg.Get(supportId)
    if not def or not client.reg.IsFullCube(supportId) or def.interactive or (classify(def.key) and def.key~="obsidian")
        or not ext.ready() or inp.PrimaryDown or inp.SecondaryDown or ext.blocked(p) or voxel(p.x,p.y,p.z)~=Build.air then return end
    j.wait,j.sent,j.ready=idx,now,now+.03
    inp.SecondaryDown=true
    local ok,err=pcall(function() inp.SecondaryPressed:Fire() end)
    inp.SecondaryDown=false
    local released,why=pcall(function() inp.SecondaryReleased:Fire() end)
    if not ok or not released then error(err or why) end
end

-- Freecam is a local view. The camera controller receives its original
-- transform at the start of the next render pass.
ext.camKeys={}
ext.pad=new("Frame",display,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,Active=true})
ext.exit=btn(ext.pad,0,0,112,35,"Выйти  ·  F6",function() ext.stopCamera() end)
ext.exit.Position=UDim2.new(.5,-56,.10,0)
function ext.restoreView()
    local c=ext.cam
    if c and c.original and c.camera.Parent and c.camera.CFrame==c.shown then c.camera.CFrame=c.original end
    if c then c.original,c.shown=nil,nil end
end
function ext.stopCamera()
    ext.restoreView()
    ext.pad.Visible=false
    ext.camNote="F6 • включить / выйти"
    ext.cam=nil ui.freeCamActive=false
    table.clear(ext.camKeys)
end
function ext.startCamera()
    if ext.cam then ext.stopCamera() return end
    if mine.on or flight.on or app.trap or ext.job or ext.restore then ext.camNote="Останови добычу, Fly и Auto Trap" return end
    local camera=workspace.CurrentCamera
    local ch=me.Character
    if not camera or not ch or not active.ready then ext.camNote="Жду мир" return end
    dropAim()
    local d=camera.CFrame.LookVector
    ext.cam={camera=camera,pos=camera.CFrame.Position,char=ch,yaw=math.atan2(-d.X,-d.Z),
        pitch=math.asin(clamp(d.Y,-1,1)),world=active.api,seed=active.seed,dim=active.dim,drag=Vector2.zero}
    ext.pad.Visible=true ui.freeCamActive=true
    ext.camNote="F6 • свободная камера"
    setOpen(false)
end
if Input.TouchEnabled then
    for _,row in ipairs({{"W","↑",64,-150},{"S","↓",64,-98},{"A","←",12,-98},{"D","→",116,-98},
        {"Space","+",-65,-155},{"LeftShift","−",-65,-100}}) do
        local b=btn(ext.pad,0,0,48,48,row[2],function() end)
        b.Position=UDim2.new(row[3]<0 and 1 or 0,row[3],1,row[4])
        connect(b.InputBegan,function(t)
            if t.UserInputType==Enum.UserInputType.Touch then ext.camKeys[t]=row[1] end
        end)
        connect(b.InputEnded,function(t) ext.camKeys[t]=nil end)
    end
end
connect(Input.InputBegan,function(t,used)
    if t.KeyCode==Enum.KeyCode.F6 and not Input:GetFocusedTextBox() and not GS.MenuIsOpen and (ext.cam or not used) then
        ext.startCamera()
    end
end)
connect(ext.pad.InputBegan,function(t)
    if ext.cam and t.UserInputType==Enum.UserInputType.Touch and not ext.cam.finger then
        ext.cam.finger=t ext.cam.touch=t.Position
    end
end)
connect(Input.InputChanged,function(t)
    local c=ext.cam
    if c and c.finger==t then
        local d=t.Position-c.touch c.touch=t.Position
        c.drag+=Vector2.new(d.X,d.Y)
    end
end)
connect(Input.InputEnded,function(t)
    ext.camKeys[t]=nil
    if ext.cam and t==ext.cam.finger then ext.cam.finger=nil end
end)
function ext.axis(key)
    if Input:IsKeyDown(Enum.KeyCode[key]) then return 1 end
    for _,k in pairs(ext.camKeys) do if k==key then return 1 end end
    return 0
end
function ext.cameraFrame(dt)
    local c=ext.cam
    if not c then return end
    if panel.Visible or app.trap or mine.on or flight.on or not live or not focused or not active.ready
        or active.api~=c.world or active.dim~=c.dim or active.seed~=c.seed or workspace.CurrentCamera~=c.camera
        or c.char~=me.Character or GS.MenuIsOpen or Input:GetFocusedTextBox() or not screen.Enabled
        or not active.state or active.state.IsMenuOpen() then ext.stopCamera() return end
    local hum=c.char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health<=0 then ext.stopCamera() return end
    hum:Move(Vector3.zero,false)
    local delta=c.drag
    if Input.MouseEnabled then delta+=Input:GetMouseDelta() end
    c.drag=Vector2.zero
    c.yaw-=delta.X*.0035
    c.pitch=clamp(c.pitch-delta.Y*.0035,-1.553,1.553)
    local rotation=CFrame.Angles(0,c.yaw,0)*CFrame.Angles(c.pitch,0,0)
    local move=rotation.LookVector*(ext.axis("W")-ext.axis("S"))+rotation.RightVector*(ext.axis("D")-ext.axis("A"))
        +Vector3.new(0,ext.axis("Space")-ext.axis("LeftShift"),0)
    if move.Magnitude>1 then move=move.Unit end
    c.pos+=move*(app.camSpeed*B*min(dt,.08))
    c.original=c.camera.CFrame
    c.camera.CFrame=CFrame.new(c.pos)*rotation
    c.shown=c.camera.CFrame
end
-- Compact dark panels share the watermark's cut-L, hairline dividers and monochrome type.
ext.radar=ext.frame(layer,180,202,12)
ext.radarTitle=ext.head(ext.radar,"BASE RADAR",180)
ext.north=txt(ext.radar,139,5,30,22,"N ↑",11,muted,true)
for i=-2,2 do
    local tone=rgb(i==0 and "404248" or "212327")
    area(ext.radar,90+i*29,42,1,118,tone)
    area(ext.radar,19,101+i*29,143,1,tone)
end
round(area(ext.radar,86,97,9,9,white),6)
ext.heading=round(area(ext.radar,89,80,3,14,green),2)
area(ext.radar,12,168,156,1,rgb("323336"))
ext.near=txt(ext.radar,6,171,168,26,"",12,white,true)
ext.dots={}
ext.hud=ext.frame(layer,270,88,13)
ext.portrait=round(area(ext.hud,12,13,60,61,rgb("222328")),10)
ext.initial=txt(ext.portrait,0,0,60,61,"",24,white,true)
ext.avatar=round(new("ImageLabel",ext.portrait,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1}),10)
ext.targetName=txt(ext.hud,84,8,133,25,"",16,white)
ext.targetName.Font=Enum.Font.GothamBold
ext.targetInfo=txt(ext.hud,84,31,116,22,"",12,muted)
ext.distance=txt(ext.hud,196,31,62,22,"",12,white)
ext.distance.TextXAlignment=Enum.TextXAlignment.Right
ext.percent=txt(ext.hud,216,8,42,25,"",13,green)
ext.percent.TextXAlignment=Enum.TextXAlignment.Right
ext.bar=round(area(ext.hud,84,59,174,9,rgb("2C2E34")),5)
ext.chip=round(area(ext.bar,0,0,1,9,rgb("62646C")),5)
ext.fill=round(area(ext.bar,0,0,1,9,green),5)
ext.report=ext.frame(layer,300,33,10)
ui.hudLogo(ext.report,11,9,18)
ext.message=txt(ext.report,38,1,254,31,"",13,white)
ext.tape=ext.frame(layer,420,32,9)
ext.quote=txt(ext.tape,7,0,406,32,"",13,green,true)
for _,pane in ipairs({ext.hud,ext.radar,ext.tape,ext.report}) do
    pane.Visible=false pane.ZIndex=7 new("UIScale",pane,{Scale=1})
end
function ext.drawRadar(position)
    local found={}
    for _,j in ipairs(ext.bases) do
        local x,z=j.x+S*.5,j.z+S*.5
        local dx,dz=x-position.X/B,z-position.Z/B
        local d=math.sqrt(dx*dx+dz*dz)
        if active.api.IsLoaded(x,z) and d<=app.blockRange+S then
            found[#found+1]={dx=dx,dz=dz,d=d,x=x,z=z}
        end
    end
    table.sort(found,function(a,b)return a.d<b.d end)
    local scale=55/(app.blockRange+S)
    local used=min(48,#found)
    for i=1,used do
        local a=found[i]
        local dot=ext.dots[i] or round(area(ext.radar,0,0,8,8,swatches[1]),4)
        ext.dots[i]=dot dot.Visible=true
        dot.Position=UDim2.fromOffset(86+a.dx*scale,97+a.dz*scale)
    end
    for i=used+1,#ext.dots do ext.dots[i].Visible=false end
    local near=found[1]
    ext.radarTitle.Text="BASE   /   "..#found
    ext.near.Text=near and ("%d, %d  ·  %d бл."):format(near.x,near.z,math.round(near.d)) or "Нет баз в радиусе"
end
function ext.targetCard(camera,position,now)
    local selected=ext.job and ext.job.player or ext.lastHit(now) or lock
    if not selected then
        local f=camera.CFrame
        local best=.985
        for _,p in ipairs(list) do
            local _,r,head,hp=target(p)
            if hp then
                local point=(r.Position+head.Position)*.5
                local d=point-f.Position
                if d.Magnitude>.01 and d.Magnitude<=app.range*B then
                    local score=d.Unit:Dot(f.LookVector)
                    if score>best and clearRay(f.Position,point) then best=score selected=p end
                end
            end
        end
    end
    if not selected then return false end
    local _,r,_,hp,cap=target(selected)
    if not hp or not cap or cap<=0 then return false end
    local distance=(r.Position-position).Magnitude/B
    if distance>app.range then return false end
    local ratio=clamp(hp/cap,0,1)
    if ext.shown~=selected then
        ext.shown=selected ext.trail=ratio
        ext.initial.Text=selected.Name:sub(1,1):upper()
        ext.avatar.Image="rbxthumb://type=AvatarHeadShot&id="..selected.UserId.."&w=150&h=150"
        ext.targetName.Text=selected.Name
    end
    ext.initial.Visible=not ext.avatar.IsLoaded
    ext.targetInfo.Text=("%.1f / %.1f HP"):format(hp,cap)
    ext.distance.Text=("%.1f бл."):format(distance)
    ext.percent.Text=math.round(ratio*100).."%"
    ext.fill.Size=UDim2.fromScale(ratio,1)
    local color=ratio<.28 and swatches[1] or ratio<.55 and swatches[3] or green
    ext.percent.TextColor3=color ext.fill.BackgroundColor3=color
    ext.health=ratio
    return true
end
-- VoxelRenderer p323. Refresh names/counts at low frequency, project the live
-- part at the current camera transform. Reuse tags and skip overlapping rows.
ext.dropLabels={}
ext.drops={}
function ext.items(position,now,camera)
    local cap=perf.slow and 20 or Input.TouchEnabled and 32 or 64
    if now>=(ext.nextDrops or 0) then
        ext.nextDrops=now+(perf.slow and .35 or .20)
        local folder=workspace:FindFirstChild(cfg.drops)
        ext.dropFolder=folder
        local rows=ext.drops
        table.clear(rows)
        if folder and client.items then
            for n,o in ipairs(folder:GetChildren()) do
                if n>8192 then break end
                if not o:IsA("BasePart") or not validPos(o.Position) then continue end
                local d=(o.Position-position).Magnitude/B
                if d>app.itemRadius then continue end
                local id,count,dim=o:GetAttribute("ItemId"),o:GetAttribute("Count"),o:GetAttribute("Dimension")
                if not finite(id) or id<=0 or id%1~=0 or (dim~=nil and dim~=active.dim) then continue end
                if #rows>=cap*6 and d>=rows[1].d then continue end
                local def=client.items.Get(id)
                if def then
                    pushNear(rows,{part=o,d=d,x=n,y=0,z=0,title=def.name or def.key or tostring(id),count=count,dim=active.dim},cap*6)
                end
            end
        end
        table.sort(rows,nearestFirst)
        for _,row in ipairs(rows) do
            local count=row.count
            local amount=finite(count) and count>1 and count%1==0 and count<=1000000 and " ×"..count or ""
            row.name=row.title..amount
            row.dist=math.round(row.d).." бл."
        end
    end
    local scale=(Input.TouchEnabled and .83 or 1)*app.hudScale/100
    local used=0
    local occupied=ext.occupiedTags
    table.clear(occupied)
    for i,row in ipairs(ext.drops) do
        if used>=cap or i>cap*6 then break end
        if row.part.Parent~=ext.dropFolder or row.dim~=active.dim then continue end
        local p,on=ext.project(camera,row.part.Position+Vector3.new(0,B*.50,0))
        if not on then continue end
        local x,y=floor(p.X/(103*scale)),floor(p.Y/(13*scale))
        local k=x*65536+y
        if occupied[k] or occupied[k+1] or occupied[k-1] or occupied[k+65536] or occupied[k-65536]
            or occupied[k+65535] or occupied[k-65535] or occupied[k+65537] or occupied[k-65537] then continue end
        occupied[k]=true used+=1
        local w=ext.dropLabels[used]
        if not w then
            local sign=ext.frame(layer,202,24,7)
            local scaler=new("UIScale",sign,{Scale=scale})
            local diamond=area(sign,9,9,7,7,white) diamond.Rotation=45
            area(sign,143,5,1,14,rgb("43454B"))
            w={sign=sign,text=txt(sign,24,0,115,24,"",12,white),dist=txt(sign,147,0,51,24,"",11,muted,true),scale=scaler}
            ext.dropLabels[used]=w
        end
        if w.scale.Scale~=scale then w.scale.Scale=scale end
        if w.text.Text~=row.name then w.text.Text=row.name end
        if w.dist.Text~=row.dist then w.dist.Text=row.dist end
        w.sign.Position=UDim2.fromOffset(p.X-101*scale,p.Y-12*scale)
        w.sign.Visible=true
    end
    ext.hideDrops(used)
end
ext.occupiedTags={}
function ext.hideDrops(used)
    for i=used+1,#ext.dropLabels do
        local sign=ext.dropLabels[i].sign
        if sign.Visible then sign.Visible=false end
    end
end

-- Constants.BLOCK_SIZE and GearFX.stepPearls: convert between studs/s and
-- blocks/tick. Predict the centre of the throw, excluding random spread.
ext.segments={}
ext.actual={}
function ext.launch(def,stack,eye,dir,owner,ground)
    local f,t,w,p=client.pearl,client.throwable,client.weapon,client.potion
    if def.key=="void_pearl" and f and client.combat and client.combat.IsJava() then
        local rate=f.TICKS_PER_SEC
        local v=f.Launch(dir,owner/(B*rate),ground)
        return eye,function(pos)
            v=Vector3.new(v.X,v.Y-f.GRAVITY,v.Z)*f.DRAG
            return pos+v*B
        end
    elseif (def.thrownKind=="egg" or def.thrownKind=="snowball") and t then
        local v=t.Launch(dir,owner,ground,function() return .5 end)
        return t.Origin(eye),function(pos,wet)
            local nextPos,nextV=t.Tick(pos,v,wet)
            v=nextV
            return nextPos
        end
    elseif w and p and (def.throwKind=="splash" or def.throwKind=="lingering" or def.throwKind=="xp") then
        local xp=def.throwKind=="xp"
        local vel=owner/(w.TICKS*B)
        local x,y,z=p.LaunchVelocity(dir.X,dir.Y,dir.Z,p.PITCH_OFFSET,xp and p.XP_POWER or p.POTION_POWER,
            0,0,0,vel.X,vel.Y,vel.Z,ground)
        return eye,function(pos,wet)
            x,y,z=p.StepVelocity(x,y,z,xp and p.XP_GRAVITY or p.POTION_GRAVITY,wet)
            return pos+Vector3.new(x,y,z)*B
        end
    elseif def.use=="trident" and w and client.tools and client.tools.Level(stack,"riptide")==0 then
        local v=dir*w.TRIDENT_POWER
        return eye,function(pos,wet)
            local step=w.TridentTick({pos=pos/B,vel=v},wet)
            v=step.vel
            return step.pos*B
        end
    end
end
function ext.predict(now)
    local st=active.state
    local char=me.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local stack=st and st.GetHeldStack and st.GetHeldStack()
    local def=stack and client.items and client.items.Get(stack.id)
    if not def or not root or not hum or hum.Health<=0 or not st.AimRay or not api or not api.Raycast then return end
    local eye,dir=st.AimRay()
    if not validPos(eye) or not validPos(dir) or math.abs(dir.Magnitude-1)>.02 then return end
    local speed=root.AssemblyLinearVelocity
    local ground=hum.FloorMaterial~=Enum.Material.Air
    local prev=ext.prediction
    if prev and ext.path and prev.id==stack.id and prev.api==api and now-prev.at<.10 and prev.ground==ground
        and (prev.eye-eye).Magnitude<.017 and (prev.dir-dir).Magnitude<.0007 and (prev.speed-speed).Magnitude<.15 then
        return ext.path
    end
    local pos,nextPoint=ext.launch(def,stack,eye,dir,speed,ground)
    if pos then ext.prediction={id=stack.id,api=api,at=now,eye=eye,dir=dir,speed=speed,ground=ground} end
    if not pos then return end
    local path={pos}
    for _=1,cfg.arcTicks do
        local x,y,z=floor(pos.X/B),floor(pos.Y/B),floor(pos.Z/B)
        if y<0 or y>=Build.tallHeight or not api.IsLoaded(x,z) then break end
        local q=nextPoint(pos,api.GetBlock(x,y,z)==Build.water)
        if not validPos(q) then break end
        local d=q-pos
        if d.Magnitude<.001 or not api.IsLoaded(floor(q.X/B),floor(q.Z/B)) then break end
        local hit=api.Raycast(pos,d.Unit,d.Magnitude/B)
        if hit and hit.hit then
            if finite(hit.distBlocks) and hit.distBlocks>=0 then
                table.insert(path,pos+d.Unit*min(hit.distBlocks*B,d.Magnitude)) path.hit=true
            end
            break
        end
        table.insert(path,q)
        pos=q
    end
    return path
end
function ext.line(camera,p,q,color,n)
    if p.Z<.1 or q.Z<.1 then return n end
    local w,h=ext.size.X,ext.size.Y
    if max(p.X,q.X)<0 or min(p.X,q.X)>w or max(p.Y,q.Y)<0 or min(p.Y,q.Y)>h then return n end
    local x,y=q.X-p.X,q.Y-p.Y
    local length=math.sqrt(x*x+y*y)
    if length<.3 or length>2*(w+h) then return n end
    n+=1
    local frame=ext.segments[n]
    if not frame then
        frame=area(layer,0,0,1,2,color) frame.AnchorPoint=Vector2.new(.5,.5)
        ext.segments[n]=frame
    end
    frame.BackgroundColor3=color frame.Visible=true
    frame.Position=UDim2.fromOffset((p.X+q.X)/2,(p.Y+q.Y)/2)
    frame.Size=UDim2.fromOffset(length+1,2)
    frame.Rotation=math.deg(math.atan2(y,x))
    return n
end
ext.endDot=round(area(layer,0,0,9,9,swatches[3]),5)
ext.endDot.Visible=false
function ext.arcs(camera,now,show)
    if not show and not ext.arcsActive then return end
    ext.arcsActive=show
    local n=0
    ext.endDot.Visible=false
    if show then
        ext.path=ext.predict(now)
        if now>=(ext.arcNext or 0) then
            ext.arcNext=now+.06
            -- RangedWeapons: OpenCraftProjectiles contains live BaseParts.
            -- Draw measured paths also for arrows, whose launch constants are server-side.
            local folder=workspace:FindFirstChild(cfg.projectiles)
            local seen={}
            if folder then
                local used=0
                for i,part in ipairs(folder:GetChildren()) do
                    if i>512 or used>=12 then break end
                    local dim=part:GetAttribute("Dimension")
                    if not part:IsA("BasePart") or (dim and dim~=active.dim) or not validPos(part.Position)
                        or (part.Position-camera.CFrame.Position).Magnitude>B*app.range then continue end
                    local hist=ext.actual[part] or {}
                    if #hist>0 and (part.Position-hist[#hist]).Magnitude>16*B then table.clear(hist) end
                    if #hist>=10 then table.remove(hist,1) end
                    hist[#hist+1]=part.Position seen[part]=hist used+=1
                end
            end
            ext.actual=seen
        end
        if ext.path then
            local p=ext.project(camera,ext.path[1])
            for i=2,#ext.path do
                local q=ext.project(camera,ext.path[i])
                n=ext.line(camera,p,q,green,n) p=q
            end
            if ext.path.hit then
                local p,on=ext.project(camera,ext.path[#ext.path])
                ext.endDot.Position=UDim2.fromOffset(p.X-4,p.Y-4) ext.endDot.Visible=on
            end
        end
        for part,hist in pairs(ext.actual) do
            if part.Parent and #hist>1 then
                local p=ext.project(camera,hist[1])
                for i=2,#hist do
                    local q=ext.project(camera,hist[i])
                    n=ext.line(camera,p,q,swatches[3],n) p=q
                end
            end
        end
    else
        ext.path=nil ext.prediction=nil table.clear(ext.actual) ext.arcNext=0
    end
    for i=n+1,#ext.segments do if ext.segments[i].Visible then ext.segments[i].Visible=false end end
end
function ext.render(camera,root,now)
    local show=active.ready and screen.Enabled and not panel.Visible and camera and root and validPos(root.Position)
    ext.tape.Visible=app.auction and market.open==true and not panel.Visible
    if ext.tape.Visible then ext.quote.Text=market.status.."  "..(market.details or "") end
    ext.report.Visible=not not (show and ((app.trap and not app.byHit) or ext.job or ext.hit and (app.web or app.trap)
        or now<(ext.noticeUntil or 0)))
    if ext.report.Visible then ext.message.Text=ext.trapNote end
    if show and app.targetHud then
        if now>=(ext.nextCard or 0) then
            ext.nextCard=now+(perf.slow and .12 or .071)
            ext.hud.Visible=ext.targetCard(camera,root.Position,now)
        end
        if ext.hud.Visible then
            local t=clamp((now-(ext.chipAt or now))*4,0,1)
            ext.chipAt=now
            ext.trail=max(ext.health,ext.trail+(ext.health-ext.trail)*t)
            if math.abs(ext.trail-ext.health)<.002 then ext.trail=ext.health end
            if ext.lastChip~=ext.trail then ext.lastChip=ext.trail ext.chip.Size=UDim2.fromScale(ext.trail,1) end
        end
    else ext.hud.Visible=false ext.nextCard=0 end
    ext.radar.Visible=not not (show and app.radar)
    if ext.radar.Visible then
        local v=camera.CFrame.LookVector
        local angle=math.atan2(v.X,-v.Z)
        if ext.lastHeading~=angle then
            ext.lastHeading=angle
            ext.heading.Rotation=math.deg(angle)
            ext.heading.Position=UDim2.fromOffset(89+math.sin(angle)*13,94-math.cos(angle)*13)
        end
        if now>=(ext.radarNext or 0) then ext.drawRadar(root.Position) ext.radarNext=now+.2 end
    end
    if show and app.items then ext.items(root.Position,now,camera)
    else
        if ext.nextDrops then ext.hideDrops(0) ext.nextDrops=nil table.clear(ext.drops) ext.dropFolder=nil end
    end
    ext.arcs(camera,now,show and app.arcs and not ext.cam)
end

local markers,traces,anchor={},{},nil
local visible,tags,labels={},{},{}
local cells,jobs,index={}, {},1
local nextBuild,nextShow,stamp,edit=0,0,0,nil
local mobs,tiles={},{}
local function hideBlocks()
    for _,pool in ipairs({markers,traces,tags,tiles}) do
        for _,item in ipairs(pool) do item.Visible=false end
    end
    visible,labels={},{}
end
resetBlocks=function()
    ext.bases={} ext.radarNext=0 ext.pending=nil
    if edit then edit:Disconnect() edit=nil end
    cells,jobs,index={}, {},1
    nextBuild,nextShow,stamp=0,0,0
    farm.candidates={} farm.scanned=false
    hideBlocks()
    app.scanState,app.origin,app.names,app.namesUntil=nil,nil,nil,nil
end

local function receive(data)
    if not live or type(data)~="table" or not client.state or
        (data.dimension~=nil and data.dimension~=client.state.Dimension) then return end
    if data.full then table.clear(mobs) end
    for i,arr in ipairs({data.removed or {},data.list or {}}) do
        if type(arr)=="table" then
            for n,rec in ipairs(arr) do
                if n>16384 then break end
                if type(rec)=="table" then
                    local x,y,z=rec.x or rec[1],rec.y or rec[2],rec.z or rec[3]
                    if finite(x) and finite(y) and finite(z) then
                        local id=key3(x,y,z)
                        mobs[id]=nil
                        if i==2 and rec.k=="spawner" and type(rec.mob)=="string" and #rec.mob<=40
                            and rec.mob:match("^[%w_]+$") then mobs[id]=rec.mob end
                    end
                end
            end
        end
    end
end
local function modelNames()
    local folder=workspace:FindFirstChild(cfg.entities)
    local result={}
    if folder then
        for n,o in ipairs(folder:GetChildren()) do
            if n>20000 then break end
            if o:IsA("Model") and o.Name:sub(1,#cfg.modelPrefix)==cfg.modelPrefix then
                local part=o:FindFirstChildWhichIsA("BasePart",true)
                local v=part and part.Position
                if validPos(v) then
                    result[key3(floor(v.X/B),floor(v.Y/B),floor(v.Z/B))]=o.Name:sub(#cfg.modelPrefix+1)
                end
            end
        end
    end
    return result
end
-- One queue for the entire loaded vertical column. Radius is measured from
-- block centers in XZ; AutoFarm retains its own 3D eligibility check.
local function gap(cell,v) return max(0,cell+.5-v,v-cell-S+.5) end
local function baseMatch(chests)
    return chests>=cfg.baseMin
end
local function invalidate(j)
    j.work,j.hits,j.surface,j.base,j.review=nil,nil,nil,false,0
end
local function plan(pos,now)
    local a=active.api
    if not edit and a.BlockChanged and a.BlockChanged.Connect then
        edit=a.BlockChanged:Connect(function(x,y,z)
            if not finite(x) or not finite(y) or not finite(z) or active.api~=a then return end
            local j=cells[key3(floor(x/S),0,floor(z/S))]
            if j then
                -- Finish the current pass. A hot column must not jump the queue on every edit.
                if j.work then j.work.dirty=true end
                j.review=0
                nextBuild=min(nextBuild,os.clock()+.27)
            end
            local key=key3(x,y,z)
            if mobs[key] then
                local ok,id=pcall(a.GetBlock,x,y,z)
                if not ok or id~=active.reg.ID.MobSpawner then mobs[key]=nil end
            end
        end)
    end
    local x,z,r=pos.X/B,pos.Z/B,app.blockRange
    local fresh,q,total={}, {},0
    for cx=floor((x-r)/S),floor((x+r)/S) do
        for cz=floor((z-r)/S),floor((z+r)/S) do
            local x0,z0=cx*S,cz*S
            local d=gap(x0,x)^2+gap(z0,z)^2
            if d>r*r then continue end
            total+=1
            if not a.IsLoaded(x0,z0) then continue end
            local key=key3(cx,0,cz)
            local j=cells[key]
            local buf
            if type(a.ChunkBuffer)=="function" then
                local ok,value=pcall(a.ChunkBuffer,cx,cz)
                if ok then buf=value end
            end
            local h=height(buf)
            if not h then
                buf=nil
                if type(a.WorldTall)=="boolean" then
                    h=a.WorldTall and Build.tallHeight or Build.shortHeight
                elseif j then
                    h=j.h
                else
                    continue
                end
            end
            if not j or j.h~=h then
                j={x=x0,z=z0,h=h,stamp=0,key=key}
            elseif j.buf~=buf then
                -- Some clients return a different buffer object for the same column.
                -- Retain the current pass, then rescan from the newest source.
                j.review=0
                if j.work then j.work.dirty=true end
            end
            j.buf,j.d=buf,d
            fresh[key]=j
            q[#q+1]=j
        end
    end
    table.sort(q,function(l,r)
        if (l.work~=nil)~=(r.work~=nil) then return l.work~=nil end
        if l.stamp~=r.stamp then return l.stamp<r.stamp end
        if l.d~=r.d then return l.d<r.d end
        return l.key<r.key
    end)
    cells,jobs,index=fresh,q,1
    ext.pending={}
    for _,j in ipairs(jobs) do
        if j.work or not j.hits or now>=(j.review or 0) then table.insert(ext.pending,j) end
    end
    app.coverage=#q.."/"..total
end

-- Merge adjacent surface voxels into horizontal rectangles, never span a drop.
local function rectangles(top)
    local out={}
    for z=0,S-1 do
        for x=0,S-1 do
            local i=z*S+x+1
            local y=top[i]
            if not y then continue end
            local w,d=1,1
            while x+w<S and top[i+w]==y do w+=1 end
            while z+d<S do
                local same=true
                for off=0,w-1 do if top[i+d*S+off]~=y then same=false break end end
                if not same then break end
                d+=1
            end
            for dz=0,d-1 do for dx=0,w-1 do top[i+dz*S+dx]=nil end end
            out[#out+1]={x=x+w*.5,y=y,z=z+d*.5,w=w,d=d}
        end
    end
    return out
end
local function recordVoxel(j,p,i,id,k)
    local x,y,z=j.x+i%S,floor(i/LAYER),j.z+floor(i/S)%S
    if id==active.reg.ID.Chest then p.count+=1 end
    local last=p.out[#p.out]
    if k==6 and last and last.id==id and last.y==y and last.z==z and last.x+last.len==x then
        last.len+=1
    else
        p.out[#p.out+1]={id=id,k=k,x=x,y=y,z=z,len=1}
    end
end
local function readColumn(j,a,map)
    if not a.IsLoaded(j.x,j.z) then invalidate(j) return true end
    local p=j.work
    if not p then
        p={index=0,out={},count=0,buf=j.buf}
        if not j.buf then p.top=table.create(LAYER) end
        j.work=p
    end
    local buf=p.buf
    local band,read=bit32.band,buffer.readu16
    local mask,bytes=cfg.mask,cfg.bytes
    local finish=min(j.h*LAYER,p.index+(buf and 4096 or 256))
    if buf then
        -- Two consecutive little-endian u16 voxels. All validated layer sizes are even.
        local high=p.high or 0
        for i=p.index,finish-1,2 do
            local pair=buffer.readu32(buf,i*bytes)
            if pair==0 then continue end
            high=i+2
            local id=band(pair,mask)
            local k=map[id]
            if k then recordVoxel(j,p,i,id,k) end
            id=band(bit32.rshift(pair,16),mask)
            k=map[id]
            if k then recordVoxel(j,p,i+1,id,k) end
        end
        p.high=high
    else
        for i=p.index,finish-1 do
            local id=a.GetBlock(j.x+i%S,floor(i/LAYER),j.z+floor(i/S)%S)
            if not finite(id) or id<0 or id>mask or id%1~=0 then invalidate(j) return true end
            if id==Build.air then continue end
            p.top[i%LAYER+1]=floor(i/LAYER)+1
            local k=map[id]
            if k then recordVoxel(j,p,i,id,k) end
        end
    end
    p.index=finish
    if finish<j.h*LAYER then return false end
    local base=not j.survey and baseMatch(p.count)
    if base and buf then
        -- Only bases need roof geometry. Search downwards, one bounded slice at a time.
        if not p.top then
            p.top=table.create(LAYER)
            p.roof,p.remaining=p.high,LAYER
            return false
        end
        local lo=max(0,p.roof-4096)
        for i=p.roof-1,lo,-1 do
            if band(read(buf,i*bytes),mask)==Build.air then continue end
            local slot=i%LAYER+1
            if not p.top[slot] then
                p.top[slot]=floor(i/LAYER)+1
                p.remaining-=1
                if p.remaining==0 then break end
            end
        end
        p.roof=lo
        if p.remaining>0 and lo>0 then return false end
    end
    j.hits=p.out
    j.base=base
    j.surface=base and rectangles(p.top) or nil
    j.work=nil
    return true,p.dirty
end
local function matchesBlock(a,x,y,z,id)
    if a.IsPending and a.IsPending(x,y,z) then return false end
    local ok,current=pcall(a.GetBlock,x,y,z)
    return ok and current==id
end
local function confirmed(j,a)
    local ordinary=0
    for _,h in ipairs(j.hits) do
        if h.id==active.reg.ID.Chest then
            if matchesBlock(a,h.x,h.y,h.z,h.id) then
                ordinary+=1
                if baseMatch(ordinary) then return true end
            end
        end
    end
    return false
end
local function mark(pool,n,pos,size,color,alpha,depth)
    local w=pool[n]
    if not w then
        w=new("BoxHandleAdornment",anchor,{Name=pool==tiles and "BaseChunk" or "Focus",
            AlwaysOnTop=true,ZIndex=depth,Adornee=anchor,Transparency=alpha})
        pool[n]=w
    end
    local cf=anchor.CFrame:ToObjectSpace(CFrame.new(pos))
    if w.Size~=size then w.Size=size end
    if w.Color3~=color then w.Color3=color end
    if w.CFrame~=cf then w.CFrame=cf end
    if not w.Visible then w.Visible=true end
end
local function scan(now,pos)
    if not active.ready or not active.map or not next(active.map) then
        ext.bases={} hideBlocks() farm.scanned=false farm.candidates={} app.scanState="Жду мир и реестр" return
    end
    local a=active.api
    if (app.baseChunk or app.radar) and not finite(active.reg.ID.Chest) then
        ext.bases={}
        app.scanState="Base Chunk • нет ID сундуков"
        if not app.blocks and not farm.on then hideBlocks() return end
    end
    local x,y,z=pos.X/B,pos.Y/B,pos.Z/B
    local r=app.blockRange
    local shift=not app.origin or (pos.X-app.origin.X)^2+(pos.Z-app.origin.Z)^2>=(B*3)^2
    if now>=nextBuild or app.lastRange~=r or (shift and now>=(ext.planAt or 0)) then
        if app.lastRange~=r then nextShow=0 end
        app.lastRange=r app.origin=pos
        plan(pos,now) nextBuild=now+.65 ext.planAt=now+.14
    end
    local t=os.clock()
    local budget=perf.slow and .00043 or Input.TouchEnabled and .00068 or .001
    if client.selection then budget*=.55 end
    for _=1,cfg.scanSlices do
        local j=ext.pending and ext.pending[index]
        if not j then break end
        local ok,done,dirty=pcall(readColumn,j,a,active.map)
        if not ok then
            -- A failed getter should only discard this column, never the entire scan.
            if not j.failed then warn("[LUCID] Block ESP "..j.key.." • "..tostring(done)) end
            invalidate(j)
            j.failed=true
        end
        if not ok or done then
            stamp+=1 j.stamp=stamp index+=1
            if j.hits then
                j.failed=nil
                j.review=dirty and 0 or now+(edit and 16 or 4)
            end
        end
        if os.clock()-t>min(cfg.scanBudget,budget) then break end
    end
    if now<nextShow then return end
    nextShow=now+(perf.slow and .26 or .16)
    if not anchor or not anchor.Parent then
        anchor=new("Part",workspace,{Anchored=true,Name="LucidFocusOrigin",CanQuery=false,CanCollide=false,CanTouch=false,
            CastShadow=false,Transparency=1,Size=Vector3.one,CFrame=CFrame.new(pos)})
        markers,tiles={},{}
    elseif (anchor.Position-pos).Magnitude>128 then anchor.CFrame=CFrame.new(pos) end
    local groups={}
    for i=1,#kinds do groups[i]={} end
    local constrained=perf.on and perf.slow
    local cap=constrained and 384 or cfg.markerLimit
    local growth=constrained and 32 or Input.TouchEnabled and 64 or 96
    local markerCap,tileCap=min(cap,#markers+growth),min(cap,#tiles+growth)
    local found=0
    local samples,nearMissing=0,false
    local candidates={}
    ext.bases={}
    local tileCount,baseCount=0,0
    for _,j in ipairs(jobs) do
        if not a.IsLoaded(j.x,j.z) then invalidate(j) end
        if not j.hits then
            if j.d<=32^2 then nearMissing=true end
            continue
        end
        samples+=1
        if (app.baseChunk or app.radar) and j.base and confirmed(j,a) then
            baseCount+=1
            ext.bases[baseCount]={x=j.x,z=j.z}
            for _,tile in ipairs(app.baseChunk and j.surface or {}) do
                if tileCount>=tileCap then break end
                tileCount+=1
                mark(tiles,tileCount,Vector3.new(j.x+tile.x,tile.y+.028,j.z+tile.z)*B,
                    Vector3.new(tile.w,.045,tile.d)*B,swatches[1],.58,2)
            end
        end
        if not app.blocks and not farm.on then continue end
        for _,h in ipairs(j.hits) do
            if not (app.blocks and kinds[h.k].on) and not (farm.on and h.id==farm.id) then continue end
            local dz=(h.z+.5-z)^2
            if dz>r*r then continue end
            local left,right=h.x,h.x+h.len-1
            if h.len>1 then
                local reach=math.sqrt(r*r-dz)
                left=max(left,math.ceil(x-reach-.5)) right=min(right,floor(x+reach-.5))
                if left>right then continue end
            end
            local d=((left+right+1)*.5-x)^2+dz
            if d<=r*r then
                if farm.on and h.id==farm.id and d+(h.y+.5-y)^2<=r*r then table.insert(candidates,h) end
                if app.blocks and kinds[h.k].on then
                    found+=1
                    h.d,h.left,h.right=d,left,right
                    pushNear(groups[h.k],h,markerCap)
                end
            end
        end
    end
    for i=tileCount+1,#tiles do if tiles[i].Visible then tiles[i].Visible=false end end
    farm.candidates=candidates
    farm.scanned=samples>0 and not nearMissing
    local count=0
    visible,labels={},{}
    local reserved=0
    local quota=floor(markerCap/#kinds)
    for _,g in ipairs(groups) do reserved+=min(quota,#g) end
    for i,group in ipairs(groups) do
        local used=0
        reserved-=min(quota,#group)
        table.sort(group,nearestFirst)
        for _,h in ipairs(group) do
            if count>=markerCap-reserved then break end
            local valid=true
            for bx=h.left,h.right do
                if not matchesBlock(a,bx,h.y,h.z,h.id) then valid=false break end
            end
            if not valid then continue end
            count+=1
            local v=Vector3.new((h.left+h.right+1)*.5,h.y+.5,h.z+.5)*B
            mark(markers,count,v,Vector3.new(h.right-h.left+.97,.97,.97)*B,swatches[kinds[i].color],.42,4)
            if kinds[i].trace and used<cfg.maxTraces then
                used+=1 table.insert(visible,{pos=v,k=i})
            end
            local s=""
            if i==1 then
                local id=key3(h.x,h.y,h.z)
                if not mobs[id] and now>=(app.namesUntil or 0) then
                    app.names=modelNames() app.namesUntil=now+1.5
                end
                s=(mobs[id] or (app.names and app.names[id]) or "?"):gsub("_"," ")
            end
            if app.distances then s..=(i==1 and "  " or "")..math.round(math.sqrt(h.d)).." бл." end
            if #s>0 then table.insert(labels,{pos=v,k=i,text=s}) end
        end
    end
    for i=count+1,#markers do if markers[i].Visible then markers[i].Visible=false end end
    app.scanState="Базы "..baseCount.."  ·  ESP "..count.."/"..found.."  ·  Проверено "..samples.."  ·  Чанки "..app.coverage
    if samples==0 and #jobs>0 then
        local current=ext.pending and ext.pending[index]
        local progress=current and current.work
        if progress then
            local mode=progress.roof and "Поверхность" or progress.buf and "Чтение" or "GetBlock"
            local progressCells=progress.roof and current.h*LAYER-progress.roof or progress.index
            app.scanState=mode.." "..floor(100*progressCells/(current.h*LAYER)).."%  ·  Проверено 0  ·  Чанки "..app.coverage
        elseif not current then
            app.scanState="Нет данных блоков  ·  Проверено 0  ·  Чанки "..app.coverage
        end
    end
    if tileCount>=tileCap then app.scanState="Лимит поверхности  ·  "..app.scanState end
    if constrained and (found>cap or tileCount>=cap) then app.scanState="FPS Boost  ·  "..app.scanState end
end

local function drawLabels(cam)
    local n=0
    local occupied=ext.labelGrid or {}
    ext.labelGrid=occupied
    table.clear(occupied)
    local cap=perf.slow and 38 or Input.TouchEnabled and 64 or 128
    local offset=Vector3.new(0,B*.56,0)
    for index,h in ipairs(labels) do
        if not app.blocks or n>=cap or index>max(256,cap*5) then break end
        local p,on=ext.project(cam,h.pos+offset)
        if not on or p.Z<.01 or not kinds[h.k].on then continue end
        local px,py=math.round(p.X),math.round(p.Y)-10
        local wide=h.k==1 and max(55,7*#h.text+9) or 51
        local x0,x1=floor((px-wide/2)/20),floor((px+wide/2)/20)
        local y0,y1=floor((py-8)/17),floor((py+8)/17)
        local clash=false
        for x=x0,x1 do for y=y0,y1 do if occupied[x*65536+y] then clash=true end end end
        if clash then continue end
        for x=x0,x1 do for y=y0,y1 do occupied[x*65536+y]=true end end
        n+=1
        local t=tags[n]
        if not t then
            t=round(txt(layer,0,0,wide,16,"",11,white,true),4)
            t.AnchorPoint=Vector2.new(.5,.5) t.BackgroundTransparency=.11 tags[n]=t
        end
        if t.Text~=h.text then t.Text=h.text end
        local isMob=h.k==1
        local bg=isMob and rgb("F5F5EF") or base
        if t.BackgroundColor3~=bg then t.BackgroundColor3=bg end
        local color=isMob and Color3.new(0,0,0) or white
        if t.TextColor3~=color then t.TextColor3=color end
        if t.Size.X.Offset~=wide then t.Size=UDim2.fromOffset(wide,16) end
        local at=t.Position
        if at.X.Offset~=px or at.Y.Offset~=py then t.Position=UDim2.fromOffset(px,py) end
        if not t.Visible then t.Visible=true end
    end
    for i=n+1,#tags do tags[i].Visible=false end
end


local function drawLines(cam)
    if not app.blocks and #visible==0 and #labels==0 and #traces==0 and #tags==0 then return end
    local frame=cam.CFrame
    if ext.lineCamera==cam and ext.lineFrame==frame and ext.lineVisible==visible and ext.lineFov==cam.FieldOfView
        and ext.lineOrigin==ext.origin and ext.lineSize==ext.size and ext.lineEnabled==app.blocks and ext.lineSlow==perf.slow then return end
    ext.lineCamera,ext.lineFrame,ext.lineVisible,ext.lineFov=cam,frame,visible,cam.FieldOfView
    ext.lineOrigin,ext.lineSize,ext.lineEnabled,ext.lineSlow=ext.origin,ext.size,app.blocks,perf.slow
    drawLabels(cam)
    local origin=ext.project(cam,cam.CFrame.Position+cam.CFrame.LookVector*B)
    local x,y=origin.X,origin.Y
    local used=0
    if app.blocks then
        for _,h in ipairs(visible) do
            local p,on=ext.project(cam,h.pos)
            if on and p.Z>.01 and kinds[h.k].on and kinds[h.k].trace then
                local dx,dy=p.X-x,p.Y-y
                local len=math.sqrt(dx*dx+dy*dy)
                if len>1 then
                    used+=1
                    local line=traces[used]
                    if not line then
                        line=area(layer,0,0,0,0,white)
                        line.AnchorPoint=Vector2.new(.5,.5)
                        line.BackgroundTransparency=.22
                        traces[used]=line
                    end
                    line.Position=UDim2.fromOffset(x+dx*.5,y+dy*.5)
                    line.Size=UDim2.fromOffset(len,1.5)
                    line.Rotation=math.deg(math.atan2(dy,dx))
                    line.BackgroundColor3=swatches[kinds[h.k].color]
                    line.Visible=true
                end
            end
        end
    end
    for i=used+1,#traces do traces[i].Visible=false end
end
-- VoxelRenderer p243 uses block X/Z, p244 takes chunk X/Z. No chunk requests.
-- Keep coordinates only after visiting a column, never retain an unloaded buffer.
function survey.choose(i)
    local p=type(i)=="table" and i or survey.points[i]
    if p and not (survey.data and survey.data.index[p.key]) then return end
    survey.selected=p and p.key
    survey.path,survey.thread,survey.nextPlan=nil,nil,0
    survey.noteText=nil
    if p then app.guide=true end
end
function survey.hide()
    if survey.label then survey.label.Visible=false end
    for _,v in ipairs(survey.segments) do v.Visible=false end
end
function survey.reset()
    survey.hide()
    survey.choose()
    if survey.event then survey.event:Disconnect() survey.event=nil end
    survey.data=nil survey.points={} survey.shown={} survey.page=1
    survey.status=app.survey and "Жду данные мира" or "Сканер выключен"
end
function survey.coords(p)
    return string.format("X %d   Y %d   Z %d",p.x,p.y,p.z)
end
function survey.paint()
    local s=survey.data
    survey.scope.Text=s and ((s.hell and "Ад  ·  спавнеры" or "Мир  ·  сундуки").."   /   "..(s.bounds and s.bounds.tile or "локальный обзор")) or ""
    survey.progress.Text=s and ("Проверено чанков  "..s.seen..(s.total and " / "..s.total or "").."    ·    найдено "..#survey.points) or ""
    survey.note.Text=survey.status
    local sel=s and s.index[survey.selected]
    survey.goal.Text=sel and survey.coords(sel) or "Выбери точку из списка"
    survey.pathNote.Text=sel and (app.guide and (survey.noteText or "Строю маршрут…") or "Маршрут выключен") or ""
    local pages=max(1,math.ceil(#survey.points/7))
    survey.page=min(survey.page,pages)
    survey.pages.Text=survey.page.." / "..pages
    survey.title.Text="Найдено  ·  "..#survey.points
    for i,b in ipairs(survey.rows) do
        local p=survey.points[(survey.page-1)*7+i]
        survey.shown[i]=p
        b.Visible=p~=nil
        if p then
            b.Text=(s.hell and "Спавнер" or "Сундуки ×"..p.n).."    "..survey.coords(p).."   ·   "..p.d.." бл."..(p.old and "  архив" or "")
            paint(b,p.key==survey.selected)
        end
    end
end
function survey.new(a,b,hell)
    local s={api=a,seed=active.seed,dim=active.dim,reg=active.reg,bounds=b,hell=hell,
        columns={},index={},seen=0,cursor=0,localCursor=0,alt=false,nextList=0,filter={}}
    if b then
        s.x0,s.z0=floor(b.left/S),floor(b.back/S)
        s.w=math.ceil((b.left+b.width)/S)-s.x0
        s.total=s.w*(math.ceil((b.back+b.width)/S)-s.z0)
    end
    for id,k in pairs(active.map) do
        if hell and k==1 then s.filter[id]=1 end
    end
    if not hell then s.filter[active.reg.ID.Chest]=2 end
    if a.BlockChanged and a.BlockChanged.Connect then
        survey.event=a.BlockChanged:Connect(function(x,y,z)
            if not finite(x) or not finite(z) or s~=survey.data then return end
            local k=key3(floor(x/S),0,floor(z/S))
            local c=s.columns[k]
            if c then c.next=0 end
            if s.work and s.work.key==k then s.work.changed=true end
            if survey.selected then survey.nextPlan=0 end
        end)
    end
    return s
end
-- Sweep the whole tile and a moving square concurrently. A failed IsLoaded is
-- not evidence that the column contains no matches.
function survey.probe(s,pos,now)
    local cx,cz
    s.alt=not s.alt
    if s.priority then
        cx,cz=floor(s.priority.x/S),floor(s.priority.z/S)
        s.priority=nil
    elseif s.total and s.alt then
        local n=s.cursor
        cx,cz=s.x0+n%s.w,s.z0+floor(n/s.w)
        s.cursor=(n+1)%s.total
    else
        local n=s.localCursor
        if n==0 then s.cx,s.cz=floor(pos.X/S),floor(pos.Z/S) end
        s.localCursor=(n+1)%1089
        local ring=math.ceil((math.sqrt(n+1)-1)/2)
        cx,cz=s.cx,s.cz
        if ring>0 then
            local k=n-(ring*2-1)^2
            local edge=floor(k/(2*ring))
            local v=k%(2*ring)-ring
            if edge==0 then cx+=v cz-=ring
            elseif edge==1 then cx+=ring cz+=v
            elseif edge==2 then cx-=v cz+=ring
            else cx-=ring cz-=v end
        end
        if s.total and (cx<s.x0 or cz<s.z0 or cx>=s.x0+s.w or cz>=s.z0+s.total/s.w) then return end
    end
    local x,z=cx*S,cz*S
    local a=s.api
    if not a.IsLoaded(x,z) then return end
    local key=key3(cx,0,cz)
    local c=s.columns[key]
    if c and c.next>now then return end
    local j=cells[key]
    if not (c and c.next==0) and j and j.hits and not j.work and (j.review or 0)>now and not j.failed then
        s.work={key=key,x=x,z=z,hits=j.hits,verify=1,found={}}
        return
    end
    local buf=a.ChunkBuffer and a.ChunkBuffer(cx,cz)
    local h=height(buf)
    if not h then
        if type(a.WorldTall)~="boolean" then return end
        buf=nil h=a.WorldTall and Build.tallHeight or Build.shortHeight
    end
    s.work={key=key,x=x,z=z,h=h,buf=buf,verify=1,found={},survey=true}
end
function survey.finish(s,j,now)
    local prev=s.columns[j.key]
    if not prev then s.seen+=1 end
    local list=j.found
    if not s.hell then
        if #list<6 then list={} else list[1].n=#list list={list[1]} end
    end
    if #list>0 or (prev and prev.list) then s.nextList=0 end
    if prev and prev.list then
        for _,p in ipairs(prev.list) do s.index[p.key]=nil end
    end
    for _,p in ipairs(list) do
        p.key=s.hell and key3(p.x,p.y,p.z) or j.key
        s.index[p.key]=p
    end
    if survey.selected and not s.index[survey.selected] then survey.choose() end
    s.columns[j.key]={next=now+(survey.event and 24 or 6),list=#list>0 and list or nil}
    s.work=nil
end
function survey.slice(s,now)
    local j=s.work
    local a=s.api
    if not a.IsLoaded(j.x,j.z) then s.work=nil return end
    if not j.hits then
        if not readColumn(j,a,s.filter) then return end
        if not j.hits then s.work=nil return end
    end
    local b=s.bounds
    for i=j.verify,min(j.verify+63,#j.hits) do
        local p=j.hits[i]
        j.verify=i+1
        if not s.filter[p.id] then continue end
        if b and (p.x<b.left or p.z<b.back or p.x>=b.left+b.width or p.z>=b.back+b.width) then continue end
        if matchesBlock(a,p.x,p.y,p.z,p.id) then
            table.insert(j.found,{x=p.x,y=p.y,z=p.z})
        end
    end
    if j.verify>#j.hits then
        if j.changed then s.work=nil else survey.finish(s,j,now) end
    end
end
function survey.rank(s,pos)
    local result={}
    for _,p in pairs(s.index) do
        p.d=math.round(math.sqrt((p.x+.5-pos.X)^2+(p.y+.5-pos.Y)^2+(p.z+.5-pos.Z)^2))
        p.old=not s.api.IsLoaded(p.x,p.z)
        result[#result+1]=p
    end
    table.sort(result,function(a,b)
        if a.d==b.d then return a.key<b.key end
        return a.d<b.d
    end)
    survey.points=result
end
-- Flight path through known empty feet and head cells only. A partial path
-- ends at the best reachable voxel, never crosses a gap in the stream.
function survey.route(start,dest,clear,pause)
    local queue,best={},{}
    local function push(x,y,z,parent,g)
        local k=key3(x,y,z)
        if best[k] and best[k]<=g then return end
        if not clear(x,y,z) then best[k]=-1 return end
        best[k]=g
        local h=math.abs(dest.x-x)+math.abs(dest.y-y)+math.abs(dest.z-z)
        local node={x=x,y=y,z=z,g=g,h=h,f=g+1.3*h,key=k,parent=parent}
        local i=#queue+1
        while i>1 and queue[floor(i/2)].f>node.f do
            queue[i]=queue[floor(i/2)] i=floor(i/2)
        end
        queue[i]=node
    end
    push(start.x,start.y,start.z,nil,0)
    local nearest
    for step=1,2400 do
        if #queue==0 then break end
        if step%8==0 then pause() end
        local node=queue[1]
        local tail=table.remove(queue)
        if #queue>0 then
            local i=1
            while 2*i<=#queue do
                local j=2*i
                if j<#queue and queue[j+1].f<queue[j].f then j+=1 end
                if tail.f<=queue[j].f then break end
                queue[i]=queue[j] i=j
            end
            queue[i]=tail
        end
        if best[node.key]~=node.g then continue end
        if not nearest or node.h<nearest.h then nearest=node end
        if node.h<=1 then break end
        local x,y,z=node.x,node.y,node.z
        local g=node.g+1
        for _,d in ipairs(dirs) do push(x+d[1],y,z+d[2],node,g) end
        push(x,y+1,z,node,g)
        push(x,y-1,z,node,g)
    end
    local path={}
    local full=nearest and nearest.h<=1
    while nearest do
        path[#path+1]=nearest
        local prev=nearest.parent
        nearest.parent=nil
        nearest=prev
    end
    return path,full
end
function survey.clear(x,y,z)
    return opt.inside(x,z) and voxel(x,y,z)==active.air and voxel(x,y+1,z)==active.air
end
function survey.navigate(s,now,pos,root)
    local point=s.index[survey.selected]
    if not point or not app.guide then
        survey.path,survey.thread,survey.nextPlan=nil,nil,0
        return
    end
    local hum=root.Parent:FindFirstChildOfClass("Humanoid")
    local y=hum and ext.feet(root,hum)
    if not y or not active.air or not s.api.IsPending then
        survey.path,survey.thread=nil,nil survey.noteText="Нет данных для маршрута" return
    end
    local start=cell(floor(pos.X),floor(y+.1),floor(pos.Z))
    local function distance(p)
        return (p.x-start.x)^2+(p.y-start.y)^2+(p.z-start.z)^2
    end
    local path=survey.path
    if path and #path>0 then
        local i=#path
        while i>1 and distance(path[i-1])<=distance(path[i]) do
            path[i]=nil i-=1
        end
        if distance(path[i])>4 or (i>1 and not survey.clear(path[i-1].x,path[i-1].y,path[i-1].z)) then
            survey.path=nil survey.nextPlan=0
        end
    end
    if survey.to and not same(point,survey.to) then
        survey.thread,survey.path,survey.nextPlan=nil,nil,0
    end
    if not survey.thread then
        if now<(survey.nextPlan or 0) then return end
        survey.to=point
        survey.thread=coroutine.create(function()
            return survey.route(start,point,survey.clear,function()
                if os.clock()>=survey.deadline then coroutine.yield() end
            end)
        end)
    end
    survey.deadline=os.clock()+(perf.slow and .00025 or .00053)
    local ok,result,full=coroutine.resume(survey.thread)
    if not ok then error(result) end
    if not result then return end
    survey.thread=nil
    if #result>0 and distance(result[#result])>9 then survey.nextPlan=0 return end
    survey.path=result
    survey.nextPlan=now+(full and 2 or 1.2)
    if full then survey.noteText=#result==1 and "Цель рядом" or "Маршрут полёта  ·  "..(#result-1).." бл."
    elseif #result>1 then survey.noteText="Частичный путь  ·  дальше нет прохода или данных"
    else survey.noteText="Только метка  ·  нет известного прохода" end
end
function survey.tick(now)
    if not active.ready or not active.map or not opt.region() then
        if survey.data then survey.reset() end
        survey.status="Жду мир и границы региона" return
    end
    local a,b=active.api,opt.bounds
    local s=survey.data
    if s and (s.api~=a or s.seed~=active.seed or s.dim~=active.dim or s.reg~=active.reg or s.bounds~=b) then
        survey.reset() s=nil
    end
    local hell=active.dim=="volcanic"
    if not hell and active.dim~="overworld" then survey.status="Нужен обычный мир или ад" return end
    local id=active.reg.ID[hell and "MobSpawner" or "Chest"]
    if not finite(id) or active.map[id]~=(hell and 1 or 2) then survey.status="Нет ID в реестре" return end
    local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
    if not root or not validPos(root.Position) then survey.thread,survey.path=nil,nil survey.nextPlan=0 return end
    if not s then s=survey.new(a,b,hell) survey.data=s end
    local sel=s.index[survey.selected]
    if sel and (now>=(s.checkAt or 0)) then
        s.checkAt=now+.4
        if a.IsLoaded(sel.x,sel.z) then
            local k=key3(floor(sel.x/S),0,floor(sel.z/S))
            local c=s.columns[k]
            if c and (sel.old or not s.filter[a.GetBlock(sel.x,sel.y,sel.z)]) then
                c.next=0
                s.priority=sel
            end
        end
    end
    local pos=root.Position/B
    local deadline=os.clock()+(perf.slow and .00025 or Input.TouchEnabled and .00038 or .00065)
    for i=1,80 do
        if s.work then survey.slice(s,now) else survey.probe(s,pos,now) end
        if os.clock()>=deadline then break end
    end
    if now>=s.nextList then
        survey.rank(s,pos) s.nextList=now+.45
        survey.status=not b and "Границы неизвестны  ·  обзор ±16 чанков" or
            (s.seen==s.total and "Все чанки проверены  ·  обновляю" or "Вне загрузки чанки остаются непроверенными")
    end
    survey.navigate(s,now,pos,root)
end
function survey.update(now)
    local ok,err=pcall(survey.tick,now)
    if not ok then
        app.survey=false survey.reset() survey.status="Ошибка поиска  ·  F9"
        warn("[LUCID Search] "..tostring(err))
    end
end
survey.label=round(txt(layer,0,0,266,27,"",13,green,true),7)
survey.label.AnchorPoint=Vector2.new(.5,.5)
survey.label.BackgroundTransparency=.12
survey.label.BackgroundColor3=base
survey.label.ZIndex=4
survey.label.Visible=false
function survey.draw(cam,root)
    local s=survey.data
    local point=s and s.index[survey.selected]
    if not app.guide or not point or not point.d or not cam or not root or not screen.Enabled or panel.Visible or not active.ready then
        if survey.label.Visible then survey.hide() end
        return
    end
    local label=survey.label
    local p=ext.project(cam,center(point))
    local w,h=ext.size.X,ext.size.Y
    local scale=min(1,w/290)
    if scale<=0 or h<50 then survey.hide() return end
    local mx,my=136*scale,20
    local dx,dy=p.X-w/2,p.Y-h/2
    if p.Z<.01 then
        dx=-dx dy=-dy
        if math.abs(dx)+math.abs(dy)<.01 then dy=1 end
    end
    local t=min((w/2-mx)/max(.001,math.abs(dx)),(h/2-my)/max(.001,math.abs(dy)))
    if p.Z>=.01 then t=min(1,t) end
    label.Size=UDim2.fromOffset(266*scale,27)
    label.TextSize=max(9,floor(13*scale))
    label.Position=UDim2.fromOffset(w/2+dx*t,h/2+dy*t)
    label.Text=(point.old and "Архив " or s.hell and "Спавнер " or "База ")..survey.coords(point).." · "..point.d.." бл."
    label.Visible=true
    local n=0
    local path=survey.path
    if path then
        local prev
        for i=#path,max(1,#path-64),-1 do
            local q=ext.project(cam,center(path[i]))
            if prev and prev.Z>.1 and q.Z>.1 and max(prev.X,q.X)>=0 and min(prev.X,q.X)<=w
                and max(prev.Y,q.Y)>=0 and min(prev.Y,q.Y)<=h then
                local x,y=q.X-prev.X,q.Y-prev.Y
                local len=math.sqrt(x*x+y*y)
                if len>=.4 and len<2*(w+h) then
                    n+=1
                    local line=survey.segments[n]
                    if not line then
                        line=area(layer,0,0,1,3,green) line.AnchorPoint=Vector2.new(.5,.5)
                        survey.segments[n]=line
                    end
                    line.Position=UDim2.fromOffset((prev.X+q.X)/2,(prev.Y+q.Y)/2)
                    line.Size=UDim2.fromOffset(len+1,3)
                    line.Rotation=math.deg(math.atan2(y,x)) line.Visible=true
                end
            end
            prev=q
        end
    end
    for i=n+1,#survey.segments do survey.segments[i].Visible=false end
end

local early,late=name.."_Aim",name.."_Display"
local teleport=game:GetService("TeleportService")
local prefKey="Lucid17_"..cfg.place.."_"..cfg.version
local bools={"players","gear","silent","follow","labels","blocks","baseChunk","distances","unit","anyBlock","targetHud","items","arcs","otherLots","radar","byHit","noRender","preview","fire","hurt","pop","rain","lightning","potion"}
local styleKeys={"skin","swing","sword","apple","totem","spin","spinRate","through","boom"}
local function preferences()
    local t={flight22=true,runSpeed=app.runSpeed,orbit=app.orbit,reverse=app.reverse,aspect=app.aspect,hudScale=app.hudScale,camSpeed=app.camSpeed,discount=app.discount,itemRadius=app.itemRadius,range=app.range,blockRange=app.blockRange,chase=app.chase,speed=app.speed,oresRadius=radius,
        oreLimit=limit,alpha=alpha,fast=perf.on,bright=perf.bright==true,enabled=enabled,group=group}
    for _,k in ipairs(bools) do t[k]=app[k] end
    for _,key in ipairs(styleKeys) do t["style_"..key]=opt[key] end
    for i,k in ipairs(kinds) do t["b"..i]=k.on t["t"..i]=k.trace t["c"..i]=k.color end
    for key,v in pairs(market.filters) do t["a_"..key]=v end
    for i,o in ipairs(ores) do t["show"..i]=o.on t["mine"..i]=o.mine t["color"..i]=o.color:ToHex() end
    return t
end
local saved
local function save()
    local nextData=preferences()
    if saved then
        local same=true
        for k,v in pairs(nextData) do if saved[k]~=v then same=false break end end
        if same then return end
    end
    local ok=pcall(function()teleport:SetTeleportSetting(prefKey,nextData)end)
    if not ok and not app.saveWarn then app.saveWarn=true warn("[LUCID] Не удалось сохранить настройки телепорта") end
    saved=nextData
end
local function restoreSettings()
    local ok,t=pcall(function()return teleport:GetTeleportSetting(prefKey)end)
    if ok and t==nil then ok,t=pcall(function()return teleport:GetTeleportSetting("Lucid16_"..cfg.place.."_"..cfg.version)end) end
    local legacy=ok and t==nil
    if legacy then ok,t=pcall(function()return teleport:GetTeleportSetting("Lucid13_"..cfg.place.."_"..cfg.version)end) end
    if not ok or type(t)~="table" then return end
    local function value(k,d,lo,hi)
        local v=t[k]
        if type(v)~=type(d) then return d end
        if type(d)=="number" and (not finite(v) or v%1~=0 or v<lo or v>hi) then return d end
        return v
    end
    for _,k in ipairs(bools) do app[k]=value(k,app[k]) end
    for _,k in ipairs({"range","blockRange"}) do app[k]=value(k,app[k],cfg.lo,cfg.hi) end
    app.chase=value("chase",app.chase,4,32) app.speed=t.flight22==true and value("speed",app.speed,1,40) or app.speed
    app.runSpeed=value("runSpeed",app.runSpeed,1,22)
    app.orbit=value("orbit",app.orbit,2,6)
    app.reverse=value("reverse",false)
    group=value("group",group,1,#nav)
    for _,key in ipairs(styleKeys) do
        local lo,hi=1,#Build.visual.styles
        if key=="swing" then hi=#Build.visual.swings elseif key=="spinRate" then lo,hi=45,720 elseif key=="boom" then hi=10 end
        opt[key]=value("style_"..key,opt[key],lo,hi)
    end
    if ui.paintStyle then ui.paintStyle() end
    app.aspect=value("aspect",1,1,#ext.ratios)
    app.hudScale=value("hudScale",100,60,130)
    app.camSpeed=value("camSpeed",app.camSpeed,1,50)
    app.discount=value("discount",app.discount,1,90)
    app.itemRadius=value("itemRadius",app.itemRadius,6,196)
    for i,k in ipairs(kinds) do
        k.on=value("b"..i,k.on) k.trace=value("t"..i,k.trace) k.color=value("c"..i,k.color,1,#colors)
    end
    if not legacy then for k,v in pairs(market.filters) do market.filters[k]=value("a_"..k,v) end end
    for i,o in ipairs(ores) do
        o.on=value("show"..i,o.on) o.mine=value("mine"..i,o.mine)
        local h=t["color"..i]
        if type(h)=="string" and #h==6 and h:match("^%x+$") then o.color=rgb(h) end
    end
    radius=value("oresRadius",radius,12,128)
    alpha=value("alpha",alpha,0,100) limit=value("oreLimit",limit,32,256)
    ui.loadedPower=value("enabled",true)
    ui.loadedFast=value("fast",true)
    perf.setBright(value("bright",false))
    if ui.repaintSaved then ui.repaintSaved() end
end
local nextUI,nextSave,retry,nextAttach=0,0,0,0
local function bindWorld()
    local a,reg=api,client.reg
    if not client.verified or not usable(a) or not reg or not reg.Get or not a.GetBlock or not a.IsLoaded
        or a.Dimension~=dimension or a.Seed~=client.seed then
        if active.ready then
            resetBlocks() dropAim() table.clear(mobs)
            if farm.on then stopMine("Данные мира изменились") end
        end
        active.ready=false return
    end
    if not active.ready or a~=active.api or reg~=active.reg or active.dim~=a.Dimension or active.seed~=a.Seed then
        if active.ready and farm.on then stopMine("Смена мира") end
        resetBlocks() dropAim()
        if active.api then table.clear(mobs) end
        active.map=identify(reg)
        active.api,active.reg,active.dim,active.seed=a,reg,a.Dimension,a.Seed
    end
    active.air=reg.ID.Air
    active.state,active.input,active.look=client.state,client.input,client.look
    active.ready=true
end
local function attach()
    local c=client.constants
    if c and c.REMOTES_FOLDER_NAME and not active.sync then
        local folder=RS:FindFirstChild(c.REMOTES_FOLDER_NAME)
        local event=folder and folder:FindFirstChild(cfg.sync)
        if event and event:IsA("RemoteEvent") then connect(event.OnClientEvent,receive) active.sync=event end
    end
    ext.bindHits()
    if app.auction and not market.model and client.verified and not market.loading then
        local ps=me:FindFirstChild("PlayerScripts")
        local folder=ps and ps:FindFirstChild(Build.client)
        market.loading=true
        task.spawn(function()
            local model=module(folder and folder:FindFirstChild("ui"),cfg.model)
            market.loading=false
            if live and app.auction then market.attach(model) end
        end)
    end
end
ui.stopFocus=function()
    if not live then return end
    ext.stopCamera()
    for _,record in pairs(ext.fx) do ext.releaseEffect(record) end
    if ext.hitLink then ext.hitLink:Disconnect() end
    if ext.job then ext.finish() end
    pcall(ext.returnSlot,os.clock())
    for _,v in ipairs(ext.dropLabels) do v.sign:Destroy() end
    Run:UnbindFromRenderStep(name.."_FreeRestore")
    live=false
    Run:UnbindFromRenderStep(early) Run:UnbindFromRenderStep(late) Run:UnbindFromRenderStep(name.."_Press")
    for _,link in ipairs(links) do link:Disconnect() end
    table.clear(links)
    flight.restoreRun() survey.reset() dropAim() resetBlocks() flight.stop() market.disconnect()
    if anchor then anchor:Destroy() end
    display:Destroy()
end
connect(Input.WindowFocusReleased,function() focused=false ext.hit=nil flight.restoreRun() ext.stopCamera() dropAim() flight.stop("Окно неактивно") end)
connect(Input.WindowFocused,function() focused=true end)
connect(GS.MenuOpened,function() flight.restoreRun() ext.stopCamera() dropAim() end)
connect(me.OnTeleport,function() if live then save() end end)
pcall(function()
    active.invert=UserSettings():GetService("UserGameSettings"):GetCameraYInvertValue()==-1 and -1 or 1
end)
restoreSettings() refresh()
connect(Run.Heartbeat,function()
    if not live then return end
    local now=os.clock()
    if ext.restore or app.totem or ext.verifyBack then
        local ok,err=pcall(function()
            local v=ext.verifyBack
            if v then
                if v.char~=me.Character or v.state~=client.state then ext.verifyBack=nil
                elseif now>=v.at or v.state.InvPending()==0 then
                    local held=v.state.GetHeldStack()
                    if not v.state.Inventory or v.state.Inventory.heldSlot~=v.slot or (held and held.id)~=v.id then
                        ext.trapNote="Возврат слота не подтверждён" ext.noticeUntil=now+3
                    end
                    ext.verifyBack=nil
                end
            end
            ext.returnSlot(now) ext.totem(now)
        end)
        if not ok then
            app.totem=false ext.restore=nil ext.verifyBack=nil ext.totemNote="Ошибка инвентаря • F9" warn("[LUCID] "..tostring(err))
        end
    end
    if now>=nextSave then nextSave=now+1.6 save() end
    if now>=nextAttach then
        nextAttach=now+1
        if not enabled and (app.run or app.strafe or app.survey or app.aim or app.players or app.blocks or app.baseChunk or app.radar or app.items or app.arcs or app.trap or app.web or app.preview or app.noRender or app.totem or app.targetHud or flight.on or app.auction or panel.Visible
            or opt.skin>1 or opt.swing>1 or opt.sword>1 or opt.totem or opt.apple or opt.spin or opt.through) then tryResolve(now) end
        attach()
    end
    if now>=nextUI then
        nextUI=now+.15
        local ok,err=pcall(ext.effects)
        if not ok then app.noRender=false warn("[LUCID] No Render "..tostring(err)) end
        ok,err=pcall(ext.boxView)
        if not ok then ext.preview.Visible=false app.preview=false warn("[LUCID] Shulker "..tostring(err)) end
        ok,err=pcall(market.draw)
        if not ok then market.clear() market.status="Нет данных страницы" if not market.error then warn(err) market.error=true end end
        if panel.Visible and ui.page==7 then refresh() end
        flight.buttons()
    end
    if now<retry then return end
    local ok,err=pcall(function()
        bindWorld()
        if app.survey then survey.update(now) end
        local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
        if not root or not screen.Enabled or not validPos(root.Position) then
            hideBlocks() hidePlayers() dropAim() return
        end
        if app.replan then
            app.replan=nil
            if not (app.blocks or app.baseChunk or app.radar or farm.on) then resetBlocks() else nextBuild,nextShow=0,0 end
        end
        if app.blocks or app.baseChunk or app.radar or farm.on then scan(now,root.Position) end
    end)
    if not ok then
        retry=now+2 resetBlocks() dropAim()
        if farm.on then stopMine("Ошибка сканирования") end
        app.scanState="Ошибка чтения чанков" warn("[LUCID] Focus • "..tostring(err))
    end
end)


connect(me.CharacterRemoving,function(ch)
    if flight.runRoot and flight.runRoot.Parent==ch then flight.restoreRun() end
    if flight.on and (not flight.root or flight.root.Parent==ch or not flight.root.Parent) then flight.stop("Смена персонажа") end
end)
connect(Run.PreSimulation,function(dt)
    if not flight.on then
        if app.run or flight.runMotor then
            local ok,err=pcall(flight.run,dt)
            if not ok then flight.restoreRun() app.run=false warn("[LUCID Speed] "..tostring(err)) end
        end
        return
    end
    local ok,err=pcall(flight.step,dt)
    if not ok then flight.stop("Ошибка полёта • F9") warn("[LUCID Fly] "..tostring(err)) end
end)
Run:BindToRenderStep(name.."_FreeRestore",Enum.RenderPriority.Input.Value-3,ext.restoreView)
Run:BindToRenderStep(early,Enum.RenderPriority.Camera.Value-2,function(dt)
    if not live then return end
    if ext.cam then
        local hum=me.Character and me.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:Move(Vector3.zero,false) hum.Jump=false end
        return
    end
    if app.trap or app.web then
        aura.resetDelta()
        local ok,err=pcall(function()
            local now=os.clock()
            ext.manual(now)
            local hit=ext.lastHit(now)
            if ext.job or hit or (app.trap and not app.byHit) then ext.build(dt,now) end
        end)
        if not ok then app.trap=false app.web=false ext.finish("Ошибка установки • F9") warn("[LUCID Trap] "..tostring(err)) end
        if ext.job or ext.restore then return end
    end
    if not app.aim then
        if app.strafe then
            local ok,err=pcall(aura.strafeStep,dt)
            if not ok then app.strafe=false dropAim() warn("[LUCID Strafe] "..tostring(err)) end
        end
        return
    end
    local ok,err=pcall(approach,dt)
    if not ok then dropAim() app.aim=false refresh() warn("[LUCID Focus] "..tostring(err)) end
end)
Run:BindToRenderStep(name.."_Press",Enum.RenderPriority.Camera.Value+4,function()
    if not live or not app.aim then return end
    local ok,err=pcall(aura.press)
    if not ok then dropAim() app.aim=false refresh() warn("[LUCID Aura] "..tostring(err)) end
end)
Run:BindToRenderStep(late,Enum.RenderPriority.Last.Value+2,function(dt)
    if not live then return end
    if ext.cam then
        local ok,err=pcall(ext.cameraFrame,dt)
        if not ok then ext.stopCamera() warn("[LUCID Camera] "..tostring(err)) end
    end
    local cam=workspace.CurrentCamera
    local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
    local now=os.clock()
    ext.layout()
    if app.survey then survey.draw(cam,root) end
    if now>=(ext.retry or 0) then
        local ok,err=pcall(ext.render,cam,root,now)
        if not ok then ext.retry=now+2 warn("[LUCID HUD] "..tostring(err)) end
    end
    if not app.aim and not app.strafe and not app.trap and not app.web and not app.targetHud and not app.players and not app.blocks and not app.baseChunk and not next(widgets) and #visible==0 and #labels==0 then return end
    if not cam or not root or not screen.Enabled or not validPos(root.Position) then
        hidePlayers() hideBlocks() return
    end
    updatePlayers(cam,root.Position,os.clock())
    drawLines(cam)
end)

end

ui.installFocus()
-- Enable automatically so the first frame does not depend on clicking a locked cursor.
setFast(ui.loadedFast~=false)
syncMouse()
if ui.loadedPower~=false then toggleEnabled() else ui.showFocus() end
