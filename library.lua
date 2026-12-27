-- Probably my newest code up to date thats available publicly. 
-- Made around march - april 2025

-- Variables 
    -- Services
    local InputService, HttpService, GuiService, RunService, Stats, CoreGui, TweenService, SoundService, Workspace, Players = game:GetService("UserInputService"), game:GetService("HttpService"), game:GetService("GuiService"), game:GetService("RunService"), game:GetService("Stats"), game:GetService("CoreGui"), game:GetService("TweenService"), game:GetService("SoundService"), game:GetService("Workspace"), game:GetService("Players")
    local Camera, lp, gui_offset = Workspace.CurrentCamera, Players.LocalPlayer, GuiService:GetGuiInset().Y
    local mouse = lp:GetMouse()

    -- Data types
    local vec2, vec3, dim2, dim, rect, dim_offset = Vector2.new, Vector3.new, UDim2.new, UDim.new, Rect.new, UDim2.fromOffset

    -- Extra data types
    local color, rgb, hex, hsv, rgbseq, rgbkey, numseq, numkey = Color3.new, Color3.fromRGB, Color3.fromHex, Color3.fromHSV, ColorSequence.new, ColorSequenceKeypoint.new, NumberSequence.new, NumberSequenceKeypoint.new
-- 

-- Library init
    getgenv().Library = {
        Directory = "Bbot v3",
        Folders = {
            "/fonts",
            "/configs",
        },
        Flags = {},
        ConfigFlags = {},
        Connections = {},   
        Notifications = {Notifs = {}},
        OpenElement = {}; -- type: table or userdata
        EasingStyle = Enum.EasingStyle.Quint;
        TweeningSpeed = 0.25
    }
    
    local themes = {
        preset = {
            inline = rgb(22, 22, 22);
            gradient = rgb(16, 16, 16);
            outline = rgb(9, 9, 9);
            accent = rgb(126, 140, 255);
            background = rgb(21, 21, 21);
            text_color = rgb(239, 239, 239);
            text_outline = rgb(0, 0, 0);
            tab_background = rgb(18, 18, 18);
        },
        utility = {},
        gradients = {
            Selected = {};
            Deselected = {};
        },
    }

    for theme,color in themes.preset do 
        themes.utility[theme] = {
            BackgroundColor3 = {}; 	
            TextColor3 = {};
            ImageColor3 = {};
            ScrollBarImageColor3 = {};
            Color = {};
        }
    end 

    local Keys = {
        [Enum.KeyCode.LeftShift] = "LS",
        [Enum.KeyCode.RightShift] = "RS",
        [Enum.KeyCode.LeftControl] = "LC",
        [Enum.KeyCode.RightControl] = "RC",
        [Enum.KeyCode.Insert] = "INS",
        [Enum.KeyCode.Backspace] = "BS",
        [Enum.KeyCode.Return] = "Ent",
        [Enum.KeyCode.LeftAlt] = "LA",
        [Enum.KeyCode.RightAlt] = "RA",
        [Enum.KeyCode.CapsLock] = "CAPS",
        [Enum.KeyCode.One] = "1",
        [Enum.KeyCode.Two] = "2",
        [Enum.KeyCode.Three] = "3",
        [Enum.KeyCode.Four] = "4",
        [Enum.KeyCode.Five] = "5",
        [Enum.KeyCode.Six] = "6",
        [Enum.KeyCode.Seven] = "7",
        [Enum.KeyCode.Eight] = "8",
        [Enum.KeyCode.Nine] = "9",
        [Enum.KeyCode.Zero] = "0",
        [Enum.KeyCode.KeypadOne] = "Num1",
        [Enum.KeyCode.KeypadTwo] = "Num2",
        [Enum.KeyCode.KeypadThree] = "Num3",
        [Enum.KeyCode.KeypadFour] = "Num4",
        [Enum.KeyCode.KeypadFive] = "Num5",
        [Enum.KeyCode.KeypadSix] = "Num6",
        [Enum.KeyCode.KeypadSeven] = "Num7",
        [Enum.KeyCode.KeypadEight] = "Num8",
        [Enum.KeyCode.KeypadNine] = "Num9",
        [Enum.KeyCode.KeypadZero] = "Num0",
        [Enum.KeyCode.Minus] = "-",
        [Enum.KeyCode.Equals] = "=",
        [Enum.KeyCode.Tilde] = "~",
        [Enum.KeyCode.LeftBracket] = "[",
        [Enum.KeyCode.RightBracket] = "]",
        [Enum.KeyCode.RightParenthesis] = ")",
        [Enum.KeyCode.LeftParenthesis] = "(",
        [Enum.KeyCode.Semicolon] = ",",
        [Enum.KeyCode.Quote] = "'",
        [Enum.KeyCode.BackSlash] = "\\",
        [Enum.KeyCode.Comma] = ",",
        [Enum.KeyCode.Period] = ".",
        [Enum.KeyCode.Slash] = "/",
        [Enum.KeyCode.Asterisk] = "*",
        [Enum.KeyCode.Plus] = "+",
        [Enum.KeyCode.Period] = ".",
        [Enum.KeyCode.Backquote] = "`",
        [Enum.UserInputType.MouseButton1] = "MB1",
        [Enum.UserInputType.MouseButton2] = "MB2",
        [Enum.UserInputType.MouseButton3] = "MB3",
        [Enum.KeyCode.Escape] = "ESC",
        [Enum.KeyCode.Space] = "SPC",
    }
        
    Library.__index = Library

    for _,path in Library.Folders do 
        makefolder(Library.Directory .. path)
    end

    local Flags = Library.Flags 
    local ConfigFlags = Library.ConfigFlags
    local Notifications = Library.Notifications 

    local Fonts = {}; do
        -- La fuente es pixel (64 unidades = 1 pixel) pero el espacio mide 2.5 pixeles,
        -- lo que desplaza medio pixel cada segunda palabra. Se redondean los anchos.
        local function SnapAdvances(data)
            local function u16(i) local a, b = string.byte(data, i, i + 1) return a * 256 + b end
            local function u32(i) return u16(i) * 65536 + u16(i + 2) end
            local tables = {}
            for n = 0, u16(5) - 1 do
                local r = 13 + n * 16
                tables[string.sub(data, r, r + 3)] = u32(r + 8) + 1
            end
            local hmtx, count = tables.hmtx, u16(tables.hhea + 34)
            local parts, from = {}, 1
            for n = 0, count - 1 do
                local i = hmtx + n * 4
                local width = u16(i)
                if width % 64 ~= 0 then
                    local new = math.ceil(width / 64) * 64
                    parts[#parts + 1] = string.sub(data, from, i - 1)
                    parts[#parts + 1] = string.char(math.floor(new / 256), new % 256)
                    from = i + 2
                end
            end
            parts[#parts + 1] = string.sub(data, from)
            return table.concat(parts)
        end

        function RegisterFont(Name, Weight, Style, Asset)
            if not isfile(Asset.Id) then
                writefile(Asset.Id, Asset.Font)
            end

            if isfile(Name .. ".font") then
                delfile(Name .. ".font")
            end

            local Data = {
                name = Name,
                faces = {
                    {
                        name = "Normal",
                        weight = Weight,
                        style = Style,
                        assetId = getcustomasset(Asset.Id),
                    },
                },
            }

            writefile(Name .. ".font", HttpService:JSONEncode(Data))

            return getcustomasset(Name .. ".font");
        end
        
        local Verdana = RegisterFont("pcTahomaSnap", 400, "Normal", {
            Id = "pcTahomaSnap.ttf",
            Font = SnapAdvances(game:HttpGet("https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/fs-tahoma-8px.ttf")),
        })

        Library.Font = Font.new(Verdana, Enum.FontWeight.Regular, Enum.FontStyle.Normal);

        -- Misma Tahoma que usa el ESP: título de la ventana y de las secciones
        local TahomaBold = RegisterFont("pcTahomaTitle", 400, "Normal", {
            Id = "pcTahomaTitle.ttf",
            Font = game:HttpGet("https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/tahoma_bold.ttf"),
        })
        Library.TitleFace = Font.new(TahomaBold, Enum.FontWeight.Regular, Enum.FontStyle.Normal);
    end
--

-- Library functions 
    -- Misc functions
        function Library:GetTransparency(obj)
            if obj:IsA("Frame") then
                return {"BackgroundTransparency"}
            elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then
                return { "TextTransparency", "BackgroundTransparency" }
            elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                return { "BackgroundTransparency", "ImageTransparency" }
            elseif obj:IsA("ScrollingFrame") then
                return { "BackgroundTransparency", "ScrollBarImageTransparency" }
            elseif obj:IsA("TextBox") then
                return { "TextTransparency", "BackgroundTransparency" }
            elseif obj:IsA("UIStroke") then 
                return { "Transparency" }
            end
            
            return nil
        end

        function Library:Tween(Object, Properties, Info)
            local tween = TweenService:Create(Object, Info or TweenInfo.new(Library.TweeningSpeed, Library.EasingStyle, Enum.EasingDirection.InOut, 0, false, 0), Properties)
            tween:Play()
            
            return tween
        end

        function Library:Fade(obj, prop, vis, speed)
            if not (obj and prop) then
                return
            end

            local OldTransparency = obj[prop]
            obj[prop] = vis and 1 or OldTransparency

            local Tween = Library:Tween(obj, { [prop] = vis and OldTransparency or 1 }, TweenInfo.new(speed or Library.TweeningSpeed, Library.EasingStyle, Enum.EasingDirection.InOut, 0, false, 0))

            Library:Connection(Tween.Completed, function()
                if not vis then
                    task.wait()
                    obj[prop] = OldTransparency
                end
            end)

            return Tween
        end

        function Library:Resizify(Parent)
            local Resizing = Library:Create("TextButton", {
                Position = dim2(1, -10, 1, -10);
                BorderColor3 = rgb(0, 0, 0);
                Size = dim2(0, 10, 0, 10);
                BorderSizePixel = 0;
                BackgroundColor3 = rgb(255, 255, 255);
                Parent = Parent;
                BackgroundTransparency = 1; 
                Text = ""
            })
        
            local IsResizing = false 
            local Size 
            local InputLost 
            local ParentSize = Parent.Size  
            
            Resizing.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    IsResizing = true
                    InputLost = input.Position
                    Size = Parent.Size
                end
            end)
        
            Resizing.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    IsResizing = false
                end
            end)
        
            Library:Connection(InputService.InputChanged, function(input, game_event) 
                if IsResizing and input.UserInputType == Enum.UserInputType.MouseMovement then            
                    Parent.Size = dim2(
                        Size.X.Scale,
                        math.clamp(Size.X.Offset + (input.Position.X - InputLost.X), ParentSize.X.Offset, Camera.ViewportSize.X), 
                        Size.Y.Scale, 
                        math.clamp(Size.Y.Offset + (input.Position.Y - InputLost.Y), ParentSize.Y.Offset, Camera.ViewportSize.Y)
                    )
                end
            end)
        end
        
        function Library:Hovering(Object)
            if type(Object) == "table" then 
                local Pass = false;

                for _,obj in Object do 
                    if Library:Hovering(obj) then 
                        Pass = true
                        return Pass
                    end 
                end 
            else 
                local y_cond = Object.AbsolutePosition.Y <= mouse.Y and mouse.Y <= Object.AbsolutePosition.Y + Object.AbsoluteSize.Y
                local x_cond = Object.AbsolutePosition.X <= mouse.X and mouse.X <= Object.AbsolutePosition.X + Object.AbsoluteSize.X
    
                return (y_cond and x_cond)
            end 
        end  

        function Library:Draggify(Parent)
            local Dragging = false 
            local IntialSize = Parent.Position
            local InitialPosition 

            Parent.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Dragging = true
                    InitialPosition = Input.Position
                    InitialSize = Parent.Position
                end
            end)

            Parent.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Dragging = false
                end
            end)

            Library:Connection(InputService.InputChanged, function(Input, game_event) 
                if Dragging and Input.UserInputType == Enum.UserInputType.MouseMovement then
                    local Horizontal = Camera.ViewportSize.X
                    local Vertical = Camera.ViewportSize.Y

                    local NewPosition = dim2(
                        0,
                        math.clamp(
                            InitialSize.X.Offset + (Input.Position.X - InitialPosition.X),
                            0,
                            Horizontal - Parent.Size.X.Offset
                        ),
                        0,
                        math.clamp(
                            InitialSize.Y.Offset + (Input.Position.Y - InitialPosition.Y),
                            0,
                            Vertical - Parent.Size.Y.Offset
                        )
                    )

                    Parent.Position = NewPosition
                end
            end)
        end 

        function Library:Convert(str)
            local Values = {}

            for Value in string.gmatch(str, "[^,]+") do
                table.insert(Values, tonumber(Value))
            end

            if #Values == 4 then              
                return unpack(Values)
            else
                return
            end
        end
        
        function Library:Lerp(start, finish, t)
            t = t or 1 / 8

            return start * (1 - t) + finish * t
        end

        function Library:ConvertEnum(enum)
            local EnumParts = {}
            
            for part in string.gmatch(enum, "[%w_]+") do
                insert(EnumParts, part)
            end
        
            local EnumTable = Enum

            for i = 2, #EnumParts do
                local EnumItem = EnumTable[EnumParts[i]]
        
                EnumTable = EnumItem
            end
            
            return EnumTable
        end

        function Library:ConvertHex(color, alpha)
            local r = math.floor(color.R * 255)
            local g = math.floor(color.G * 255)
            local b = math.floor(color.B * 255)
            local a = alpha and math.floor(alpha * 255) or 255
            return string.format("#%02X%02X%02X%02X", r, g, b, a)
        end

        function Library:ConvertFromHex(color)
            color = color:gsub("#", "")
            local r = tonumber(color:sub(1, 2), 16) / 255
            local g = tonumber(color:sub(3, 4), 16) / 255
            local b = tonumber(color:sub(5, 6), 16) / 255
            local a = tonumber(color:sub(7, 8), 16) and tonumber(color:sub(7, 8), 16) / 255 or 1
            return Color3.new(r, g, b), a
        end

        local ConfigHolder;
        function Library:UpdateConfigList() 
            if not ConfigHolder then 
                print("no exist :(")
                return 
            end
            
            local List = {}
            
            for _,file in listfiles(Library.Directory .. "/configs") do
                local Name = file:gsub(Library.Directory .. "/configs\\", ""):gsub(".cfg", ""):gsub(Library.Directory .. "\\configs\\", "")
                List[#List + 1] = Name
            end

            for _,v in List do 
                print(_,v)
            end 

            ConfigHolder.RefreshOptions(List)
        end

        function Library:Keypicker(properties) 
            local Cfg = {
                Name = properties.Name or "Color", 
                Flag = properties.Flag or properties.Name or "Colorpicker",
                Callback = properties.Callback or function() end,

                Color = properties.Color or color(1, 1, 1), -- Default to white color if not provided
                Alpha = properties.Alpha or properties.Transparency or 0,
                
                Mode = properties.Mode or "Keypicker"; -- Animation

                -- Other
                Open = false, 
                Items = {};
            }

            local DraggingSat = false 
            local DraggingHue = false 
            local DraggingAlpha = false 

            local h, s, v = Cfg.Color:ToHSV() 
            local a = Cfg.Alpha 

            Flags[Cfg.Flag] = {Color = Cfg.Color, Transparency = Cfg.Alpha}

            local Items = Cfg.Items; do 
                -- Component
                    Items.ColorpickerObject = Library:Create( "TextButton" , {
                        Name = "\0";
                        Text = "";
                        AutoButtonColor = false;
                        Parent = self.Items.Components;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 24, 0, 11);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.ColorpickerObject, "inline", "BackgroundColor3")
                    
                    Items.InlineColorPicker = Library:Create( "Frame" , {
                        Parent = Items.ColorpickerObject;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIGradient" , {
                        Color = rgbseq{rgbkey(0, rgb(162, 162, 162)), rgbkey(1, rgb(162, 162, 162))};
                        Parent = Items.InlineColorPicker
                    });
                    
                    Items.Inner = Library:Create( "Frame" , {
                        Parent = Items.InlineColorPicker;
                        Name = "\0";
                        Position = dim2(0, 2, 0, 2);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -4, 1, -4);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                --
                
                -- Colorpicker
                    Items.Colorpicker = Library:Create( "TextButton" , {
                        Parent = Library.Other;
                        Text = "";
                        AutoButtonColor = false;
                        Name = "\0";
                        Visible = false;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 214, 0, 210);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.Colorpicker, "inline", "BackgroundColor3")

                    Items.Fade = Library:Create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = Items.Colorpicker;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Position = dim2(0, 1, 0, 23);
                        Size = dim2(1, -2, 1, -24);
                        ZIndex = 100;
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.gradient
                    });	Library:Themify(Items.Fade, "gradient", "BackgroundColor3")
                    
                    Items.UIStroke = Library:Create( "UIStroke" , {
                        Color = themes.preset.outline;
                        LineJoinMode = Enum.LineJoinMode.Miter;
                        Parent = Items.Colorpicker;
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
                    }); Library:Themify(Items.UIStroke, "outline", "Color")
                    
                    Items.ColorTab = Library:Create( "Frame" , {
                        Parent = Items.Colorpicker;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 23);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -24);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.gradient
                    });	Library:Themify(Items.ColorTab, "gradient", "BackgroundColor3")
                    
                    Library:Create( "UIPadding" , {
                        PaddingTop = dim(0, 2);
                        PaddingBottom = dim(0, 2);
                        Parent = Items.ColorTab;
                        PaddingRight = dim(0, 2);
                        PaddingLeft = dim(0, 2)
                    });
                    
                    Items.SatValHolder = Library:Create( "Frame" , {
                        Name = "\0";
                        Parent = Items.ColorTab;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -36, 1, -41);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.SatValHolder, "outline", "BackgroundColor3")
                    
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.SatValHolder;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                    
                    Items.Color = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(0, 221, 255)
                    });
                    
                    Items.Val = Library:Create( "Frame" , {
                        Name = "\0";
                        Parent = Items.Color;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 1, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIGradient" , {
                        Parent = Items.Val;
                        Transparency = numseq{numkey(0, 0), numkey(1, 1)}
                    });
                    
                    Items.SatValPicker = Library:Create( "Frame" , {
                        Name = "\0";
                        AnchorPoint = vec2(0.5, 0);
                        Parent = Items.Color;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 3, 0, 3);
                        BorderSizePixel = 0;
                        ZIndex = 3;
                        BackgroundColor3 = rgb(0, 0, 0)
                    });
                    
                    Items.inline = Library:Create( "Frame" , {
                        Parent = Items.SatValPicker;
                        Name = "\0";
                        ZIndex = 3;
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Items.Sat = Library:Create( "TextButton" , {
                        Parent = Items.Color;
                        Name = "\0";
                        Text = "";
                        AutoButtonColor = false;
                        Size = dim2(1, 0, 1, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        ZIndex = 2;
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIGradient" , {
                        Rotation = 270;
                        Transparency = numseq{numkey(0, 0), numkey(1, 1)};
                        Parent = Items.Sat;
                        Color = rgbseq{rgbkey(0, rgb(0, 0, 0)), rgbkey(1, rgb(0, 0, 0))}
                    });
                    
                    Items.AlphaInputFrame = Library:Create( "Frame" , {
                        AnchorPoint = vec2(0, 1);
                        Parent = Items.ColorTab;
                        Name = "\0";
                        Position = dim2(0, 0, 1, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -36, 0, 18);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.AlphaInputFrame, "outline", "BackgroundColor3")
                    
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.AlphaInputFrame;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                    
                    Items.Input = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Input;
                        Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                    }); Library:SaveGradient(gradient, "Selected");
                    
                    Items.InputAlpha = Library:Create( "TextBox" , {
                        CursorPosition = -1;
                        Parent = Items.Input;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "255, 255, 255, 0";
                        Name = "\0";
                        ClearTextOnFocus = false;
                        Size = dim2(1, -2, 1, -2);
                        Position = dim2(0, 1, 0, 1);
                        BorderSizePixel = 0;
                        TextXAlignment = Enum.TextXAlignment.Left;
                        BackgroundTransparency = 1;
                        PlaceholderColor3 = themes.preset.text_color;
                        AutomaticSize = Enum.AutomaticSize.X;
                        FontFace = Library.Font;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIStroke" , {
                        Parent = Items.InputAlpha;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });
                    
                    Library:Create( "UIPadding" , {
                        PaddingLeft = dim(0, 3);
                        Parent = Items.InputAlpha
                    });
                    
                    Items.RGBTextBox = Library:Create( "Frame" , {
                        AnchorPoint = vec2(0, 1);
                        Parent = Items.ColorTab;
                        Name = "\0";
                        Position = dim2(0, 0, 1, -20);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -36, 0, 18);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.RGBTextBox, "outline", "BackgroundColor3")
                    
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.RGBTextBox;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                    
                    Items.Input = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Input;
                        Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                    }); Library:SaveGradient(gradient, "Selected");
                    
                    Items.RGBInput = Library:Create( "TextBox" , {
                        CursorPosition = -1;
                        Parent = Items.Input;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "255, 255, 255, 0";
                        Name = "\0";
                        ClearTextOnFocus = false;
                        Size = dim2(1, -2, 1, -2);
                        Position = dim2(0, 1, 0, 1);
                        BorderSizePixel = 0;
                        TextXAlignment = Enum.TextXAlignment.Left;
                        BackgroundTransparency = 1;
                        PlaceholderColor3 = themes.preset.text_color;
                        AutomaticSize = Enum.AutomaticSize.X;
                        FontFace = Library.Font;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIStroke" , {
                        Parent = Items.RGBInput;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });
                    
                    Library:Create( "UIPadding" , {
                        PaddingLeft = dim(0, 3);
                        Parent = Items.RGBInput
                    });
                    
                    Items.AlphaSlider = Library:Create( "TextButton" , {
                        AnchorPoint = vec2(1, 1);
                        Parent = Items.ColorTab;
                        Name = "\0";
                        AutoButtonColor = false;
                        Text = "";
                        Position = dim2(1, 0, 1, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 16, 1, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.AlphaSlider, "outline", "BackgroundColor3")
                    
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.AlphaSlider;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                    
                    Items.Background = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Background;
                        Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(9, 9, 9))}
                    });
                    
                    Items.AlphaPicker = Library:Create( "Frame" , {
                        Parent = Items.Background;
                        Name = "\0";
                        BorderMode = Enum.BorderMode.Inset;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 2, 0, 3);
                        Position = dim2(0, -1, 0, -1);
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Items.HueSlider = Library:Create( "TextButton" , {
                        AnchorPoint = vec2(1, 1);
                        Parent = Items.ColorTab;
                        Text = "";
                        AutoButtonColor = false;
                        Name = "\0";
                        Position = dim2(1, -18, 1, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 16, 1, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.HueSlider, "outline", "BackgroundColor3")
                    
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.HueSlider;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                    
                    Items.hue_drag = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.hue_drag;
                        Color = rgbseq{rgbkey(0, rgb(255, 0, 0)), rgbkey(0.17, rgb(255, 255, 0)), rgbkey(0.33, rgb(0, 255, 0)), rgbkey(0.5, rgb(0, 255, 255)), rgbkey(0.67, rgb(0, 0, 255)), rgbkey(0.83, rgb(255, 0, 255)), rgbkey(1, rgb(255, 0, 0))}
                    });
                    
                    Items.HuePicker = Library:Create( "Frame" , {
                        Parent = Items.hue_drag;
                        Name = "\0";
                        BorderMode = Enum.BorderMode.Inset;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 2, 0, 3);
                        Position = dim2(0, -1, 0, -1);
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    if Cfg.Mode == "Animation" then 
                        Items.AnimationTab = Library:Create( "Frame" , {
                            Visible = false;
                            Parent = Items.Colorpicker;
                            Name = "\0";
                            Position = dim2(0, 1, 0, 23);
                            BorderColor3 = rgb(0, 0, 0);
                            Size = dim2(1, -2, 1, -24);
                            BorderSizePixel = 0;
                            BackgroundColor3 = themes.preset.gradient
                        });	Library:Themify(Items.AnimationTab, "gradient", "BackgroundColor3")
                        
                        Library:Create( "UIPadding" , {
                            PaddingTop = dim(0, 2);
                            PaddingBottom = dim(0, 2);
                            Parent = Items.AnimationTab;
                            PaddingRight = dim(0, 2);
                            PaddingLeft = dim(0, 2)
                        });
                        
                        Items.Elements = Library:Create( "Frame" , {
                            BorderColor3 = rgb(0, 0, 0);
                            Parent = Items.AnimationTab;
                            Name = "\0";
                            BackgroundTransparency = 1;
                            Position = dim2(0, 6, 0, 0);
                            Size = dim2(1, -13, 0, 0);
                            BorderSizePixel = 0;
                            AutomaticSize = Enum.AutomaticSize.Y;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });
                        
                        Library:Create( "UIListLayout" , {
                            Parent = Items.Elements;
                            Padding = dim(0, 4);
                            SortOrder = Enum.SortOrder.LayoutOrder
                        });
                        
                        Library:Create( "UIPadding" , {
                            PaddingBottom = dim(0, 10);
                            Parent = Items.Elements
                        });

                        task.spawn(function()
                            while true do 
                                task.wait() 
                                local Type = Flags[Cfg.Flag .. "_ANIMATION_TYPE"]
                                local FlashSpeed = (100 - Flags[Cfg.Flag .. "_ANIMATION_SPEED"]) / 25
                                if Type ~= "None" then 
                                    local Speed = math.abs(math.sin(tick() * (Flags[Cfg.Flag .. "_ANIMATION_SPEED"] / 25)))
                                    if Type == "Rainbow" then 
                                        Cfg.Set(hsv(Speed, s, v), a)
                                    elseif Type == "Fading" then 
                                        local Color = Flags[Cfg.Flag .. "_PRIMARY_COLOR"].Color:Lerp(Flags[Cfg.Flag .. "_SECONDARY_COLOR"].Color, Speed)
                                        Cfg.Set(Color, Library:Lerp(Flags[Cfg.Flag .. "_PRIMARY_COLOR"].Transparency, Flags[Cfg.Flag .. "_SECONDARY_COLOR"].Transparency, Speed))
                                    elseif Type == "Flashing" then 
                                        Cfg.Set(Flags[Cfg.Flag .. "_PRIMARY_COLOR"].Color, Flags[Cfg.Flag .. "_PRIMARY_COLOR"].Transparency)
                                        task.wait(FlashSpeed)
                                        Cfg.Set(Flags[Cfg.Flag .. "_SECONDARY_COLOR"].Color, Flags[Cfg.Flag .. "_SECONDARY_COLOR"].Transparency)
                                        task.wait(FlashSpeed)
                                    end 
                                end 
                            end 
                        end)
                    end
                -- 

                -- 
                    Items.TabButtons = Library:Create( "Frame" , {
                        Parent = Items.Colorpicker;
                        Name = "\0";
                        Position = dim2(0, 0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 23);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Items.Accent = Library:Create( "Frame" , {
                        Name = "\0";
                        Parent = Items.TabButtons;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.accent
                    });	Library:Themify(Items.Accent, "accent", "BackgroundColor3")
                    
                    Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Accent;
                        Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                    });
                    
                    Items.Outline = Library:Create( "Frame" , {
                        Parent = Items.TabButtons;
                        Name = "\0";
                        Position = dim2(0, 0, 0, 2);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")

                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.TabButtons;
                        Color = rgbseq{rgbkey(0, themes.preset.gradient), rgbkey(1, themes.preset.background)}
                    }); Library:SaveGradient(gradient, "Deselected");
                    
                    Items.Buttons = Library:Create( "Frame" , {
                        Parent = Items.TabButtons;
                        BackgroundTransparency = 1;
                        Name = "\0";
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 1, -1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIListLayout" , {
                        Parent = Items.Buttons;
                        FillDirection = Enum.FillDirection.Horizontal;
                        SortOrder = Enum.SortOrder.LayoutOrder;
                        Padding = dim(0, -1);
                    });
                    
                    Library:Create( "UIPadding" , {
                        Parent = Items.Buttons;
                        PaddingTop = dim(0, 3)
                    });
                    
                    Items.Outline = Library:Create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        AnchorPoint = vec2(0, 1);
                        Parent = Items.TabButtons;
                        Name = "\0";
                        Position = dim2(0, 0, 1, 0);
                        Size = dim2(1, 0, 0, 1);
                        ZIndex = 2;
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                --
                
                -- Buttons
                    local Tabs = {}
                    local OldTab;

                    if Cfg.Mode == "Animation" then 
                        Tabs = {"ColorTab", "AnimationTab"}
                    else 
                        Tabs = {"ColorTab"}
                    end 

                    for _,tab in Tabs do
                        local Temp = {}

                        Temp.Button = Library:Create( "TextButton" , {
                            Parent = Items.Buttons;
                            Name = "\0";
                            Size = dim2(0, 0, 1, 0);
                            BorderColor3 = rgb(0, 0, 0);
                            BorderSizePixel = 0;
                            Text = "";
                            AutomaticSize = Enum.AutomaticSize.X;
                            AutoButtonColor = false;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });
                        
                        Temp.Background = Library:Create( "TextLabel" , {
                            FontFace = Library.Font;
                            TextColor3 = themes.preset.text_color;
                            BorderColor3 = rgb(0, 0, 0);
                            Text = tab:gsub("Tab", "");
                            Parent = Temp.Button;
                            Name = "\0";
                            BackgroundTransparency = _==1 and 1;
                            Size = dim2(0, 0, 1, 0);
                            BorderSizePixel = 0;
                            AutomaticSize = Enum.AutomaticSize.XY;
                            TextSize = 12;
                            BackgroundColor3 = themes.preset.tab_background
                        });	Library:Themify(Temp.Background, "tab_background", "BackgroundColor3")
                        
                        Temp.TextPadding = Library:Create( "UIPadding" , {
                            Parent = Temp.Background;
                            PaddingRight = dim(0, 6);
                            PaddingLeft = dim(0, 5)
                        });
                        
                        Library:Create( "UIStroke" , {
                            Parent = Temp.Background;
                            LineJoinMode = Enum.LineJoinMode.Miter;
                        });
                        
                        Temp.Fill = Library:Create( "Frame" , {
                            BorderColor3 = rgb(0, 0, 0);
                            AnchorPoint = vec2(0, 1);
                            Parent = Temp.Button;
                            Name = "\0";
                            Position = dim2(0, 0, 1, 1);
                            Size = dim2(1, 0, 0, 1);
                            ZIndex = 3;
                            BackgroundTransparency = _==1 and 0;
                            BorderSizePixel = 0;
                            BackgroundColor3 = themes.preset.gradient
                        });	Library:Themify(Temp.Fill, "gradient", "BackgroundColor3")
                        
                        local gradient = Library:Create( "UIGradient" , {
                            Rotation = 90;
                            Parent = Temp.Button;
                            Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                        });  Library:SaveGradient(gradient, "Selected");
                        
                        Temp.UIStroke = Library:Create( "UIStroke" , {
                            Color = themes.preset.outline;
                            LineJoinMode = Enum.LineJoinMode.Miter;
                            Parent = Temp.Button;
                            ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                        });	Library:Themify(Temp.UIStroke, "outline", "Color");

                        if _ == 1 then 
                            OldTab = Temp
                        end 

                        Temp.Button.MouseButton1Click:Connect(function()
                            for _,close in Tabs do 
                                Items[close].Visible = false
                            end 
                            
                            if OldTab then 
                                Library:Tween(OldTab.Fill, {BackgroundTransparency = 1})
                                Library:Tween(OldTab.Background, {BackgroundTransparency = 0})
                            end 

                            Items[tab].Visible = true
                            Library:Tween(Temp.Fill, {BackgroundTransparency = 0})
                            Library:Tween(Temp.Background, {BackgroundTransparency = 1})

                            if Items.Dropdown then 
                                Items.Dropdown.SetVisible(false)
                                Items.Dropdown.Open = false

                                Items.Primary.SetVisible(false)
                                Items.Primary.Open = false

                                Items.Secondary.SetVisible(false)
                                Items.Secondary.Open = false
                            end

                            Items.Fade.BackgroundTransparency = 0 
                            Library:Tween(Items.Fade, {BackgroundTransparency = 1})

                            OldTab = Temp
                        end)
                    end 
                --
            end;
            
            if Cfg.Mode == "Animation" then 
                local Index = setmetatable(Cfg, Library)
                Items.Dropdown = Index:Dropdown({Name = "Animation", Flag = Cfg.Flag .. "_ANIMATION_TYPE", Options = {"None", "Rainbow", "Fading", "Flashing"}})
                Items.Primary = Index:Label({Name = "Primary"}):Keypicker({Mode = "Keypicker", Flag = Cfg.Flag .. "_PRIMARY_COLOR"})
                Items.Secondary = Index:Label({Name = "Secondary"}):Keypicker({Mode = "Keypicker", Flag = Cfg.Flag .. "_SECONDARY_COLOR"})
                Index:Slider({Name = "Speed", Min = 0, Max = 100, Interval = 1, Suffix = "%", Flag = Cfg.Flag .. "_ANIMATION_SPEED"})
                
                Library:Connection(InputService.InputBegan, function(input, game_event) 
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        if Items.Colorpicker.Visible and not Library:Hovering({
                                Items.ColorpickerObject, 
                                Items.Dropdown.Items.DropdownElements, 
                                Items.Dropdown.Items.Dropdown, 
                                Items.Colorpicker,
                                Items.Primary.Items.Colorpicker,
                                Items.Secondary.Items.Colorpicker
                            }) then
                            Items.Dropdown.SetVisible(false)
                            Items.Dropdown.Open = false
                            
                            Cfg.Open = false
                            Cfg.SetVisible(false)
                            
                            Items.Primary.SetVisible(false)
                            Items.Primary.Open = false

                            Items.Secondary.SetVisible(false)
                            Items.Secondary.Open = false
                        end 
                    end 
                end) 
                
                local Pickers = {Items.Primary, Items.Secondary}
                for _,picker in Pickers do
                    Library:Connection(InputService.InputBegan, function(input, game_event)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 then
                            if picker.Items.Colorpicker.Visible and not Library:Hovering({picker.Items.ColorpickerObject, picker.Items.Colorpicker}) then
                                picker.SetVisible(false)
                                picker.Open = false
                            end 
                        end 
                    end)
                end
            end
            
            function Cfg.SetVisible(bool)
                Items.Fade.BackgroundTransparency = 0 
                Library:Tween(Items.Fade, {BackgroundTransparency = 1})

                Items.Colorpicker.Visible = bool
                Items.Colorpicker.Parent = bool and Library.Items or Library.Other
                Items.Colorpicker.Position = dim2(0, Items.ColorpickerObject.AbsolutePosition.X + 2, 0, Items.ColorpickerObject.AbsolutePosition.Y + 74)
            end
            
            function Cfg.Set(color, alpha)
                if type(color) == "boolean" then 
                    return
                end 

                if color then 
                    h, s, v = color:ToHSV()
                end
                
                if alpha then 
                    a = alpha
                end 
                
                local Color = hsv(h, s, v)

                Items.SatValPicker.Position = dim2(s, 0, 1 - v, 0)
                Items.AlphaPicker.Position = dim2(0, -1, a, -1)
                Items.HuePicker.Position = dim2(0, -1, h, -1)
                
                Items.Inner.BackgroundColor3 = hsv(h,s,v)
                Items.InlineColorPicker.BackgroundColor3 = hsv(h,s,v)
                Items.Color.BackgroundColor3 = hsv(h, 1, 1)

                Flags[Cfg.Flag] = {
                    Color = Color;
                    Transparency = a 
                }
                
                local Color = Items.InlineColorPicker.BackgroundColor3 -- Overwriting to format<<
                Items.RGBInput.Text = string.format("%s, %s, %s, ", Library:Round(Color.R * 255), Library:Round(Color.G * 255), Library:Round(Color.B * 255))
                Items.RGBInput.Text ..= Library:Round(1 - a, 0.01)
                
                Items.InputAlpha.Text = Library:ConvertHex(Color, 1 - a)

                Cfg.Callback(Color, a)
            end

            function Cfg.UpdateColor() 
                local Mouse = InputService:GetMouseLocation()
                local offset = vec2(Mouse.X, Mouse.Y - gui_offset) 
                
                if DraggingSat then	
                    s = math.clamp((offset - Items.Sat.AbsolutePosition).X / Items.Sat.AbsoluteSize.X, 0, 1)
                    v = 1 - math.clamp((offset - Items.Sat.AbsolutePosition).Y / Items.Sat.AbsoluteSize.Y, 0, 1)
                elseif DraggingHue then
                    h = math.clamp((offset - Items.HueSlider.AbsolutePosition).Y / Items.HueSlider.AbsoluteSize.Y, 0, 1)
                elseif DraggingAlpha then
                    a = math.clamp((offset - Items.AlphaSlider.AbsolutePosition).Y / Items.AlphaSlider.AbsoluteSize.Y, 0, 1)
                end

                Cfg.Set()
            end

            Items.ColorpickerObject.MouseButton1Click:Connect(function()
                Cfg.Open = not Cfg.Open
                Cfg.SetVisible(Cfg.Open)            
            end)

            InputService.InputChanged:Connect(function(input)
                if (DraggingSat or DraggingHue or DraggingAlpha) and input.UserInputType == Enum.UserInputType.MouseMovement then
                    Cfg.UpdateColor() 
                end
            end)

            Library:Connection(InputService.InputEnded, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    DraggingSat = false
                    DraggingHue = false
                    DraggingAlpha = false
                end
            end)    

            Items.AlphaSlider.MouseButton1Down:Connect(function()
                DraggingAlpha = true 
            end)
            
            Items.HueSlider.MouseButton1Down:Connect(function()
                DraggingHue = true 
            end)
            
            Items.Sat.MouseButton1Down:Connect(function()
                DraggingSat = true  
            end)

            Items.RGBInput.FocusLost:Connect(function()
                local text = Items.RGBInput.Text
                local r, g, b, a = Library:Convert(text)
                
                if r and g and b and a then 
                    Cfg.Set(rgb(r, g, b), 1 - a)
                end 
            end)

            Items.InputAlpha.FocusLost:Connect(function()
                local Color, Alpha = Library:ConvertFromHex(Items.InputAlpha.Text)
                Cfg.Set(Color, 1 - Alpha)
            end)

            Cfg.Set(Cfg.Color, Cfg.Alpha)
            ConfigFlags[Cfg.Flag] = Cfg.Set

            return setmetatable(Cfg, Library)
        end 

        function Library:GetConfig()
            local Config = {}
            
            for Idx, Value in Flags do
                if type(Value) == "table" and Value.key then
                    Config[Idx] = {active = Value.Active, mode = Value.Mode, key = tostring(Value.Key)}
                elseif type(Value) == "table" and Value["Transparency"] and Value["Color"] then
                    Config[Idx] = {Transparency = Value["Transparency"], Color = Value["Color"]:ToHex()}
                else
                    Config[Idx] = Value
                end
            end 

            return HttpService:JSONEncode(Config)
        end

        function Library:LoadConfig(JSON) 
            local Config = HttpService:JSONDecode(JSON)
            
            for Idx, Value in Config do                
                if Idx == "config_name_list" then 
                    continue 
                end

                local Function = ConfigFlags[Idx]

                if Function then 
                    if type(Value) == "table" and Value["Transparency"] and Value["Color"] then
                        Function(hex(Value["Color"]), Value["Transparency"])
                    elseif type(Value) == "table" and Value["Active"] then 
                        Function(Value)
                    else
                        Function(Value)
                    end
                end 
            end 
        end 
        
        function Library:Round(num, float) 
            local Multiplier = 1 / (float or 1)
            return math.floor(num * Multiplier + 0.5) / Multiplier
        end

        -- Degradado vertical en gris que multiplica el color del tema (top y bottom: 0-255)
        function Library:Shade(instance, theme, top, bottom)
            instance.BackgroundColor3 = themes.preset[theme]
            Library:Themify(instance, theme, "BackgroundColor3")
            Library:Create("UIGradient", {
                Parent = instance;
                Rotation = 90;
                Color = rgbseq{rgbkey(0, rgb(top, top, top)), rgbkey(1, rgb(bottom, bottom, bottom))};
            })
        end

        function Library:Themify(instance, theme, property)
            table.insert(themes.utility[theme][property], instance)
        end

        function Library:SaveGradient(instance, theme) -- instance, tabfill or background, color
            table.insert(themes.gradients[theme], instance)
        end

        --[[
            gradients = {
            Selected = {};
            Deselected = {};
        },
        gradient_preset = {
            Selected = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)};
            Deselected = rgbseq{rgbkey(0, themes.preset.gradient), rgbkey(1, themes.preset.background)};
        },
        ]]

        function Library:RefreshTheme(theme, color)
            for property,instances in themes.utility[theme] do 
                for _,object in instances do
                    if object[property] == themes.preset[theme] then 
                        object[property] = color 
                    end
                end 
            end

            themes.preset[theme] = color 
        end 

        function Library:Connection(signal, callback)
            local connection = signal:Connect(callback)
            
            table.insert(Library.Connections, connection)

            return connection 
        end

        function Library:CloseElement() 
            local IsMulti = typeof(Library.OpenElement)

            if not Library.OpenElement then 
                return 
            end

            for i = 1, #Library.OpenElement do
                local Data = Library.OpenElement[i]

                if Data.Ignore then 
                    continue 
                end 

                Data.SetVisible(false)
                Data.Open = false
            end

            Library.OpenElement = {}
		end

        function Library:Create(instance, options)
            local ins = Instance.new(instance) 

            for prop, value in options do
                ins[prop] = value
            end

            if ins == "TextButton" then 
                ins["AutoButtonColor"] = false 
                ins["Text"] = ""
            end 
            
            return ins 
        end

        function Library:Unload() 
            if Library.Items then 
                Library.Items:Destroy()
            end

            if Library.Other then 
                Library.Other:Destroy()
            end
            
            for _,connection in Library.Connections do 
                connection:Disconnect() 
                connection = nil 
            end

            getgenv().Library = nil 
        end
    --
    
    -- Library element functions
        function Library:Window(properties)
            local Cfg = {
                Name = properties.Name or "nebula";
                Size = properties.Size or dim2(0, 455, 0, 605);
                TabInfo;
                Items = {};
            }
            
            Library.Items = Library:Create( "ScreenGui" , {
                Parent = CoreGui;
                Name = "\0";
                Enabled = true;
                ZIndexBehavior = Enum.ZIndexBehavior.Global;
                IgnoreGuiInset = true;
            });
            
            Library.Other = Library:Create( "ScreenGui" , {
                Parent = CoreGui;
                Name = "\0";
                Enabled = false;
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
                IgnoreGuiInset = true;
            }); 

            local Items = Cfg.Items; do
                -- Window
                    Items.Window = Library:Create( "Frame" , {
                        Parent = Library.Items;
                        Name = "\0";
                        Position = dim2(0.5, -Cfg.Size.X.Offset / 2, 0.5, -Cfg.Size.Y.Offset / 2);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = Cfg.Size;
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    }); Items.Window.Position = dim2(0, Items.Window.AbsolutePosition.X, 0, Items.Window.AbsolutePosition.Y); Library:Themify(Items.Window, "outline", "BackgroundColor3");

                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.Window;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.gradient
                    });	Library:Themify(Items.Inline, "gradient", "BackgroundColor3")
                    
                    Items.Gradient = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 0, 16);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Gradient;
                        Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                    }); Library:SaveGradient(gradient, "Selected");
                    
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Name = "\0";
                        Position = dim2(0, 5, 0, 18);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -10, 1, -23);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                    
                    Items.Outline = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                    
                    Items.Background = Library:Create( "Frame" , {
                        Parent = Items.Outline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.background
                    });	Library:Themify(Items.Background, "background", "BackgroundColor3")
                    
                    Items.PageHolder = Library:Create( "Frame" , {
                        Parent = Items.Background;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.PageHolder, "outline", "BackgroundColor3")
                    
                    Items.TabButtons = Library:Create( "Frame" , {
                        Parent = Items.PageHolder;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 0, 23);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Items.Accent = Library:Create( "Frame" , {
                        Name = "\0";
                        Parent = Items.TabButtons;
                        Visible = false;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.accent
                    });	Library:Themify(Items.Accent, "accent", "BackgroundColor3")
                    
                    Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Accent;
                        Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                    });
                    
                    Items.Outline = Library:Create( "Frame" , {
                        Parent = Items.TabButtons;
                        Visible = false;
                        Name = "\0";
                        Position = dim2(0, 0, 0, 2);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")

                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.TabButtons;
                        Color = rgbseq{rgbkey(0, themes.preset.gradient), rgbkey(1, themes.preset.background)}
                    }); Library:SaveGradient(gradient, "Deselected");
                    
                    Items.Buttons = Library:Create( "Frame" , {
                        Parent = Items.TabButtons;
                        BackgroundTransparency = 1;
                        Name = "\0";
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 1, -1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIListLayout" , {
                        Parent = Items.Buttons;
                        FillDirection = Enum.FillDirection.Horizontal;
                        SortOrder = Enum.SortOrder.LayoutOrder;
                        Padding = dim(0, -1);
                    });
                    
                    Library:Create( "UIPadding" , {
                        Parent = Items.Buttons;
                        PaddingTop = dim(0, 0)
                    });
                    
                    Items.Outline = Library:Create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        AnchorPoint = vec2(0, 1);
                        Parent = Items.TabButtons;
                        Name = "\0";
                        Position = dim2(0, 0, 1, 0);
                        Size = dim2(1, 0, 0, 1);
                        ZIndex = 2;
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                    
                    Items.PageHolder = Library:Create( "Frame" , {
                        Parent = Items.PageHolder;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 24);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -25);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.background
                    });	Library:Themify(Items.PageHolder, "background", "BackgroundColor3")

                    Items.Fade = Library:Create( "Frame" , {
                        Parent = Items.PageHolder;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Size = dim2(1, 0, 1, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        ZIndex = 5;
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.background
                    });	Library:Themify(Items.Fade, "background", "BackgroundColor3")                

                    Items.FadeGradient = Library:Create( "Frame" , {
                        Name = "\0";
                        Parent = Items.Fade;
                        ZIndex = 5;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 20);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.FadeGradient;
                        Color = rgbseq{rgbkey(0, themes.preset.gradient), rgbkey(1, themes.preset.background)}
                    }); Library:SaveGradient(gradient, "Deselected");                

                    Items.Gradient = Library:Create( "Frame" , {
                        Name = "\0";
                        Parent = Items.PageHolder;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 20);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Gradient;
                        Color = rgbseq{rgbkey(0, themes.preset.gradient), rgbkey(1, themes.preset.background)}
                    }); Library:SaveGradient(gradient, "Deselected");
                    
                    -- Items.Outline = Library:Create( "Frame" , {
                    --     Parent = Items.PageHolder;
                    --     Name = "\0";
                    --     Position = dim2(0, 2, 0, 3);
                    --     BorderColor3 = rgb(0, 0, 0);
                    --     Size = dim2(1, -4, 0, 1);
                    --     BorderSizePixel = 0;
                    --     BackgroundColor3 = themes.preset.outline
                    -- });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                    
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Size = dim2(1, -2, 1, -5);
                        Name = "\0";
                        Position = dim2(0, 1, 0, 4);
                        BorderColor3 = rgb(0, 0, 0);
                        ZIndex = 0;
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.gradient
                    });	Library:Themify(Items.Inline, "gradient", "BackgroundColor3")
                    
                    Items.UITitle = Library:Create( "TextLabel" , {
                        FontFace = Library.TitleFace;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Text = Cfg.Name;
                        Parent = Items.Window;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Position = dim2(0, 5, 0, 3);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIStroke" , {
                        Parent = Items.UITitle;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });  
                --
                
                -- Keybind list
                    Items.Keybind_List = Library:Create( "Frame" , {
                        Parent = Library.Items;
                        Name = "\0";
                        Position = dim2(0, 50, 0, 500);
                        BorderColor3 = rgb(0, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Keybind_List, "outline", "BackgroundColor3"); Library:Draggify(Items.Keybind_List)
                        
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.Keybind_List;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 4);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 6, 1, 22);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.gradient
                    });	Library:Themify(Items.Inline, "gradient", "BackgroundColor3")
                    
                    Items.Accent = Library:Create( "Frame" , {
                        Parent = Items.Keybind_List;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 6, 0, 2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.accent
                    });	Library:Themify(Items.Accent, "accent", "BackgroundColor3")
                    
                    Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Accent;
                        Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                    });
                    
                    Items.Outline = Library:Create( "Frame" , {
                        Parent = Items.Keybind_List;
                        Name = "\0";
                        Position = dim2(0, 0, 0, 3);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 7, 0, 1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                    
                    Items.Activity = Library:Create( "TextLabel" , {
                        FontFace = Library.Font;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "Activity";
                        Parent = Items.Keybind_List;
                        Name = "\0";
                        AutomaticSize = Enum.AutomaticSize.XY;
                        BackgroundTransparency = 1;
                        Position = dim2(0, 3, 0, 6);
                        BorderSizePixel = 0;
                        ZIndex = 2;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIStroke" , {
                        Parent = Items.Activity;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });
                    
                    Items.Gradient = Library:Create( "Frame" , {
                        Parent = Items.Keybind_List;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 4);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 6, 0, 16);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Gradient;
                        Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                    }); Library:SaveGradient(gradient, "Selected");
                    
                    Library:Create( "UIPadding" , {
                        PaddingBottom = dim(0, 5);
                        Parent = Items.Keybind_List
                    });
                    
                    Items.Elements = Library:Create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = Items.Keybind_List;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Position = dim2(0, 16, 0, 38);
                        Size = dim2(1, -8, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.Y;
                        BackgroundColor3 = rgb(255, 255, 255)
                    }); Library.KeybindParent = Items.Elements
                    
                    Library:Create( "UIListLayout" , {
                        Parent = Items.Elements;
                        Padding = dim(0, 3);
                        SortOrder = Enum.SortOrder.LayoutOrder
                    });
                    
                    Items.Keybinds = Library:Create( "TextLabel" , {
                        FontFace = Library.Font;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "Keybinds";
                        Parent = Items.Keybind_List;
                        Name = "\0";
                        AutomaticSize = Enum.AutomaticSize.XY;
                        BorderSizePixel = 0;
                        BackgroundTransparency = 1;
                        Position = dim2(0, 8, 0, 22);
                        RichText = true;
                        ZIndex = 2;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIStroke" , {
                        Parent = Items.Keybinds;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });
                    
                    Items.Activity = Library:Create( "TextLabel" , {
                        FontFace = Library.Font;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "Activity: Ready";
                        Parent = Items.Keybind_List;
                        Name = "\0";
                        AutomaticSize = Enum.AutomaticSize.XY;
                        BackgroundTransparency = 1;
                        Position = dim2(0, 6, 1, 8);
                        BorderSizePixel = 0;
                        ZIndex = 2;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIStroke" , {
                        Parent = Items.Activity;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });
                    
                    Library:Create( "UIPadding" , {
                        PaddingBottom = dim(0, 7);
                        Parent = Items.Activity
                    });
                    
                    Items.ActivityLine = Library:Create( "Frame" , {
                        Parent = Items.Keybind_List;
                        Name = "\0";
                        Position = dim2(0, 5, 1, 5);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -3, 0, 1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(143, 143, 143)
                    });
                -- 

                -- Watermark
                    Items.Watermark = Library:Create( "Frame" , {
                        Parent = Library.Items;
                        Name = "\0";
                        Position = dim2(0, 20, 0, 60);
                        BorderColor3 = rgb(0, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        BackgroundColor3 = themes.preset.inline
                    }); Library:Themify(Items.Watermark, "inline", "BackgroundColor3")
                    Library:Draggify(Items.Watermark)

                    local stroke = Library:Create( "UIStroke" , {
                        Color = themes.preset.outline;
                        LineJoinMode = Enum.LineJoinMode.Miter;
                        Parent = Items.Watermark
                    }); Library:Themify(stroke, "outline", "Color")
                    
                    Items.Holder = Library:Create( "Frame" , {
                        Parent = Items.Watermark;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    local grad = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Holder;
                        Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                    });  Library:SaveGradient(grad, "Selected");
                    
                    Items.Accent = Library:Create( "Frame" , {
                        Name = "\0";
                        Parent = Items.Watermark;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.accent
                    }); Library:Themify(Items.Accent, "accent", "BackgroundColor3")
                    
                    Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Accent;
                        Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                    });
                    
                    Items.Outline = Library:Create( "Frame" , {
                        Parent = Items.Watermark;
                        Name = "\0";
                        Position = dim2(0, 0, 0, 2);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    }); Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                    
                    Items.WatermarkTitle = Library:Create( "TextLabel" , {
                        FontFace = Library.Font;
                        TextColor3 = rgb(239, 239, 239);
                        BorderColor3 = rgb(0, 0, 0);
                        RichText = true;
                        Text = Cfg.Name .. "lua";
                        Parent = Items.Watermark;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Position = dim2(0, 14, 0, -2);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIStroke" , {
                        Parent = Items.WatermarkTitle;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });
                    
                    Library:Create( "UIPadding" , {
                        PaddingTop = dim(0, 5);
                        PaddingBottom = dim(0, 2);
                        Parent = Items.WatermarkTitle;
                        PaddingRight = dim(0, 5);
                        PaddingLeft = dim(0, 5)
                    });
                    
                    Library:Create( "ImageLabel" , {
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = Items.Watermark;
                        Image = "rbxassetid://133601737414791";
                        BackgroundTransparency = 1;
                        Position = dim2(0, 3, 0, 2);
                        Size = dim2(0, 11, 0, 15);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                --
            end

            do -- Other
                Library:Draggify(Items.Window)
                Library:Resizify(Items.Window)
            end

            function Cfg.ToggleMenu(bool) 
                if Cfg.Tweening then 
                    return 
                end 

                Cfg.Tweening = true 

                if bool then 
                    Items.Window.Visible = true
                end

                local Children = Items.Window:GetDescendants()
                table.insert(Children, Items.Window)

                local Tween;
                for _,obj in Children do
                    local Index = Library:GetTransparency(obj)

                    if not Index then 
                        continue 
                    end

                    if type(Index) == "table" then
                        for _,prop in Index do
                            Tween = Library:Fade(obj, prop, bool)
                        end
                    else
                        Tween = Library:Fade(obj, Index, bool)
                    end
                end

                Library:Connection(Tween.Completed, function()
                    Cfg.Tweening = false
                    Items.Window.Visible = bool
                end)
            end 

            function Cfg.ChangeTitle(text)
                Items.UITitle.Text = text
            end

            function Cfg.ToggleWatermark(bool) 
                Items.Watermark.Visible = bool
            end 

            function Cfg.ChangeWatermarkTitle(text)
                Items.WatermarkTitle.Text = text
            end

            function Cfg.ToggleStatus(bool) 
                Items.Activity.Visible = bool
                Items.ActivityLine.Visible = bool
            end

            function Cfg.ToggleKeybindList(bool)
                Items.Keybind_List.Visible = bool
                print(bool)
            end
            
            return setmetatable(Cfg, Library)
        end 

        function Library:Tab(properties)
            local Cfg = {
                Name = properties.name or properties.Name or "visuals"; 
                Items = {};
            }

            local list = self.Items.Buttons:FindFirstChildOfClass("UIListLayout")
            if list then list.HorizontalFlex = Enum.UIFlexAlignment.Fill end

            local hoverInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

            local Items = Cfg.Items; do 
                -- Tab buttons 
                    Items.Button = Library:Create( "TextButton" , {
                        Parent = self.Items.Buttons;
                        Name = "\0";
                        Size = dim2(0, 0, 1, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        BorderSizePixel = 0;
                        Text = "";
                        AutomaticSize = Enum.AutomaticSize.XY;
                        AutoButtonColor = false;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Items.Background = Library:Create( "TextLabel" , {
                        FontFace = Library.Font;
                        TextColor3 = rgb(188, 188, 188);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = Cfg.Name;
                        Parent = Items.Button;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        ZIndex = 2;
                        Size = dim2(1, 0, 1, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 12;
                        BackgroundColor3 = themes.preset.tab_background
                    });	Library:Themify(Items.Background, "tab_background", "BackgroundColor3")
                    Library:Themify(Items.Background, "accent", "TextColor3")
                    
                    Items.Underline = Library:Create( "Frame" , {
                        Parent = Items.Background;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        BorderSizePixel = 0;
                        ZIndex = 4;
                        BackgroundColor3 = themes.preset.accent
                    });	Library:Themify(Items.Underline, "accent", "BackgroundColor3")

                    Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Underline;
                        Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                    });

                    local label, underline = Items.Background, Items.Underline
                    local function fitUnderline()
                        local width = math.ceil(label.TextBounds.X) + 5
                        underline.Position = dim2(0.5, -math.floor(width / 2), 0.5, 8)
                        underline.Size = dim2(0, width, 0, 2)
                    end
                    label:GetPropertyChangedSignal("TextBounds"):Connect(fitUnderline)
                    fitUnderline()

                    Items.TextPadding = Library:Create( "UIPadding" , {
                        Parent = Items.Background;
                        PaddingRight = dim(0, 6);
                        PaddingLeft = dim(0, 5)
                    });
                    
                    Library:Create( "UIStroke" , {
                        Parent = Items.Background;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });
                    
                    Items.Fill = Library:Create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        AnchorPoint = vec2(0, 1);
                        Parent = Items.Button;
                        Name = "\0";
                        Position = dim2(0, 0, 1, 1);
                        Size = dim2(1, -2, 0, 1);
                        ZIndex = 3;
                        BackgroundTransparency = 1;
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.gradient
                    });	Library:Themify(Items.Fill, "gradient", "BackgroundColor3")
                    
                    Library:Shade(Items.Button, properties.Base or "gradient", 205, 255)

                    -- tab sin seleccionar: más oscuro abajo -> algo menos oscuro arriba
                    Items.Off = Library:Create( "Frame" , {
                        Parent = Items.Button;
                        Name = "\0";
                        Size = dim2(1, 0, 1, 0);
                        BorderSizePixel = 0;
                    });
                    Library:Shade(Items.Off, "gradient", 190, 125)
                    
                    Items.UIStroke = Library:Create( "UIStroke" , {
                        Color = themes.preset.outline;
                        LineJoinMode = Enum.LineJoinMode.Miter;
                        Parent = Items.Button;
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                    });	Library:Themify(Items.UIStroke, "outline", "Color");
                -- 

                -- Page directory 
                    Items.Page = Library:Create( "Frame" , {
                        Parent = Library.Other; -- self.Items.PageHolder
                        Name = "\0";
                        Visible = false;
                        BackgroundTransparency = 1;
                        Position = dim2(0, 2, 0, 2);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -4, 1, -4);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIListLayout" , {
                        FillDirection = Enum.FillDirection.Horizontal;
                        HorizontalFlex = Enum.UIFlexAlignment.Fill;
                        Parent = Items.Page;
                        Padding = dim(0, 4);
                        SortOrder = Enum.SortOrder.LayoutOrder;
                        VerticalFlex = Enum.UIFlexAlignment.Fill
                    });
                    
                    Items.Left = Library:Create( "Frame" , {
                        Parent = Items.Page;
                        BackgroundTransparency = 1;
                        Name = "\0";
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 100, 0, 100);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIListLayout" , {
                        Parent = Items.Left;
                        Padding = dim(0, 4);
                        SortOrder = Enum.SortOrder.LayoutOrder
                    });
                    
                    Items.Right = Library:Create( "Frame" , {
                        Parent = Items.Page;
                        BackgroundTransparency = 1;
                        Name = "\0";
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 100, 0, 100);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIListLayout" , {
                        Parent = Items.Right;
                        Padding = dim(0, 4);
                        SortOrder = Enum.SortOrder.LayoutOrder;
                    });
                -- 
            end 

            function Cfg.OpenTab() 
                local Tab = self.TabInfo
                
                if Tab then
                    Library:Tween(Tab.Fill, {BackgroundTransparency = 1})
                    Library:Tween(Tab.Off, {BackgroundTransparency = 0})
                    Library:Tween(Tab.Underline, {BackgroundTransparency = 1}, hoverInfo)

                    Library:Tween(Tab.Background, {TextColor3 = rgb(188, 188, 188)}, hoverInfo)

                    Tab.Page.Visible = false
                    Tab.Page.Parent = Library.Other
                end

                Library:Tween(Items.Fill, {BackgroundTransparency = 0})
                Library:Tween(Items.Off, {BackgroundTransparency = 1})
                Library:Tween(Items.Underline, {BackgroundTransparency = 0}, hoverInfo)

                Library:Tween(Items.Background, {TextColor3 = themes.preset.accent}, hoverInfo)

                Items.Page.Parent = self.Items.PageHolder
                Items.Page.Visible = true

                if Tab ~= Items then
                    self.Items.Fade.BackgroundTransparency = 0
                    self.Items.FadeGradient.BackgroundTransparency = 0

                    Library:Tween(self.Items.Fade, {BackgroundTransparency = 1})
                    Library:Tween(self.Items.FadeGradient, {BackgroundTransparency = 1})
                end

                self.TabInfo = Cfg.Items
            end

            Items.Button.MouseEnter:Connect(function()
                if self.TabInfo ~= Items then Library:Tween(Items.Background, {TextColor3 = themes.preset.text_color}, hoverInfo) end
            end)

            Items.Button.MouseLeave:Connect(function()
                if self.TabInfo ~= Items then Library:Tween(Items.Background, {TextColor3 = rgb(188, 188, 188)}, hoverInfo) end
            end)

            Items.Button.MouseButton1Down:Connect(function()
                Library:CloseElement()
                Cfg.OpenTab()
            end)

            if not self.TabInfo then
                Items.TextPadding.PaddingRight = dim(0, 8);
                Cfg.OpenTab()
            end

            return setmetatable(Cfg, Library)
        end

        function Library:PlayerList(properties)
            local Cfg = {
                Players = {};
                Items = {};

                Selected;
            }   

            local Colors = {
                ["Neutral"] = themes.preset.text_color;
                ["Friendly"] = rgb(38, 89, 140);
                ["Enemy"] = rgb(140, 0, 2)
            }

            self.Items.Left:Destroy()
            self.Items.Right:Destroy()

            local Items = Cfg.Items; do 
                Library:Create( "UIListLayout" , {
                    FillDirection = Enum.FillDirection.Horizontal;
                    HorizontalFlex = Enum.UIFlexAlignment.Fill;
                    Parent = self.Items.Page;
                    Padding = dim(0, 4);
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    VerticalFlex = Enum.UIFlexAlignment.Fill
                });
                
                Items.Column = Library:Create( "Frame" , {
                    Parent = self.Items.Page;
                    BackgroundTransparency = 1;
                    Name = "\0";
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 100, 0, 100);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIListLayout" , {
                    Parent = Items.Column;
                    Padding = dim(0, 4);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });
                
                Items.Outline = Library:Create( "Frame" , {
                    Name = "\0";
                    Parent = Items.Column;
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 1, -84);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline
                }); Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                
                Items.PriorityHolder = Library:Create( "Frame" , {
                    Parent = Items.Outline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 19);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 0, 18);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline
                }); Library:Themify(Items.PriorityHolder, "outline", "BackgroundColor3")
                
                Items.Inline = Library:Create( "Frame" , {
                    Parent = Items.PriorityHolder;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.inline
                }); Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                
                Items.Background = Library:Create( "Frame" , {
                    Parent = Items.Inline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                local gradient = Library:Create( "UIGradient" , {
                    Rotation = 90;
                    Parent = Items.Background;
                    Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                }); Library:SaveGradient(gradient, "Selected");
                
                Library:Create( "UIListLayout" , {
                    FillDirection = Enum.FillDirection.Horizontal;
                    HorizontalFlex = Enum.UIFlexAlignment.Fill;
                    Parent = Items.Background;
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    VerticalFlex = Enum.UIFlexAlignment.Fill
                });
                
                Items.UITitle = Library:Create( "TextLabel" , {
                    LayoutOrder = -1;
                    FontFace = Library.TitleFace;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "Name";
                    Parent = Items.Background;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 1, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.X;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.UITitle;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Items.UITitle = Library:Create( "TextLabel" , {
                    LayoutOrder = -1;
                    FontFace = Library.TitleFace;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "UserId";
                    Parent = Items.Background;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 1, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.X;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.UITitle;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Items.UITitle = Library:Create( "TextLabel" , {
                    LayoutOrder = -1;
                    FontFace = Library.TitleFace;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "Priority";
                    Parent = Items.Background;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 1, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.X;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.UITitle;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Items.ScrollingFrame = Library:Create( "ScrollingFrame" , {
                    ScrollBarImageColor3 = rgb(45, 108, 168);
                    MidImage = "rbxassetid://74268315755026";
                    Active = true;
                    AutomaticCanvasSize = Enum.AutomaticSize.Y;
                    ScrollBarThickness = 3;
                    Parent = Items.Outline;
                    Size = dim2(1, -4, 1, -38);
                    BorderColor3 = rgb(0, 0, 0);
                    BackgroundColor3 = rgb(255, 255, 255);
                    TopImage = "rbxassetid://74268315755026";
                    Position = dim2(0, 2, 0, 38);
                    BackgroundTransparency = 1;
                    BottomImage = "rbxassetid://74268315755026";
                    BorderSizePixel = 0;
                    CanvasSize = dim2(0, 0, 0, 0)
                });
                
                Library:Create( "UIListLayout" , {
                    Parent = Items.ScrollingFrame;
                    SortOrder = Enum.SortOrder.LayoutOrder
                });
                
                Items.Refresh = Library:Create( "TextButton" , {
                    Active = false;
                    BorderColor3 = rgb(0, 0, 0);
                    AnchorPoint = vec2(1, 0);
                    Parent = Items.Outline;
                    Name = "\0";
                    Position = dim2(1, -1, 0, 1);
                    Size = dim2(0, 58, 0, 18);
                    Selectable = false;
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline
                }); Library:Themify(Items.Refresh, "outline", "BackgroundColor3")
                
                Items.Inline = Library:Create( "Frame" , {
                    Parent = Items.Refresh;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.inline
                }); Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                
                Items.Background = Library:Create( "Frame" , {
                    Parent = Items.Inline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                local gradient = Library:Create( "UIGradient" , {
                    Rotation = 90;
                    Parent = Items.Background;
                    Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                }); Library:SaveGradient(gradient, "Selected");
                
                Items.Name = Library:Create( "TextLabel" , {
                    FontFace = Library.Font;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "Refresh";
                    Parent = Items.Background;
                    Name = "\0";
                    Size = dim2(1, 0, 1, 0);
                    Position = dim2(0, 3, 0, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.Name;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Library:Create( "UIPadding" , {
                    Parent = Items.Name
                });
                
                Items.Holder = Library:Create( "Frame" , {
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = Items.Outline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    Size = dim2(1, -60, 0, 18);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline;
                }); Library:Themify(Items.Holder, "outline", "BackgroundColor3")

                Items.Search = Library:Create( "TextBox" , {
                    Active = true;
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = Items.Holder;
                    Name = "\0";    
                    Selectable = false;
                    Position = dim2(0, 5, 0, 0);
                    Size = dim2(1, 0, 1, 0);
                    BorderSizePixel = 0;
                    FontFace = Library.Font;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    TextTransparency = 0;
                    TextColor3 = themes.preset.text_color;
                    BackgroundTransparency = 1;
                    Text = "";
                    TextSize = 12;
                    ZIndex = 2;
                    PlaceholderText = "Search Here";
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.Search;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });

                Items.Inline = Library:Create( "Frame" , {
                    Parent = Items.Holder;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.inline
                }); Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                
                Items.Background = Library:Create( "Frame" , {
                    Parent = Items.Inline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                local gradient = Library:Create( "UIGradient" , {
                    Rotation = 90;
                    Parent = Items.Background;
                    Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                }); Library:SaveGradient(gradient, "Selected");             
                
                Items.PlayerSelection = Library:Create( "Frame" , {
                    Name = "\0";
                    Parent = Items.Column;
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 80);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline
                }); Library:Themify(Items.PlayerSelection, "outline", "BackgroundColor3");
                
                Items.ImageProfile = Library:Create( "ImageLabel" , {
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = Items.PlayerSelection;
                    Name = "\0";
                    AnchorPoint = vec2(0, 0.5);
                    Image = "rbxassetid://131920135912699";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 8, 0.5, 0);
                    Size = dim2(0, 64, 0, 64);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Items.Elements = Library:Create( "Frame" , {
                    Parent = Items.PlayerSelection;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 84, 0, 8);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 100, 0, 1);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });

                local Parent = setmetatable(Cfg, Library)
                Items.NameLabel = Parent:Label({Name = "Name: ???"})
                Items.DisplayNameLabel = Parent:Label({Name = "DisplayName: ???"})
                Items.UserIdLabel = Parent:Label({Name = "UserId: ???"})

                Library:Create( "UIListLayout" , {
                    Parent = Items.Elements;
                    Padding = dim(0, 3);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });
                
                Items.Elements = Library:Create( "Frame" , {
                    BorderColor3 = rgb(0, 0, 0);
                    AnchorPoint = vec2(1, 0);
                    Parent = Items.PlayerSelection;
                    BackgroundTransparency = 1;
                    Position = dim2(1, -4, 0, 8);
                    Name = "\0";
                    Size = dim2(0, 150, 0, 1);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });

                local Parent = setmetatable(Cfg, Library)
                Items.PriorityDropdown = Parent:Dropdown({Name = "Priority", Options = {"Friendly", "Enemy", "Neutral"}, Callback = function(option)
                    if Cfg.ModifyPriority then 
                        Cfg.ModifyPriority(option)
                    end
                end})
                
                Library:Create( "UIListLayout" , {
                    Parent = Items.Elements;
                    Padding = dim(0, 3);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });
            end     

            function Cfg.AddPlayer(player)
                local SeperateData = {}

                SeperateData.Background = Library:Create( "TextButton" , {
                    Active = false;
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = Items.ScrollingFrame;
                    Name = "\0";
                    Size = dim2(1, -2, 0, 19);
                    BackgroundTransparency = 1;
                    Position = dim2(0, 1, 0, 1);
                    Selectable = false;
                    TextTransparency = 1;
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                local gradient = Library:Create( "UIGradient" , {
                    Rotation = 90;
                    Parent = SeperateData.Background;
                    Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                }); Library:SaveGradient(gradient, "Selected");
                
                Library:Create( "UIListLayout" , {
                    FillDirection = Enum.FillDirection.Horizontal;
                    HorizontalFlex = Enum.UIFlexAlignment.Fill;
                    Parent = SeperateData.Background;
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    VerticalFlex = Enum.UIFlexAlignment.Fill
                });
                
                SeperateData.Name = Library:Create( "TextLabel" , {
                    LayoutOrder = -1;
                    FontFace = Library.Font;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = player.Name;
                    Parent = SeperateData.Background;
                    Name = "\0";
                    Size = dim2(1, 0, 1, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.X;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                }); Library:Themify(SeperateData.Name, "accent", "TextColor3");
                
                Library:Create( "UIStroke" , {
                    Parent = SeperateData.Name;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Library:Create( "UIPadding" , {
                    PaddingLeft = dim(0, 4);
                    Parent = SeperateData.Name
                });
                
                SeperateData.UserId = Library:Create( "TextLabel" , {
                    LayoutOrder = -1;
                    FontFace = Library.Font;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = player.UserId;
                    Parent = SeperateData.Background;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 1, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.X;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                }); Library:Themify(SeperateData.UserId, "accent", "TextColor3");
                
                Library:Create( "UIStroke" , {
                    Parent = SeperateData.UserId;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                SeperateData.Priority = Library:Create( "TextLabel" , {
                    LayoutOrder = -1;
                    FontFace = Library.Font;
                    TextColor3 = player.Name == Players.LocalPlayer.Name and rgb(119, 119, 119) or themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = player.Name == Players.LocalPlayer.Name and "LocalPlayer" or "Neutral";
                    Parent = SeperateData.Background;
                    Name = "\0";
                    Size = dim2(1, 0, 1, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Right;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.X;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = SeperateData.Priority;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Library:Create( "UIPadding" , {
                    PaddingRight = dim(0, 8);
                    Parent = SeperateData.Priority
                });               
                
                SeperateData.Background.MouseButton1Click:Connect(function()
                    if SeperateData.Priority.Text == "LocalPlayer" then 
                        return
                    end 

                    local Old = Cfg.Selected

                    if Old then
                        Old.Name.TextColor3 = themes.preset.text_color
                        Old.UserId.TextColor3 = themes.preset.text_color
                    end     

                    SeperateData.Name.TextColor3 = themes.preset.accent
                    SeperateData.UserId.TextColor3 = themes.preset.accent
                    Items.ImageProfile.Image = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size150x150)

                    Items.NameLabel.Set("Name: " .. player.Name)
                    Items.UserIdLabel.Set("UserId: " .. player.UserId)
                    Items.DisplayNameLabel.Set("DisplayName: " .. player.DisplayName)

                    Cfg.Selected = SeperateData
                    task.wait()
                    Items.PriorityDropdown.Set(SeperateData.Priority.Text)
                end)

                Cfg.Players[player.Name] = SeperateData
            end 
            
            function Cfg.ModifyPriority(Priority, Items)
                local Path = Items or Cfg.Selected
                if Path then
                    Path.Priority.Text = Priority
                    Path.Priority.TextColor3 = Colors[Priority]
                end
            end 

            function Cfg.GetPriority(Player)
                return Cfg.Players[Player].Priority.Text;
            end     

            for _,player in Players:GetPlayers() do 
                Cfg.AddPlayer(player)
            end

            Items.Refresh.MouseButton1Click:Connect(function()
                for _,player in Players:GetPlayers() do
                    if player == Players.LocalPlayer then 
                        continue 
                    end 

                    Cfg.ModifyPriority("Neutral", Cfg.Players[player.Name])
                end
            end)

            Items.Search:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = Items.Search.Text

                for _,player in Players:GetPlayers() do 
                    local Path = Cfg.Players[player.Name] and Cfg.Players[player.Name].Background

                    if not Path then
                        return 
                    end 

                    if string.match(string.lower(player.Name), string.lower(Text)) then 
                        Path.Visible = true 
                    else 
                        Path.Visible = false
                    end
                end 
            end)

            return setmetatable(Cfg, Library)
        end 

        function Library:MultiSection(properties)
            local Cfg = {
                Tabs = properties.Tabs or {"1", "2", "3"}; 
                Side = properties.side or properties.Side or "Left";

                -- Fill settings 
                Size = properties.size or properties.Size or nil;
                
                -- Other
                Items = {};
                Store = {};

                TabInfo;
            };

            local Items = Cfg.Items; do
                Items.Section = Library:Create( "Frame" , {
                    Parent = self.Items[Cfg.Side];
                    Name = "\0";
                    Size = dim2(1, 0, Cfg.Size or 0, -4);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Cfg.Size and Enum.AutomaticSize.None or Enum.AutomaticSize.Y;
                    BackgroundColor3 = themes.preset.outline
                });	Library:Themify(Items.Section, "outline", "BackgroundColor3")

                -- Tab buttons 
                    Items.TabButtons = Library:Create( "Frame" , {
                        Parent = Items.Section;
                        Name = "\0";
                        ZIndex = 2;
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 0, 23);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Items.Accent = Library:Create( "Frame" , {
                        Name = "\0";
                        ZIndex = 2;
                        Parent = Items.TabButtons;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.accent
                    });	Library:Themify(Items.Accent, "accent", "BackgroundColor3")
                    
                    Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Accent;
                        Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                    });
                    
                    Items.Outline = Library:Create( "Frame" , {
                        Parent = Items.TabButtons;
                        Name = "\0";
                        ZIndex = 2;
                        Position = dim2(0, 0, 0, 2);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")

                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.TabButtons;
                        Color = rgbseq{rgbkey(0, themes.preset.gradient), rgbkey(1, themes.preset.background)}
                    }); Library:SaveGradient(gradient, "Deselected");
                    
                    Items.Buttons = Library:Create( "Frame" , {
                        Parent = Items.TabButtons;
                        BackgroundTransparency = 1;
                        ZIndex = 3;
                        Name = "\0";
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 1, -1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIListLayout" , {
                        Parent = Items.Buttons;
                        FillDirection = Enum.FillDirection.Horizontal;
                        SortOrder = Enum.SortOrder.LayoutOrder;
                        Padding = dim(0, -1);
                    });
                    
                    Library:Create( "UIPadding" , {
                        Parent = Items.Buttons;
                        PaddingTop = dim(0, 3)
                    });
                    
                    Items.Outline = Library:Create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        AnchorPoint = vec2(0, 1);
                        Parent = Items.TabButtons;
                        Name = "\0";
                        Position = dim2(0, 0, 1, 0);
                        Size = dim2(1, 0, 0, 1);
                        ZIndex = 3;
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                --

                Items.Inline = Library:Create( "Frame" , {
                    Parent = Items.Section;
                    Size = dim2(1, -2, Cfg.Size and 1 or 0, -4);
                    Name = "\0";
                    Position = dim2(0, 1, 0, 4);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Cfg.Size and Enum.AutomaticSize.None or Enum.AutomaticSize.Y;
                    BackgroundColor3 = themes.preset.gradient
                });	Library:Themify(Items.Inline, "gradient", "BackgroundColor3")

                Items.Fade = Library:Create( "Frame" , {
                    Parent = Items.Inline;
                    Size = dim2(1, 0, 1, -24);
                    Name = "\0";
                    Position = dim2(0, 0, 0, 24);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    ZIndex = 2;
                    BackgroundTransparency = 1;
                    BackgroundColor3 = themes.preset.gradient
                });	Library:Themify(Items.Fade, "gradient", "BackgroundColor3")

                Items.Gradient = Library:Create( "Frame" , {
                    Parent = Items.Inline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 0, 16);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                local gradient = Library:Create( "UIGradient" , {
                    Rotation = 90;
                    Parent = Items.Gradient;
                    Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                }); Library:SaveGradient(gradient, "Selected");
                
                Library:Create( "UIPadding" , {
                    PaddingBottom = dim(0, 5);
                    Parent = Items.Inline
                });
                
                Items.Accent = Library:Create( "Frame" , {
                    Parent = Items.Section;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 0, 2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.accent
                });	Library:Themify(Items.Accent, "accent", "BackgroundColor3")
                
                Library:Create( "UIGradient" , {
                    Rotation = 90;
                    Parent = Items.Accent;
                    Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                });
                
                Items.Outline = Library:Create( "Frame" , {
                    Parent = Items.Section;
                    Name = "\0";
                    Position = dim2(0, 0, 0, 3);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 1);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline
                });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")

                Library:Create( "UIStroke" , {
                    Parent = Items.UITitle;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });  
                
                Items.Elements = Library:Create( "Frame" , {
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = Items.Inline; -- SubItems.Inline
                    Name = "\0";
                    Visible = true;
                    BackgroundTransparency = 1;
                    Position = dim2(0, 6, 0, 26);
                    Size = dim2(1, 12, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    BackgroundColor3 = rgb(255, 255, 255)
                });	Library:Themify(Items.Elements, "text_outline", "BackgroundColor3")   

                Library:Create( "UIListLayout" , {
                    Parent = Items.Elements;
                    Padding = dim(0, 4);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });

                Items.ScrollingFrame = Library:Create( "ScrollingFrame" , {
                    Active = true;
                    ScrollingEnabled = true;
                    AutomaticCanvasSize = Enum.AutomaticSize.Y;
                    ZIndex = 2;
                    BorderSizePixel = 0;
                    CanvasSize = dim2(0, 0, 0, 0);
                    ScrollBarImageColor3 = themes.preset.accent;
                    MidImage = "rbxassetid://120496541810421";
                    BorderColor3 = rgb(0, 0, 0);
                    ScrollBarThickness = 0;
                    Parent = Items.Inline;
                    Size = dim2(1, -3, 1, -21);
                    TopImage = "rbxassetid://118750478739322";
                    Position = dim2(0, 0, 0, 23);
                    BottomImage = "rbxassetid://74268315755026";
                    BackgroundTransparency = 1;
                    BackgroundColor3 = rgb(255, 255, 255)
                });	Library:Themify(Items.ScrollingFrame, "accent", "ScrollBarImageColor3")
                
                Items.ScrollingLine = Library:Create( "Frame" , {
                    Visible = false;
                    BorderColor3 = rgb(0, 0, 0);
                    AnchorPoint = vec2(1, 0);
                    Name = "\0";
                    Position = dim2(1, -2, 0, 22);
                    Parent = Items.Inline;
                    Size = dim2(0, 4, 1, -18);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline
                });	Library:Themify(Items.ScrollingLine, "outline", "BackgroundColor3")
                
                Items.Elements:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    if Items.ScrollingFrame.AbsoluteSize.Y < Items.Elements.AbsoluteSize.Y then 
                        Items.ScrollingLine.Visible = true 
                        Library:Tween(Items.ScrollingFrame, {ScrollBarThickness = 2})
                        Library:Tween(Items.Elements, {Size = dim2(1, -14, 0, 0)})
                    else
                        Items.ScrollingLine.Visible = false
                        Library:Tween(Items.ScrollingFrame, {ScrollBarThickness = 0})
                        Library:Tween(Items.Elements, {Size = dim2(1, -10, 0, 0)})
                    end     
                end)
                
                Items.Elements.Parent = Items.ScrollingFrame
                Items.Elements.Position = dim2(0, 6, 0, 6);
            end;

            for _,tab in Cfg.Tabs do 
                local Data = {Items = {}}

                local SubItems = Data.Items; do 
                    -- Tab buttons 
                        SubItems.Button = Library:Create( "TextButton" , {
                            Parent = Items.Buttons;
                            Name = "\0";
                            ZIndex = 4;
                            Size = dim2(0, 0, 1, 0);
                            BorderColor3 = rgb(0, 0, 0);
                            BorderSizePixel = 0;
                            Text = "";
                            AutomaticSize = Enum.AutomaticSize.X;
                            AutoButtonColor = false;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });
                        
                        SubItems.Background = Library:Create( "TextLabel" , {
                            FontFace = Library.Font;
                            TextColor3 = themes.preset.text_color;
                            BorderColor3 = rgb(0, 0, 0);
                            Text = tab;
                            ZIndex = 4;
                            Parent = SubItems.Button;
                            Name = "\0";
                            BackgroundTransparency = Cfg.TabInfo and 0 or 1;
                            Size = dim2(0, 0, 1, 0);
                            BorderSizePixel = 0;
                            AutomaticSize = Enum.AutomaticSize.XY;
                            TextSize = 12;
                            BackgroundColor3 = themes.preset.tab_background
                        });	Library:Themify(SubItems.Background, "tab_background", "BackgroundColor3")
                        
                        SubItems.TextPadding = Library:Create( "UIPadding" , {
                            Parent = SubItems.Background;
                            PaddingRight = dim(0, 6);
                            PaddingLeft = dim(0, 5)
                        });
                        
                        Library:Create( "UIStroke" , {
                            Parent = SubItems.Background;
                            LineJoinMode = Enum.LineJoinMode.Miter
                        });
                        
                        SubItems.Fill = Library:Create( "Frame" , {
                            BorderColor3 = rgb(0, 0, 0);
                            AnchorPoint = vec2(0, 1);
                            Parent = SubItems.Button;
                            ZIndex = 5;
                            Name = "\0";
                            Position = dim2(0, 0, 1, 1);
                            Size = dim2(1, 0, 0, 1);
                            BackgroundTransparency = Cfg.TabInfo and 1 or 0;
                            BorderSizePixel = 0;
                            BackgroundColor3 = themes.preset.gradient
                        });	Library:Themify(SubItems.Fill, "gradient", "BackgroundColor3")
                        
                        local gradient = Library:Create( "UIGradient" , {
                            Rotation = 90;
                            Parent = SubItems.Button;
                            Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                        });  Library:SaveGradient(gradient, "Selected");
                        
                        SubItems.UIStroke = Library:Create( "UIStroke" , {
                            Color = themes.preset.outline;
                            LineJoinMode = Enum.LineJoinMode.Miter;
                            Parent = SubItems.Button;
                            ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                        });	Library:Themify(SubItems.UIStroke, "outline", "Color");
                    -- 
                        
                    -- Page directory  
                        SubItems.Elements = Library:Create( "Frame" , {
                            BorderColor3 = rgb(0, 0, 0);
                            Parent = Library.Other; -- SubItems.Inline
                            Name = "\0";
                            Visible = false;
                            BackgroundTransparency = 1;
                            Position = dim2(0, 6, 0, 26);
                            Size = dim2(1, 1, 0, 0);
                            BorderSizePixel = 0;
                            AutomaticSize = Enum.AutomaticSize.Y;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });	Library:Themify(SubItems.Elements, "text_outline", "BackgroundColor3")   

                        Library:Create( "UIListLayout" , {
                            Parent = SubItems.Elements;
                            Padding = dim(0, 4);
                            SortOrder = Enum.SortOrder.LayoutOrder
                        });
                    --
                end 

                function Data.OpenTab() 
                    local Cache = Cfg.TabInfo
                    
                    if Cache then
                        Items.Fade.BackgroundTransparency = 0 
                        Library:Tween(Items.Fade, {BackgroundTransparency = 1})
                        Library:Tween(Cache.Fill, {BackgroundTransparency = 1})
                        Library:Tween(Cache.Background, {BackgroundTransparency = 0})
                        
                        Cache.Elements.Visible = false
                        Cache.Elements.Parent = Library.Other
                    end

                    Library:Tween(SubItems.Fill, {BackgroundTransparency = 0})
                    Library:Tween(SubItems.Background, {BackgroundTransparency = 1})

                    SubItems.Elements.Parent = Items.Elements
                    SubItems.Elements.Visible = true
                    
                    Cfg.TabInfo = SubItems
                end
                
                SubItems.Button.MouseButton1Down:Connect(function()
                    Data.OpenTab()
                end)
    
                if not Cfg.TabInfo then
                    print("new tab")
                    SubItems.Fill.Size = dim2(1, -2, 0, 1);
                    SubItems.TextPadding.PaddingRight = dim(0, 8);
                    Data.OpenTab()
                end

                Cfg.Store[#Cfg.Store + 1] = setmetatable(Data, Library)
            end

            return unpack(Cfg.Store)
        end 
        
        function Library:Section(properties)
            local Cfg = {
                Name = properties.name or properties.Name or "Section"; 
                Side = properties.side or properties.Side or "Left";

                -- Fill settings 
                Size = properties.size or properties.Size or nil;
                
                -- Other
                Items = {};
            };
            
            local Items = Cfg.Items; do
                Items.Section = Library:Create( "Frame" , {
                    Parent = self.Items[Cfg.Side];
                    Name = "\0";
                    Size = dim2(1, 0, Cfg.Size or 0, -4);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Cfg.Size and Enum.AutomaticSize.None or Enum.AutomaticSize.Y;
                    BackgroundTransparency = 1
                });

                Items.Box = Library:Create( "Frame" , {
                    Parent = Items.Section;
                    Name = "\0";
                    Position = dim2(0, 0, 0, 7);
                    Size = dim2(1, 0, Cfg.Size and 1 or 0, Cfg.Size and -7 or 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Cfg.Size and Enum.AutomaticSize.None or Enum.AutomaticSize.Y;
                    BackgroundColor3 = themes.preset.outline
                });	Library:Themify(Items.Box, "outline", "BackgroundColor3")

                Items.Inline = Library:Create( "Frame" , {
                    Parent = Items.Box;
                    Size = dim2(1, -2, Cfg.Size and 1 or 0, 0);
                    Name = "\0";
                    Position = dim2(0, 1, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Cfg.Size and Enum.AutomaticSize.None or Enum.AutomaticSize.Y;
                    BackgroundColor3 = themes.preset.gradient
                });	Library:Themify(Items.Inline, "gradient", "BackgroundColor3")

                Items.Gradient = Library:Create( "Frame" , {
                    Parent = Items.Inline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 0, 16);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                local gradient = Library:Create( "UIGradient" , {
                    Rotation = 90;
                    Parent = Items.Gradient;
                    Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                }); Library:SaveGradient(gradient, "Selected");
                
                Items.Elements = Library:Create( "Frame" , {
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = Items.Inline;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 6, 0, 12);
                    Size = dim2(1, -12, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                if Cfg.Size then 
                    Items.ScrollingFrame = Library:Create( "ScrollingFrame" , {
                        Active = true;
                        ScrollingEnabled = true;
                        AutomaticCanvasSize = Enum.AutomaticSize.Y;
                        ZIndex = 2;
                        BorderSizePixel = 0;
                        CanvasSize = dim2(0, 0, 0, 0);
                        ScrollBarImageColor3 = themes.preset.accent;
                        MidImage = "rbxassetid://120496541810421";
                        BorderColor3 = rgb(0, 0, 0);
                        ScrollBarThickness = 0;
                        Parent = Items.Inline;
                        Size = dim2(1, -3, 1, -15);
                        TopImage = "rbxassetid://118750478739322";
                        Position = dim2(0, 0, 0, 12);
                        BottomImage = "rbxassetid://74268315755026";
                        BackgroundTransparency = 1;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });	Library:Themify(Items.ScrollingFrame, "accent", "ScrollBarImageColor3")
                    
                    Items.ScrollingLine = Library:Create( "Frame" , {
                        Visible = false;
                        BorderColor3 = rgb(0, 0, 0);
                        AnchorPoint = vec2(1, 0);
                        Name = "\0";
                        Position = dim2(1, -2, 0, 11);
                        Parent = Items.Inline;
                        Size = dim2(0, 4, 1, -13);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.ScrollingLine, "outline", "BackgroundColor3")
                    
                    Items.Elements:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                        if Items.ScrollingFrame.AbsoluteSize.Y < Items.Elements.AbsoluteSize.Y then 
                            Items.ScrollingLine.Visible = true 
                            Library:Tween(Items.ScrollingFrame, {ScrollBarThickness = 2})
                            Library:Tween(Items.Elements, {Size = dim2(1, -14, 0, 0)})
                        else
                            Items.ScrollingLine.Visible = false
                            Library:Tween(Items.ScrollingFrame, {ScrollBarThickness = 0})
                            Library:Tween(Items.Elements, {Size = dim2(1, -10, 0, 0)})
                        end     
                    end)

                    Items.Elements.Parent = Items.ScrollingFrame
                    Items.Elements.Position = dim2(0, 6, 0, 0);
                end 

                Library:Create( "UIListLayout" , {
                    Parent = Items.Elements;
                    Padding = dim(0, 4);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });
                
                Library:Create( "UIPadding" , {
                    PaddingBottom = dim(0, 5);
                    Parent = Items.Inline
                });
                
                local function piece(theme, px, py, w, h)
                    local line = Library:Create( "Frame" , {
                        Parent = Items.Section;
                        Name = "\0";
                        Position = dim2(0, px, 0, py);
                        Size = dim2(0, w, 0, h);
                        BorderSizePixel = 0;
                        ZIndex = 2;
                        BackgroundColor3 = themes.preset[theme]
                    });	Library:Themify(line, theme, "BackgroundColor3")

                    if theme == "accent" then
                        Library:Create( "UIGradient" , {
                            Rotation = 90;
                            Parent = line;
                            Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                        });
                    end

                    return line
                end

                piece("outline", 0, 6, 10, 1)
                piece("outline", 0, 7, 1, 2)
                piece("accent", 1, 7, 9, 2)
                Items.TopOutline = piece("outline", 0, 6, 0, 1)
                Items.Accent = piece("accent", 0, 7, 0, 2)
                local edge = piece("outline", 0, 7, 1, 2)
                edge.AnchorPoint, edge.Position = vec2(1, 0), dim2(1, 0, 0, 7)

                Items.UITitle = Library:Create( "TextLabel" , {
                    FontFace = Library.TitleFace;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = Cfg.Name;
                    Parent = Items.Section;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 13, 0, 1);
                    ZIndex = 2;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });	Library:Themify(Items.UITitle, "text_outline", "BackgroundColor3")
                
                Library:Create( "UIStroke" , {
                    Parent = Items.UITitle;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                local function fitLine()
                    local start = 13 + math.ceil(Items.UITitle.TextBounds.X) + 3
                    Items.TopOutline.Position = dim2(0, start, 0, 6)
                    Items.TopOutline.Size = dim2(1, -start, 0, 1)
                    Items.Accent.Position = dim2(0, start, 0, 7)
                    Items.Accent.Size = dim2(1, -start - 1, 0, 2)
                end
                Items.UITitle:GetPropertyChangedSignal("TextBounds"):Connect(fitLine)
                fitLine()

                Library:Create( "UIPadding" , {
                    PaddingBottom = dim(0, 1);
                    Parent = Items.Box
                });                
            end;

            return setmetatable(Cfg, Library)
        end  

        function Library:Toggle(properties) 
            local Cfg = {
                Name = properties.Name or "Toggle";
                Flag = properties.Flag or properties.Name or "Toggle";
                Enabled = properties.Default or false;
                Callback = properties.Callback or function() end;

                -- Sub / Group Section
                Folding = properties.Folding or false;
                Collapsable = properties.Collapsing or true;

                Items = {};
            }

            local Items = Cfg.Items; do 
                Items.Object = Library:Create( "TextButton" , {
                    FontFace = Library.Font;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    Parent = self.Items.GroupElements or self.Items.Elements;
                    BackgroundTransparency = 1;
                    Name = "\0";
                    Size = dim2(1, 0, 0, 11);
                    BorderSizePixel = 0;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });

                Items.Outline = Library:Create( "Frame" , {
                    Name = "\0";
                    Parent = Items.Object;
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 11, 0, 11);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline
                });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")

                Items.Accent = Library:Create( "Frame" , {
                    Parent = Items.Outline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.accent
                }); Library:Themify(Items.Accent, "accent", "BackgroundColor3")
                Library:Themify(Items.Accent, "inline", "BackgroundColor3")
                Items.Accent.BackgroundColor3 = themes.preset.inline 

                Library:Create( "UIGradient" , {
                    Rotation = 90;
                    Parent = Items.Accent;
                    Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                });

                Items.Name = Library:Create( "TextLabel" , {
                    FontFace = Library.Font;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = Cfg.Name;
                    Parent = Items.Object;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 15, 0, -2);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.Name;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });

                Items.Components = Library:Create( "Frame" , {
                    Parent = Items.Object;
                    Name = "\0";
                    Position = dim2(1, 0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 0, 1, 0);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIListLayout" , {
                    Parent = Items.Components;
                    FillDirection = Enum.FillDirection.Horizontal;
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    HorizontalAlignment = Enum.HorizontalAlignment.Right;
                    Padding = dim(0, 4)
                }); 

                if Cfg.Folding then 
                    -- Object
                        Items.ArrowHolder = Library:Create( "Frame" , {
                            Parent = Items.Components;
                            BackgroundTransparency = 1;
                            Name = "\0";
                            BorderColor3 = rgb(0, 0, 0);
                            Size = dim2(0, 7, 0, 7);
                            BorderSizePixel = 0;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });
                        
                        Items.Arrow = Library:Create( "ImageLabel" , {
                            ScaleType = Enum.ScaleType.Fit;
                            BorderColor3 = rgb(0, 0, 0);
                            Parent = Items.ArrowHolder;
                            Name = "\0";
                            ResampleMode = Enum.ResamplerMode.Pixelated;
                            BackgroundTransparency = 1;
                            Size = dim2(0, 7, 1, 7);
                            Image = "rbxassetid://108270041153906";
                            BorderSizePixel = 0;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });
                    --          
                    
                    -- Elements
                        Items.Group = Library:Create( "Frame" , {
                            LayoutOrder = 2;
                            BorderColor3 = rgb(0, 0, 0);
                            Parent = Library.Other;
                            Name = "\0";
                            Visible = false;
                            BackgroundTransparency = 1;
                            Position = dim2(0, 6, 0, 20);
                            Size = dim2(1, -12, 0, 0);
                            BorderSizePixel = 0;
                            AutomaticSize = Enum.AutomaticSize.Y;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });

                        Items.Fade = Library:Create( "Frame" , {
                            Parent = Items.Group;
                            Name = "\0";
                            BackgroundTransparency = 1;
                            Size = dim2(1, 12, 1, 0);
                            BorderColor3 = rgb(0, 0, 0);
                            ZIndex = 5;
                            BorderSizePixel = 0;
                            BackgroundColor3 = rgb(28,28,28)
                        });	Library:Themify(Items.Fade, "gradient", "BackgroundColor3")  
                        
                        Items.GroupElements = Library:Create( "Frame" , {
                            Parent = Items.Group;
                            Name = "\0";
                            BackgroundTransparency = 1;
                            Size = dim2(1, 12, 0, 0);
                            BorderColor3 = rgb(0, 0, 0);
                            BorderSizePixel = 0;
                            AutomaticSize = Enum.AutomaticSize.Y;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });
                        
                        Library:Create( "UIListLayout" , {
                            Parent = Items.GroupElements;
                            Padding = dim(0, 4);
                            SortOrder = Enum.SortOrder.LayoutOrder
                        });
                        
                        Library:Create( "UIPadding" , {
                            PaddingLeft = dim(0, 9);
                            Parent = Items.GroupElements
                        });
                        
                        Items.GroupLine = Library:Create( "Frame" , {
                            Parent = Items.Group;
                            Name = "\0";
                            Position = dim2(0, 2, 0, 0);
                            BorderColor3 = rgb(0, 0, 0);
                            Size = dim2(0, 3, 1, 0);
                            BorderSizePixel = 0;
                            BackgroundColor3 = themes.preset.outline
                        });	Library:Themify(Items.GroupLine, "outline", "BackgroundColor3")
                        
                        Library:Create( "UIGradient" , {
                            Rotation = 90;
                            Transparency = numseq{numkey(0, 1), numkey(0.05, 0), numkey(0.5, 0.018750011920928955), numkey(0.95, 0), numkey(1, 1)};
                            Parent = Items.GroupLine
                        });                
                    -- 
                end 
            end;
            
            function Cfg.Set(bool)
                Cfg.Callback(bool)

                Library:Tween(Items.Accent, {BackgroundColor3 = bool and themes.preset.accent or themes.preset.inline})
                
                Flags[Cfg.Flag] = bool
                
                if Cfg.Folding then
                    Items.Group.Visible = bool
                    Items.Group.Parent = bool and (self.Items.GroupElements or self.Items.Elements) or Library.Other
                    Items.Fade.BackgroundTransparency = 0
                    
                    Library:Tween(Items.Arrow or Items.Arrow, {Rotation = bool and 180 or 0})
                    Library:Tween(Items.Fade, {BackgroundTransparency = 1})
                end 
            end 
            
            Items.Object.MouseButton1Click:Connect(function()
                Cfg.Enabled = not Cfg.Enabled
                Cfg.Set(Cfg.Enabled)
            end)

            Cfg.Set(Cfg.Enabled)

            ConfigFlags[Cfg.Flag] = Cfg.Set

            return setmetatable(Cfg, Library)
        end 
        
        function Library:Slider(properties) 
            local Cfg = {
                Name = properties.Name,
                Suffix = properties.Suffix or "",
                Flag = properties.Flag or properties.Name or "Slider",
                Callback = properties.Callback or function() end, 

                -- Value Settings
                Min = properties.Min or 0,
                Max = properties.Max or 100,
                Intervals = properties.Decimal or 1,
                Value = properties.Default or 10, 

                -- Other
                Dragging = false,
                Items = {}
            } 

            local Items = Cfg.Items; do
                Items.Slider = Library:Create( "TextButton" , {
                    FontFace = Library.Font;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    Parent = self.Items.GroupElements or self.Items.Elements;
                    BackgroundTransparency = 1;
                    Name = "\0";
                    Size = dim2(1, 0, 0, 25);
                    BorderSizePixel = 0;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Items.Outline = Library:Create( "TextButton" , {
                    Parent = Items.Slider;
                    Text = "";
                    AutoButtonColor = false;
                    Name = "\0";
                    Position = dim2(0, 0, 0, 14);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 11);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline
                });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                
                Items.Track = Library:Create( "Frame" , {
                    Parent = Items.Outline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.inline
                });	Library:Themify(Items.Track, "inline", "BackgroundColor3")

                Items.Accent = Library:Create( "Frame" , {
                    Parent = Items.Outline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0.5, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.accent
                });	Library:Themify(Items.Accent, "accent", "BackgroundColor3")
                
                Library:Create( "UIGradient" , {
                    Rotation = 90;
                    Parent = Items.Accent;
                    Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                });
                
                Items.Value = Library:Create( "TextLabel" , {
                    LayoutOrder = -1;
                    FontFace = Library.Font;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "0.1";
                    Parent = Items.Outline;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 1, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.Value;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Library:Create( "UIPadding" , {
                    Parent = Items.Value;
                    PaddingTop = dim(0, -1)
                });
                
                Items.Name = Library:Create( "TextLabel" , {
                    FontFace = Library.Font;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = Cfg.Name;
                    Parent = Items.Slider;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 1, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.Name;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Items.Components = Library:Create( "Frame" , {
                    Parent = Items.Slider;
                    Name = "\0";
                    Position = dim2(1, 0, 0, 2);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 0, 0, 11);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIListLayout" , {
                    FillDirection = Enum.FillDirection.Horizontal;
                    HorizontalAlignment = Enum.HorizontalAlignment.Right;
                    Parent = Items.Components;
                    Padding = dim(0, 4);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });
                
                Items.Minus = Library:Create( "ImageButton" , {
                    ScaleType = Enum.ScaleType.Fit;
                    AutoButtonColor = false;
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = Items.Components;
                    Image = "rbxassetid://120056247050601";
                    BackgroundTransparency = 1;
                    Name = "\0";
                    Size = dim2(0, 7, 1, 0);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Items.Plus = Library:Create( "ImageButton" , {
                    ScaleType = Enum.ScaleType.Fit;
                    AutoButtonColor = false;
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = Items.Components;
                    Image = "rbxassetid://120458671764177";
                    BackgroundTransparency = 1;
                    Name = "\0";
                    Size = dim2(0, 7, 1, 0);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Items.Interval = Library:Create( "TextLabel" , {
                    LayoutOrder = -1;
                    FontFace = Library.Font;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = Cfg.Intervals;
                    Parent = Items.Components;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 1, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.Interval;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Library:Create( "UIPadding" , {
                    Parent = Items.Interval;
                    PaddingTop = dim(0, -1)
                });                          
            end 

            function Cfg.Set(value)
                Cfg.Value = math.clamp(Library:Round(value, Cfg.Intervals), Cfg.Min, Cfg.Max)

                Items.Accent.Size = dim2((Cfg.Value - Cfg.Min) / (Cfg.Max - Cfg.Min), Cfg.Value == Cfg.Min and 0 or -2, 1, -2)
                Items.Value.Text = tostring(Cfg.Value) .. Cfg.Suffix

                Flags[Cfg.Flag] = Cfg.Value
                Cfg.Callback(Flags[Cfg.Flag])
            end
            
            Items.Outline.MouseButton1Down:Connect(function()
                Cfg.Dragging = true 
            end)

            Items.Minus.MouseButton1Down:Connect(function()
                Cfg.Value -= Cfg.Intervals

                Cfg.Set(Cfg.Value)
            end)

            Items.Plus.MouseButton1Down:Connect(function()
                Cfg.Value += Cfg.Intervals

                Cfg.Set(Cfg.Value)
            end)

            Library:Connection(InputService.InputChanged, function(input)
                if Cfg.Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then 
                    local Size = (input.Position.X - Items.Outline.AbsolutePosition.X) / Items.Outline.AbsoluteSize.X
                    local Value = ((Cfg.Max - Cfg.Min) * Size) + Cfg.Min
                    Cfg.Set(Value)
                end
            end)

            Library:Connection(InputService.InputEnded, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Cfg.Dragging = false
                end 
            end)

            Cfg.Set(Cfg.Value)
            ConfigFlags[Cfg.Flag] = Cfg.Set

            return setmetatable(Cfg, Library)
        end 

        function Library:Dropdown(properties) 
            local Cfg = {
                Name = properties.Name or nil;
                Flag = properties.Flag or properties.Name or "Dropdown";
                Options = properties.Options or {""};
                Callback = properties.Callback or function() end;
                Multi = properties.Multi or false;
                Scrolling = properties.Scrolling or false;

                -- Ignore these 
                Open = false;
                OptionInstances = {};
                MultiItems = {};
                Items = {};
                Tweening = false;
                Ignore = properties.Ignore or false;
            }   

            Cfg.Default = properties.Default or (Cfg.Multi and {Cfg.Items[1]}) or Cfg.Items[1] or "None"
            Flags[Cfg.Flag] = Cfg.Default
            
            local Items = Cfg.Items; do 
                -- Element
                    Items.Dropdown = Library:Create( "TextButton" , {
                        FontFace = Library.Font;
                        TextColor3 = rgb(0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "";
                        Parent = self.Items.GroupElements or self.Items.Elements;
                        BackgroundTransparency = 1;
                        Name = "\0";
                        Size = dim2(1, 0, 0, 32);
                        BorderSizePixel = 0;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });

                    Items.Outline = Library:Create( "TextButton" , {
                        Parent = Items.Dropdown;
                        AutoButtonColor = false;
                        Text = "";
                        Name = "\0";
                        Position = dim2(0, 0, 0, 14);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 18);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")

                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.Outline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.Inline, "inline", "BackgroundColor3")

                    Items.Background = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });

                    Items.InnerText = Library:Create( "TextLabel" , {
                        FontFace = Library.Font;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "Closest";
                        Parent = Items.Background;
                        Name = "\0";
                        Size = dim2(0, 0, 1, 0);
                        BackgroundTransparency = 1;
                        Position = dim2(0, 3, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });

                    Library:Create( "UIStroke" , {
                        Parent = Items.InnerText;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });

                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Background;
                        Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                    }); Library:SaveGradient(gradient, "Selected");

                    Items.Icon = Library:Create( "TextLabel" , {
                        FontFace = Library.Font;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Text = Cfg.Multi and "..." or "-";
                        Parent = Items.Background;
                        Name = "\0";
                        AnchorPoint = vec2(1, 0);
                        Size = dim2(0, 0, 1, 0);
                        BackgroundTransparency = 1;
                        Position = dim2(1, -4, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });

                    Library:Create( "UIStroke" , {
                        Parent = Items.Icon;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });

                    Items.Name = Library:Create( "TextLabel" , {
                        FontFace = Library.Font;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Text = Cfg.Name;
                        Parent = Items.Dropdown;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Position = dim2(0, 1, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });

                    Library:Create( "UIStroke" , {
                        Parent = Items.Name;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });
                -- 
                
                -- Element Holder
                    Items.DropdownElements = Library:Create( "Frame" , {
                        Parent = Library.Other;
                        Size = dim2(0, 0, 0, 0);
                        Name = "\0";
                        Position = dim2(0.30000001192092896, 0, 0.5, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.Y;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.DropdownElements, "outline", "BackgroundColor3")
                    
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.DropdownElements;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                    
                    Items.DropdownHolder = Library:Create( "Frame" , {
                        Parent = Items.Inline;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.DropdownHolder;
                        Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                    }); Library:SaveGradient(gradient, "Selected");
                    
                    Library:Create( "UIListLayout" , {
                        Parent = Items.DropdownHolder;
                        SortOrder = Enum.SortOrder.LayoutOrder
                    });                
                -- 
            end 

            function Cfg.RenderOption(text)
                local Button = Library:Create( "TextButton" , {
                    FontFace = Library.Font;
                    TextColor3 = rgb(179, 179, 179);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = text;
                    Parent = Items.DropdownHolder;
                    Name = "\0";
                    ZIndex = 999;
                    Size = dim2(1, 0, 0, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Button;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Library:Create( "UIPadding" , {
                    PaddingTop = dim(0, 3);
                    PaddingBottom = dim(0, 3);
                    Parent = Button;
                    PaddingRight = dim(0, 3);
                    PaddingLeft = dim(0, 3)
                });          

                table.insert(Cfg.OptionInstances, Button)

                return Button
            end
            
            function Cfg.SetVisible(bool)
                if Library.OpenElement ~= Cfg then 
                    Library:CloseElement()
                end

                Items.DropdownElements.Position = dim2(0, Items.Outline.AbsolutePosition.X, 0, Items.Outline.AbsolutePosition.Y + 80)
				Items.DropdownElements.Size = dim_offset(Items.Outline.AbsoluteSize.X + 1, 0)
                Items.DropdownElements.Visible = bool 
                Items.DropdownElements.Parent = bool and Library.Items or Library.Other; 

                if not Cfg.Multi then 
                    Items.Icon.Text = bool and "+" or "-"
                end

                -- Cfg.Tween(bool)
                
                Library.OpenElement = Cfg
            end
            
            function Cfg.Set(value)
                local Selected = {}
                local IsTable = type(value) == "table"

                for _,option in Cfg.OptionInstances do 
                    if option.Text == value or (IsTable and table.find(value, option.Text)) then 
                        table.insert(Selected, option.Text)
                        Cfg.MultiItems = Selected
                        option.TextColor3 = themes.preset.text_color
                    else
                        option.TextColor3 = rgb(179, 179, 179)
                        option.BackgroundTransparency = 1
                    end
                end

                Items.InnerText.Text = if IsTable then table.concat(Selected, ", ") else Selected[1] or ""
                Flags[Cfg.Flag] = if IsTable then Selected else Selected[1]
                
                Cfg.Callback(Flags[Cfg.Flag]) 
            end
            
            function Cfg.RefreshOptions(options) 
                for _,option in Cfg.OptionInstances do 
                    option:Destroy() 
                end
                
                Cfg.OptionInstances = {} 

                for _,option in options do
                    local Button = Cfg.RenderOption(option)
                    
                    Button.MouseButton1Down:Connect(function()
                        if Cfg.Multi then 
                            local Selected = table.find(Cfg.MultiItems, Button.Text)
                            
                            if Selected then 
                                table.remove(Cfg.MultiItems, Selected)
                            else
                                table.insert(Cfg.MultiItems, Button.Text)
                            end
                            
                            Cfg.Set(Cfg.MultiItems) 				
                        else 
                            Cfg.SetVisible(false)
                            Cfg.Open = false
                            
                            Cfg.Set(Button.Text)
                        end
                    end)
                end
            end

            function Cfg.Tween(bool) 
                if Cfg.Tweening == true then 
                    return 
                end 

                Cfg.Tweening = true 

                if bool then 
                    Items.DropdownElements.Visible = true
                    Items.DropdownElements.Parent = Library.Items
                end

                local Children = Items.DropdownElements:GetDescendants()
                table.insert(Children, Items.DropdownElements)

                local Tween;
                for _,obj in Children do
                    local Index = Library:GetTransparency(obj)

                    if not Index then 
                        continue 
                    end

                    if type(Index) == "table" then
                        for _,prop in Index do
                            Tween = Library:Fade(obj, prop, bool, 0.1)
                        end
                    else
                        Tween = Library:Fade(obj, Index, bool, 0.1)
                    end
                end

                task.delay(0.09, function() 
                    Cfg.Tweening = false
                    Items.DropdownElements.Visible = bool
                    Items.DropdownElements.Parent = bool and Library.Items or Library.Other
                end)
            end

            Items.Outline.MouseButton1Click:Connect(function()
                Cfg.Open = not Cfg.Open 

                Cfg.SetVisible(Cfg.Open)
            end)

            Library:Connection(InputService.InputBegan, function(input, game_event)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    print("clicked")
                    if (Items.DropdownElements.Visible) and not Library:Hovering({Items.DropdownElements, Items.Dropdown}) then
                        Cfg.SetVisible(false)
                        Cfg.Open = false
                    end 
                end 
            end)

            Flags[Cfg.Flag] = {} 
            ConfigFlags[Cfg.Flag] = Cfg.Set
            
            Cfg.RefreshOptions(Cfg.Options)
            Cfg.Set(Cfg.Default)
                
            return setmetatable(Cfg, Library)
        end

        function Library:Label(properties)
            local Cfg = {
                Name = properties.Name or "Label",

                -- Other
                Items = {};
            }

            local Items = Cfg.Items; do 
                Items.Label = Library:Create( "TextButton" , {
                    LayoutOrder = 1;
                    FontFace = Library.Font;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    Parent = self.Items.Elements;
                    BackgroundTransparency = 1;
                    Name = "\0";
                    Size = dim2(1, 0, 0, 11);
                    BorderSizePixel = 0;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Items.Name = Library:Create( "TextLabel" , {
                    FontFace = Library.Font;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = Cfg.Name;
                    Parent = Items.Label;
                    BackgroundTransparency = 1;
                    Name = "\0";
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.Name;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Items.Components = Library:Create( "Frame" , {
                    Parent = Items.Label;
                    Name = "\0";
                    Position = dim2(1, 0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 0, 1, 0);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIListLayout" , {
                    Parent = Items.Components;
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    HorizontalAlignment = Enum.HorizontalAlignment.Right
                });                
            end 

            function Cfg.Set(Text)
                Items.Name.Text = Text
            end 

            return setmetatable(Cfg, Library)
        end
        
        function Library:Colorpicker(properties) 
            local Cfg = {
                Name = properties.Name or "Color", 
                Flag = properties.Flag or properties.Name or "Colorpicker",
                Callback = properties.Callback or function() end,

                Color = properties.Color or color(1, 1, 1), -- Default to white color if not provided
                Alpha = properties.Alpha or properties.Transparency or 0,
                
                -- Other
                Open = false;
                Mode = properties.Mode or "Animation";
                Items = {};
            }

            local Picker = self:Keypicker(Cfg)

            local Items = Picker.Items; do
                Cfg.Items = Items
                Cfg.Set = Picker.Set
            end;
            
            Cfg.Set(Cfg.Color, Cfg.Alpha)
            ConfigFlags[Cfg.Flag] = Cfg.Set

            return setmetatable(Cfg, Library)
        end 

        function Library:Textbox(properties) 
            local Cfg = {
                Name = properties.Name or "TextBox",
                PlaceHolder = properties.PlaceHolder or properties.PlaceHolderText or properties.Holder or properties.HolderText or "Type here...",
                Default = properties.Default or "",
                Flag = properties.Flag or properties.Name or "TextBox",
                Callback = properties.Callback or function() end,
                
                Items = {};
            }

            Flags[Cfg.Flag] = Cfg.default

            local Items = Cfg.Items; do 
                Items.Textbox = Library:Create( "TextButton" , {
                    FontFace = Library.Font;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    Parent = self.Items.GroupElements or self.Items.Elements;
                    BackgroundTransparency = 1;
                    Name = "\0";
                    Size = dim2(1, 0, 0, 32);
                    BorderSizePixel = 0;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Items.Outline = Library:Create( "Frame" , {
                    Parent = Items.Textbox;
                    Name = "\0";
                    Position = dim2(0, 0, 0, 14);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 18);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline
                });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                
                Items.Inline = Library:Create( "Frame" , {
                    Parent = Items.Outline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.inline
                });	Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                
                Items.Background = Library:Create( "Frame" , {
                    Parent = Items.Inline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                local gradient = Library:Create( "UIGradient" , {
                    Rotation = 90;
                    Parent = Items.Background;
                    Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                }); Library:SaveGradient(gradient, "Selected");
                
                Items.Input = Library:Create( "TextBox" , {
                    FontFace = Library.Font;
                    ClearTextOnFocus = false;
                    Active = false;
                    Selectable = false;
                    PlaceholderColor3 = themes.preset.text_color;
                    PlaceholderText = "Hi!";
                    TextSize = 12;
                    TextTruncate = Enum.TextTruncate.AtEnd;
                    Size = dim2(1, 0, 1, 0);
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = Cfg.Default;
                    Parent = Items.Background;
                    TextXAlignment= Enum.TextXAlignment.Left;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 3, 0, 0);
                    CursorPosition = -1;
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.Input;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });
                
                Items.Name = Library:Create( "TextLabel" , {
                    FontFace = Library.Font;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = Cfg.Name;
                    Parent = Items.Textbox;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 1, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.Name;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });                
            end 
            
            function Cfg.Set(text) 
                Flags[Cfg.Flag] = text

                Items.Input.Text = text

                Cfg.Callback(text)
            end 
            
            Items.Input:GetPropertyChangedSignal("Text"):Connect(function()
                Cfg.Set(Items.Input.Text) 
            end) 

            if Cfg.Default then 
                Cfg.Set(Cfg.Default) 
            end

            ConfigFlags[Cfg.Flag] = Cfg.Set

            return setmetatable(Cfg, Library)
        end

        function Library:Keybind(properties) 
            local Cfg = {
                Flag = properties.Flag or properties.Name;
                Callback = properties.Callback or function() end;
                Name = properties.Name or nil; 

                Key = properties.Key or nil;
                Mode = properties.Mode or "Toggle";
                Active = properties.Default or false; 
                
                Show = properties.ShowInList or true;

                Open = false;
                Binding;
                Ignore = false;

                Items = {}
            }

            Flags[Cfg.Flag] = {
                Mode = Cfg.Mode,
                Key = Cfg.Key, 
                Active = Cfg.Active
            }

            local Items = Cfg.Items; do 
                -- Component
                    Items.KeybindOutline = Library:Create( "TextButton" , {
                        Parent = self.Items.Components;
                        AutoButtonColor = false;
                        Text = "";
                        Name = "\0";
                        Size = dim2(0, 10, 0, 11);
                        BorderColor3 = rgb(0, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.X;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.KeybindOutline, "inline", "BackgroundColor3")
                    
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.KeybindOutline;
                        Size = dim2(1, -2, 1, -2);
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.X;
                        BackgroundColor3 = themes.preset.background
                    });	Library:Themify(Items.Inline, "background", "BackgroundColor3")
                    
                    Items.Key = Library:Create( "TextLabel" , {
                        FontFace = Library.Font;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "MB2";
                        Parent = Items.Inline;
                        BackgroundTransparency = 1;
                        Name = "\0";
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIStroke" , {
                        Parent = Items.Key;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });
                    
                    Library:Create( "UIPadding" , {
                        Parent = Items.Key;
                        PaddingTop = dim(0, -2);
                        PaddingRight = dim(0, 2);
                        PaddingLeft = dim(0, 4)
                    });
                    
                    Library:Create( "UIPadding" , {
                        PaddingRight = dim(0, 2);
                        Parent = Items.KeybindOutline
                    });                  
                -- 
                
                -- Mode Holder
                    Items.ModeHolder = Library:Create( "Frame" , {
                        Parent = Library.Items;
                        Size = dim2(0, 150, 0, 44);
                        Name = "\0";
                        BorderColor3 = rgb(0, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        BackgroundColor3 = themes.preset.inline
                    });	Library:Themify(Items.ModeHolder, "inline", "BackgroundColor3")
                    
                    Items.UIStroke = Library:Create( "UIStroke" , {
                        Color = themes.preset.outline;
                        LineJoinMode = Enum.LineJoinMode.Miter;
                        Parent = Items.ModeHolder
                    });	Library:Themify(Items.UIStroke, "outline", "Color")
                    
                    Items.Inline = Library:Create( "Frame" , {
                        Parent = Items.ModeHolder;
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Inline;
                        Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                    }); Library:SaveGradient(gradient, "Selected");
                    
                    Items.Elements = Library:Create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = Items.Inline;
                        AnchorPoint = vec2(0, 0.5);
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Position = dim2(0, 5, 0.5, 0);
                        Size = dim2(1, -10, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.Y;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Library:Create( "UIListLayout" , {
                        Parent = Items.Elements;
                        Padding = dim(0, 4);
                        SortOrder = Enum.SortOrder.LayoutOrder
                    });
                    
                    Items.Accent = Library:Create( "Frame" , {
                        Name = "\0";
                        Parent = Items.ModeHolder;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.accent
                    });	Library:Themify(Items.Accent, "accent", "BackgroundColor3")
                    
                    Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Accent;
                        Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(158, 158, 158))}
                    });
                    
                    Items.Outline = Library:Create( "Frame" , {
                        Parent = Items.ModeHolder;
                        Name = "\0";
                        Position = dim2(0, 0, 0, 2);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 0, 1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = themes.preset.outline
                    });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                    
                    Items.Fade = Library:Create( "Frame" , {
                        Parent = Items.ModeHolder;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    local gradient = Library:Create( "UIGradient" , {
                        Rotation = 90;
                        Parent = Items.Fade;
                        Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                    }); Library:SaveGradient(gradient, "Selected");

                    Items.Dropdown = setmetatable(Cfg, Library):Dropdown({Name = "Mode", Options = {"Hold", "Toggle", "Always"}, Flag = Cfg.Flag .. "OPTION_SETTINGS", Callback = function(options)
                        if Cfg.Set then 
                            Cfg.Set(options)
                        end
                    end})
                --
                
                if Cfg.Show then
                    Items.Keybinds = Library:Create( "TextLabel" , {
                        FontFace = Library.Font;
                        TextColor3 = themes.preset.text_color;
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = Library.KeybindParent;
                        Name = "\0";
                        AutomaticSize = Enum.AutomaticSize.XY;
                        BackgroundTransparency = 1;
                        BorderSizePixel = 0;
                        RichText = true;
                        Visible = false;
                        ZIndex = 2;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    Items.KeybindsStroke = Library:Create( "UIStroke" , {
                        Parent = Items.Keybinds;
                        LineJoinMode = Enum.LineJoinMode.Miter
                    });                    
                end 
            end 

            function Cfg.SetMode(mode) 
                Cfg.Mode = mode 

                if mode == "Always" then
                    Cfg.Set(true)
                elseif mode == "Hold" then
                    Cfg.Set(false)
                end

                Flags[Cfg.Flag].Mode = mode
            end

            function Cfg.Set(input)
                if type(input) == "boolean" then 
                    Cfg.Active = input

                    if Cfg.Mode == "Always" then 
                        Cfg.Active = true
                    end
                elseif tostring(input):find("Enum") then 
                    input = input.Name == "Escape" and "NONE" or input
                    
                    Cfg.Key = input or "NONE"	
                elseif table.find({"Toggle", "Hold", "Always"}, input) then 
                    if input == "Always" then 
                        Cfg.Active = true 
                    end 

                    Cfg.Mode = input
                    Cfg.SetMode(Cfg.Mode) 
                elseif type(input) == "table" then
                    input.Key = type(input.Key) == "string" and input.Key ~= "NONE" and Library:ConvertEnum(input.key) or input.Key
                    input.Key = input.Key == Enum.KeyCode.Escape and "NONE" or input.Key

                    Cfg.Key = input.Key or "NONE"
                    Cfg.Mode = input.Mode or "Toggle"

                    if input.Active then
                        Cfg.Active = input.Active
                    end

                    Cfg.SetMode(Cfg.Mode) 
                end 

                Cfg.Callback(Cfg.Active)

                local text = (tostring(Cfg.Key) ~= "Enums" and (Keys[Cfg.Key] or tostring(Cfg.Key):gsub("Enum.", "")) or nil)
                local __text = text and tostring(text):gsub("KeyCode.", ""):gsub("UserInputType.", "")

                Items.Key.Text = __text

                if Items.Keybinds then
                    Items.Keybinds.TextTransparency = 1
                    Library:Tween(Items.Keybinds, {TextTransparency = 0})

                    Items.KeybindsStroke.Transparency = 1
                    Library:Tween(Items.KeybindsStroke, {Transparency = 0})

                    Items.Keybinds.Visible = Cfg.Active
                    Items.Keybinds.Text = string.format("[%s]: %s", __text, Cfg.Name or Cfg.Flag or "Key")
                end 

                Flags[Cfg.Flag] = {
                    mode = Cfg.Mode,
                    key = Cfg.Key, 
                    active = Cfg.Active
                }
            end

            function Cfg.SetVisible(bool)
                Items.Fade.BackgroundTransparency = 0
                Library:Tween(Items.Fade, {BackgroundTransparency = 1})

                Items.ModeHolder.Visible = bool 
                Items.ModeHolder.Position = dim2(0, Items.KeybindOutline.AbsolutePosition.X + 2, 0, Items.KeybindOutline.AbsolutePosition.Y + 74)
            end

            Items.KeybindOutline.MouseButton1Down:Connect(function()
                task.wait()
                Items.Key.Text = "..."	

                Cfg.Binding = Library:Connection(InputService.InputBegan, function(keycode, game_event)  
                    Cfg.Set(keycode.KeyCode ~= Enum.KeyCode.Unknown and keycode.KeyCode or keycode.UserInputType)
                    
                    Cfg.Binding:Disconnect() 
                    Cfg.Binding = nil
                end)
            end)

            Items.KeybindOutline.MouseButton2Down:Connect(function()
                Cfg.Open = not Cfg.Open 

                Cfg.SetVisible(Cfg.Open)
            end)

            Library:Connection(InputService.InputBegan, function(input, game_event) 
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    if (Items.Dropdown.Items.DropdownElements.Visible and Items.ModeHolder.Visible) and not (Library:Hovering(Items.Dropdown.Items.DropdownElements) or Library:Hovering(Items.ModeHolder)) then 
                        Items.Dropdown.SetVisible(false)
                        Items.Dropdown.Visible = false

                        Cfg.SetVisible(false)
                        Cfg.Open = false;
                    end 
                end 
                
                if not game_event then
                    local selected_key = input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode or input.UserInputType

                    if selected_key == Cfg.Key then 
                        if Cfg.Mode == "Toggle" then 
                            Cfg.Active = not Cfg.Active
                            Cfg.Set(Cfg.Active)
                        elseif Cfg.Mode == "Hold" then 
                            Cfg.Set(true)
                        end
                    end
                end
            end)    

            Library:Connection(InputService.InputEnded, function(input, game_event) 
                if game_event then 
                    return 
                end 

                local selected_key = input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode or input.UserInputType
    
                if selected_key == Cfg.Key then
                    if Cfg.Mode == "Hold" then 
                        Cfg.Set(false)
                    end
                end
            end)
            
            Cfg.Set({Mode = Cfg.Mode, Active = Cfg.Active, Key = Cfg.Key})           
            ConfigFlags[Cfg.Flag] = Cfg.Set
            Items.Dropdown.Set(Cfg.Mode)

            return setmetatable(Cfg, Library)
        end
        
        function Library:Button(properties) 
            local Cfg = {
                Name = properties.Name or "TextBox",
                Callback = properties.Callback or function() end,
                 
                -- Other
                Items = {};
            }
            
            local Items = Cfg.Items; do 
                Items.Button = Library:Create( "TextButton" , {
                    FontFace = Library.Font;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    Parent = self.Items.GroupElements or self.Items.Elements;
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Items.Outline = Library:Create( "Frame" , {
                    Name = "\0";
                    Parent = Items.Button;
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 18);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.outline
                });	Library:Themify(Items.Outline, "outline", "BackgroundColor3")
                
                Items.Inline = Library:Create( "Frame" , {
                    Parent = Items.Outline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.inline
                });	Library:Themify(Items.Inline, "inline", "BackgroundColor3")
                
                Items.Background = Library:Create( "Frame" , {
                    Parent = Items.Inline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Shade(Items.Background, "inline", 165, 240)
                
                Items.Name = Library:Create( "TextLabel" , {
                    FontFace = Library.Font;
                    TextColor3 = themes.preset.text_color;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = Cfg.Name;
                    Parent = Items.Background;
                    Name = "\0";
                    Size = dim2(1, 0, 1, 0);
                    BackgroundTransparency = 1;
                    Position = dim2(0, 3, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIStroke" , {
                    Parent = Items.Name;
                    LineJoinMode = Enum.LineJoinMode.Miter
                });                                  
            end 

            Items.Button.MouseButton1Click:Connect(function()
                Items.Name.TextColor3 = rgb(255, 255, 255)
                Library:Tween(Items.Name, {TextColor3 = themes.preset.text_color})
                
                Cfg.Callback()
            end)
            
            return setmetatable(Cfg, Library)
        end

        function Library:Configs(window) 
            local Text;
            local ConfigText; 

            local Tab = window:Tab({Name = "Settings"})
            local Subs = Library:SubTabs(Tab)
            local ConfigsTab, MenuTab, ThemeTab = Subs:Tab({Name = "Configs"}), Subs:Tab({Name = "Menu"}), Subs:Tab({Name = "Theme"})
            Library.SettingsMenuTab = MenuTab

            local Section = ConfigsTab:Section({Name = "Configs", Side = "Left"})
            ConfigHolder = Section:Dropdown({Name = "Configs", Options = {"Report", "This", "Error", "To", "Finobe"}, Callback = function(option) if Text then Text.Set(option) end end, Flag = "config_Name_list"}); Library:UpdateConfigList()
            window.Tweening = true
            Text = Section:Textbox({Name = "Config Name:", Flag = "config_Name_text", Callback = function(text)
                ConfigText = text
            end})
            window.Tweening = false
            Section:Button({Name = "Save", Callback = function() 
                writefile(Library.Directory .. "/configs/" .. ConfigText .. ".cfg", Library:GetConfig())
                Library:UpdateConfigList()
                Notifications:Create({Name = "Saved Config (" ..  Library.Directory .. "/configs/" .. ConfigText .. ".cfg" .. ")"}) 
            end})

            Section:Button({Name = "Load", Callback = function() 
                Library:LoadConfig(readfile(Library.Directory .. "/configs/" .. ConfigText .. ".cfg"))  
                Library:UpdateConfigList() 
                Notifications:Create({Name = "Loaded Config (" ..  Library.Directory .. "/configs/" .. ConfigText .. ".cfg" .. ")"}) 
            end})

            Section:Button({Name = "Delete", Callback = function() 
                delfile(Library.Directory .. "/configs/" .. ConfigText .. ".cfg")  
                Library:UpdateConfigList() 
                Notifications:Create({Name = "Deleted Config (" ..  Library.Directory .. "/configs/" .. ConfigText .. ".cfg" .. ")"}) 
            end})

            window.Tweening = true
            Section:Label({Name = "Menu Bind"}):Keybind({Name = "Menu Bind", ShowInList = false, Key = Enum.KeyCode.RightShift, Callback = function(bool) 
                if window.Tweening then
                    return 
                end 

                window.ToggleMenu(bool) 
            end, Default = true})

            delay(2, function() window.Tweening = false end)

            local Section = MenuTab:Section({Name = "Menu", Side = "Left"})
            Section:Toggle({Name = "Watermark", Flag = "Watermark", Default = true, Callback = window.ToggleWatermark})
            Section:Toggle({Name = "Keybind List", Flag = "KeybindList", Default = true, Callback = window.ToggleKeybindList})
            Section:Toggle({Name = "Toggle Status", Flag = "Status", Callback = window.ToggleStatus})
            Section:Textbox({Name = "Custom Menu Name", Callback = window.ChangeTitle, Default = window.Name, Placeholder = "Title name here..."})
            Section:Textbox({Name = "Custom Watermark Name", Callback = window.ChangeWatermarkTitle, Default = window.Name .. ".lua", Placeholder = "Title name here..."})
            Section:Dropdown({Name = "Tweening Style", Options = {"Linear", "Sine", "Back", "Quad", "Quart", "Quint", "Bounce", "Elastic", "Exponential", "Circular", "Cubic"}, Flag = "LibraryEasingStyle", Default = "Quint", Callback = function(Option)
                Library.EasingStyle = Enum.EasingStyle[Option]
            end});
            Section:Slider({Name = "Tweening Speed", Min = 0, Max = 10, Decimal = 0.01, Suffix = "s", Default = 0.25, Flag = "TweeningSpeed", Callback = function(int)
                Library.TweeningSpeed = int
            end})

            Section = ThemeTab:Section({Name = "Theme", Side = "Left"})
            Section:Label({Name = "Inline"}):Colorpicker({Flag = "Inline", Callback = function(color, alpha) 
                Library:RefreshTheme("inline", color) 

                for _,seq in themes.gradients.Selected do 
                    seq.Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                end 
            end, Color = themes.preset.inline})

            Section:Label({Name = "Gradient"}):Colorpicker({Flag = "Gradient", Callback = function(color, alpha) 
                Library:RefreshTheme("gradient", color)

                for _,seq in themes.gradients.Selected do 
                    seq.Color = rgbseq{rgbkey(0, themes.preset.inline), rgbkey(1, themes.preset.gradient)}
                end

                for _,seq in themes.gradients.Deselected do 
                    seq.Color = rgbseq{rgbkey(0, themes.preset.gradient), rgbkey(1, themes.preset.background)}
                end
            end, Color = themes.preset.gradient})
            
            Section:Label({Name = "Outline"}):Colorpicker({Flag = "Outline", Callback = function(color, alpha) 
                Library:RefreshTheme("outline", color) 
            end, Color = themes.preset.outline})
            
            Section:Label({Name = "Accent"}):Colorpicker({Flag = "Accent", Callback = function(color, alpha) 
                Library:RefreshTheme("accent", color) 
            end, Color = themes.preset.accent})
            
            Section:Label({Name = "Background"}):Colorpicker({Flag = "Background", Callback = function(color, alpha) 
                Library:RefreshTheme("background", color) 

                for _,seq in themes.gradients.Deselected do 
                    seq.Color = rgbseq{rgbkey(0, themes.preset.gradient), rgbkey(1, themes.preset.background)}
                end
            end, Color = themes.preset.background})
            
            Section:Label({Name = "Text Color"}):Colorpicker({Flag = "Text Color", Callback = function(color, alpha) 
                Library:RefreshTheme("text_color", color) 
            end, Color = themes.preset.text_color})
            
            Section:Label({Name = "Text Outline"}):Colorpicker({Flag = "Text Outline", Callback = function(color, alpha) 
                Library:RefreshTheme("text_outline", color) 
            end, Color = themes.preset.text_outline})
            
            Section:Label({Name = "Background"}):Colorpicker({Flag = "Background", Callback = function(color, alpha) 
                Library:RefreshTheme("tab_background", color) 
            end, Color = themes.preset.tab_background})
            
            

        end
    --

    -- Notification Library
        -- IGNORE: , TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
        function Notifications:RefreshNotifications() 
            local offset = 50
            
            for i, v in Notifications.Notifs do
                local Position = vec2(20, offset)
                Library:Tween(v, {Position = dim_offset(Position.X, Position.Y)})
                offset += (v.AbsoluteSize.Y + 10)
            end

            return offset
        end
        
        function Notifications:FadeNotifs(path, is_fading)
            local fading = is_fading and 1 or 0 
            
            Library:Tween(path, {BackgroundTransparency = fading})

            for _, instance in path:GetDescendants() do 
                if not instance:IsA("GuiObject") then 
                    if instance:IsA("UIStroke") then
                        Library:Tween(instance, {Transparency = fading})
                    end
        
                    continue
                end 
        
                if instance:IsA("TextLabel") then
                    Library:Tween(instance, {TextTransparency = fading})
                elseif instance:IsA("Frame") then
                    Library:Tween(instance, {BackgroundTransparency = instance.Transparency and 0.6 and is_fading and 1 or 0.6})
                end
            end
        end 
        
        function Notifications:Create(properties)
            local Cfg = {
                Name = properties.Name or "This is a title!";
                Lifetime = properties.LifeTime or 3;
                
                Items = {};
                outline;
            }

            local Items = Cfg.Items; do 
                Items.Outline = Library:Create( "Frame" , {
                    Parent = Library.Items;
                    Size = dim2(0, 0, 0, 18);
                    Name = "\0";
                    AnchorPoint = vec2(1, 0);
                    Position = dim2(0, 7, 0, 46);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    BackgroundColor3 = rgb(36, 36, 36)
                });
                
                Items.Inline = Library:Create( "Frame" , {
                    Parent = Items.Outline;
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    BackgroundColor3 = rgb(4, 4, 4)
                });
                
                Library:Create( "UIPadding" , {
                    PaddingTop = dim(0, 7);
                    PaddingBottom = dim(0, 6);
                    Parent = Items.Inline;
                    PaddingRight = dim(0, 8);
                    PaddingLeft = dim(0, 4)
                });
                
                Items.Text = Library:Create( "TextLabel" , {
                    FontFace = Library.Font;
                    Parent = Items.Inline;
                    TextColor3 = rgb(255, 255, 255);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = Cfg.Name;
                    Name = "\0";
                    AutomaticSize = Enum.AutomaticSize.XY;
                    Size = dim2(1, -4, 1, 0);
                    Position = dim2(0, 4, 0, -2);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    ZIndex = 2;
                    TextSize = 12;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                Library:Create( "UIPadding" , {
                    PaddingBottom = dim(0, 1);
                    PaddingRight = dim(0, 1);
                    Parent = Items.Outline
                });
                
                Items.AccentLine = Library:Create( "Frame" , {
                    Parent = Items.Outline;
                    Name = "\0";
                    Position = dim2(0, 2, 1, -1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -1, 0, 1);
                    BorderSizePixel = 0;
                    ZIndex = 100;
                    BackgroundColor3 = themes.preset.accent
                });	Library:Themify(Items.AccentLine, "accent", "BackgroundColor3")
                
                Items.Accent = Library:Create( "Frame" , {
                    Parent = Items.Outline;
                    Name = "\0";
                    ZIndex = 100;
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 1, 1, -1);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.accent
                });	Library:Themify(Items.Accent, "accent", "BackgroundColor3")                    
            end 
            
            local index = #Notifications.Notifs + 1
            Notifications.Notifs[index] = Items.Outline

            -- Notifications:FadeNotifs(Items.Outline, false)
            
            local offset = Notifications:RefreshNotifications()

            Items.Outline.Position = dim_offset(20, offset)

            Library:Tween(Items.Outline, {AnchorPoint = vec2(0, 0)})
            Library:Tween(Items.AccentLine, {Size = dim2(0, -2, 0, 1)}, TweenInfo.new(Cfg.Lifetime, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut, 0, false, 0))

            print(Items.AccentLine.BackgroundTransparency)
            task.spawn(function()
                task.wait(Cfg.Lifetime)
                Notifications.Notifs[index] = nil
                Notifications:FadeNotifs(Items.Outline, true)
                Library:Tween(Items.Outline, {AnchorPoint = vec2(1, 0)})
                task.wait(1)
                Items.Outline:Destroy() 
            end)
        end
    --
-- 

do
    local Core = Library
    local RawToggle, RawSlider, RawDropdown, RawLabel = Core.Toggle, Core.Slider, Core.Dropdown, Core.Label
    local RawColorpicker, RawTextbox, RawKeybind, RawButton = Core.Colorpicker, Core.Textbox, Core.Keybind, Core.Button
    local RawSection, RawWindow, RawConfigs, RawUnload = Core.Section, Core.Window, Core.Configs, Core.Unload

    local counter = 0
    local function flagOf(d)
        if d.Flag or d.flag then return d.Flag or d.flag end
        counter += 1
        return "compat_" .. counter
    end

    local function track(parent, build)
        local before = {}
        if parent then
            for _, c in parent:GetChildren() do before[c] = true end
        end
        local raw = build()
        local added = {}
        if parent then
            for _, c in parent:GetChildren() do
                if not before[c] and c:IsA("GuiObject") then added[#added + 1] = c end
            end
        end
        return raw, added
    end

    local function visibility(obj, added)
        function obj:SetVisibility(bool)
            for _, c in added do c.Visible = bool and true or false end
        end
        return obj
    end

    local function addColorpicker(owner, d)
        local flag = flagOf(d)
        local raw = RawColorpicker(owner, {
            Name = d.Name or "Color", Flag = flag, Mode = "Keypicker",
            Color = d.Default, Alpha = d.Alpha or 0, Callback = d.Callback,
        })
        return {
            Set = function(_, c, a) raw.Set(c, a) end,
            Get = function() return Core.Flags[flag] end,
        }
    end

    local function addKeybind(owner, d)
        local mode = d.Mode == "Always On" and "Always" or d.Mode or "Toggle"
        local userCallback = d.Callback or function() end
        local raw = RawKeybind(owner, {
            Name = d.Name, Flag = flagOf(d), Mode = mode, Key = d.Default,
            Default = false, Callback = userCallback,
        })
        local kb = {}
        setmetatable(kb, {
            __index = function(_, k)
                if k == "Toggled" then return raw.Active end
                if k == "Mode" then return raw.Mode == "Always" and "Always On" or raw.Mode end
                if k == "Key" then return raw.Key end
            end,
            __newindex = function(t, k, v)
                if k == "Toggled" then raw.Active = v else rawset(t, k, v) end
            end,
        })
        function kb:Press(bool) raw.Set(bool and true or false) end
        function kb:Set(value) raw.Set(value) end
        return kb
    end

    function Core:SubTabs(tab)
        local page = tab.Items.Page
        for _, c in page:GetChildren() do c:Destroy() end
        page.Position, page.Size = UDim2.fromOffset(2, 2), UDim2.new(1, -4, 1, -4)

        local function frame(parent, props)
            props.Parent = parent
            props.BorderSizePixel = 0
            return Core:Create("Frame", props)
        end
        local function fade(instance)
            local g = Core:Create("UIGradient", {
                Parent = instance, Rotation = 90,
                Color = ColorSequence.new(themes.preset.gradient, themes.preset.background),
            })
            Core:SaveGradient(g, "Deselected")
        end

        local holder = frame(page, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
        local strip = frame(holder, { Position = UDim2.fromOffset(-2, 0), Size = UDim2.new(1, 4, 0, 22), BackgroundTransparency = 1 })
        local backdrop = frame(strip, {
            Position = UDim2.fromOffset(0, 1), Size = UDim2.new(1, 0, 1, -1), ZIndex = 0,
            BackgroundColor3 = Color3.new(1, 1, 1),
        })
        fade(backdrop)
        local buttons = frame(strip, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -1) })
        Core:Create("UIListLayout", {
            Parent = buttons, FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, -1),
        })
        Core:Create("UIPadding", { Parent = buttons, PaddingTop = UDim.new(0, 1) })
        local line = frame(strip, {
            Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 2, BackgroundColor3 = themes.preset.outline,
        })
        Core:Themify(line, "outline", "BackgroundColor3")

        local pages = frame(holder, {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 23), Size = UDim2.new(1, 0, 1, -23),
        })
        local cover = frame(pages, {
            BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5,
            BackgroundColor3 = themes.preset.background,
        })
        Core:Themify(cover, "background", "BackgroundColor3")
        local coverTop = frame(cover, {
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), ZIndex = 5, BackgroundColor3 = themes.preset.background,
        })
        Core:Themify(coverTop, "background", "BackgroundColor3")

        local mini = { Items = { Buttons = buttons, PageHolder = pages, Fade = cover, FadeGradient = coverTop } }
        local group = {}
        function group:Tab(props)
            props.Base = "background"
            local t = Core.Tab(mini, props)
            Core:Themify(t.Items.Fill, "background", "BackgroundColor3")
            t.Items.Fill.BackgroundColor3 = themes.preset.background
            for index, side in { "Left", "Right" } do
                local old = t.Items[side]
                local column = Core:Create("ScrollingFrame", {
                    Parent = t.Items.Page, LayoutOrder = index, Visible = false,
                    BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(100, 100),
                    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 2,
                    ScrollBarImageColor3 = themes.preset.accent,
                })
                Core:Themify(column, "accent", "ScrollBarImageColor3")
                Core:Create("UIListLayout", { Parent = column, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
                Core:Create("UIPadding", { Parent = column, PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 3), PaddingBottom = UDim.new(0, 2) })
                column.ChildAdded:Connect(function(child)
                    if child:IsA("GuiObject") then column.Visible = true end
                end)
                old:Destroy()
                t.Items[side] = column
            end
            return t
        end
        return group
    end

    local Section = {}
    Section.__index = Section

    function Section:Toggle(d)
        local target, holder = self:Target(d)
        local W = { Value = d.Default and true or false }
        local raw, added = track(holder, function()
            return RawToggle(target, {
                Name = d.Name, Flag = flagOf(d), Default = W.Value,
                Callback = function(v)
                    W.Value = v
                    if d.Callback then d.Callback(v) end
                    if W.OnChanged then W.OnChanged() end
                end,
            })
        end)
        function W:Get() return W.Value end
        function W:Set(v)
            raw.Enabled = v and true or false
            raw.Set(raw.Enabled)
        end
        function W:Colorpicker(data) return addColorpicker(raw, data) end
        function W:Keybind(data) return addKeybind(raw, data) end
        return self:Finish(W, added)
    end

    function Section:Slider(d)
        local target, holder = self:Target(d)
        local raw, added = track(holder, function()
            return RawSlider(target, {
                Name = d.Name or "", Flag = flagOf(d), Min = d.Min or 0, Max = d.Max or 100,
                Decimal = d.Decimals or 1, Suffix = d.Suffix or "",
                Default = d.Default or d.Min or 0, Callback = d.Callback,
            })
        end)
        return self:Finish({
            Set = function(_, v) raw.Set(v) end,
            Get = function() return raw.Value end,
        }, added)
    end

    function Section:Dropdown(d)
        local flag = flagOf(d)
        local options = table.clone(d.Items or {})
        if #options == 0 then options[1] = "None" end
        local default = d.Default
        if default == "" then default = nil end
        if d.Multi and type(default) == "string" then default = { default } end
        local target, holder = self:Target(d)
        local raw, added = track(holder, function()
            return RawDropdown(target, {
                Name = d.Name, Flag = flag, Options = options, Multi = d.Multi or false,
                Default = default, Callback = d.Callback,
            })
        end)
        local function refresh(list)
            options = table.clone(list or {})
            raw.RefreshOptions(options)
        end
        return self:Finish({
            Set = function(_, v) raw.Set(v) end,
            Get = function() return Core.Flags[flag] end,
            Refresh = function(_, list) refresh(list) end,
            Add = function(_, option)
                local list = table.clone(options)
                list[#list + 1] = option
                refresh(list)
            end,
        }, added)
    end

    function Section:Label(d)
        if type(d) ~= "table" then d = { Name = tostring(d or "") } end
        local target, holder = self:Target(d)
        local raw, added = track(holder, function()
            return RawLabel(target, { Name = d.Name or "" })
        end)
        local W = { Items = { Text = { Instance = raw.Items.Name } } }
        function W:SetText(t) raw.Set(t) end
        function W:Colorpicker(data) return addColorpicker(raw, data) end
        function W:Keybind(data) return addKeybind(raw, data) end
        return self:Finish(W, added)
    end

    function Section:Textbox(d)
        local target, holder = self:Target(d)
        local raw, added = track(holder, function()
            return RawTextbox(target, {
                Name = d.Name or "", Flag = flagOf(d), Default = d.Default or "",
                PlaceHolder = d.Placeholder, Callback = d.Callback,
            })
        end)
        return self:Finish({
            Set = function(_, v) raw.Set(v) end,
            Get = function() return Core.Flags[raw.Flag] end,
        }, added)
    end

    function Section:Button(d)
        local target, holder = self:Target(d)
        local _, added = track(holder, function()
            return RawButton(target, { Name = d.Name, Callback = d.Callback })
        end)
        return self:Finish({ Press = function() if d.Callback then d.Callback() end end }, added)
    end

    function Section:Finish(obj, added)
        if self.NoHide then
            function obj:SetVisibility() end
            return obj
        end
        return visibility(obj, added)
    end

    function Section:Target(d)
        local raw = self.Route(d)
        return raw, raw.Items.Elements
    end

    local function wrap(route, noHide)
        local items = setmetatable({}, {
            __index = function(t, k)
                local dummy = { Instance = Instance.new("Frame") }
                rawset(t, k, dummy)
                return dummy
            end,
        })
        return setmetatable({ Route = route, NoHide = noHide, Items = items }, Section)
    end

    local COLUMN_LIMIT = 13

    local function columns(tab, leftName, rightName, goesRight)
        local made, count = {}, 0
        return function(d)
            count += 1
            local side
            if goesRight then
                side = goesRight(tostring(d.Name or "")) and "Right" or "Left"
            else
                side = count > COLUMN_LIMIT and "Right" or "Left"
            end
            if not made[side] then
                made[side] = RawSection(tab, { Name = side == "Left" and leftName or rightName, Side = side })
            end
            return made[side]
        end
    end

    local function aimExtras(name)
        for _, pattern in { "FOV", "Snapline", "Checks", "Targets", "Notifications", "Max distance" } do
            if name:find(pattern, 1, true) then return true end
        end
        return false
    end

    local function scriptSection(group, name)
        if name == "Aimlock" or name == "Silent Aim" then
            return wrap(columns(group:Tab({ Name = name }), name, "FOV & Checks", aimExtras))
        elseif name == "Players" then
            local routes = {}
            for _, kind in { "Player", "NPC", "Self" } do
                routes[kind] = columns(group:Tab({ Name = kind }), kind, kind .. " extra")
            end
            local last = "Player"
            return wrap(function(d)
                local flag = tostring(d.Flag or "")
                if flag:find("^pc_npc") or flag == "pc_rig_team" then
                    last = "NPC"
                elseif flag:find("^pc_self") then
                    last = "Self"
                elseif flag ~= "" then
                    last = "Player"
                end
                return routes[last](d)
            end, true)
        end
        local label = name == "Player" and "Aura" or name
        return wrap(columns(group:Tab({ Name = label }), label, label .. " extra"))
    end

    local themeKeys = {
        Text = "text_color", Accent = "accent", Outline = "outline", Border = "text_outline",
        Inline = "inline", Element = "inline", Background = "background",
    }
    local extraTheme = {
        ["Hovered Element"] = Color3.fromRGB(43, 43, 43),
        Inactive = Color3.fromRGB(155, 155, 155),
    }
    Core.Theme = setmetatable({}, {
        __index = function(_, k)
            return themeKeys[k] and themes.preset[themeKeys[k]] or extraTheme[k]
        end,
    })

    function Core:AddToTheme(item, props)
        for property, key in props do
            if themeKeys[key] then Core:Themify(item.Instance, themeKeys[key], property) end
        end
    end

    function Core:Connect(signal, callback) return Core:Connection(signal, callback) end

    function Core:Notification(text, duration)
        pcall(function() Notifications:Create({ Name = tostring(text), LifeTime = duration or 3 }) end)
    end

    function Core:Alert(kind, text, duration)
        if tostring(text):find("layout", 1, true) then return end
        Core:Notification(tostring(kind) .. " (" .. tostring(text) .. ")", duration)
    end

    local rawWindow, window

    Core.Window = function(self, data)
        data = data or {}
        rawWindow = RawWindow(Core, { Name = data.Name or "pchaxx13", Size = UDim2.fromOffset(500, 525) })
        Core.Holder = { Instance = Core.Items }
        Core.SetFlags = Core.ConfigFlags
        Core.MenuFont, Core.TitleFont, Core.SectionTitleFont = Core.Font, Core.TitleFace, Core.TitleFace
        Core.MenuOpen = true

        -- sombra de texto nativa (UIShadow en modo Text) en lugar de contornos
        local function isText(o)
            return o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
        end
        local hasShadow = pcall(function()
            local probe = Instance.new("UIShadow")
            probe.Mode = Enum.ApplyShadowMode.Text
            probe:Destroy()
        end)
        local function removeOutline(o)
            if o:IsA("UIStroke") and o.Parent and isText(o.Parent) and o.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual then
                o.Enabled = false
            end
        end
        local function style(o)
            if o:IsA("UIStroke") then
                if hasShadow then task.defer(removeOutline, o) end
            elseif isText(o) then
                o:SetAttribute("pc_outlined", true)
                if not hasShadow or o:FindFirstChild("pcShadow") then return end
                o.TextStrokeTransparency = 1
                local shadow = Instance.new("UIShadow")
                shadow.Name = "pcShadow"
                shadow.Mode = Enum.ApplyShadowMode.Text
                shadow.Color = Color3.new(0, 0, 0)
                shadow.BlurRadius = UDim.new(0, 0)
                shadow.Offset = UDim2.fromOffset(1, 1)
                shadow.Transparency = o.TextTransparency
                shadow.Parent = o
                o:GetPropertyChangedSignal("TextTransparency"):Connect(function()
                    shadow.Transparency = o.TextTransparency
                end)
            end
        end
        for _, root in { Core.Items, Core.Other } do
            for _, o in root:GetDescendants() do style(o) end
            Core:Connection(root.DescendantAdded, style)
        end

        window = { Items = { MainFrame = { Instance = Instance.new("Frame") } }, Pages = {}, IsOpen = true }
        local toggleMenu = rawWindow.ToggleMenu
        function window:SetOpen(bool)
            window.IsOpen = bool and true or false
            Core.MenuOpen = window.IsOpen
            toggleMenu(window.IsOpen)
            if Core.PreviewObj then Core.PreviewObj:Apply() end
        end
        rawWindow.ToggleMenu = function(bool) window:SetOpen(bool) end

        function window:Page()
            local page = { SubPages = {} }
            function page:SubPage(d)
                local group = Core:SubTabs(rawWindow:Tab({ Name = d.Name or "Tab" }))
                local sub = { Name = d.Name, Items = {} }
                function sub:Section(s)
                    if not s.Tab then if not s.Tab then return scriptSection(group, s.Name or "General") end
                    -- varias secciones compartiendo un subtab
                    sub.Tabs = sub.Tabs or {}
                    sub.Tabs[s.Tab] = sub.Tabs[s.Tab] or group:Tab({ Name = s.Tab })
                    local raw = RawSection(sub.Tabs[s.Tab], { Name = s.Name, Side = s.Side or "Left" })
                    return wrap(function() return raw end) end
                    -- varias secciones compartiendo un subtab
                    sub.Tabs = sub.Tabs or {}
                    sub.Tabs[s.Tab] = sub.Tabs[s.Tab] or group:Tab({ Name = s.Tab })
                    local raw = RawSection(sub.Tabs[s.Tab], { Name = s.Name, Side = s.Side or "Left" })
                    return wrap(function() return raw end)
                end
                page.SubPages[#page.SubPages + 1] = sub
                return sub
            end
            window.Pages[#window.Pages + 1] = page
            return page
        end

        return window
    end

    function Core:KeybindList()
        local list = { Enabled = true }
        function list:SetVisibility(bool) rawWindow.ToggleKeybindList(bool and true or false) end
        function list:SetStyle() end
        list:SetVisibility(true)
        return list
    end

    function Core:Watermark(name)
        local mark = {}
        function mark:SetText(text) rawWindow.ChangeWatermarkTitle(text) end
        function mark:SetVisibility(bool) rawWindow.ToggleWatermark(bool and true or false) end
        mark:SetText(name)
        mark:SetVisibility(true)
        return mark
    end

    function Core:EspPreview(width, height)
        local panel = Core:Create("Frame", {
            Parent = Core.Items, Visible = false, BorderSizePixel = 0,
            Position = UDim2.new(0, 20, 0, 140), Size = UDim2.fromOffset(width + 12, height + 30),
            BackgroundColor3 = themes.preset.background,
        })
        Core:Themify(panel, "background", "BackgroundColor3")
        local edge = Core:Create("UIStroke", { Parent = panel, Color = themes.preset.outline, LineJoinMode = Enum.LineJoinMode.Miter })
        Core:Themify(edge, "outline", "Color")
        local line = Core:Create("Frame", {
            Parent = panel, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = themes.preset.accent,
        })
        Core:Themify(line, "accent", "BackgroundColor3")
        local title = Core:Create("TextLabel", {
            Parent = panel, BackgroundTransparency = 1, FontFace = Core.TitleFace, TextSize = 12,
            Text = "ESP Preview", TextColor3 = themes.preset.text_color,
            Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0, 18),
            TextXAlignment = Enum.TextXAlignment.Left,
        })
        Core:Create("UIStroke", { Parent = title, LineJoinMode = Enum.LineJoinMode.Miter })
        local stage = Core:Create("Frame", {
            Parent = panel, BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.fromOffset(6, 24), Size = UDim2.fromOffset(width, height),
        })
        Core:Draggify(panel)

        local preview = { Stage = stage, Wanted = false, Shown = false }
        function preview:Apply()
            local show = preview.Wanted and Core.MenuOpen ~= false
            panel.Visible = show
            if show ~= preview.Shown then
                preview.Shown = show
                if preview.OnVisibility then task.spawn(preview.OnVisibility, show) end
            end
        end
        function preview:SetVisibility(bool)
            preview.Wanted = bool and true or false
            preview:Apply()
        end
        Core.PreviewObj = preview
        return preview
    end

    local MONOCRAFT = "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MxUjNTMVIzUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVFzUzFSM1MxUjNTMVAWh48HjweHh4eHh4eHh4eHh4ePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAAcAAAAAAlgDSAADAAcACwAPABMAFwAbAAARNTMVFTUzFQc1MxUVNTMVFTUzFQc1MxUVNTMVeHh4eHh4eHh4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eAAACwB4AAAB4ANIAAMABwALAA8AEwAXABsAHwAjACcAKwAAATUzFSM1MxUjNTMVFzUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVIzUzFSM1MxUBaHjwePB4eHh4eHh4eHh4eHh48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAABQAAAeACWANIAAMABwALAA8AEwAAEzUzFRU1MxUhNTMVFzUzFSE1MxXweHj+mHjweP2oeALQeHh4eHh4eHh4eHh4AAAFAAD/iAJYAAAAAwAHAAsADwATAAAFNTMVIzUzFSM1MxUjNTMVIzUzFQHgePB48HjwePB4eHh4eHh4eHh4eHgAAgB4AlgBaANIAAMABwAAEzUzFRU1MxV4eHgC0Hh4eHh4AA4AAAAAAlgCWAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAAAE1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVAWh48HjwePB4eHjwePB48HjweP2oeAFoePB48HjweAHgeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABAAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAARNTMVBzUzFRc1MxUjNTMVITUzFQU1MxUhNTMVIzUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUjNTMVeHh48HjweP6YeAFoeP4gePB4AWh4/ah4AWh4/ah48HjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAsAAAAAAlgCWAADAAcACwAPABMAFwAbAB8AIwAnACsAAAE1MxUjNTMVIzUzFRc1MxUhNTMVBzUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVAWh48HjwePB4/ah4eHgBaHj9qHjwePB48HgB4Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABAAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAABNTMVBzUzFQc1MxUhNTMVIzUzFRc1MxUjNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVAeB4eHh4eP6YePB48HjweP4geAFoeP2oeAFoeP2oeAFoePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADwAAAAACWAJYAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AAABNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxUBaHjwePB48Hj9qHgBaHjwePB48HjweHh4AWh48HjwePB4AeB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAsAeAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsAAAE1MxUjNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUVNTMVBzUzFQc1MxUHNTMVAeB48HjweHh48HjwePB4eHh4eHh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAARAAD/iAJYAlgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAAABNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUXNTMVBzUzFSM1MxUjNTMVIzUzFQHgePB48HjwePB4/ah4AWh4/ah4AWh48HjwePB48HjwePB48HjweAHgeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AA4AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAABE1MxUHNTMVFzUzFSM1MxUhNTMVBTUzFSE1MxUjNTMVBTUzFSE1MxUFNTMVITUzFQU1MxUhNTMVeHh48HjweP6YeAFoeP4gePB4AWh4/ah4AWh4/ah4AWh4/ah4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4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MxUjNTMVFzUzFQHgeP2oePB4/ph4eHh48HjwePB48Hh4eHh48HjwePB48Hh4eALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAGAPAAAAFoA0gAAwAHAAsADwATABcAABM1MxUHNTMVBzUzFQc1MxUHNTMVBzUzFfB4eHh4eHh4eHh4eALQeHh4eHh4eHjweHh4eHh4eHgAABIAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwAAATUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUXNTMVITUzFRc1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMVAeB48HjwePB48HjwePB48HjweP2oePB48HjwePB48HjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAACAAAC0AFoA0gAAwAHAAATNTMVITUzFfB4/ph4AtB4eHh4AAAXAAAAAALQA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwBPAFMAVwBbAAABNTMVIzUzFSM1MxUjNTMVBTUzFSE1MxUFNTMVITUzFSM1MxUhNTMVBTUzFSE1MxUhNTMVBTUzFSE1MxUjNTMVITUzFQU1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFQHgePB48HjweAFoeP0weAHgeP6YePB4/ph4AeB4/iB4/ph4AeB4/ph48Hj+mHgB4Hj9MHgBaHjwePB48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA4AAAB4AeADSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAABM1MxUjNTMVFzUzFQc1MxUjNTMVIzUzFSM1MxUXNTMVIzUzFSM1MxUXNTMVIzUzFSM1MxUjNTMV8HjweHh4eHjwePB48HjwePB48Hh4ePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHjweHh4eHh4eHgACgAAAHgC0ALQAAMABwALAA8AEwAXABsAHwAjACcAAAE1MxUhNTMVFzUzFSE1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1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AAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsAABM1MxUVNTMVFzUzFSM1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxV4eHh4ePB48HjwePB4eHh4ePB48Hh4eHh4eHgBaHjwePB48HjweAQ4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAATAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFQc1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQFoePB4eHjwePB48HjweHh4eHjwePB4eHh4eHh4AWh48HjwePB48HgEOHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAFAAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsATwAAEzUzFRU1MxUhNTMVFzUzFSM1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxXweHj+mHjwePB48HjwePB4eHh4ePB48Hh4eHh4eHgBaHjwePB48HjweAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAATAAAAAAJYBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFSE1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQFoeP6YePB48HjwePB48Hh4eHh48HjweHh4eHh4eAFoePB48HjwePB4A8B4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADQB4AAAB4ASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMAABM1MxUVNTMVFTUzFSM1MxUjNTMVFTUzFQc1MxUHNTMVBzUzFQc1MxUVNTMVIzUzFSM1MxV4eHh48HjweHh4eHh4eHh4eHjwePB4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AA0AeAAAAeAEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzAAABNTMVBzUzFRU1MxUjNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVFTUzFSM1MxUjNTMVAWh48Hh48HjweHh4eHh4eHh4eHjwePB4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AA4AeAAAAeAEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAABM1MxUVNTMVITUzFRc1MxUjNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVFTUzFSM1MxUjNTMV8Hh4/ph4eHjwePB4eHh4eHh4eHh4ePB48HgEOHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAANAHgAAAHgBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwAAATUzFSE1MxUXNTMVIzUzFSM1MxUVNTMVBzUzFQc1MxUHNTMVBzUzFRU1MxUjNTMVIzUzFQFoeP6YeHh48HjweHh4eHh4eHh4eHjwePB4A8B4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABQAAAAAAtADSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwBLAE8AAAE1MxUjNTMVIzUzFSM1MxUFNTMVITUzFQU1MxUhNTMVIzUzFSM1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUjNTMVAeB48HjwePB4AWh4/ah4AWh4/iB48HjweAHgeP2oeAFoeP2oeAFoeP2oePB48HjwePB4AtB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAVAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwBPAFMAAAE1MxUhNTMVFTUzFSE1MxUXNTMVITUzFQU1MxUhNTMVIzUzFQU1MxUhNTMVITUzFQU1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eP6YeHh48HjwePB4eHjwePB48HjweP2oeAFoePB48HjweANIeHh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABAAAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAABNTMVITUzFRc1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVAWh4/ph4eHjwePB48Hh4ePB48HjwePB4/ah4AWh48HjwePB4AtB4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAASAAAAAAJYBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcAABM1MxUVNTMVITUzFRU1MxUVNTMVIzUzFSM1MxUXNTMVBzUzFSM1MxUjNTMVIzUzFRc1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFfB4eP6YeHh48HjwePB4eHjwePB48HjweP2oeAFoePB48HjweAPAeHh4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADgAAAAACWAJYAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwAAATUzFSE1MxUXNTMVITUzFRc1MxUjNTMVIzUzFSM1MxUVNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUBaHj+mHjweP6YeHh48HjwePB4eP6YeAFoePB48HjweAHgeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADQAA/xACWAJYAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMAAAE1MxUjNTMVIzUzFRc1MxUhNTMVBzUzFQU1MxUhNTMVFzUzFSM1MxUjNTMVFzUzFQc1MxUBaHjwePB48Hj9qHh4eAFoeP2oePB48HjweHh48HgB4Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABEAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAABM1MxUVNTMVFTUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVeHh4ePB48HjweP2oeAFoePB48HjwePB4eHgBaHjwePB48HgDSHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABEAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAAAE1MxUHNTMVFTUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVAWh48Hh48HjwePB4/ah4AWh48HjwePB48Hh4eAFoePB48HjweANIeHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEgAAAAACWAPAAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAAATNTMVFTUzFSE1MxUXNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxXweHj+mHh4ePB48HjweP2oeAFoePB48HjwePB4eHgBaHjwePB48HgDSHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEQAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwAAATUzFSE1MxUXNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxUBaHj+mHh4ePB48HjweP2oeAFoePB48HjwePB4eHgBaHjwePB48HgC0Hh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAJAHgAAAJYA8AAAwAHAAsADwATABcAGwAfACMAABM1MxUVNTMVBzUzFSM1MxUVNTMVBzUzFQc1MxUXNTMVIzUzFXh4eHh48Hh4eHh4eHh48HgDSHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eAAJAHgAAAJYA8AAAwAHAAsADwATABcAGwAfACMAAAE1MxUHNTMVBzUzFSM1MxUVNTMVBzUzFQc1MxUXNTMVIzUzFQFoePB4eHjweHh4eHh4eHjweANIeHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4AAoAeAAAAlgDwAADAAcACwAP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AAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwBPAFMAAAE1MxUhNTMVFzUzFSM1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQHgeP4geHh48Hh4ePB48HjwePB4eHh4ePB48Hh4eHh4eHgBaHjwePB48HjweAQ4eHh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABMAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwBLAAABNTMVITUzFRc1MxUjNTMVFTUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVAeB4/iB4eHjweHjwePB48Hj9qHgBaHjwePB48HjweHh4AWh48HjwePB4A0h4eHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAASAAAAAAJYBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcAABM1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFfB4eHjwePB48HjweHh4eHjwePB4eHh4eHh4AWh48HjwePB48HgDwHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEAAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AABM1MxUVNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxXweHjwePB48Hj9qHgBaHjwePB48HjweHh4AWh48HjwePB4AtB4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAATAAD/EAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFSM1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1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FzUzFSM1MxUjNTMV8Hh4ePB48HjwePB4AWh48Hj+IHgBaHj9qHgBaHj9qHgBaHj9qHjwePB48HgDwHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABIAAP+IAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwAAEzUzFRc1MxUjNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFRc1MxUHNTMVIzUzFSM1MxUjNTMV8Hh4ePB48HjwePB4/ah4AWh4/ah4AWh48HjwePB48HjwePB48HjweALQeHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABMAAP8QAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMARwBLAAABNTMVIzUzFSM1MxUjNTMVBzUzFQU1MxUjNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUjNTMVIzUzFRU1MxUHNTMVAeB48HjwePB48HgBaHjweP4geAFoeP2oeAFoeP2oeAFoeP2oePB48HjweHjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAATAAD/iAJYA8AAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFQc1MxUXNTMVIzUzFSM1MxUjNTMVFzUzFSE1MxUFNTMVITUzFQU1MxUjNTMVIzUzFSM1MxUXNTMVBzUzFSM1MxUjNTMVIzUzFQFoePB4eHjwePB48HjweP2oeAFoeP2oeAFoePB48HjwePB48HjwePB48HgDSHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAUAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwBPAAATNTMVFTUzFSE1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxUFNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFfB4eP6YePB4/ah4AWh4/ah4AWh48HjwePB48HgBaHj9qHgBaHj9qHgBaHj9qHgBaHj9qHgEOHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAARAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAAATNTMVFTUzFSE1MxUHNTMVBzUzFRc1MxUjNTMVITUzFQU1MxUhNTMVIzUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFfB4eP6YePB4eHjwePB4/ph4AWh4/iB48HgBaHj9qHgBaHj9qHgBaHj9qHgEOHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADwB4AAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AAABNTMVITUzFRU1MxUhNTMVFzUzFSM1MxUjNTMVFTUzFQc1MxUHNTMVBzUzFQc1MxUVNTMVIzUzFSM1MxUB4Hj+mHh4/ph4eHjwePB4eHh4eHh4eHh4ePB48HgEOHh4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAsAeAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsAAAE1MxUhNTMVFTUzFSE1MxUVNTMVIzUzFRU1MxUHNTMVBzUzFRc1MxUjNTMVAeB4/ph4eP6YeHjweHh4eHh4eHjweANIeHh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eAAOAHgAAAHgBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3AAABNTMVIzUzFSM1MxUXNTMVIzUzFSM1MxUVNTMVBzUzFQc1MxUHNTMVBzUzFRU1MxUjNTMVIzUzFQFoePB48Hh4ePB48Hh4eHh4eHh4eHh48HjweAPAeHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgACgB4AAACWANIAAMABwALAA8AEwAXABsAHwAjACcAAAE1MxUjNTMVIzUzFRU1MxUjNTMVFTUzFQc1MxUHNTMVFzUzFSM1MxUBaHjwePB4ePB4eHh4eHh4ePB4AtB4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4AA8AeAAAAlgEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwAAATUzFSE1MxUXNTMVIzUzFRU1MxUjNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVFTUzFSM1MxUjNTMVAeB4/iB4eHjweHjwePB4eHh4eHh4eHh4ePB48HgEOHh4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAALAHgAAAJYA8AAAwAHAAsADwATABcAGwAfACMAJwArAAABNTMVITUzFRc1MxUjNTMVBzUzFSM1MxUVNTMVBzUzFQc1MxUXNTMVIzUzFQHgeP4geHh48Hh4ePB4eHh4eHh4ePB4A0h4eHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4AAAMAHgAAAHgBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AABM1MxUVNTMVIzUzFSM1MxUVNTMVBzUzFQc1MxUHNTMVBzUzFRU1MxUjNTMVIzUzFfB4ePB48Hh4eHh4eHh4eHh48HjweAPAeHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAANAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwAAEzUzFRU1MxUhNTMVFzUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVITUzFRc1MxUjNTMVIzUzFfB4eP6YePB4eHh4eHh4eHh4eP2oePB48HjweAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADQAA/4gCWAPAAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMAABM1MxUVNTMVITUzFRc1MxUHNTMVBzUzFQc1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxXweHj+mHjweHh4eHh4eP2oeAFoeP2oePB48HjweANIeHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4ABEAAP8QAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AEMAAAE1MxUhNTMVFzUzFSE1MxUXNTMVIzUzFSM1MxUXNTMVITUzFQU1MxUhNTMVBTUzFSE1MxUFNTMVITUzFRc1MxUHNTMVAeB4/ah48Hj+IHh4ePB48HjweP4geAFoeP2oeAFoeP2oeAFoeP2oeHh48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAOAHj/EAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3AAATNTMVBzUzFRc1MxUhNTMVFzUzFSE1MxUVNTMVIzUzFRc1MxUhNTMVFzUzFSE1MxUXNTMVBzUzFXh4eHjweP4geHh4/ph4ePB4eHj+mHjweP4geHh48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADQAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMAAAE1MxUHNTMVBTUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxUBaHjweP6YeHh4eHh4eHh4eHgBaHjwePB48HjweAQ4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAACwB4AAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAAATUzFQc1MxUHNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVFzUzFSM1MxUBaHjweHh48Hh4eHh4eHh4eHh4ePB4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgADQAA/xACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMAABE1MxUHNTMVBzUzFQc1MxUHNTMVBzUzFQU1MxUjNTMVIzUzFSM1MxUjNTMVFzUzFQc1MxV4eHh4eHh4eHh4eAFoePB48HjwePB48HjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAALAHj/EAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAAATNTMVIzUzFRU1MxUHNTMVBzUzFQc1MxUHNTMVFzUzFSM1MxUHNTMVBzUzFfB48Hh4eHh4eHh4eHh4ePB4eHjweALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAOAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3AAABNTMVITUzFRU1MxUFNTMVBzUzFQc1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQFoeP6YeHj+mHh4eHh4eHh4eHh4AWh48HjwePB48HgEOHh4eHh4eHjweHh4eHh4eHh4eHh4eHh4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mHjwePB48HjwePB48HjwePB48Hh4eHh4/ah48HjwePB4BDh4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEAAAAAACWAPAAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AABM1MxUVNTMVITUzFRc1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVFzUzFQc1MxUjNTMVIzUzFSM1MxXweHj+mHjwePB48HjwePB48HjwePB48HjwePB48HjweANIeHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEQAA/xACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwAAATUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUXNTMVBzUzFQc1MxUhNTMVFzUzFSM1MxUjNTMVFzUzFQc1MxUB4HjwePB48HjwePB48HjwePB4eHh4eP2oePB48HjweHh48HgC0Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAPAAD/EAJYAlgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAAAE1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVFzUzFQc1MxUjNTMVIzUzFSM1MxUXNTMVBzUzFQHgePB48HjwePB48HjwePB48HjwePB48HjwePB48HgB4Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEgAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAAABNTMVITUzFRU1MxUXNTMVIzUzFSM1MxUjNTMVBzUzFRc1MxUjNTMVIzUzFRc1MxUHNTMVBzUzFSE1MxUXNTMVIzUzFSM1MxUBaHj+mHh4eHjwePB48HjwePB48HjwePB4eHh4eP2oePB48HjweAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEAAAAAACWAPAAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AAAE1MxUhNTMVFTUzFRc1MxUjNTMVIzUzFSM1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A8AAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAAAE1MxUHNTMVFzUzFSM1MxUjNTMVIzUzFSM1MxUXNTMVBzUzFQc1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQFoePB4eHjwePB48HjwePB48HjwePB48HjwePB48HgDSHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEAAAAAACWAQ4AAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AABM1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQU1MxUHNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxXweHh48HjwePB48HgBaHjwePB48HjweAFoePB48HjwePB4A8B4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA4AAAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAABM1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFRc1MxUHNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUjNTMV8Hh4ePB48HjwePB48HjwePB48HjwePB48HjweALQeHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAASAAAAAAJYBLAAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcAAAE1MxUhNTMVFTUzFRc1MxUjNTMVIzUzFSM1MxUjNTMVBTUzFQc1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQFoeP6YeHh4ePB48HjwePB4AWh48HjwePB48HgBaHjwePB48HjweAQ4eHh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAABAAAAAAAlgDwAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzADcAOwA/AAABNTMVITUzFRU1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFRc1MxUHNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUjNTMVAWh4/ph4eHh48HjwePB48HjwePB48HjwePB48HjwePB4A0h4eHh4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAAEwAAAAACWASwAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AQwBHAEsAABM1MxUVNTMVFzUzFSM1MxUjNTMVIzUzFSM1MxUHNTMVFzUzFSM1MxUjNTMVBzUzFQc1MxUHNTMVBTUzFSM1MxUjNTMVIzUzFSM1MxV4eHh4ePB48HjwePB4eHh4ePB48Hh4eHh4eHgBaHjwePB48HjweAQ4eHh4eHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAATAAAAAAJYBDgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAPwBDAEcASwAAATUzFSE1MxUXNTMVIzUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUHNTMVBzUzFQc1MxUFNTMVIzUzFSM1MxUjNTMVIzUzFQFoeP6YePB48HjwePB48Hh4eHh48HjweHh4eHh4eAFoePB48HjwePB4A8B4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAEAAAAAACWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwA7AD8AAAE1MxUjNTMVIzUzFSM1MxUVNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUXNTMVITUzFRc1MxUhNTMVFzUzFSE1MxUBaHjwePB48Hh4eHjwePB48HjwePB4/iB48Hj+IHh4eP6YeALQeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHgAAA0AAAAAAlgEsAADAAcACwAPABMAFwAbAB8AIwAnACsALwAzAAABNTMVBzUzFRc1MxUjNTMVIzUzFSM1MxUjNTMVBzUzFQc1MxUHNTMVBzUzFQc1MxUHNTMVAWh48Hh4ePB48HjwePB4eHh4eHh4eHh4eHh4BDh4eHh4ePB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAPAAAAAAJYA0gAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3ADsAAAE1MxUjNTMVIzUzFRc1MxUhNTMVBzUzFRc1MxUjNTMVIzUzFQc1MxUFNTMVITUzFRc1MxUjNTMVIzUzFQFoePB48HjweP2oeHh4eHjwePB4eHgBaHj9qHjwePB48HgC0Hh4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MxUXNTMVIzUzFSM1MxUBaHjwePB48Hj9qHh4ePB48HgBaHj9qHjwePB48HgB4Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAANAAAAAAJYAlgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwAAATUzFSM1MxUjNTMVIzUzFQc1MxUXNTMVIzUzFSM1MxUXNTMVBzUzFSM1MxUjNTMVIzUzFQHgePB48HjwePB48HjwePB48HjwePB48HjweAHgeHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4AAAIAHgAAAJYA0gAAwAHAAsADwATABcAGwAfAAATNTMVBzUzFSM1MxUVNTMVBzUzFQc1MxUXNTMVIzUzFfB4eHjweHh4eHh4eHjweALQeHjweHh4eHh4eHh4eHh4eHh4eHh4AAkAeAAAAlgDSAADAAcACwAPABMAFwAbAB8AIwAAATUzFSE1MxUVNTMVIzUzFRU1MxUHNTMVBzUzFRc1MxUjNTMVAWh4/ph4ePB4eHh4eHh4ePB4AtB4eHh48Hh4eHh4eHh4eHh4eHh4eHh4eAAACwAA/4gCWANIAAMABwALAA8AEwAXABsAHwAjACcAKwAAATUzFQc1MxUHNTMVBzUzFQc1MxUhNTMVBTUzFSE1MxUXNTMVIzUzFSM1MxUB4Hh4eHh4eHh4eP2oeAFoeP2oePB48HjweALQeHjweHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAOAAAAAALQAlgAAwAHAAsADwATABcAGwAfACMAJwArAC8AMwA3AAABNTMVIzUzFSM1MxUXNTMVITUzFRc1MxUjNTMVITUzFQU1MxUhNTMVITUzFRc1MxUjNTMVITUzFQFoePB48Hh4eP6YePB48Hj+mHgBaHj+mHj+mHjwePB4/iB4AeB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAADgAAAAACWAJYAAMABwALAA8AEwAXABsAHwAjACcAKwAvADMANwAAEzUzFSE1MxUXNTMVITUzFRc1MxUjNTMVIzUzFSM1MxUFNTMVITUzFSE1MxUXNTMVIzUzFSE1MxXweP6YeHh4/ph48HjwePB48HgBaHj+mHj+mHjwePB4/ph4AeB4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eAAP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AAEECQAFAD4BGAADAAEECQAGADQBVgADAAEECQAQACYAagADAAEECQASADgA4ABJAGQAcgBlAGUAcwAgAEgAYQBzAHMAYQBuACwAIABoAHQAdABwAHMAOgAvAC8AZwBpAHQAaAB1AGIALgBjAG8AbQAvAEkAZAByAGUAZQBzAEkAbgBjAC8ATQBvAG4AbwBjAHIAYQBmAHQATQBvAG4AbwBjAHIAYQBmAHQAIABOAGUAcgBkACAARgBvAG4AdABCAG8AbwBrAEYAbwBuAHQARgBvAHIAZwBlACAAMgAuADAAIAA6ACAATQBvAG4AbwBjAHIAYQBmAHQAIAA6ACAAMQAtADEALQAyADAAMgAzAE0AbwBuAG8AYwByAGEAZgB0ACAATgBlAHIAZAAgAEYAbwBuAHQAIABDAG8AbQBwAGwAZQB0AGUAVgBlAHIAcwBpAG8AbgAgADIALgAzADsATgBlAHIAZAAgAEYAbwBuAHQAcwAgADIALgAzAC4AMAAtAFIAQwBNAG8AbgBvAGMAcgBhAGYAdABOAGUAcgBkAEYAbwBuAHQAQwBvAG0AcABsAGUAdABlAC0AAwAAAAAAAP+hADIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH//wAC"

    local function decode64(data)
        local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local value = {}
        for i = 1, 64 do value[string.byte(alphabet, i)] = i - 1 end
        local out, buffer, bits = {}, 0, 0
        for i = 1, #data do
            local v = value[string.byte(data, i)]
            if v then
                buffer = buffer * 64 + v
                bits += 6
                if bits >= 8 then
                    bits -= 8
                    out[#out + 1] = string.char(math.floor(buffer / 2 ^ bits))
                    buffer %= 2 ^ bits
                end
            end
        end
        return table.concat(out)
    end

    local monocraft
    function Core:GetUIFont(name)
        if name ~= "Monocraft" then return nil end
        if not monocraft then
            local ttf = Core.Directory .. "/fonts/MonocraftFix.ttf"
            local family = Core.Directory .. "/fonts/MonocraftFix.font"
            writefile(ttf, decode64(MONOCRAFT))
            writefile(family, game:GetService("HttpService"):JSONEncode({
                name = "MonocraftFix",
                faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(ttf) } },
            }))
            monocraft = Font.new(getcustomasset(family), Enum.FontWeight.Regular)
        end
        return monocraft
    end

    function Core:PlayerList()
        Core.WantPlayerList = true
    end

    local function buildPlayerList()
        local Players = game:GetService("Players")
        local me = Players.LocalPlayer
        getgenv().PlayerPriority = getgenv().PlayerPriority or {}
        local priority = getgenv().PlayerPriority
        local colors = { Friendly = Color3.fromRGB(110, 200, 255), Enemy = Color3.fromRGB(255, 70, 70) }

        local tab = rawWindow:Tab({ Name = "Players" })
        local listSection = RawSection(tab, { Name = "Player list", Side = "Left" })
        local info = RawSection(tab, { Name = "Info", Side = "Right" })

        local selected, filter, rows = nil, "", {}
        local refresh, list

        RawTextbox(listSection, {
            Name = "Search", Flag = "compat_pl_search", PlaceHolder = "name...",
            Callback = function(text)
                filter = tostring(text or ""):lower()
                if refresh then refresh() end
            end,
        })
        list = Core:Create("ScrollingFrame", {
            Parent = listSection.Items.Elements, BackgroundTransparency = 1, BorderSizePixel = 0,
            Size = UDim2.new(1, -8, 0, 330), CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2,
        })
        Core:Create("UIListLayout", { Parent = list, SortOrder = Enum.SortOrder.LayoutOrder })

        local avatar = Core:Create("ImageLabel", {
            Parent = info.Items.Elements, BorderSizePixel = 0, Size = UDim2.fromOffset(64, 64),
            BackgroundColor3 = themes.preset.inline,
        })
        local nameLabel = RawLabel(info, { Name = "Name: -" })
        local displayLabel = RawLabel(info, { Name = "Display: -" })
        local idLabel = RawLabel(info, { Name = "User Id: -" })

        local syncing = false
        local prio = RawDropdown(info, {
            Name = "Priority", Flag = "compat_pl_priority",
            Options = { "Neutral", "Friendly", "Enemy" }, Default = "Neutral",
            Callback = function(v)
                if syncing or not selected then return end
                priority[selected.UserId] = v ~= "Neutral" and v or nil
                if refresh then refresh() end
            end,
        })

        local function select(plr)
            selected = plr
            nameLabel.Set("Name: " .. (plr and plr.Name or "-"))
            displayLabel.Set("Display: " .. (plr and plr.DisplayName or "-"))
            idLabel.Set("User Id: " .. (plr and tostring(plr.UserId) or "-"))
            avatar.Image = plr and ("rbxthumb://type=AvatarHeadShot&id=" .. plr.UserId .. "&w=150&h=150") or ""
            syncing = true
            prio.Set(plr and priority[plr.UserId] or "Neutral")
            syncing = false
            refresh()
        end

        refresh = function()
            for _, row in rows do row:Destroy() end
            table.clear(rows)
            local all = Players:GetPlayers()
            table.sort(all, function(a, b) return a.Name:lower() < b.Name:lower() end)
            for order, plr in all do
                if filter == "" or plr.Name:lower():find(filter, 1, true) or plr.DisplayName:lower():find(filter, 1, true) then
                    local tag = plr == me and "Local" or priority[plr.UserId] or "Neutral"
                    local row = Core:Create("TextButton", {
                        Parent = list, LayoutOrder = order, AutoButtonColor = false, BorderSizePixel = 0,
                        Size = UDim2.new(1, -4, 0, 20), BackgroundColor3 = themes.preset.inline,
                        BackgroundTransparency = selected == plr and 0 or 1, Text = "",
                    })
                    for _, cell in { { plr.Name, 6, UDim2.new(1, -76, 1, 0), 0 }, { tag, -66, UDim2.new(0, 64, 1, 0), 1 } } do
                        local label = Core:Create("TextLabel", {
                            Parent = row, BackgroundTransparency = 1, FontFace = Core.Font, TextSize = 12,
                            Text = cell[1], Size = cell[3], Position = UDim2.new(cell[4], cell[2], 0, 0),
                            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                            TextColor3 = colors[tag] or themes.preset.text_color,
                        })
                        Core:Create("UIStroke", { Parent = label, LineJoinMode = Enum.LineJoinMode.Miter })
                    end
                    row.MouseButton1Click:Connect(function() select(plr) end)
                    rows[#rows + 1] = row
                end
            end
        end

        Core:Connection(Players.PlayerAdded, function() refresh() end)
        Core:Connection(Players.PlayerRemoving, function(plr)
            if selected == plr then select(nil) end
            task.defer(refresh)
        end)
        refresh()
    end

    function Core:CreateSettingsPage()
        if Core.WantPlayerList then
            local okList, errList = pcall(buildPlayerList)
            if not okList then warn("Player list: " .. tostring(errList)) end
        end

        local ok, err = pcall(RawConfigs, Core, rawWindow)
        if not ok then warn("Settings tab: " .. tostring(err)) end
        if not Core.SettingsMenuTab then return end

        local extra = RawSection(Core.SettingsMenuTab, { Name = "Extra", Side = "Right" })
        local menu = wrap(function() return extra end)
        menu:Toggle({
            Name = "ESP preview", Flag = "compat_esp_preview", Default = false,
            Callback = function(v)
                if Core.PreviewObj then Core.PreviewObj:SetVisibility(v) end
            end,
        })
        menu:Button({ Name = "Unload", Callback = function() Core:Unload() end })
        Core.MenuSectionObj = menu
        window.Pages[#window.Pages + 1] = { SubPages = {} }
    end

    Core.Unload = function() RawUnload(Core) end
end

return Library
