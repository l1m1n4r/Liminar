(function()
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local HttpService = game:GetService("HttpService")
    local TeleportService = game:GetService("TeleportService")
    local MarketplaceService = game:GetService("MarketplaceService")
    local CoreGui = game:GetService("CoreGui")

    local LocalPlayer = Players.LocalPlayer
    local versionLabel = "v0.2.0"
    local iconUrl = "https://raw.githubusercontent.com/MCUpload123/images/main/liminar.jpg"
    local discordInvite = "https://discord.gg/R5JKyWQ2AG"
    local rootFolder = "liminar"
    local thumbFolder = "liminar/loader"
    local accentFile = "liminar/accent.txt"
    local winWidth = 760
    local winHeight = 540
    local pureWhite = Color3.new(1, 1, 1)
    local ink = Color3.fromRGB(17, 17, 17)
    local scrambleChars = "!<>-_\\/[]{}=+*^?#abcdefghijklmnopqrstuvwxyz0123456789"

    local mapsUrl = "https://raw.githubusercontent.com/l1m1n4r/Liminar/refs/heads/main/maps.lua"
    local localMaps = {
        {
            name = "Murder Mystery 2",
            universeId = 66654135,
            placeId = 142823291,
            status = "online",
            script = "https://raw.githubusercontent.com/l1m1n4r/Liminar/refs/heads/main/game/mm2-_.lua",
            tags = { "mm2", "murder" },
        },
    }

    local statusStyles = {
        online = { label = "ONLINE", color = Color3.fromRGB(52, 211, 123), action = "Online" },
        maintenance = { label = "UNDER MAINTENANCE", color = Color3.fromRGB(245, 185, 66), action = "Under maintenance" },
        unavailable = { label = "UNAVAILABLE", color = Color3.fromRGB(255, 107, 90), action = "Unavailable" },
        soon = { label = "COMING SOON", color = Color3.fromRGB(128, 160, 255), action = "Coming soon" },
    }

    local palette = {
        win = Color3.fromRGB(12, 12, 14),
        card = Color3.fromRGB(22, 22, 26),
        field = Color3.fromRGB(30, 30, 35),
        line = Color3.fromRGB(42, 42, 49),
        text = Color3.fromRGB(241, 241, 243),
        muted = Color3.fromRGB(140, 140, 150),
        disabled = Color3.fromRGB(38, 38, 44),
        accent = Color3.fromRGB(255, 99, 173),
        go = Color3.fromRGB(52, 211, 123),
        discord = Color3.fromRGB(88, 101, 242),
        neutral = Color3.fromRGB(150, 150, 160),
    }

    local tweenQuick = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tweenToast = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local tweenEnter = TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local tweenOpen = TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local function parseHex(text)
        if type(text) ~= "string" then
            return nil
        end
        local hex = string.gsub(string.gsub(text, "#", ""), "%s", "")
        if #hex ~= 6 or not string.find(hex, "^%x+$") then
            return nil
        end
        return Color3.fromRGB(tonumber(string.sub(hex, 1, 2), 16), tonumber(string.sub(hex, 3, 4), 16), tonumber(string.sub(hex, 5, 6), 16))
    end

    local function ensureFolder(path)
        if type(makefolder) ~= "function" then
            return
        end
        if type(isfolder) == "function" and isfolder(path) then
            return
        end
        pcall(makefolder, path)
    end

    local function loadAccent()
        if type(isfile) ~= "function" or type(readfile) ~= "function" then
            return nil
        end
        local ok, data = pcall(function()
            if isfile(accentFile) then
                return readfile(accentFile)
            end
            return nil
        end)
        if ok then
            return parseHex(data)
        end
        return nil
    end

    palette.accent = loadAccent() or palette.accent

    local function fileReady()
        return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" and type(getcustomasset) == "function"
    end

    local function make(class, props)
        local inst = Instance.new(class)
        for key, value in pairs(props) do
            inst[key] = value
        end
        return inst
    end

    local function round(inst, radius)
        return make("UICorner", { CornerRadius = UDim.new(0, radius), Parent = inst })
    end

    local function stroke(inst, color, thickness, transparency)
        return make("UIStroke", {
            Color = color,
            Thickness = thickness or 1,
            Transparency = transparency or 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = inst,
        })
    end

    local function tween(inst, info, props)
        local running = TweenService:Create(inst, info, props)
        running:Play()
        return running
    end

    local function scramble(label, text, duration)
        local total = #text
        local started = os.clock()
        task.spawn(function()
            while label.Parent do
                local progress = math.clamp((os.clock() - started) / duration, 0, 1)
                local resolved = math.floor(progress * total)
                local out = {}
                for index = 1, total do
                    local char = string.sub(text, index, index)
                    if index <= resolved or char == " " then
                        out[index] = char
                    else
                        local pick = math.random(1, #scrambleChars)
                        out[index] = string.sub(scrambleChars, pick, pick)
                    end
                end
                label.Text = table.concat(out)
                if progress >= 1 then
                    break
                end
                task.wait(0.03)
            end
            if label.Parent then
                label.Text = text
            end
        end)
    end

    local function httpGet(url)
        if type(request) == "function" then
            local ok, response = pcall(request, { Url = url, Method = "GET" })
            if ok and type(response) == "table" and type(response.Body) == "string" then
                local code = response.StatusCode
                if response.Success == true or (type(code) == "number" and code >= 200 and code < 300) then
                    return response.Body
                end
            end
        end
        local ok, body = pcall(game.HttpGet, game, url)
        if ok and type(body) == "string" then
            return body
        end
        return nil
    end

    local function decodeJson(body)
        if type(body) ~= "string" then
            return nil
        end
        local ok, decoded = pcall(HttpService.JSONDecode, HttpService, body)
        if ok and type(decoded) == "table" then
            return decoded
        end
        return nil
    end

    local function firstRecord(decoded)
        if decoded and type(decoded.data) == "table" and type(decoded.data[1]) == "table" then
            return decoded.data[1]
        end
        return nil
    end

    local function isImageBody(body)
        if type(body) ~= "string" then
            return false
        end
        return string.sub(body, 1, 8) == "\137PNG\r\n\26\n" or string.sub(body, 1, 3) == "\255\216\255"
    end

    local function retry(attempts, fn)
        for attempt = 1, attempts do
            local result = fn()
            if result ~= nil then
                return result
            end
            if attempt < attempts then
                task.wait(attempt)
            end
        end
        return nil
    end

    local function fetchGameInfo(universeId)
        local info = {}
        local detail = firstRecord(decodeJson(httpGet("https://games.roblox.com/v1/games?universeIds=" .. tostring(universeId))))
        if detail and type(detail.name) == "string" then
            info.name = detail.name
        end
        info.thumbUrl = retry(3, function()
            local thumb = firstRecord(decodeJson(httpGet("https://thumbnails.roblox.com/v1/games/icons?universeIds=" .. tostring(universeId) .. "&returnPolicy=PlaceHolder&size=256x256&format=Png&isCircular=false")))
            if thumb and type(thumb.imageUrl) == "string" then
                return thumb.imageUrl
            end
            return nil
        end)
        return info
    end

    local function cacheAsset(path, url)
        if not fileReady() or not url then
            return nil
        end
        local ok, asset = pcall(function()
            if isfile(path) and isImageBody(readfile(path)) then
                return getcustomasset(path)
            end
            local body = retry(3, function()
                local data = httpGet(url)
                if isImageBody(data) then
                    return data
                end
                return nil
            end)
            if not body then
                return nil
            end
            writefile(path, body)
            return getcustomasset(path)
        end)
        if ok then
            return asset
        end
        return nil
    end

    local function thumbAsset(universeId, url)
        if not url then
            return nil
        end
        ensureFolder(rootFolder)
        ensureFolder(thumbFolder)
        return cacheAsset(thumbFolder .. "/" .. tostring(universeId) .. ".png", url)
    end

    local function logoAsset()
        ensureFolder(rootFolder)
        return cacheAsset(rootFolder .. "/liminar.jpg", iconUrl)
    end

    local function copyText(text)
        if type(setclipboard) == "function" then
            return (pcall(setclipboard, text))
        end
        if type(toclipboard) == "function" then
            return (pcall(toclipboard, text))
        end
        return false
    end

    local function sanitizeMaps(list)
        if type(list) ~= "table" then
            return nil
        end
        local clean = {}
        for _, raw in ipairs(list) do
            if type(raw) == "table" and type(raw.name) == "string" and type(raw.universeId) == "number" and type(raw.placeId) == "number" and statusStyles[raw.status] then
                table.insert(clean, {
                    name = raw.name,
                    universeId = raw.universeId,
                    placeId = raw.placeId,
                    status = raw.status,
                    script = type(raw.script) == "string" and raw.script or "",
                    tags = type(raw.tags) == "table" and raw.tags or {},
                })
            end
        end
        return clean
    end

    local function compileMaps(body)
        if type(loadstring) ~= "function" or type(body) ~= "string" then
            return nil
        end
        local chunk = loadstring(body .. "\nreturn maps")
        if not chunk then
            chunk = loadstring(body)
        end
        if not chunk then
            return nil
        end
        local ok, result = pcall(chunk)
        if ok and type(result) == "table" then
            return result
        end
        return nil
    end

    local function loadMaps()
        if mapsUrl ~= "" then
            local remote = sanitizeMaps(compileMaps(retry(3, function()
                return httpGet(mapsUrl)
            end)))
            if remote and #remote > 0 then
                return remote
            end
            warn("[liminar] remote map list failed, using built-in list")
        end
        return sanitizeMaps(localMaps) or {}
    end

    local maps = loadMaps()

    local guiParent = (gethui and gethui()) or CoreGui
    local stale = guiParent:FindFirstChild("_liminar_script_loader")
    if stale then
        stale:Destroy()
    end

    local gui = make("ScreenGui", {
        Name = "_liminar_script_loader",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 80,
        Parent = guiParent,
    })
    if syn and syn.protect_gui then
        syn.protect_gui(gui)
    end

    local alive = true
    local connections = {}
    local cards = {}
    local currentEntry = nil
    local unsupportedName = nil
    local activeToast = nil

    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
    local baseScale = math.clamp(math.min(viewport.X * 0.94 / winWidth, viewport.Y * 0.9 / winHeight), 0.4, 1)

    local window = make("CanvasGroup", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(winWidth, winHeight),
        BackgroundColor3 = palette.win,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        GroupTransparency = 1,
        Parent = gui,
    })
    round(window, 16)
    stroke(window, palette.line, 1)
    local windowScale = make("UIScale", { Scale = baseScale * 0.92, Parent = window })

    local particleLayer = make("Frame", {
        Name = "Particles",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = window,
    })
    local particles = {}
    for index = 1, 26 do
        local size = math.random(2, 4)
        local dot = make("Frame", {
            Size = UDim2.fromOffset(size, size),
            BackgroundColor3 = palette.accent,
            BackgroundTransparency = 0.6 + math.random() * 0.3,
            BorderSizePixel = 0,
            Parent = particleLayer,
        })
        round(dot, 4)
        particles[index] = {
            frame = dot,
            x = math.random() * winWidth,
            y = math.random() * winHeight,
            ax = 10 + math.random() * 22,
            ay = 8 + math.random() * 18,
            sx = 0.15 + math.random() * 0.35,
            sy = 0.15 + math.random() * 0.35,
            phase = math.random() * 6.283,
        }
    end

    local function makePill(parent, position, anchor, text, color, pulse)
        local frame = make("Frame", {
            AnchorPoint = anchor,
            Position = position,
            Size = UDim2.fromOffset(0, 22),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = color,
            BackgroundTransparency = 0.86,
            BorderSizePixel = 0,
            Parent = parent,
        })
        round(frame, 11)
        local edge = stroke(frame, color, 1, 0.45)
        make("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 11), Parent = frame })
        make("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = frame,
        })
        local dot = make("Frame", {
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            LayoutOrder = 1,
            Parent = frame,
        })
        round(dot, 3)
        local label = make("TextLabel", {
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = color,
            Text = text,
            LayoutOrder = 2,
            Parent = frame,
        })
        if pulse then
            tween(dot, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.7 })
        end
        return { frame = frame, stroke = edge, dot = dot, label = label }
    end

    local function paintPill(pill, color, text)
        pill.frame.BackgroundColor3 = color
        pill.stroke.Color = color
        pill.dot.BackgroundColor3 = color
        pill.label.TextColor3 = color
        pill.label.Text = text
    end

    local function discordGlyph(parent, x, y)
        local body = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(16, 12),
            BackgroundColor3 = pureWhite,
            BorderSizePixel = 0,
            Parent = parent,
        })
        round(body, 6)
        for _, offset in ipairs({ 5, 11 }) do
            local eye = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, offset, 0.5, 0),
                Size = UDim2.fromOffset(3, 4),
                BackgroundColor3 = palette.discord,
                BorderSizePixel = 0,
                Parent = body,
            })
            round(eye, 2)
        end
    end

    local function showToast(message)
        if activeToast then
            activeToast:Destroy()
        end
        local holder = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -18),
            Size = UDim2.fromOffset(0, 36),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = palette.field,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = window,
        })
        activeToast = holder
        round(holder, 10)
        local edge = stroke(holder, palette.accent, 1, 1)
        make("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16), Parent = holder })
        local text = make("TextLabel", {
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextColor3 = palette.text,
            TextTransparency = 1,
            Text = message,
            Parent = holder,
        })
        tween(holder, tweenToast, { BackgroundTransparency = 0 })
        tween(edge, tweenToast, { Transparency = 0.3 })
        tween(text, tweenToast, { TextTransparency = 0 })
        task.delay(2.6, function()
            if activeToast ~= holder then
                return
            end
            tween(holder, tweenToast, { BackgroundTransparency = 1 })
            tween(edge, tweenToast, { Transparency = 1 })
            tween(text, tweenToast, { TextTransparency = 1 })
            task.delay(0.35, function()
                holder:Destroy()
            end)
        end)
    end

    local header = make("Frame", {
        Name = "Header",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 64),
        Parent = window,
    })
    make("Frame", {
        Name = "Rule",
        BackgroundColor3 = palette.line,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 64),
        Size = UDim2.new(1, 0, 0, 1),
        Parent = window,
    })

    local mark = make("Frame", {
        Position = UDim2.fromOffset(20, 16),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = palette.accent,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = header,
    })
    round(mark, 9)
    local logo = logoAsset()
    make("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBlack,
        TextSize = 16,
        TextColor3 = ink,
        Text = "L",
        Visible = logo == nil,
        Parent = mark,
    })
    if logo then
        make("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = logo,
            ScaleType = Enum.ScaleType.Crop,
            Parent = mark,
        })
    end

    local titleLabel = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(62, 12),
        Size = UDim2.fromOffset(300, 24),
        Font = Enum.Font.GothamBlack,
        TextSize = 20,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = palette.text,
        Text = "",
        Parent = header,
    })
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(62, 36),
        Size = UDim2.fromOffset(300, 16),
        Font = Enum.Font.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = palette.muted,
        Text = "SCRIPT LOADER · MULTI-MAP",
        Parent = header,
    })

    local versionFrame = make("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -200, 0, 20),
        Size = UDim2.fromOffset(56, 24),
        BackgroundColor3 = palette.field,
        BorderSizePixel = 0,
        Parent = header,
    })
    round(versionFrame, 7)
    stroke(versionFrame, palette.line, 1)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = palette.muted,
        Text = versionLabel,
        Parent = versionFrame,
    })

    local discordButton = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -62, 0, 16),
        Size = UDim2.fromOffset(128, 32),
        AutoButtonColor = false,
        BackgroundColor3 = palette.discord,
        BorderSizePixel = 0,
        Text = "",
        Parent = header,
    })
    round(discordButton, 9)
    discordGlyph(discordButton, 20, 16)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(38, 0),
        Size = UDim2.new(1, -46, 1, 0),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = pureWhite,
        Text = "Discord",
        Parent = discordButton,
    })

    local closeButton = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -20, 0, 16),
        Size = UDim2.fromOffset(32, 32),
        AutoButtonColor = false,
        BackgroundColor3 = palette.field,
        BorderSizePixel = 0,
        Text = "",
        Parent = header,
    })
    round(closeButton, 9)
    stroke(closeButton, palette.line, 1)
    for _, angle in ipairs({ 45, -45 }) do
        local bar = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(12, 2),
            Rotation = angle,
            BackgroundColor3 = palette.muted,
            BorderSizePixel = 0,
            Parent = closeButton,
        })
        round(bar, 1)
    end

    local locationCard = make("Frame", {
        Position = UDim2.fromOffset(20, 80),
        Size = UDim2.fromOffset(winWidth - 40, 64),
        BackgroundColor3 = palette.card,
        BorderSizePixel = 0,
        Parent = window,
    })
    round(locationCard, 12)
    stroke(locationCard, palette.line, 1)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 11),
        Size = UDim2.fromOffset(300, 14),
        Font = Enum.Font.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = palette.muted,
        Text = "YOU ARE IN",
        Parent = locationCard,
    })
    local locationName = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 28),
        Size = UDim2.new(1, -250, 0, 26),
        Font = Enum.Font.GothamBold,
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextColor3 = palette.text,
        Text = "Detecting map...",
        Parent = locationCard,
    })
    local locationPill = makePill(locationCard, UDim2.new(1, -16, 0.5, 0), Vector2.new(1, 0.5), "NOT SUPPORTED", palette.neutral, false)

    local function refreshLocation()
        if currentEntry then
            local style = statusStyles[currentEntry.status] or statusStyles.unavailable
            locationName.Text = currentEntry.displayName
            paintPill(locationPill, style.color, "SUPPORTED · " .. style.label)
        else
            locationName.Text = unsupportedName or "Detecting map..."
            paintPill(locationPill, palette.neutral, "NOT SUPPORTED")
        end
    end

    local searchFrame = make("Frame", {
        Position = UDim2.fromOffset(20, 158),
        Size = UDim2.fromOffset(winWidth - 40, 40),
        BackgroundColor3 = palette.card,
        BorderSizePixel = 0,
        Parent = window,
    })
    round(searchFrame, 10)
    local searchStroke = stroke(searchFrame, palette.line, 1)
    local searchGlyph = make("Frame", {
        Position = UDim2.fromOffset(16, 12),
        Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 1,
        Parent = searchFrame,
    })
    local searchRing = make("Frame", {
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.fromOffset(11, 11),
        BackgroundTransparency = 1,
        Parent = searchGlyph,
    })
    round(searchRing, 6)
    stroke(searchRing, palette.muted, 2)
    make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(13, 13),
        Size = UDim2.fromOffset(6, 2),
        Rotation = 45,
        BackgroundColor3 = palette.muted,
        BorderSizePixel = 0,
        Parent = searchGlyph,
    })
    local searchBox = make("TextBox", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(42, 0),
        Size = UDim2.new(1, -170, 1, 0),
        ClearTextOnFocus = false,
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = palette.text,
        PlaceholderText = "Search maps or tags",
        PlaceholderColor3 = palette.muted,
        Text = "",
        Parent = searchFrame,
    })
    local countLabel = make("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(120, 16),
        BackgroundTransparency = 1,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextColor3 = palette.muted,
        Text = "",
        Parent = searchFrame,
    })
    searchBox.Focused:Connect(function()
        tween(searchStroke, tweenQuick, { Color = palette.accent })
    end)
    searchBox.FocusLost:Connect(function()
        tween(searchStroke, tweenQuick, { Color = palette.line })
    end)

    local listFrame = make("ScrollingFrame", {
        Name = "Maps",
        Position = UDim2.fromOffset(20, 212),
        Size = UDim2.fromOffset(winWidth - 40, winHeight - 230),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = palette.muted,
        Parent = window,
    })
    make("UIGridLayout", {
        CellSize = UDim2.fromOffset(344, 124),
        CellPadding = UDim2.fromOffset(20, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = listFrame,
    })
    make("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 10), Parent = listFrame })

    local emptyLabel = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(20, 212),
        Size = UDim2.fromOffset(winWidth - 40, 40),
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
        TextColor3 = palette.muted,
        Text = "",
        Visible = false,
        Parent = window,
    })

    local function actionMode(entry)
        if entry.status ~= "online" then
            return "disabled"
        end
        if entry.universeId == game.GameId then
            return "load"
        end
        return "teleport"
    end

    local function paintAction(card)
        card.mode = actionMode(card.entry)
        local action = card.action
        if card.mode == "disabled" then
            action.BackgroundColor3 = palette.disabled
            action.TextColor3 = palette.muted
            action.Text = card.style.action
        elseif card.mode == "load" then
            action.BackgroundColor3 = palette.go
            action.TextColor3 = ink
            action.Text = "Load script"
        else
            action.BackgroundColor3 = palette.go
            action.TextColor3 = ink
            action.Text = "Go to that game"
        end
    end

    local function performAction(card)
        if card.busy or card.mode == "disabled" then
            return
        end
        if not LocalPlayer then
            showToast("Player is not ready. No changes were applied.")
            return
        end
        if card.mode == "teleport" then
            local ok, err = pcall(TeleportService.Teleport, TeleportService, card.entry.placeId, LocalPlayer)
            if not ok then
                showToast("Teleport failed: " .. tostring(err))
            end
            return
        end
        if card.entry.script == "" then
            showToast("No script is configured for " .. card.entry.name .. ". No changes were applied.")
            return
        end
        card.busy = true
        card.action.Text = "Loading..."
        task.spawn(function()
            local ok, err = pcall(function()
                local source = httpGet(card.entry.script)
                if not source then
                    error("download failed", 0)
                end
                local chunk, compileError = loadstring(source)
                if not chunk then
                    error(compileError, 0)
                end
                chunk()
            end)
            card.busy = false
            if ok then
                card.action.Text = "Loaded"
                showToast(card.entry.displayName .. " script loaded")
            else
                paintAction(card)
                showToast("Load failed: " .. tostring(err))
            end
        end)
    end

    local function buildCard(entry)
        local style = statusStyles[entry.status] or statusStyles.unavailable
        local cell = make("Frame", {
            Name = "Cell",
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(344, 124),
            LayoutOrder = #cards + 1,
            Parent = listFrame,
        })
        local inner = make("CanvasGroup", {
            Name = "Inner",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = palette.card,
            BorderSizePixel = 0,
            GroupTransparency = 1,
            Parent = cell,
        })
        round(inner, 14)
        local edge = stroke(inner, palette.line, 1)
        local hover = make("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            Parent = inner,
        })
        local thumb = make("Frame", {
            Position = UDim2.fromOffset(12, 12),
            Size = UDim2.fromOffset(100, 100),
            BackgroundColor3 = palette.field,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = inner,
        })
        round(thumb, 10)
        make("UIGradient", { Rotation = 135, Color = ColorSequence.new(palette.field, palette.line), Parent = thumb })
        local initial = make("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Font = Enum.Font.GothamBlack,
            TextSize = 38,
            TextColor3 = palette.muted,
            Text = string.upper(string.sub(entry.name, 1, 1)),
            Parent = thumb,
        })
        local image = make("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Crop,
            ImageTransparency = 1,
            Parent = thumb,
        })
        round(image, 10)
        local nameLabel = make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(124, 14),
            Size = UDim2.fromOffset(208, 22),
            Font = Enum.Font.GothamBold,
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = palette.text,
            Text = entry.name,
            Parent = inner,
        })
        local pill = makePill(inner, UDim2.fromOffset(124, 44), Vector2.new(0, 0), style.label, style.color, entry.status == "online")
        make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(124, 70),
            Size = UDim2.fromOffset(208, 14),
            Font = Enum.Font.Code,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = palette.muted,
            Text = table.concat(entry.tags, "  ·  "),
            Parent = inner,
        })
        local action = make("TextButton", {
            Position = UDim2.fromOffset(124, 88),
            Size = UDim2.fromOffset(208, 24),
            AutoButtonColor = false,
            BorderSizePixel = 0,
            BackgroundColor3 = palette.go,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextColor3 = ink,
            Text = "",
            Parent = inner,
        })
        round(action, 8)

        local card = {
            entry = entry,
            style = style,
            cell = cell,
            inner = inner,
            edge = edge,
            name = nameLabel,
            pill = pill,
            image = image,
            initial = initial,
            action = action,
            shown = true,
            busy = false,
            mode = "disabled",
        }

        hover.MouseEnter:Connect(function()
            tween(edge, tweenQuick, { Color = palette.accent, Transparency = 0.25 })
        end)
        hover.MouseLeave:Connect(function()
            tween(edge, tweenQuick, { Color = palette.line, Transparency = 0 })
        end)
        action.MouseButton1Click:Connect(function()
            performAction(card)
        end)
        paintAction(card)
        return card
    end

    for _, entry in ipairs(maps) do
        entry.displayName = entry.name
        if entry.universeId == game.GameId then
            currentEntry = entry
        end
        table.insert(cards, buildCard(entry))
    end

    local function matchesQuery(entry, query)
        if string.find(string.lower(entry.displayName), query, 1, true) then
            return true
        end
        for _, tag in ipairs(entry.tags) do
            if string.find(string.lower(tag), query, 1, true) then
                return true
            end
        end
        return false
    end

    local function playEntrance(card, delayTime)
        card.inner.GroupTransparency = 1
        card.inner.Position = UDim2.fromOffset(0, 18)
        task.delay(delayTime, function()
            if card.inner.Parent then
                tween(card.inner, tweenEnter, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) })
            end
        end)
    end

    local function applyFilter()
        local query = string.lower(searchBox.Text)
        local visibleCount = 0
        for _, card in ipairs(cards) do
            local show = query == "" or matchesQuery(card.entry, query)
            if show and not card.shown then
                playEntrance(card, 0)
            end
            card.cell.Visible = show
            card.shown = show
            if show then
                visibleCount = visibleCount + 1
            end
        end
        countLabel.Text = visibleCount == 1 and "1 map" or (visibleCount .. " maps")
        emptyLabel.Visible = visibleCount == 0
        emptyLabel.Text = "No maps match \"" .. searchBox.Text .. "\""
    end

    local function hydrate(card)
        local entry = card.entry
        local info = fetchGameInfo(entry.universeId)
        if info.name then
            entry.displayName = info.name
            scramble(card.name, info.name, 0.6)
            card.initial.Text = string.upper(string.sub(info.name, 1, 1))
            if currentEntry == entry then
                refreshLocation()
            end
            applyFilter()
        end
        local asset = thumbAsset(entry.universeId, info.thumbUrl)
        if asset and card.image.Parent then
            card.image.Image = asset
            card.initial.Visible = false
            tween(card.image, tweenEnter, { ImageTransparency = 0 })
        elseif not asset then
            warn("[liminar] cover unavailable for universe " .. tostring(entry.universeId) .. (info.thumbUrl and " (image download failed)" or " (no thumbnail url)"))
        end
    end

    local function intro()
        tween(window, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { GroupTransparency = 0 })
        tween(windowScale, tweenOpen, { Scale = baseScale })
        local band = make("Frame", {
            Size = UDim2.new(1, 0, 0, 90),
            Position = UDim2.new(0, 0, 0, -90),
            BackgroundColor3 = palette.accent,
            BorderSizePixel = 0,
            Parent = window,
        })
        make("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.9, 0.6),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Parent = band,
        })
        tween(band, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = UDim2.new(0, 0, 0, winHeight) })
        task.delay(0.95, function()
            band:Destroy()
        end)
        scramble(titleLabel, "liminar", 0.9)
        for index, card in ipairs(cards) do
            playEntrance(card, 0.2 + index * 0.07)
        end
    end

    local function destroyLoader()
        if not alive then
            return
        end
        alive = false
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        table.clear(connections)
        gui:Destroy()
    end

    table.insert(connections, searchBox:GetPropertyChangedSignal("Text"):Connect(applyFilter))

    table.insert(connections, UserInputService.InputBegan:Connect(function(input, processed)
        if processed or not alive then
            return
        end
        if input.KeyCode == Enum.KeyCode.Insert then
            gui.Enabled = not gui.Enabled
        end
    end))

    local clock = 0
    table.insert(connections, RunService.RenderStepped:Connect(function(dt)
        clock = clock + dt
        for _, particle in ipairs(particles) do
            particle.frame.Position = UDim2.fromOffset(
                (particle.x + math.sin(clock * particle.sx + particle.phase) * particle.ax) % winWidth,
                (particle.y + math.cos(clock * particle.sy + particle.phase) * particle.ay) % winHeight
            )
        end
    end))

    closeButton.MouseButton1Click:Connect(destroyLoader)

    discordButton.MouseButton1Click:Connect(function()
        if copyText(discordInvite) then
            showToast("Discord invite copied to clipboard")
        else
            showToast("Clipboard unavailable · " .. discordInvite)
        end
    end)

    applyFilter()
    refreshLocation()
    intro()

    if not currentEntry then
        task.spawn(function()
            local info = fetchGameInfo(game.GameId)
            local name = info.name
            if not name then
                local ok, product = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
                if ok and type(product) == "table" and type(product.Name) == "string" then
                    name = product.Name
                end
            end
            if alive then
                unsupportedName = name or ("Place " .. tostring(game.PlaceId))
                refreshLocation()
            end
        end)
    end

    task.spawn(function()
        for _, card in ipairs(cards) do
            if not alive then
                return
            end
            hydrate(card)
            task.wait(0.25)
        end
    end)
end)()
