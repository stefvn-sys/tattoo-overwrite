--!nonstrict
-- Tattoo Overwrite 0.9.1 for VISE (game build 1.0.2.1, story mode)
-- Warns when a tattoo takes the place of one you already have.
-- It only reads what characters wear. It changes nothing in the game or the save and does not block a purchase.
--
-- When it looks: right after a character has loaded or changed, all the time at a tattoo parlor, and every 10 seconds
--   anywhere else. At a parlor it also reads the other main character close by, who may be the one to take the seat.
-- Before you buy: the figure the studio shows lacks a tattoo you have. (Another figure than your own character is
--   only found with VISE 1.0.0 or newer.)
-- After you bought: your character has a new tattoo and an old one is gone.
-- Every replacement seen goes to vise.log; search it for tattoo_overwrite.
--
-- Licence: GPL-3.0, https://www.gnu.org/licenses/gpl-3.0.html
-- The list of tattoo slots comes from Nosee Ink (GPL-3.0), https://github.com/NoseeMods/nosee-ink
-- The list of tattoo names comes from Kerosene, Copyright (c) 2026 ACDevkit and the Kerosene contributors (MIT),
-- https://github.com/ACDevkit/Kerosene, by way of VISE, Copyright (c) 2026 letilav0 (MIT).
-- The places of the parlors come from VISE.
-- Which parlor sells what is read from the running game's own shop lists.

-- true: the line in the colors of the game's menu; false: all white
local COLORS = false

-- true: the pictures in black and white, as these tattoos go (from tattoo_icons_bw); false: in color
local BLACK_AND_WHITE = true
local DARKER = 17 -- the pictures this many percent darker
local DROP_SHADOW = 1 -- the shadow around them: 0 none, 1 fine, 2 twice as strong
local INNER_SHADOW = 1 -- the shadow along their edges, inwards: 0 none, 1 fine, 2 twice as strong

local PARLOR_MS = 400 -- how often to look at a parlor, or while a change isn't settled
local AWAY_MS = 10000 -- how often to look anywhere else
local LIGHT_MS = 1000 -- how often to check for a loading screen, another character or a parlor, without reading tattoos
local ARRIVE, LEAVE = 50, 65 -- metres from a parlor: closer than the first is there, farther than the second is gone
local VISIT_MS = 60000 -- away for less than this is still the same visit: a cutscene may play somewhere else
local RADIUS = 12 -- metres around you to look for the studio's figure
local SETTLE_MS = 15000 -- a change that stays this long counts when ownership can't be read
local OTHER_SETTLE_MS = 60000 -- the same for the other character, whose ownership is less certain
local STEADY_MS = 3000 -- the look must stay the same this long before it counts as yours
local RETRY_MS = 3000 -- how often to look again for a slot that wasn't known
local SHOW_MS = 8000 -- how long the message after a purchase stays
-- Where the text goes, as parts of the screen: right edge and letter height as the game's own BUY / BACK, one row above.
local RIGHT, TOP, LETTER, ROW = 0.979, 0.9097, 0.017, 0.036
local SPACING = 0.025 -- the space the game's buttons add between letters, by the height of a capital
local ICON, ICON_GAP, ICON_UP = 0.103, 0.0075, 0.018 -- the pictures: size, space between them, space to the text under them

-- Slot hash = where it is on the body; false = a slot whose name is not known.
local SLOTS: { [number]: any } = {
  [0x006FABE3] = "left forearm, inner side",
  [0x012A53DE] = "right full leg",
  [0x04D172F6] = "right wrist, inner side",
  [0x082CAE2B] = "right ear, lower",
  [0x089B9D09] = "right full sleeve",
  [0x0C401BC2] = "lower back",
  [0x0D1F1B4D] = "back, full",
  [0x0D9B4BC4] = "back, centre",
  [0x0FE62D1B] = "right collarbone",
  [0x12926679] = "neck, centre",
  [0x13090C0C] = "upper back",
  [0x1509EAFF] = "left hand",
  [0x1527E13C] = false,
  [0x16AF092E] = "left chest",
  [0x17C09418] = "right upper arm, back (triceps side)",
  [0x17CAFAC2] = "right hip",
  [0x18C93ACD] = "left/right thigh, back",
  [0x1F1E163B] = "left stomach",
  [0x1F5890A9] = "left hip",
  [0x24235CA1] = false,
  [0x256A3A62] = "left ankle, outer side",
  [0x25C3FBE2] = "lower back, centre",
  [0x28286D14] = "chest, centre",
  [0x2B32474F] = "middle back",
  [0x2E3FF261] = "left full sleeve",
  [0x2EEDCE35] = false,
  [0x2EFC9CDC] = "left upper back",
  [0x302A6AD5] = "right ribs",
  [0x375CD11A] = "left ear, lower",
  [0x37ADE687] = false,
  [0x399A9C28] = "stomach",
  [0x399FB475] = "right neck",
  [0x3A344DD0] = "left wrist, back",
  [0x3E31B83C] = "collarbone, centre",
  [0x40520CCD] = "right knee, back",
  [0x413DA039] = "left lower leg (whole)",
  [0x4214A25D] = "left/right full leg",
  [0x42266C96] = "collarbone, full",
  [0x44EB5200] = "left neck",
  [0x47A5D9DB] = "left/right knee",
  [0x4A151301] = "right forearm, back",
  [0x4AC1B72A] = "right lower leg, inner side",
  [0x4C328051] = "right upper arm, outer side",
  [0x4F5CFFDC] = false,
  [0x509345D4] = "right lower leg (whole)",
  [0x50C96F0A] = "right elbow, back",
  [0x51E00D73] = false,
  [0x57989F8A] = false,
  [0x5939FFE0] = "right lower leg, outer side",
  [0x5969339C] = "left collarbone",
  [0x5C4ADAC3] = "left/right forearm (whole)",
  [0x5CFB929B] = "stomach, centre",
  [0x60B531C3] = false,
  [0x63E686B7] = "left thigh, front",
  [0x6594D21D] = "left lower leg, back",
  [0x65CDC12B] = "right wrist, back",
  [0x66DFDB06] = "left thigh (whole)",
  [0x67C224C3] = "left lower leg, front",
  [0x68A2BD50] = "right chest",
  [0x69057228] = "left forearm (whole)",
  [0x69DABB8B] = "chest, full",
  [0x6B3970A2] = "left/right upper arm (whole)",
  [0x7054A1BB] = "right upper back",
  [0x70C99FC5] = "left wrist, front",
  [0x75EB5122] = "left full leg",
  [0x764D8A26] = "left upper arm, back (triceps side)",
  [0x766EF65A] = "upper body",
  [0x78925E45] = "left middle back",
  [0x7BB43CD5] = "right temple",
  [0x7FEA21F5] = "right forearm (whole)",
  [0x8111ACBD] = "left arm",
  [0x822A4D8C] = "left shoulder",
  [0x86CC072B] = "right forearm, outer side",
  [0x8CF610FC] = "right ear, front",
  [0x8EC4F0AA] = "left back",
  [0x9410E79C] = "right thigh, outer side",
  [0x97D58B97] = "left wrist",
  [0x980C20E1] = "upper back, centre",
  [0x99AD9136] = "left thigh, outer side",
  [0x9AB1C4DE] = "left upper arm (whole)",
  [0x9F28E232] = "right buttock",
  [0xA34E73FA] = "right brow",
  [0xA4782C36] = false,
  [0xA87A2E0F] = "left ribs",
  [0xAA6996B4] = "right thigh, back",
  [0xAB86A011] = "left lower leg, outer side",
  [0xABB2213B] = "left elbow",
  [0xAD666F11] = "left upper arm, front (biceps side)",
  [0xAEF4908B] = false,
  [0xB0EA2A38] = "right thigh, front",
  [0xB249C93B] = "right shoulder",
  [0xB28D1F1A] = "right hand",
  [0xB3024C9F] = "right wrist",
  [0xB3A919F8] = false,
  [0xB9339A05] = "left upper arm, outer side",
  [0xB9AA0034] = "right foot",
  [0xBA509595] = "right forearm, inner side",
  [0xBBA335B4] = "left forearm, outer side",
  [0xBEF4A1E0] = "right lower leg, back",
  [0xC671ACAF] = "right ankle, outer side",
  [0xC7950F0F] = "left torso",
  [0xCDD20C03] = "torso, front",
  [0xD069DA5A] = false,
  [0xD24982FD] = "neck, back",
  [0xD37F7931] = "torso, centre",
  [0xD53ACC89] = "left/right thigh (whole)",
  [0xD5B7625F] = "left knee",
  [0xD5CF893B] = "right torso",
  [0xD75A045F] = false,
  [0xD775ABE6] = "left elbow, back",
  [0xDB2820CB] = "right middle back",
  [0xDBD8D6C2] = "left ankle, back",
  [0xE0BB7418] = false,
  [0xE1251173] = "left forearm, back",
  [0xE232C2D2] = false,
  [0xE3A17FE7] = "right upper arm, inner side",
  [0xE534FD0F] = false,
  [0xE85F0996] = "right back",
  [0xE8E4417B] = false,
  [0xE9E4A2EB] = "torso, full",
  [0xEB4099EE] = "head, full",
  [0xEB636BB7] = "left thigh, back",
  [0xEBD570E3] = "right ankle, inner side",
  [0xEC45046E] = "left brow",
  [0xED13B364] = "right thigh (whole)",
  [0xF13CC158] = "left foot",
  [0xF1BA7686] = "neck, full",
  [0xF3A56B84] = "right upper arm (whole)",
  [0xF4A6ACA1] = "right knee",
  [0xF969C61B] = "right forehead",
  [0xFC7D53D9] = "left wrist, inner side",
  [0xFCC0C531] = "left ear, back",
  [0xFD51EE81] = "right elbow",
  [0xFD866D63] = "left wrist, outer side",
  [0xFDE1C3B3] = "right stomach",
}

-- Where the parlors are, x and y.
local PLACES = {
  { 1798.3, 965.8 }, -- Black Spot Tattoo
  { -2744.5, 4365.1 }, -- Blood Sugar Tattoo
  { -749.7, 939.0 }, -- Cross My Heart
  { -800.4, -297.7 }, -- Dominion Ink
  { -385.0, 1841.5 }, -- Electric Fang Tattoo
  { -6396.2, 3626.3 }, -- Freedom Tattoo
  { -1372.0, 402.9 }, -- Hyper Ink
  { -1185.0, 1129.7 }, -- Inkomplete Tattoo Co.
  { -2555.4, -3450.1 }, -- Layin' Ink
  { -2096.6, -5489.1 }, -- The Inked Mermaid
  { -1054.0, 1393.8 }, -- Twa Ponya Tattoo
  { -679.5, 470.7 }, -- two more that VISE lists only as "Tattoo Parlor"
  { -9080.4, 4378.4 },
}

-- The models of the main characters. VISE's notes name two for each; the ones really played are added and remembered.
local MAIN = {
  ["0xFBF1DAE41545B75D"] = true, ["0xB7431D4F0C0A634F"] = true, -- Jason
  ["0x6B13B6B43F959856"] = true, ["0xA6B910D64A400959"] = true, -- Lucia
}

local NONE = "0x0000000000000000"
local call = vise.native.call

local base = {} -- [model] = the tattoos that character really has: { [item] = slot }
local pending = {} -- [model] = a change that isn't final yet
local stale = {} -- [model] = true: read before this visit to a parlor, to be read again
local notice = nil -- { lines, till }; without till: as long as it is true
local logged = {}
local slot_of = {} -- [item] = slot, only once it is known
local retry_at = {} -- [item] = when to look for its slot again
local first = {} -- [model] = the look seen while waiting for it to stay the same
local image = nil -- where the game is in memory
local broken = false

local function say(text)
    vise.log(string.sub("[tattoo_overwrite] " .. text, 1, 250))
end

local function place(slot)
    return SLOTS[slot] or string.format("unknown spot %08X", slot)
end

local function ptr(b, o)
    return buffer.readu32(b, o) + buffer.readu32(b, o + 4) * 4294967296
end

-- The slot of an item, from the game's own list of clothes. All reads are checked by VISE.
local function look_up(item)
    if not image then
        local at = tonumber(call("VISE::_GAME_IMAGE_BASE", "->u64"))
        if not at or at == 0 then
            return nil
        end
        image = at
    end
    local head = vise.memory.read(image + 0x0AB566BC, 12)
    if not head then
        return nil
    end
    local lists, first = buffer.readu32(head, 0), ptr(head, 4)
    if lists == 0 or lists > 2 or first == 0 then
        return nil
    end
    local ready = false
    for n = 0, lists - 1 do
        local list = vise.memory.read(first + n * 0x30, 0x30)
        if list and buffer.readu8(list, 0x28) == 1 then
            local count, dense = buffer.readu32(list, 0x0C), ptr(list, 0x10)
            local groups, at = buffer.readu32(list, 0x18), ptr(list, 0x20)
            if groups > 0 and groups <= 65536 and bit32.band(groups, groups - 1) == 0 then
                ready = true
                for i = 0, math.min(groups, 64) - 1 do
                    local g = bit32.band(bit32.rshift(item, 7) + i, groups - 1)
                    local group = vise.memory.read(at + g * 0xD0, 0xD0)
                    if not group then
                        return nil
                    end
                    local gap = false
                    for k = 0, 15 do
                        if buffer.readu8(group, k) >= 0x80 then
                            gap = true
                        elseif buffer.readu32(group, 0x10 + k * 12) == item then
                            local index = buffer.readu32(group, 0x14 + k * 12)
                            local slot = index < count and vise.memory.read(dense + index * 0x58 + 0x18, 4)
                            return slot and buffer.readu32(slot, 0) or nil
                        end
                    end
                    if gap then
                        break
                    end
                end
            end
        end
    end
    return if ready then 0 else nil
end

-- What a character wears, as { [item] = slot }, tattoos only. nil when it can't be read right now.
-- Also returns every piece as text and how many have a known slot, for the log.
local function tattoos(ped)
    local c = call("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32")
    if bit32.band(c, 0xFFFF) == 0xFFFF then
        return nil
    end
    local out, pieces, known, all = {}, 0, 0, {}
    local now = vise.perf.now_ms()
    local ok, why = pcall(function()
        if not call("MISC::_COPY_PED_OUTFIT_TO_COLLECTION", "h,i32->b", ped, c) then
            return
        end
        for i = 0, 255 do
            local worn = call("VISE::_GET_OUTFIT_COLLECTION_ITEM", "i32,i32->u64", c, i)
            if worn == NONE then
                break
            end
            local item = tonumber(string.sub(worn, 11), 16)
            local slot = slot_of[item]
            if slot == nil and now >= (retry_at[item] or 0) then
                slot = look_up(item)
                if slot == nil then
                    pieces = 0
                    return
                end
                if slot == 0 then -- not in the list (yet): never remember that for good
                    slot, retry_at[item] = nil, now + RETRY_MS
                else
                    slot_of[item] = slot
                end
            end
            slot = slot or 0
            pieces += 1
            if slot ~= 0 then
                known += 1
            end
            table.insert(all, string.format("%08X/%08X", item, slot))
            if SLOTS[slot] ~= nil then
                out[item] = slot
            end
        end
    end)
    call("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", c)
    if not ok then
        error(why, 0)
    end
    if pieces == 0 then
        return nil
    end
    return out, all, known
end

-- Names ---------------------------------------------------------------------------------------------------------

local NAMES: { [number]: any } = {} -- [item] = name; false = a tattoo without a known name
for line in string.gmatch([[
014E455E 
0274B368 
0366C929 
06EFA773 
09E8AD42 
0DE8325E 
0FE089E9 
10DD7BDB 
137F69C0 
216DED8C 
2A2657A0 
2B721DD4 
2DE69034 
312FFBF3 
3A811293 
3D0F4686 
3EC75579 
421FEA33 
44AD5A70 
4971D02C 
4D2BED10 
4D7DF343 
4DA591EC 
4F94B655 
51BB49E0 
52D75C2E 
555B89FF 
575131F5 
5B2AB04D 
5B2CBD63 
5FE874FE 
6104EE28 
63D05DE5 
64E9CE3F 
651074D4 
677C9AAF 
6895E868 
68FBD901 
69A2F0D6 
69AC77AA 
6AE0CFB9 
73981147 
743B7D7D 
77EC6679 
7C3BCEBB 
7D48D20F 
7DE32023 
7F7D4848 
83FAAE71 
85B1037C 
85E73362 
861082FA 
862F3499 
88926A60 
8B696D16 
8DA6A7F3 
90075CFA 
914A067E 
936684B4 
94B1D0F7 
97AFF64E 
986AC71D 
98A6483A 
98CA1281 
9C22C26C 
9C3008DC 
9D3BDEC8 
9EC0A5E8 
9EE734DB 
9F890BF4 
A2B2ADC3 
A57BCF66 
AAFB7A47 
AB53B5D7 
ABBB2458 
ACA8D05E 
AD25F996 
ADDBD1AB 
B15DA55D 
B43B1D65 
B7134F13 
B9105150 
BC4AAFF7 
BEE973C6 
BF2B17C7 
C0E7AD57 
C1393F5D 
C2C3BA76 
C89F26F9 
CBBF8833 
CE36D9C4 
CF4CFA33 
D244D2A1 
D3E4CE11 
D443BAE2 
D4444E29 
D558E750 
D60E4B04 
D74B5511 
D96B5023 
D9EB8871 
D9FA7D43 
DA04D90D 
DA90546A 
DCC5A958 
DCE7F460 
DE8A62B5 
E35D71B3 
E7EFBA04 
E9A61F04 
EC322CFE 
F4FB41E2 
F6E605B1 
F7A709F8 
F80A9E94 
F95B8C2F 
F95E0B23 
FC49F8A5 
FE87A162 
67A18B64 A Call To Adventure
B18CFC9A Abstract Line
DA40D3D4 Ad Astra Per Aspera
E5713183 Adventurer Patchwork
8C19CF91 Afortunada
095F2DE5 Against All Odds
2B8F7245 Against All Odds
322D7907 Aim and Fire
4A6C9347 Alligator
57581772 Amphiptere
63C5F467 Ancient Statue
BBF59FD3 And The Next
7BB27B5B Anime Girl
A7A72C36 Baby Tomas
573121BC Barbed Rose
E86DCCEE Barbed Wire Skull
B36F0089 Barracuda
DF069D18 Bat Woman
53055EF5 Battle Royale
E759D275 Beach Pinup
CC7416B3 Beast
FDB554F1 Beauty
95BA96A9 Bed of Roses
8C74F558 Bejeweled Mace
471B5C4C Bendecida
944852E3 Birds of a Feather Patchwork
C117B038 Bitch Goddess
3690F1F2 Blood, Sweat, and Fears
4EA24B17 Blooming Floral
91600F0F Blooming Rifle
B371015E Blossoming Portrait
35E91CDE Blossoming Snake
3AEF1EA1 Blowing Smoke
D53EA8F9 Born To This
8D2634F2 Boxer & Rose
7A742763 Brothers
7E3A4969 Bubblegum Power
0E9BF06C Bubblegum Sidekicks
9B42FC5F Budding Mandala
FCEFEEBF Budding Rose
04ED641E Buena Suerte, Mala Suerte
438B13DD Bunching Floral
76E451A0 Bunny Girl
074691BC Butterfly Floral
18A6B84D Butterfly Lady
BA4562E9 Butterfly Lady
50D1A0CB Butterfly Portrait
C167DE84 Candled Skull
F1AB0542 Cannonball
5C7EBE78 Cardinal Snake
756A3F01 Celestial Flowers
6F408173 Ceremonial Mandala
47B76859 Chained Beauty
01B8431E Chained Three-Eyed Dog
9F14879F Charm Chain
B107985E Cheek to Cheek
9FFA34C3 Cherry Skulls
3B03E6C3 Cherub
7BB74B14 Cherub & Masks
C3226A49 Cherub Soldier
E428623E Chrome Charm Chain
A8397FAD Chrome Devil Heart
E18CD810 Chrome Reaper
7E57313A Circles of Hell Demon Boss
C30EDD03 Circles of Hell Demon Boss
A31BDF47 Circling Mandala
1626F86A City Lady
90B10C00 Cloudy Eye
E1F7C868 Cobra & Skull
49A42592 Cogwheel Mandala
F6D91D40 Collared Dog
964E87C0 Alligator (Colored)
07D29494 Anchor (Colored)
4096EF86 Angel Wings (Colored)
5255F792 Barbed Wire (Colored)
68C6D000 Barbed Wire (Colored)
76561BE0 Bow (Colored)
68E9182D Boxer (Colored)
3B95C06B Bulldog (Colored)
4185261F Butterfly (Colored)
F05B36E5 Butterfly Dagger (Colored)
6E086A46 Celestial (Colored)
22F3EC5E Cherries (Colored)
C59E596A Cherry Blossoms & Clouds (Colored)
0E5568F5 Cherub (Colored)
5C7532C3 Chrysanthemum (Colored)
E80D5518 Cobra (Colored)
443CD0C1 Crane (Colored)
D5BDA4AA Dagger (Colored)
19393658 Dagger Through Hearts (Colored)
B28E41A5 Diamond (Colored)
80C18D95 Dollar Sign (Colored)
70120709 Dolphin (Colored)
2FDC6715 Dotted Fan (Colored)
76568A8F Dragonfly (Colored)
FE17F8A4 Drama Masks (Colored)
D874BE51 Eagle (Colored)
629ECF2A Eagle & Snake (Colored)
9BE5EBCD Eastern Dragon (Colored)
A0F0D879 Eastern Dragon (Colored)
DC474397 Embellished Design (Colored)
6A260E5D Embellished Line (Colored)
285EF9CC Feather (Colored)
5F0F2930 Fire (Colored)
AE661BC6 Flail (Colored)
213FF7C6 Flames (Colored)
539303B2 Flaming 8-Ball (Colored)
E0674B77 Flaming Dice (Colored)
76C3156A Flaming Torch (Colored)
009AF4D0 Flower (Colored)
5B396320 Four Suits (Colored)
16977595 Gentleman Skull (Colored)
515B6E97 Gorilla (Colored)
A4AB9D36 Hammerhead Shark (Colored)
B7795155 Hannya Mask (Colored)
E25D1C79 Hooked Fish (Colored)
318C5A7D Irezumi Waves (Colored)
957580F5 Leaves (Colored)
A0AF7E08 Liberty City (Colored)
023CB8C1 Lips (Colored)
B796B8CC Lotus (Colored)
7FBEE292 Man's Ruin (Colored)
075EB3A2 Martini (Colored)
B316B30F Ornamental (Colored)
D7D5E850 Ornate Line (Colored)
F420BE98 Ornate Symbol (Colored)
7EF9C3A4 Palm Tree (Colored)
73BF50CD Panther (Colored)
FFC3F843 Paradise (Colored)
26738173 Parrot (Colored)
1B4B89D4 Patriot Beer (Colored)
C8639692 Peacock (Colored)
8A9290C3 Reaper & Raven (Colored)
16AA589B Reaper Head (Colored)
BF476E82 Rose (Colored)
FB7850E1 Rose (Colored)
CDF66351 Rose & Dagger (Colored)
05D775B1 Sad Jester (Colored)
03025214 Sailor Knot (Colored)
7D5EAA53 Sakura Branch (Colored)
2DE7915B Scorpion (Colored)
F19BCDC8 Scorpion (Colored)
36D983ED Scythe (Colored)
14491965 Seahorse (Colored)
DC6CD1FC Ship & Anchor (Colored)
66C6C720 Sin Miedo (Colored)
A3F2CCA3 Siren (Colored)
0EA92D24 Skull & Crossbones (Colored)
7C124C61 Skull & Crossbones (Colored)
36A492F0 Snake (Colored)
635A4B4C Snake (Colored)
A28FBBB7 Sparkles (Colored)
77043472 Spider (Colored)
774D4C53 Spider (Colored)
980BAAFB Stars (Colored)
4BFEE705 Swallow (Colored)
2DCA0E79 Tiger (Colored)
FF9B207A Tribal (Colored)
535F0BED Tribal Butterfly (Colored)
3B22EB37 Twin Tigers (Colored)
98AC8891 Vice (Colored)
DEBC90AF Winged Skull (Colored)
933EB7B1 Wolf (Colored)
F2FB1FC8 Wreath (Colored)
A26FB44D Combat Knife
7090A260 Come Back
84FBD745 Corruption Patchwork
C1B71F78 Cosmic Floral
6DEF4E28 Cowboy
3B162313 Cowgirl
1D164075 Crazy Young Minds Break
28636D7E Crime of Passion
B096B24C Crying Eyes
46D9A389 Crying Jester
FC4FC011 Crystal Pendant
8468E81D Cuts Like a Knife
2FD7BD5D Cyber Glyph Butterfly
0378E43C Cyber Glyph Gunner
48631FE8 Daddy
845C2242 Dancing with Death
E9091B32 Dancing with Death Patchwork
601D0426 Dangerous Love Patchwork
ADA8E5B6 Danse Macabre
6928E685 Death Before Dishonor
40883EDD Death Not Today
7C3754AE Death To Innocence Patchwork
905DCB44 Death's Embrace
BA599BD4 Death's Gamble
2B0C88A7 Death's Head
B73C7141 Death's Maiden
468D2A45 Deathlock Patchwork
F2CB395B Deathly Delights
A6A32FA2 Deathly Duo
2F55FE3E Deathly Weapons
3B980BDA Decorative Pistols
213E2D8D Demise of Venus
72FA96F0 Demon Biker
C96E3DF0 Demon Knight
F82B5BF7 Demon Knight
3967F6CA Demoness
4403B1D5 Demoness
7F72B2A2 Dicing with Death Patchwork
CA82B5A5 Dollar Rose
7B5DF603 Don't Be Picky 'Pretty'
75AD0958 Don't Be Picky 'Thorns'
CBB7F24F Double Dollars
C8DC5A8B Draconic Three-Eyed Dog
80D2DC0E Dragon's Sacrifice
89963F0C Drama Masks & Dice
2B8C91BB Dual Hearts
A8AB46F2 Dual Morality
156E44D1 Duality Patchwork
DCDDCFEE Duval
06C55C6C Embellished Dollar Sign
2D36F97E Enamored Wolf
8CFED095 Endless Anarchy
F9551EB8 Every Sinner, Every Saint
E38A4011 Exotic Orchids
14013AF3 Exploder
E8519FEC Exploder
8208F109 Eye of the Beholder
ABAAB0C7 Fairy Pinup
7E6631CB Family
63D9C43E Family Web
EB8021CF Fatalitas
C993D742 Feline Warriors
DBBBC476 Female Assassin
B0D11D55 Female Reaper
71E06A98 Female Soldier
90B4A3BF Female Warriors
6A2B793F Fight Like a Girl
2C5831D5 Fighting Panthers
7C6853B2 Film Noir Beauty
1A63FCE2 Fire Clover
20EEFF4C Fire-Breathing Dragon
75A2B66E Five-Flower Bunch
42A59AE2 Five-Flower Chain
2883B2C5 Flame Dagger Patchwork
CC33657F Flaming Hot Rod
AA25DC02 Flaming Panther
FDED40BF Flaming Patchwork
9C36603A Flaming Tiger
A88EFFFB Floral Mandala
FB5FC5C0 Floral Vine
BB83F027 Flower Dragon
0ED5FDE4 Flower Line
41236719 Flowering Blackout
2B753A33 Flowering Skulls
102E3DBE Flyin' Brian
DDDD591D Flyin' Brian
88824BB6 Flying Tiger
F819595B Folklore Frog Patchwork
EBA8FA2B Four-Flower Chain
A6B8AF97 Gambler Patchwork
B52F4773 Garden of Eden
1DB2E362 Gator Girl
B9B7B35B Geisha
21219C0D Geometric Line
BD7B1352 Geometric Mandala
1650852D Giddy Up
E6789D36 Gilded Dagger
95E2F56A Gilded Mandala
D1E8E599 Global Reaper
9910906E Go To Hell Patchwork
00694392 Goldfish & Koi
D6291C7B Good Girls & Bad Girls
7AA5CEE6 Gorilla King
E11AFEE6 Gothic Joyride
41CDF75C Grassrivers Gator
0B405A7C Griffin Range Adept
1D4DFE97 Griffin Range Adept
7DAC9887 Griffin Range Adept
EC72CE08 Grim Monkey
3CB1306E Gunner Girls Patchwork
941DB31F Hand of Fate
C324FEBA Happy Daze
2E85DBF0 Heart Switchblade
28318D32 Hello, Old Friend
C00B0B62 Hey, Man
71FDCF1B Hibiscus
B03CD2DD Hidden Sorrow
7E562568 Hold Fast
9B415F3E Hold Steady
051361F0 Honor Among Thieves
AF20C631 Horned Dragon
77D07D9A Hungry Eye
32BC030E Husky Girl
42D1E071 I'll Bleed After You
2155045D Impaled Snake
984D8FE6 Imperfect Match
0D478648 In Case of Doubt, Attack
2937FA56 In This Life
940C1071 Island Vices
ABF688FB J
876B0142 J Script
48D1DF6B Japanese Blooms
33A89AE9 Kaleidoscope Mandala
791FE57E Kissing Bench
84E32938 Koi
F36C145D L Script
C2580147 La Elegancia
CF36961F Layered Mandala
B201A774 Leafy Flower
51043721 Leafy Rose
894EC6F9 Left Fire Swallow
4567FE18 Leonida Gator
97FB82BD Let It Ride
2BF2CD45 Liberty Or Death
1086A4E8 Life & Death Patchwork
EA34756C Life is My Enemy Patchwork
FEDC4781 Life Sentence
A38EE84F Light 'Em Up
EA218CF3 Liquor is Quicker
3C8DF840 Little Devil
09B5D153 Live Every Day
8EE7147F Live Fast Patchwork
9A27E503 Loaded Dice
643D2700 Lollipop
4C22F5F4 Lotus Pillar
BDA7CD33 Love At First Bite
6E3313DB Love Cuts Patchwork
081DDE99 Love is Thicker Than Blood
3245C896 Love Me Nots
9744FA41 Love Me Nots
FD092E82 Love Will Be There
13852C62 Lovely Butterfly
66CCE573 Lucia
6147DA6F Lucky Bird
F8C949EC Lucky Horseshoe
9EB4BA41 Macabre Portrait
7973293D Machete Flower
ED4842EA Mahi Mahi
16EE21D2 Maiden Mandala
07C20C0B Make It Rain
F3187C1C Mami
0E26986B Man's Ruin
2AA95170 Man's Ruin
3C67F4ED Man's Ruin
29220527 Mandala Blackout
33B35372 Maneki-neko
24D1F165 Manhunt
A5ACB241 Martha & Lyle
DFAB263D Martha & Lyle
6273DE8A Masked Portrait
0539D7B1 Matador
0499CCE3 Medusa
1D2561B9 Medusa's Gaze
77971A2F Menpo & Katanas
86C2B547 Mermaid
73B05467 Merman
45D359AF Metamorphosis
04465CE7 Mia
8501B4CC Military Knife Pinup
D52E8E5E Mirrored Divine
39612BBD Momentos de Suerte
E56EA1AE Mors Ab Alto
2B57BBA7 Mother's Nature
A49ECD22 Mother's Nature
95D3204A Musical Mori
1E7733B6 Mutant
45557246 Mythic Patchwork
4CE3BFE6 Nautical Journey
4C20A301 Nefertiti
E58902FB New Beginnings Patchwork
739E29A9 Ni Permiso, Ni Perdon
EC8C860D Night Mandala
C6C596F5 No Risk, No Reward
3E7D1109 Not Everything That Glitters
77841355 Occult Patchwork
38379935 One Last Kiss
E77A393F Open Heart
6AD448AE Orca
792E6562 Orca
FE99D855 Alligator (Outline)
1E61AB1C Angel Wings (Outline)
862D8ACD Barbed Wire (Outline)
ECE9ACBB Barbed Wire (Outline)
487E402D Bow (Outline)
8B1E5C97 Boxer (Outline)
28191972 Bulldog (Outline)
2D1E7D52 Butterfly (Outline)
D5E901F5 Butterfly Dagger (Outline)
3A818339 Celestial (Outline)
08683747 Cherries (Outline)
E11A1061 Cherry Blossoms & Clouds (Outline)
2CB625BA Cherub (Outline)
7800E9DA Chrysanthemum (Outline)
2780D3FA Cobra (Outline)
BABE3DBA Crane (Outline)
8BEF110E Dagger (Outline)
355FEEA5 Dagger Through Hearts (Outline)
9F099A9C Diamond (Outline)
34F8BFDE Do It Anyway (Outline)
67215A51 Dollar Sign (Outline)
916CC9BE Dolphin (Outline)
DB3F3DDC Dotted Fan (Outline)
52E0C3A4 Dragonfly (Outline)
8C5C952B Drama Masks (Outline)
1D0AC77C Eagle (Outline)
47F299D2 Eagle & Snake (Outline)
7D551142 Eastern Dragon (Outline)
A66A80E2 Eastern Dragon (Outline)
7CC9849D Embellished Design (Outline)
C6CB47B6 Embellished Line (Outline)
7535B8E4 Fast Life (Outline)
037E300B Feather (Outline)
BC7563FB Fire (Outline)
8919512D Flail (Outline)
04DB3EFD Flames (Outline)
3F335B1B Flaming 8-Ball (Outline)
440392AE Flaming Dice (Outline)
9B18DE15 Flaming Torch (Outline)
DFB9B30E Flower (Outline)
2EEC8A83 Four Suits (Outline)
7CCE4201 Gentleman Skull (Outline)
EC4B2478 Gorilla (Outline)
C08754ED Hammerhead Shark (Outline)
9BB799EA Hannya Mask (Outline)
C8D4E969 Hooked Fish (Outline)
FAF7ED59 Irezumi Waves (Outline)
8726645B Leaves (Outline)
7C24B4F3 Liberty City (Outline)
F837BF7B Life's a Gamble (Outline)
DB0BFFB6 Lotus (Outline)
6C4B3BAB Man's Ruin (Outline)
34058D07 Martini (Outline)
AF0FC2F3 Nails (Outline)
E4AAAE20 Nautical Star (Outline)
D6997A14 Ornamental (Outline)
745AA15B Ornate Line (Outline)
36B1C3B5 Ornate Symbol (Outline)
226E8A8F Palm Tree (Outline)
7959DBFE Panther (Outline)
9DE7B48C Paradise (Outline)
4B104AAC Parrot (Outline)
71CAB6D5 Patriot Beer (Outline)
ECAD5F25 Peacock (Outline)
32EFE17B Reaper & Raven (Outline)
AB3501B2 Reaper Head (Outline)
FD639D5A Relentless Script (Outline)
0925823D Rose (Outline)
D4D80399 Rose (Outline)
78593818 Rose & Dagger (Outline)
B459D2F3 Sad Jester (Outline)
3B72C2F0 Sailor Knot (Outline)
1681DC8F Sakura Branch (Outline)
1AF9A087 Scorpion (Outline)
516A5860 Scorpion (Outline)
748B7F50 Scythe (Outline)
860AFCEB Seahorse (Outline)
6FE778EF Ship & Anchor (Outline)
4A020D97 Sin Miedo (Outline)
7743F346 Siren (Outline)
7D85FB29 Skeleton Hand (Outline)
1828048E Skull & Crossbones (Outline)
3253F479 Skull & Crossbones (Outline)
8CD09E38 Snake (Outline)
A4FDEF91 Snake (Outline)
B56B616E Sparkles (Outline)
6D7538A3 Spider (Outline)
97BAF5DF Spider (Outline)
1AE720C5 Spider Web (Outline)
27CFCA85 Stars (Outline)
20989039 Swallow (Outline)
C8F2381A Sword (Outline)
4A2EC742 Tiger (Outline)
E293E674 Tribal (Outline)
7C015D31 Tribal Butterfly (Outline)
CF57939E Twin Tigers (Outline)
B5B742A6 Vice (Outline)
3C18CB66 Winged Skull (Outline)
B6CD7ECE Wolf (Outline)
331E200D Wreath (Outline)
384FF72E Panther Head
4BDCA910 Papacito Patchwork
8626443F Pastoral Skull
5D2EADAC Petal Mandala
F783DB3C Pharaoh's Horses
10F874C7 Pierced Torso
F53B04B7 Pirate's Voyage
4D17A931 Play It Koi
56583771 Play It Koi
871D1C92 Poison Patchwork
4AE56C89 Pole Dance Macabre
F8012577 Pool / 8 Ball
858C48D5 Pool Reaper
2FA07E25 Pop Trio
087F0169 Por Mi Familia Me Sacrificare
6E12F920 Pride & Protection
2348B0DF Princess Robot Bubblegum
9A709B8D Quartet Mandala
27AEEB44 Queen of Thorns
84B421FF Rabid Wolf
67071AA5 Ratface & Wokester
46B9DDB4 Ratface Salute
09384329 Reaper with Peacock
4D3A1317 Reaper's Best Friend
B1D1228D Reaper's Finger
9379C715 Rearing Cobra
7CB638D3 Rebellious Biker
763E5D73 Reckless Crane
D5D5EF33 Relentless
C8D1E2AA Right Fire Swallow
2179CF81 Romantic Lady
BFA01CB4 Rose Garden
C4400756 Rustic Patchwork
35BE83CA Samurai Sword
B56AE761 Say Sorry, Be Nice
DCD36259 Scorpion & Skull
B906F9F2 Seafarer Patchwork
8191AD9E Seraph
AC42753E Shackled Rose
B0CEBCC0 Alligator (Shaded)
2E594B0B Angel Wings (Shaded)
4024532F Barbed Wire (Shaded)
5F17BCA2 Barbed Wire (Shaded)
66BA7CA5 Bow (Shaded)
7B2ABCB0 Boxer (Shaded)
95CAF4D4 Bulldog (Shaded)
FB5899C7 Butterfly (Shaded)
47216470 Butterfly Dagger (Shaded)
2B05E43E Celestial (Shaded)
F64192FA Cherries (Shaded)
D3E475F6 Cherry Blossoms & Clouds (Shaded)
566D7928 Cherub (Shaded)
4E39964C Chrysanthemum (Shaded)
D9D2389E Cobra (Shaded)
35FD3442 Crane (Shaded)
9E99B663 Dagger (Shaded)
EAA1D92A Dagger Through Hearts (Shaded)
E8E8AE61 Diamond (Shaded)
9511B635 Dollar Sign (Shaded)
A2A76C33 Dolphin (Shaded)
1E1DC398 Dotted Fan (Shaded)
A82B6E38 Dragonfly (Shaded)
D34FA314 Drama Masks (Shaded)
C34A93FD Eagle (Shaded)
B9C3FD77 Eagle & Snake (Shaded)
89AFC761 Eastern Dragon (Shaded)
932A3CEC Eastern Dragon (Shaded)
B208EF1B Embellished Design (Shaded)
78D8ABC2 Embellished Line (Shaded)
B9D49CB9 Feather (Shaded)
ACB2C476 Fire (Shaded)
9C22F740 Flail (Shaded)
BA972A76 Flames (Shaded)
517FFFB4 Flaming 8-Ball (Shaded)
90AB2C00 Flaming Dice (Shaded)
886638B0 Flaming Torch (Shaded)
D1FC1793 Flower (Shaded)
40CB2E40 Four Suits (Shaded)
A4541110 Gentleman Skull (Shaded)
230011E1 Gorilla (Shaded)
EE273028 Hammerhead Shark (Shaded)
AC0E3A97 Hannya Mask (Shaded)
F045B84A Hooked Fish (Shaded)
438EFE82 Irezumi Waves (Shaded)
0703E410 Leaves (Shaded)
8F06DAB7 Liberty City (Shaded)
0D7D648C Lotus (Shaded)
5D789E06 Man's Ruin (Shaded)
5645D187 Martini (Shaded)
D3800BD3 Nails (Shaded)
5632912E Nautical Star (Shaded)
A3BF1460 Ornamental (Shaded)
869C45DE Ornate Line (Shaded)
47F36638 Ornate Symbol (Shaded)
90D5675B Palm Tree (Shaded)
8531F3B2 Panther (Shaded)
8BAA1011 Paradise (Shaded)
F15A973E Parrot (Shaded)
638C9A59 Patriot Beer (Shaded)
D3BBAD42 Peacock (Shaded)
24F54586 Reaper & Raven (Shaded)
E05F6C06 Reaper Head (Shaded)
02A95F3B Rose (Shaded)
F76B5ECD Rose (Shaded)
8AC4DCEF Rose & Dagger (Shaded)
F79C593B Sad Jester (Shaded)
1537F67F Sailor Knot (Shaded)
012EB1E9 Sakura Branch (Shaded)
63B8FCFD Scorpion (Shaded)
FF5B6947 Scorpion (Shaded)
44FC2032 Scythe (Shaded)
93C4985E Seahorse (Shaded)
5D725405 Ship & Anchor (Shaded)
11071BA2 Sin Miedo (Shaded)
499917F1 Siren (Shaded)
8FD09FBE Skeleton Hand (Shaded)
217152B4 Skull & Crossbones (Shaded)
29EA2812 Skull & Crossbones (Shaded)
092396E0 Snake (Shaded)
92534A3C Snake (Shaded)
A7BDC613 Sparkles (Shaded)
3F365C26 Spider (Shaded)
82B54BD4 Spider (Shaded)
7E4E6756 Spider Web (Shaded)
86488775 Stars (Shaded)
3E49CB9B Swallow (Shaded)
74470EC5 Sword (Shaded)
5C0CEAFE Tiger (Shaded)
DD56DBFA Tribal (Shaded)
2A323994 Tribal Butterfly (Shaded)
2D6D4FCC Twin Tigers (Shaded)
D4507FD8 Vice (Shaded)
1102753A Winged Skull (Shaded)
A490DA55 Wolf (Shaded)
444BC268 Wreath (Shaded)
7D20EE66 Ship's Warning
768488CF Si Dubitas, Impetum Fac
A542E5E3 Si Vis Pacem, Para Bellum
125E4A37 Significant Other
2D1479A3 Significant Other
1F3C29C6 Sitting Mermaid
55F6C1FA Skeletal Cowboy
1DA20708 Skewered Skulls
13636EB5 Skull & Dagger
4C031FE1 Skull Crescent Moon
418A3D5D Skull Mandala
90BF6DE5 Skull Spider
AB43D35A Skull Stars
C84D8134 Skull with Boned Wings
16E7626D Skulls & Roses
94586107 Skulls & Web
F854F529 Sky Battle
D9093AF3 Small Spider
FDFA2C18 Smoking Floral
332C06CE Smoking Revolver & Dice
A868059D Snow Leopard
094E8CA1 Soy Como Soy
5FBF244F Spiked Heart
5C15B969 Sprunk Head
FC4A2A23 Stacked Skulls
EB4066B3 Star Dance
CFAAC22B Star Mandala
5A59F5D0 Strength and Courage
51825B06 Sunburst Mandala
62712D77 Sunburst Pattern
F07A91BE Swan Song
371A0C42 Switchblade
229A0EF7 Target This
9737C966 Tarpin
864F729F The Commander
24988D7D The Final Reveal
BEDCD90F The Hand of Luck
90FB728B The Razor's Edge
DC982951 This Too Shall Pass
78D27E7B Three-Eyed Dog Pinup
E610A955 Three-Eyed Dog Witch
34F32B70 Tiered Mandala
DA111EDC Tiger Butterfly
A7470E81 Tiger Eating Snake
8B7FC647 Till Death Do Us Part
A516645A Together Forever
F776A66C Together Forever
C4FC08BF Tommy
2EC820B7 Tomorrow
7B31831F Tomorrow's Troubles
5F9A46C5 Tomas
151818ED Touching Hands
CC7DBD8C Tough To Love
E6CD04CD Trailing Ram Skull
7ECF579F Trailing Reaper
F71E3EA2 Trapped by Grief
B232C401 Tribal
EA4DD1A5 Tribal Metal
888E462E Tribal Scythe
E50E0DE3 True Until Death
95FDD20A Trust Me
072D35CC Twin Scorpions
AB9EF338 Two Cranes
6D38D6EB Two Flowers
74ECFD11 Two-Faced Heart
00875C50 Unlock My Heart
887B2913 Unlucky in Love Patchwork
02C0568E Unnatural Death Patchwork
BC077D0C Vampiric Skull
F9297892 Vanity
B7001402 Vice Butterfly
2FDFE664 Vice City Graphic
CF1CBBCF Vice City Narcos Couple
E7E644EC Vice City Outline
4C5656C4 Vice Skull
DAF5130D Vice Wreath
5E207E49 Vida Loca
B247EA02 Virtue & Vice
6B442B6A Voyager Patchwork
6E2C5813 Wanted
803DEA88 Wasted
630F688D Webbed Skull
2001A770 Wild Child Patchwork
B618DBD1 Wild Ride Patchwork
3B903C98 Winged Demon
CC1648A1 Winged Devil
50F1A066 Winged Eyeball
245B35BB Winged Heart
7828990F Winged Leopard
C62659DD Winged Skeletons
F559FF05 Winged Skeletons
468ECE47 Winged Tiger
F1E7BB75 Wings
26FBDECD Wings of Freedom
5E9126DF Winter Butterfly
5A9F2A16 Wishing Web
8ED2DDD0 Within Us
64DB3894 Wounded Snake
50C622CA Yellow Fin Tuna
A5CB7A04 
EAE86823 
]], "[^\n]+") do
    local name = string.sub(line, 10)
    NAMES[tonumber(string.sub(line, 1, 8), 16)] = if name ~= "" then name else false
end

-- Tattoos sold by one parlor only, as several guides agree. They tell which of the game's lists is which parlor.
local PARLORS = {
    ["Cross My Heart"] = { "Cyber Glyph Butterfly", "Deathly Delights", "Female Assassin", "Female Soldier" },
    ["Hyper Ink"] = { "Skeletal Cowboy", "Chained Three-Eyed Dog", "Macabre Portrait", "Three-Eyed Dog Witch" },
    ["Dominion Ink"] = { "Blossoming Snake", "Cosmic Floral", "Princess Robot Bubblegum", "Bubblegum Power", "Winged Eyeball", "Sky Battle", "Romantic Lady", "Butterfly Floral" },
    ["Black Spot Tattoo"] = { "Flowering Blackout", "Ceremonial Mandala", "Floral Mandala" },
    ["Layin' Ink"] = { "Death's Embrace", "Deathly Duo" },
    ["Inkomplete Tattoo Co."] = { "Mythic Patchwork", "Fatalitas", "Military Knife Pinup" },
    ["Twa Ponya Tattoo"] = { "Fairy Pinup", "Medusa", "Death's Head", "Embellished Dollar Sign", "Vampiric Skull" },
    ["The Inked Mermaid"] = { "Battle Royale", "Winged Tiger", "Panther Head", "Butterfly Portrait" },
    ["Electric Fang Tattoo"] = { "Winged Skeletons", "Unlock My Heart", "Vice Butterfly", "Open Heart", "Together Forever" },
    ["Blood Sugar Tattoo"] = { "Love Will Be There", "No Risk, No Reward", "Blood, Sweat, and Fears", "Death Before Dishonor", "Ad Astra Per Aspera", "Mors Ab Alto", "Live Every Day", "Born To This", "Wasted" },
    ["Freedom Tattoo"] = { "Twin Scorpions", "Switchblade", "Rustic Patchwork", "Deathly Weapons", "Corruption Patchwork", "Skull Spider", "Barbed Wire Skull", "Barbed Rose", "Budding Rose", "Tribal Metal" },
}
local MAGAZINE = { "The Freedom Raft", "Glide or Die Hovercraft", "Circles of Hell Skull", "Home Street Home", "The Bridge to Enlightenment", "Tee'd Off Dino", "The Tower Tarot Card", "Men From Mars", "Women From Venus", "Backyard Wrestling Belt", "Backyard Wrestler Belt", "Luchadora", "Humanatee", "Seductive Mermaid", "Vice City Monster Sculpture", "Fairyland Forest Gnome", "Zombie Deer", "Zombie Deer Motif", "Beached Cargo", "Wandering Cowboy", "Wandering Cowgirl", "Graffiti Point", "Even Death Can't Part Us", "One Life, One Love" }
local MEMENTO = { "Lucia", "Hold Fast" }

local function plain(name)
    return (string.gsub(string.gsub(string.lower(name), "\226\128\153", ""), "[^%w]", ""))
end
local function set_of(list)
    local out = {}
    for _, name in list do
        out[plain(name)] = true
    end
    return out
end
local magazine, memento = set_of(MAGAZINE), set_of(MEMENTO)
local parlor_of = {} -- [plain name] = its only parlor, from PARLORS
for parlor, list in PARLORS do
    for _, name in list do
        parlor_of[plain(name)] = parlor
    end
end
local anchor = {} -- [item] = parlor
for item, name in NAMES do
    if name then
        anchor[item] = parlor_of[plain(name)]
    end
end

-- A list in the game's memory: a pointer and a 16-bit count. Copied in checked pieces of 4 KB at most.
local function read_list(at, count, size)
    local out = buffer.create(math.max(count * size, 1))
    local done, total = 0, count * size
    while done < total do
        local n = math.min(4096, total - done)
        local part = vise.memory.read(at + done, n)
        if not part then
            return nil
        end
        buffer.copy(out, done, part)
        done += n
    end
    return out
end

-- What the game's menus know of an item: its texts and its pictures. nil: can't be read now; false: nothing there.
local function menu_entry(item)
    local slot = image and vise.memory.read(image + 0x0ABB75A0, 8)
    local mgr = slot and ptr(slot, 0) or 0
    local head = mgr ~= 0 and vise.memory.read(mgr + 0x110, 16)
    if not head then
        return nil
    end
    local at, low, high = ptr(head, 0), 0, buffer.readu16(head, 8) - 1
    while low <= high do
        local mid = (low + high) // 2
        local entry = vise.memory.read(at + mid * 0x30, 0x30)
        if not entry then
            return nil
        end
        local key = buffer.readu32(entry, 0)
        if key == item then
            return entry
        elseif key < item then
            low = mid + 1
        else
            high = mid - 1
        end
    end
    return false
end

-- The name in the game's own words, for the ones the list above doesn't have.
local game_name = {}
local function name_from_game(item)
    if game_name[item] ~= nil then
        return game_name[item]
    end
    local entry = menu_entry(item)
    if entry == nil then
        return false
    end
    game_name[item] = false
    if entry then
        for i = 0, math.min(buffer.readu16(entry, 0x18), 16) - 1 do
            local label = vise.memory.read(ptr(entry, 0x10) + i * 0x18, 0x18)
            if label and buffer.readu32(label, 0) == 0x73186832 and buffer.readu16(label, 0x10) > 0 then -- LABEL_TYPE_LABEL
                local text = vise.memory.read(ptr(label, 8), 4)
                if text then
                    local words = buffer.create(256)
                    local ok, n = pcall(call, "VISE::_GET_TEXT_LABEL", "u32,buf,i32->i32", buffer.readu32(text, 0), words, 256)
                    if ok and n > 0 then
                        game_name[item] = buffer.readstring(words, 0, n)
                    end
                end
            end
        end
    end
    return game_name[item]
end

local function name_of(item)
    return NAMES[item] or name_from_game(item)
end

-- Where it is sold -----------------------------------------------------------------------------------------------

local sold = {} -- [item] = { [parlor] = true }
local known_parlors = 0
local shops_read = false

-- The parlor whose own designs are in this set of items: nearly all marked ones there have to be of one parlor.
local function whose(items)
    local hits, total, best = {}, 0, nil
    for item in items do
        local p = anchor[item]
        if p then
            hits[p] = (hits[p] or 0) + 1
            total += 1
            if not best or hits[p] > hits[best] then
                best = p
            end
        end
    end
    return if best and hits[best] >= 0.7 * total then best else nil, total
end

-- The tattoos in a list of { item, tab } pairs
local function tattoos_in(at, count)
    local out, n = {}, 0
    if count == 0 or at == 0 then
        return out, 0
    end
    local list = read_list(at, count, 8)
    if list then
        for i = 0, count - 1 do
            local item = buffer.readu32(list, i * 8)
            if NAMES[item] ~= nil then
                out[item] = true
                n += 1
            end
            if i % 4000 == 3999 then
                vise.wait(0)
            end
        end
    end
    return out, n
end

-- Reads the game's store lists once, a little per frame. Works in a tick handler of its own.
local function read_shops()
    local slot = vise.memory.read(image + 0x0ABB8E50, 8)
    local db = slot and ptr(slot, 0) or 0
    local head = db ~= 0 and vise.memory.read(db + 0x20, 0x20)
    if not head then
        return false
    end
    local found = {}
    local function sells(items, parlor)
        found[parlor] = true
        for item in items do
            sold[item] = sold[item] or {}
            sold[item][parlor] = true
        end
    end
    local all, lists, rules = {}, 0, 0
    -- Source lists: { u32 key, list +8, u16 count +0x10 }, 0x18 each
    local at, count = ptr(head, 0), buffer.readu16(head, 8)
    for i = 0, count - 1 do
        local rec = vise.memory.read(at + i * 0x18, 0x18)
        if rec then
            local items, n = tattoos_in(ptr(rec, 8), buffer.readu16(rec, 0x10))
            if n > 0 then
                lists += 1
                local parlor, marked = whose(items)
                say(string.format("shop list %08X: %d tattoos, %d marked, %s", buffer.readu32(rec, 0), n, marked, parlor or "shared"))
                if parlor then
                    sells(items, parlor)
                else
                    for item in items do
                        all[item] = true
                    end
                end
            end
        end
        vise.wait(0)
    end
    -- Store rules: { u32 key, added +8, u16 +0x10, left out +0x18, u16 +0x20 }, 0x28 each
    at, count = ptr(head, 0x10), buffer.readu16(head, 0x18)
    for i = 0, count - 1 do
        local rec = vise.memory.read(at + i * 0x28, 0x28)
        if rec then
            local added, a = tattoos_in(ptr(rec, 8), buffer.readu16(rec, 0x10))
            local left, l = tattoos_in(ptr(rec, 0x18), buffer.readu16(rec, 0x20))
            if a + l > 0 then
                rules += 1
                local here = {}
                for item in all do
                    if not left[item] then
                        here[item] = true
                    end
                end
                for item in added do
                    here[item] = true
                end
                local parlor, marked = whose(here)
                say(string.format("store rules %08X: +%d -%d tattoos, %d marked, %s", buffer.readu32(rec, 0), a, l, marked, parlor or "unclear"))
                if parlor then
                    sells(here, parlor)
                end
            end
        end
        vise.wait(0)
    end
    for _ in found do
        known_parlors += 1
    end
    say(string.format("shops read: %d lists, %d rules, %d of 11 parlors recognized", lists, rules, known_parlors))
    return true
end

-- "only at Freedom Tattoo", "magazine ...", ...
-- "Hyper Ink", "Standard", "Magazine", ...; nil when it isn't known
local function source_of(item)
    local name = name_of(item)
    local key = name and plain(name) or ""
    if magazine[key] then
        return "Magazine"
    end
    if memento[key] then
        return "Memento"
    end
    local shops = {}
    for parlor in sold[item] or {} do
        table.insert(shops, parlor)
    end
    table.sort(shops)
    if #shops == 1 and known_parlors >= 8 then
        return shops[1]
    elseif #shops >= 4 then
        return "Standard"
    elseif parlor_of[key] then
        return parlor_of[key]
    elseif #shops > 0 then
        return table.concat(shops, " / ")
    elseif name and (string.find(name, "(Colored)", 1, true) or string.find(name, "(Outline)", 1, true) or string.find(name, "(Shaded)", 1, true)) then
        return "Standard"
    elseif known_parlors >= 8 then
        return "Memento / Award / Special"
    end
    return nil
end

-- The parlors a tattoo is bound to, "Freedom Tattoo" or "Hyper Ink / Layin' Ink"; nil when most parlors sell it, when it
-- comes from no parlor (magazine, memento, award), or when that isn't known.
local MOST = 3
local function bound_to(item)
    local shops = {}
    for parlor in sold[item] or {} do
        table.insert(shops, parlor)
    end
    if known_parlors >= 8 and #shops > 0 then
        table.sort(shops)
        return if #shops <= MOST then table.concat(shops, " / ") else nil
    end
    local name = name_of(item)
    return if name then parlor_of[plain(name)] else nil
end

local function short(t)
    return name_of(t.item) or ("Tattoo on the " .. place(t.slot))
end
local function full(t)
    local where = SLOTS[t.slot]
    return short(t) .. (if where and name_of(t.item) then " (" .. where .. ")" else "") .. " - " .. (source_of(t.item) or "source unknown")
end

-- What is in a and not in b, sorted
local function missing(a, b)
    local out = {}
    for item, slot in a do
        if not b[item] then
            table.insert(out, { item = item, slot = slot })
        end
    end
    table.sort(out, function(x, y)
        return x.item < y.item
    end)
    return out
end

local function each(list, fn, between)
    local out = {}
    for i, t in list do
        out[i] = fn(t)
    end
    return table.concat(out, between)
end
local WHITE, GREY, BLUE = { 1, 1, 1 }, { 0.68, 0.68, 0.7 }, { 0.36, 0.83, 0.95 }

-- One line for each, in capitals and without brackets, as pieces of { text, color }:
-- "REMOVES DEATHLY WEAPONS OBTAINED FROM FREEDOM TATTOO", or only "REMOVES DAGGER COLORED"
local function lines(what, list)
    local out = {}
    for i, t in list do
        local from = bound_to(t.item)
        local pieces = { { what .. " ", GREY }, { short(t), WHITE } }
        if from then
            table.insert(pieces, { " obtained from ", GREY })
            table.insert(pieces, { from, BLUE })
        end
        for _, p in pieces do
            p[1] = string.upper((string.gsub(p[1], "[()]", "")))
            if not COLORS then
                p[2] = WHITE
            end
        end
        out[i] = pieces
    end
    return out
end
local function items_of(list)
    local out = {}
    for i, t in list do
        out[i] = t.item
    end
    return out
end
local function details(list)
    return each(list, function(t)
        return string.format("%s [%08X/%08X]", full(t), t.item, t.slot)
    end, "; ")
end
local function ids(list)
    return each(list, function(t)
        return tostring(t.item)
    end, ",")
end

-- One new tattoo and one to four gone is a replacement. More at once is a loaded save or another look.
local function is_swap(gained, lost)
    return #gained == 1 and #lost >= 1 and #lost <= 4
end

local function write(what, gained, lost)
    say(what .. " | new: " .. details(gained))
    say(what .. " | gone: " .. details(lost))
end

local function warn_before(where, gained, lost)
    notice = { lines = lines("Removes", lost), items = items_of(lost) }
    local key = ids(gained) .. ">" .. ids(lost)
    if not logged[key] then
        logged[key] = true
        write("preview on " .. where, gained, lost)
    end
end

local function owned(item, ped) -- ped: only for somebody else than the player
    local ok, has
    if ped then
        ok, has = pcall(vise.wardrobe.has, item, ped)
    else
        ok, has = pcall(vise.wardrobe.has, item)
    end
    if ok then
        return has -- true, false, or nil when it can't be read
    end
    return nil
end

-- A main character: the player's own, or the other one (then other is true). True while an unfinished change is a
-- replacement.
local function check_person(ped, model, now, other)
    local mine, all, known = tattoos(ped)
    if not mine then
        return false
    end
    if not base[model] or stale[model] then
        -- Right after loading the game is still dressing the character: wait until the look stays the same.
        local look = table.concat(all, " ")
        local f = first[model]
        if not f or f.look ~= look or now - f.seen > STEADY_MS then
            first[model] = { look = look, since = now, seen = now }
            return false
        end
        f.seen = now
        if now - f.since < STEADY_MS then
            return false
        end
        if known == 0 then
            if not f.told then
                f.told = true
                say(#all .. " pieces worn, but the game's list of slots isn't ready; still trying")
            end
            return false
        end
        base[model], stale[model], first[model], pending[model] = mine, nil, nil, nil
        local list = missing(mine, {})
        say(string.format("%d tattoos on %s character (%d pieces, %d with a known slot)", #list, if other then "the other" else "this", #all, known))
        return false
    end
    local gained, lost = missing(mine, base[model]), missing(base[model], mine)
    if #gained == 0 and #lost == 0 then
        pending[model] = nil
        return false
    end
    local key = ids(gained) .. ">" .. ids(lost)
    local p = pending[model]
    if not p or p.key ~= key then
        pending[model] = { key = key, since = now }
        return false -- look a second time before believing it
    end
    local swap = is_swap(gained, lost)
    local whom = if other then ped else nil
    local bought = #gained == 1 and owned(gained[1].item, whom) == true
    -- The old one still owned and the new one not: only being looked at, however long that takes.
    local looking = swap and not bought and owned(lost[1].item, whom) == true
    if bought or (not looking and now - p.since >= (if other then OTHER_SETTLE_MS else SETTLE_MS)) then
        base[model], pending[model] = mine, nil
        if swap then
            write("REPLACED", gained, lost)
            notice = { lines = lines("Removed", lost), items = items_of(lost), till = now + SHOW_MS }
        else
            local count = #missing(mine, {})
            say(count .. " tattoos on " .. (if other then "the other" else "this") .. " character now")
            if #gained > 0 then
                write("CHANGED", gained, lost)
            end
        end
        return false
    end
    if swap then
        warn_before(if other then "the other character" else "your character", gained, lost)
    end
    return swap
end

-- Figures close by: another one with the player's model is the studio's preview, one with the other main character's model
-- (only looked for at a parlor) is that character. Needs VISE 1.0.0 or newer.
local pools = nil
local function check_figures(me, model, now, near)
    if pools == nil then
        local ok, id = pcall(vise.native.resolve, "VISE::_POOL_SNAPSHOT_AT")
        pools = ok and id ~= nil
        if not pools then
            say("this VISE can't list nearby figures (needs 1.0.0 or newer): warnings mostly come after a purchase")
        end
    end
    if not pools then
        return false
    end
    local others = {} -- [model] = the figures with it
    local x, y, z = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", me, true)
    local count = call("VISE::_POOL_SNAPSHOT", "i32->i32", 0)
    for i = 0, math.min(count, 512) - 1 do
        local ped = call("VISE::_POOL_SNAPSHOT_AT", "i32,i32->h", 0, i)
        if vise.native.handle_valid(ped) and ped ~= me and call("ENTITY::DOES_ENTITY_EXIST", "h->b", ped) then
            local its = call("ENTITY::GET_ENTITY_MODEL", "h->u64", ped)
            if its == model or (near and MAIN[its]) then
                local px, py, pz = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
                if (px - x) ^ 2 + (py - y) ^ 2 + (pz - z) ^ 2 <= RADIUS * RADIUS then
                    others[its] = others[its] or {}
                    table.insert(others[its], ped)
                end
            end
        end
    end
    local previewing = false
    for its, peds in others do
        if its ~= model and #peds == 1 then
            previewing = check_person(peds[1], its, now, true) or previewing
        elseif base[its] and not stale[its] and next(base[its]) then
            for _, ped in peds do
                local shown = tattoos(ped)
                if shown then
                    local gained, lost = missing(shown, base[its]), missing(base[its], shown)
                    if is_swap(gained, lost) then
                        warn_before("the studio's figure", gained, lost)
                        previewing = true
                        break
                    end
                end
            end
        end
    end
    return previewing
end

-- A black screen or a loading screen: nothing of the mod belongs there.
local function covered()
    local ok, on = pcall(call, "DLC::GET_IS_LOADING_SCREEN_ACTIVE", "->b")
    if ok and on == true then
        return true, true
    end
    ok, on = pcall(call, "CAMERA::IS_SCREEN_FADED_OUT", "->b")
    return ok and on == true, false
end

local visit_at = -1e9 -- when the player was last at a parlor
local here = false -- at one now
local last_model = nil
local scan_at = -1e9 -- when to read tattoos again
-- A save is being loaded: whatever was known about the characters may no longer be true.
local function forget()
    notice, pending, stale, first = nil, {}, {}, {}
    here, visit_at, last_model, scan_at = false, -1e9, nil, -1e9
    if next(base) then
        base = {}
        say("loading: the tattoos are read again")
    end
end

local function at_parlor(me)
    local x, y = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", me, true)
    local reach = if here then LEAVE else ARRIVE
    for _, p in PLACES do
        if (p[1] - x) ^ 2 + (p[2] - y) ^ 2 <= reach * reach then
            return true
        end
    end
    return false
end

pcall(function()
    for _, model in vise.storage.get("models") or {} do
        MAIN[model] = true
    end
end)
local played = {}
local function remember(model)
    if played[model] then
        return
    end
    played[model] = true
    say("playing as model " .. model)
    if not MAIN[model] then
        MAIN[model] = true
        pcall(function()
            local list = vise.storage.get("models") or {}
            table.insert(list, model)
            vise.storage.set("models", list)
        end)
    end
end

-- The other main character took the seat, or the player switched.
local function changed_character(model, visiting)
    scan_at, notice = -1e9, nil
    if not visiting then
        base[model], first[model], pending[model] = nil, nil, nil
    elseif base[model] then
        -- In the seat a tattoo may be on show already, so what was read before counts, not what is worn now.
        stale[model], first[model] = nil, nil
        say("other character at the parlor: their tattoos are known")
    else
        say("other character at the parlor: their tattoos were not read before, so a tattoo already on show can be missed")
    end
end

local checked_at = -1e9
-- Returns how long to wait until the next time.
local function check()
    local now = vise.perf.now_ms()
    local gap = now - checked_at
    checked_at = now
    local dark, loading = covered()
    if loading then
        forget()
    end
    -- At a parlor a pause or a missing player can be the cutscene of the seat: only a loading screen counts there.
    local visiting = now - visit_at < VISIT_MS + (if gap < 1e8 then gap else 0)
    if gap > 4000 and gap < 1e8 and not visiting then
        forget()
    end
    if dark then
        notice = nil
        return LIGHT_MS
    end
    if notice and notice.till and now > notice.till then
        notice = nil
    end
    local me = call("PLAYER::PLAYER_PED_ID", "->h")
    if not vise.native.handle_valid(me) or not call("ENTITY::DOES_ENTITY_EXIST", "h->b", me) then
        if visiting then
            notice = nil
        else
            forget()
        end
        return LIGHT_MS
    end
    local model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", me)
    remember(model)
    local near = at_parlor(me)
    if near ~= here then
        say(if near then "at a tattoo parlor" else "left the tattoo parlor")
    end
    here = near
    if last_model and model ~= last_model then
        changed_character(model, visiting)
    end
    last_model = model
    if near then
        if not visiting then
            -- What was read earlier may be out of date by now: read it again, before anything is tried on.
            first, pending = {}, {}
            for known in base do
                stale[known] = true
            end
        end
        visit_at = now
    end
    local settled = base[model] and not stale[model] and not next(pending)
    if not near and settled and now < scan_at then
        return LIGHT_MS
    end
    scan_at = now + AWAY_MS
    if not near then
        for known in pending do -- the other character is only followed at a parlor
            if known ~= model then
                pending[known] = nil
            end
        end
    end
    local previewing = check_person(me, model, now, false)
    -- Always look at the figures too: the other character has to be read before taking the seat.
    previewing = check_figures(me, model, now, near) or previewing
    if not previewing then
        if notice and not notice.till then
            notice = nil
        end
    end
    if near or previewing or next(pending) then
        scan_at = -1e9
        return PARLOR_MS
    end
    return LIGHT_MS
end

vise.on_tick(function()
    local rest = LIGHT_MS
    if not broken and vise.native.available() then
        local ok, why = pcall(check)
        if not ok then
            broken, notice = true, nil
            say("stopped until the next start: " .. tostring(why))
        else
            rest = why
        end
    end
    vise.wait(rest)
end)

-- The shop lists, once, after the first character could be read; then what each tattoo is, for the log.
local listed = {}
vise.on_tick(function()
    if not broken and next(base) and vise.native.available() then
        if not shops_read then
            shops_read = true
            local ok, why = pcall(read_shops)
            if not ok then
                say("shop lists not read: " .. tostring(why))
            elseif not why then
                say("shop lists not there")
            end
        end
        for model, mine in base do
            if not listed[model] then
                listed[model] = true
                for _, t in missing(mine, {}) do
                    say("yours: " .. full(t))
                    vise.wait(0)
                end
                break
            end
        end
    end
    vise.wait(1000)
end)

-- Pictures -------------------------------------------------------------------------------------------------------

-- The game has no finished picture of a tattoo, so they are files: scripts/tattoo_icons, square PNGs, named after the
-- tattoo as the game writes it (open_heart.png for Open Heart) or by its number (E77A393F.png). A file is read only when
-- its tattoo is about to be shown, and given back a while after. Without one there is just the text.
local FOLDERS = if BLACK_AND_WHITE then { "tattoo_icons_bw/", "tattoo_icons/" } else { "tattoo_icons/" }

-- Standard designs come as outline, shaded and colored. All three get the picture of the finished one: the colored, or
-- the shaded where there is none. Two designs can share a name (Rose, Snake ...); then it is the one of the same spot.
local function finished(item)
    local name = NAMES[item]
    local design, version = nil, nil
    if name then
        design, version = string.match(name, "^(.*) %((%a+)%)$")
    end
    if version ~= "Outline" and version ~= "Shaded" then
        return item
    end
    for _, better in { "Colored", "Shaded" } do
        if better == version then
            break
        end
        local same = {}
        for other, its in NAMES do
            if its == design .. " (" .. better .. ")" then
                table.insert(same, other)
            end
        end
        if #same == 1 then
            return same[1]
        elseif #same > 1 then
            local spot, hit = look_up(item), nil
            for _, other in same do
                if spot and spot ~= 0 and look_up(other) == spot then
                    if hit then
                        return item -- can't be told apart
                    end
                    hit = other
                end
            end
            return hit or item
        end
    end
    return item
end

local pictures = {} -- [item] = { key, tex, used, again }
local function picture_of(item, now)
    local p = pictures[item]
    if not p or (not p.key and now >= p.again) then
        local number, name, tries = string.format("%08X", item), name_of(item), {}
        local best = finished(item)
        for _, one in if best ~= item then { best, item } else { item } do
            local its = name_of(one)
            if its then
                local file = string.gsub(string.gsub(string.lower(its), "['.]", ""), "%W+", "_")
                table.insert(tries, (string.gsub(string.gsub(file, "^_", ""), "_$", "")))
            end
            table.insert(tries, string.format("%08X", one))
        end
        local told = p ~= nil
        p = { used = now, again = now + 60000 }
        pictures[item] = p
        for _, folder in FOLDERS do
            for _, file in tries do
                local dictionary = "tattoo_overwrite_" .. number
                local ok, key = pcall(vise.gameui.picture_load, folder .. file .. ".png", dictionary)
                if ok and type(key) == "string" then
                    p.key, p.tex = key, vise.joaat(dictionary)
                    break
                end
            end
            if p.key then
                break
            end
        end
        if not told then
            say(string.format("picture of %s: %s", name or number, if p.key then "there" else "no file tattoo_icons/" .. table.concat(tries, ".png or ") .. ".png"))
        end
    end
    p.used = now
    return if p.key then p else nil
end
-- Gives back the pictures not shown for a while.
local function release_pictures(now)
    for item, p in pictures do
        if p.key and now - p.used > 15000 then
            pcall(vise.gameui.picture_release, p.key)
            pictures[item] = nil
        end
    end
end

-- Drawing --------------------------------------------------------------------------------------------------------

-- In the game itself, with its own letters (the ones of its button hints), which VISE reads from the installed game.
local font = nil -- { glyphs = { [code] = {x, y, w, h, xoff, advance} }, cap, cap_top, width, height, key, hash, white }
local font_told = false
vise.on_tick(function()
    if not font and vise.native.available() then
        local ok, atlas, why = pcall(vise.gameui.game_atlas)
        if ok and type(atlas) == "table" then
            local best = nil
            for _, f in atlas.fonts do
                if f.face == "heavy" and (not best or f.size > best.size) then
                    best = f
                end
            end
            if best then
                local glyphs = {}
                for i = 1, #best.glyphs - 6, 7 do
                    glyphs[best.glyphs[i]] = table.move(best.glyphs, i + 1, i + 6, 1, {})
                end
                font = { glyphs = glyphs, cap = best.cap, cap_top = best.cap_top, width = atlas.width, height = atlas.height,
                    key = atlas.key, hash = atlas.hash, white = atlas.shapes and atlas.shapes.white }
                say("text in the game's own font")
            end
        elseif why ~= "building" and not font_told then
            font_told = true
            say("the game's own font isn't there yet (" .. tostring(if ok then why else atlas) .. "): VISE's font for now")
        end
    end
    vise.wait(if font then 60000 else 1000)
end)

local screen_w, screen_h = 1920, 1080
local function read_screen()
    local bw, bh = buffer.create(8), buffer.create(8)
    if pcall(call, "GRAPHICS::GET_ACTUAL_SCREEN_RESOLUTION", "buf,buf->", bw, bh) then
        local w, h = buffer.readi32(bw, 0), buffer.readi32(bh, 0)
        if w >= 320 and h >= 200 and w <= 16384 and h <= 16384 then
            screen_w, screen_h = w, h
        end
    end
end

-- A piece of VISE's font picture at x, y (its top left corner), in pixels
local LETTERS = "u64,u32,f32,f32,f32,f32,f32,i32,i32,i32,i32,f32,f32,f32,f32->"
local function piece(x, y, w, h, u0, v0, u1, v1, c)
    call("GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV", LETTERS, font.key, font.hash, (x + w / 2) / screen_w, (y + h / 2) / screen_h, w / screen_w,
        h / screen_h, 0, c[1], c[2], c[3], 255, u0, v0, u1, v1)
end
local function box(x, y, w, h, c)
    local s = font.white
    if s then
        piece(x, y, w, h, (s[1] + 2) / font.width, (s[2] + 2) / font.height, (s[1] + s[3] - 2) / font.width, (s[2] + s[4] - 2) / font.height, c)
    end
end

local function text_of(pieces)
    return each(pieces, function(p)
        return p[1]
    end, "")
end
local BLACK = { 0, 0, 0 }
local function dim(c, percent)
    local k = 1 - math.clamp(percent, 0, 100) / 100
    return { math.round(c[1] * k), math.round(c[2] * k), math.round(c[3] * k) }
end
local CARD, SHADE = dim({ 195, 180, 156 }, DARKER), dim({ 255, 255, 255 }, DARKER)
local SHADOW = {
    { 340 // 5, { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } },
    { 340 // 3, { { -1, -1 }, { 1, 1 } } },
    { 340 // 2, { { 1, 1 } } },
}
local AROUND = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 }, { 0, -1.3 }, { 0, 1.3 }, { -1.3, 0 }, { 1.3, 0 } }

-- One line that ends at right, with the top of its capitals at y; around: where it is drawn in black behind itself
local function draw_line(pieces, right, y, letter, most, around)
    local f, wide, more = font, -font.cap * SPACING, font.cap * SPACING
    for _, p in pieces do
        for i = 1, #p[1] do
            local g = f.glyphs[string.byte(p[1], i)]
            wide += if g then g[6] + more else 0
        end
    end
    local k = math.min(letter / f.cap, most / math.max(wide, 1))
    local edge = math.max(1, letter / 11)
    for n = 1, #around + 1 do
        local d = around[n] or { 0, 0 }
        local x = right - wide * k + d[1] * edge
        for _, p in pieces do
            local c = if around[n] then BLACK else { p[2][1] * 255 // 1, p[2][2] * 255 // 1, p[2][3] * 255 // 1 }
            for i = 1, #p[1] do
                local code = string.byte(p[1], i)
                local g = f.glyphs[code]
                if g then
                    if g[3] > 0 and code ~= 32 then
                        piece(x + g[5] * k, y + d[2] * edge - f.cap_top * k, g[3] * k, g[4] * k, g[1] / f.width, g[2] / f.height,
                            (g[1] + g[3]) / f.width, (g[2] + g[4]) / f.height, c)
                    end
                    x += (g[6] + more) * k
                end
            end
        end
    end
end

local function draw_notice(n, now)
    local w, h, count = screen_w, screen_h, #n.lines
    local letters = 0
    for _, pieces in n.lines do
        letters += #(string.gsub(text_of(pieces), " ", ""))
    end
    -- The game shows 400 such pieces a frame for all mods together, so long texts get a simpler edge.
    local around = if letters <= 340 // 9 then AROUND else {}
    for _, step in SHADOW do
        if #around == 0 and letters <= step[1] then
            around = step[2]
        end
    end
    for i, pieces in n.lines do
        draw_line(pieces, w * RIGHT, h * (TOP - ROW * (count - i)), h * LETTER, w * 0.6, around)
    end
end

-- Both shadows: one picture in the size of a tile and the space around it, made once and laid over every tile
local shade, shade_again = nil, -1e9
local function below(z) -- how much of a blurred edge has been passed at z
    local half = 0.5 * math.sqrt(1 - math.exp(-2 * z * z / math.pi))
    return if z < 0 then 0.5 - half else 0.5 + half
end
local function shade_of(size, around, now)
    if (not shade or shade.size ~= size) and now >= shade_again and (DROP_SHADOW > 0 or INNER_SHADOW > 0) then
        shade_again = now + 60000
        local n, unit, name = size + 2 * around, size / 148, "tattoo_overwrite_shadow"
        -- a square blurred by blur pixels and moved by move pixels, along one side
        local function side(blur, move)
            local list = table.create(n)
            for i = 1, n do
                local at = i - 0.5 - around - move * unit
                list[i] = below(at / (blur * unit)) - below((at - size) / (blur * unit))
            end
            return list
        end
        local near, far_x, far_y, thin, wide = side(1, 0), side(4, 1), side(4, 2), side(0.9, 0), side(4, 0)
        local pixels = buffer.create(n * n * 4)
        for row = 1, n do
            local inside = row > around and row <= around + size
            for column = 1, n do
                local light
                if inside and column > around and column <= around + size then
                    light = (1 - math.min(1, 0.6 * INNER_SHADOW * (1 - thin[row] * thin[column])))
                        * (1 - math.min(1, 0.2 * INNER_SHADOW * (1 - wide[row] * wide[column])))
                else
                    light = (1 - math.min(1, 0.75 * DROP_SHADOW * near[row] * near[column]))
                        * (1 - math.min(1, 0.45 * DROP_SHADOW * far_y[row] * far_x[column]))
                end
                buffer.writeu8(pixels, ((row - 1) * n + column - 1) * 4 + 3, math.round((1 - light) * 255))
            end
        end
        local ok, key, why = pcall(vise.gameui.picture_rgba, name, n, n, pixels)
        if ok and type(key) == "string" then
            shade = { key = key, tex = vise.joaat(name), size = size, all = n }
        else
            say("no shadow: " .. tostring(if ok then why else key))
        end
    end
    return shade
end

-- The pictures over it, from left to right as the lines from top to bottom
local function draw_pictures(n, now)
    local w, h, count = screen_w, screen_h, #n.lines
    -- whole pixels, so that the shadows meet the edge
    local size, gap = math.round(h * ICON), math.round(h * ICON_GAP)
    local right, y = math.round(w * RIGHT), math.round(h * (TOP - ROW * (count - 1) - ICON_UP)) - size
    local shown = {}
    for _, item in n.items or {} do
        local way = picture_of(item, now)
        if way then
            table.insert(shown, way)
        end
    end
    local over = if #shown > 0 then shade_of(size, gap, now) else nil
    for i, way in shown do
        local x = right - size * (#shown - i + 1) - gap * (#shown - i)
        box(x + 2, y + 2, size - 4, size - 4, CARD) -- behind pictures with see-through parts
        local cx, cy = (x + size / 2) / w, (y + size / 2) / h
        call("GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV", LETTERS, way.key, way.tex, cx, cy, size / w, size / h, 0, SHADE[1], SHADE[2], SHADE[3], 255, 0, 0, 1, 1)
        if over then
            call("GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV", LETTERS, over.key, over.tex, cx, cy, over.all / w, over.all / h, 0, 255, 255, 255, 255, 0, 0, 1, 1)
        end
    end
end

local last_frame, faults, picture_faults, screen_at = -1, 0, 0, -1e9
vise.on_tick(function()
    local n = notice
    if not n or not font or faults >= 5 or not vise.native.available() then
        if not n and next(pictures) then
            release_pictures(vise.perf.now_ms())
        end
        vise.wait(if faults >= 5 then 60000 else 30)
        return
    end
    local now = vise.perf.now_ms()
    local ok, why = pcall(function()
        local frame = call("MISC::GET_FRAME_COUNT", "->i32")
        if frame == last_frame then
            return
        end
        last_frame = frame
        if covered() then
            notice = nil
            return
        end
        if now - screen_at > 5000 then
            screen_at = now
            read_screen()
        end
        draw_notice(n, now)
        if picture_faults < 5 then
            local fine, fault = pcall(draw_pictures, n, now)
            if not fine then
                picture_faults += 1
                say("pictures failed: " .. tostring(fault))
            end
        end
    end)
    if not ok then
        faults += 1
        say("drawing failed: " .. tostring(why))
    end
end)

-- Without the game's font: VISE's overlay, in its own font, with a dark edge
vise.ui.on_hud(function()
    local n = notice
    -- With the game's font there, a stop in drawing means the pause menu or a loading screen: nothing belongs there.
    if not n or (font and faults < 5) or vise.perf.now_ms() - checked_at > 1500 then
        return
    end
    local w, h = vise.ui.viewport_size()
    for i, pieces in n.lines do
        local text, size = text_of(pieces), h * LETTER * 1.4
        local x, y = w * RIGHT, h * (TOP - ROW * (#n.lines - i)) - size * 0.25
        for _, d in AROUND do
            vise.ui.draw_text_px(x + d[1] * 2, y + d[2] * 2, text, size, 0, 0, 0, 1, 2, 2)
        end
        vise.ui.draw_text_px(x, y, text, size, 1, 1, 1, 1, 2, 2)
    end
end)

say("0.9.1 loaded")
