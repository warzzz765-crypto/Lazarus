--// Servicios
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera

--// Configuración del Aimbot, Silent Aim y ESP
local Config = {
	AimbotEnabled = false,
	StrongAimbot = true,
	SilentAim = false,
	ESPLines = true,
	ESPSkeleton = true,
	TeamCheck = true,
	ShowFOV = true,
	RainbowFOV = true,
	FOVRadius = 130,
	Smoothness = 0.18,
	AimStrength = 0.85,
	TargetPart = "Head",
	SelectedPlayerName = nil,
	MenuOpen = true
}

--// IDs de imagen (pon aquí tus IDs de Roblox: "rbxassetid://123456789")
local BackgroundAssetId = "rbxassetid://0"
local LazarusLogoAssetId = "rbxassetid://0"

local function resolveRobloxAsset(assetId)
	if typeof(assetId) == "string" and assetId ~= "" and assetId ~= "rbxassetid://0" then
		return assetId
	end
	return ""
end

local ResolvedBgImage = resolveRobloxAsset(BackgroundAssetId)
local ResolvedLogoImage = resolveRobloxAsset(LazarusLogoAssetId)

local StaticFOVColor = Color3.fromRGB(220, 220, 220)
local StaticESPColor = Color3.fromRGB(235, 110, 45)
local AccentCrimson = Color3.fromRGB(195, 45, 75)
local RainbowSpeed = 0.45

--// Conexiones de huesos para Skeleton ESP (R15 y R6)
local SkeletonConnections = {
	-- R15
	{"Head", "UpperTorso"},
	{"UpperTorso", "LowerTorso"},
	{"UpperTorso", "LeftUpperArm"},
	{"LeftUpperArm", "LeftLowerArm"},
	{"LeftLowerArm", "LeftHand"},
	{"UpperTorso", "RightUpperArm"},
	{"RightUpperArm", "RightLowerArm"},
	{"RightLowerArm", "RightHand"},
	{"LowerTorso", "LeftUpperLeg"},
	{"LeftUpperLeg", "LeftLowerLeg"},
	{"LeftLowerLeg", "LeftFoot"},
	{"LowerTorso", "RightUpperLeg"},
	{"RightUpperLeg", "RightLowerLeg"},
	{"RightLowerLeg", "RightFoot"},
	-- R6
	{"Head", "Torso"},
	{"Torso", "Left Arm"},
	{"Torso", "Right Arm"},
	{"Torso", "Left Leg"},
	{"Torso", "Right Leg"},
}

--// Crear interfaz oscura personalizada
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LazarusCustomUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentTarget = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.Parent = parentTarget

--// Animación de inicio (Splash Intro estilo Lazarus)
local function playIntroAnimation()
	local Splash = Instance.new("Frame")
	Splash.Name = "IntroSplash"
	Splash.Size = UDim2.fromScale(1.2, 1.2)
	Splash.Position = UDim2.fromScale(-0.1, -0.1)
	Splash.BackgroundColor3 = Color3.fromRGB(6, 6, 8)
	Splash.BackgroundTransparency = 0
	Splash.BorderSizePixel = 0
	Splash.ZIndex = 500
	Splash.Parent = ScreenGui

	local StreaksHolder = Instance.new("Frame")
	StreaksHolder.Size = UDim2.fromScale(1, 1)
	StreaksHolder.BackgroundTransparency = 1
	StreaksHolder.ClipsDescendants = true
	StreaksHolder.ZIndex = 501
	StreaksHolder.Parent = Splash

	local streaks = {}
	for i = 1, 14 do
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Size = UDim2.new(2.2, 0, 0, (i % 2 == 0) and 2 or 1)
		bar.Position = UDim2.fromScale(-0.35 + (i * 0.02), 1.15 - (i * 0.02))
		bar.Rotation = -38
		bar.BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(165, 35, 55) or Color3.fromRGB(95, 85, 95)
		bar.BackgroundTransparency = 0.88
		bar.BorderSizePixel = 0
		bar.ZIndex = 501
		bar.Parent = StreaksHolder
		table.insert(streaks, bar)
	end

	local TitleIntro = Instance.new("TextLabel")
	TitleIntro.AnchorPoint = Vector2.new(0.5, 0.5)
	TitleIntro.Position = UDim2.fromScale(0.5, 0.5)
	TitleIntro.Size = UDim2.fromOffset(500, 120)
	TitleIntro.BackgroundTransparency = 1
	TitleIntro.Text = "Lazarus"
	TitleIntro.Font = Enum.Font.Fondamento
	TitleIntro.TextSize = 72
	TitleIntro.TextColor3 = Color3.fromRGB(255, 255, 255)
	TitleIntro.TextTransparency = 1
	TitleIntro.ZIndex = 502
	TitleIntro.Parent = Splash

	local LogoIntro = nil
	if ResolvedLogoImage ~= "" then
		LogoIntro = Instance.new("ImageLabel")
		LogoIntro.AnchorPoint = Vector2.new(0.5, 0.5)
		LogoIntro.Position = UDim2.fromScale(0.5, 0.5)
		LogoIntro.Size = UDim2.fromOffset(340, 110)
		LogoIntro.BackgroundTransparency = 1
		LogoIntro.Image = ResolvedLogoImage
		LogoIntro.ScaleType = Enum.ScaleType.Fit
		LogoIntro.ImageTransparency = 1
		LogoIntro.ZIndex = 503
		LogoIntro.Parent = Splash
		TitleIntro.Visible = false
	end

	local Grad = Instance.new("UIGradient")
	Grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 35, 40)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(190, 45, 65)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(245, 220, 225)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 40, 46))
	})
	Grad.Offset = Vector2.new(-0.8, 0)
	Grad.Parent = TitleIntro

	task.spawn(function()
		if LogoIntro then
			TweenService:Create(LogoIntro, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				ImageTransparency = 0
			}):Play()
		else
			TweenService:Create(TitleIntro, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				TextTransparency = 0.08
			}):Play()
		end

		for idx, bar in ipairs(streaks) do
			task.delay(idx * 0.03, function()
				if bar and bar.Parent then
					TweenService:Create(bar, TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						Position = UDim2.fromScale(1.25, -0.25),
						BackgroundTransparency = 0.65
					}):Play()
				end
			end)
		end

		TweenService:Create(Grad, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Offset = Vector2.new(0.8, 0)
		}):Play()

		task.wait(1.95)

		if LogoIntro then
			TweenService:Create(LogoIntro, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				ImageTransparency = 1
			}):Play()
		else
			TweenService:Create(TitleIntro, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				TextTransparency = 1
			}):Play()
		end

		for _, bar in ipairs(streaks) do
			TweenService:Create(bar, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				BackgroundTransparency = 1
			}):Play()
		end
		local fadeBg = TweenService:Create(Splash, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1
		})
		fadeBg:Play()
		fadeBg.Completed:Wait()
		Splash:Destroy()
	end)
end

playIntroAnimation()

--// Contenedores para ESP Lines y ESP Skeleton
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ESPLinesFolder"
ESPFolder.Parent = ScreenGui

local SkeletonFolder = Instance.new("Folder")
SkeletonFolder.Name = "ESPSkeletonFolder"
SkeletonFolder.Parent = ScreenGui

local TracerPool = {}
local SkeletonPool = {}
local activeSegmentCount = 0

local function getSegmentLine(pool, folder, prefix, index, zIndex)
	local line = pool[index]
	if not line then
		line = Instance.new("Frame")
		line.Name = prefix .. tostring(index)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.BorderSizePixel = 0
		line.ZIndex = zIndex
		line.Parent = folder
		pool[index] = line
	end
	return line
end

local function hideAllTracers()
	for _, line in ipairs(TracerPool) do
		line.Visible = false
	end
end

local function hideAllSkeletons()
	for i = 1, activeSegmentCount do
		if SkeletonPool[i] then
			SkeletonPool[i].Visible = false
		end
	end
	activeSegmentCount = 0
end

local function updateLineSegment(line, startPos, endPos, color, thickness)
	local delta = endPos - startPos
	local length = delta.Magnitude
	if length < 1 then
		line.Visible = false
		return
	end

	local mid = (startPos + endPos) * 0.5
	local angleDeg = math.deg(math.atan2(delta.Y, delta.X))

	line.Position = UDim2.fromOffset(mid.X, mid.Y)
	line.Size = UDim2.fromOffset(length, thickness or 1.6)
	line.Rotation = angleDeg
	line.BackgroundColor3 = color
	line.Visible = true
end

--// Círculo FOV garantizado en pantalla (centrado exacto)
local FOVFrame = Instance.new("Frame")
FOVFrame.Name = "FOVCircleUI"
FOVFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FOVFrame.Position = UDim2.fromScale(0.5, 0.5)
FOVFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)
FOVFrame.BackgroundTransparency = 1
FOVFrame.Visible = Config.ShowFOV
FOVFrame.ZIndex = 100
FOVFrame.Parent = ScreenGui

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVFrame

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = StaticFOVColor
FOVStroke.Thickness = 2
FOVStroke.Transparency = 0.1
FOVStroke.Parent = FOVFrame

-- Botón flotante para minimizar / abrir (texto "Lazarus" con rainbow solo en las letras)
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Size = UDim2.fromOffset(95, 32)
ToggleButton.Position = UDim2.new(0, 16, 0.5, -16)
ToggleButton.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Text = "Lazarus"
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextSize = 12
ToggleButton.ZIndex = 120
ToggleButton.Parent = ScreenGui

local ToggleTextGradient = Instance.new("UIGradient")
ToggleTextGradient.Name = "RainbowTextGradient"
ToggleTextGradient.Parent = ToggleButton

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 8)
ToggleCorner.Parent = ToggleButton

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(70, 55, 65)
ToggleStroke.Thickness = 1
ToggleStroke.Parent = ToggleButton

-- Ventana principal ancha (horizontal) y por encima del FOV
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(470, 275)
MainFrame.Position = UDim2.new(0.5, -235, 0.5, -137)
MainFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
MainFrame.BackgroundTransparency = 0.05
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Visible = Config.MenuOpen
MainFrame.ZIndex = 150
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(255, 255, 255)
MainStroke.Thickness = 1.8
MainStroke.Parent = MainFrame

local MainBorderGradient = Instance.new("UIGradient")
MainBorderGradient.Name = "RainbowBorderGradient"
MainBorderGradient.Parent = MainStroke

-- Imagen de fondo opcional (solo si se configuró un ID válido)
if ResolvedBgImage ~= "" then
	local BgArt = Instance.new("ImageLabel")
	BgArt.Name = "CustomBackgroundArt"
	BgArt.Size = UDim2.fromScale(1, 1)
	BgArt.Position = UDim2.fromScale(0, 0)
	BgArt.BackgroundTransparency = 1
	BgArt.Image = ResolvedBgImage
	BgArt.ScaleType = Enum.ScaleType.Crop
	BgArt.ImageTransparency = 0.35
	BgArt.ZIndex = 151
	BgArt.Parent = MainFrame

	local DarkOverlay = Instance.new("Frame")
	DarkOverlay.Name = "DarkGlassOverlay"
	DarkOverlay.Size = UDim2.fromScale(1, 1)
	DarkOverlay.Position = UDim2.fromScale(0, 0)
	DarkOverlay.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
	DarkOverlay.BackgroundTransparency = 0.45
	DarkOverlay.BorderSizePixel = 0
	DarkOverlay.ZIndex = 152
	DarkOverlay.Parent = MainFrame
end

-- Barra superior
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
TopBar.BackgroundTransparency = 0.15
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 155
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 12)
TopCorner.Parent = TopBar

local dotColors = {
	Color3.fromRGB(225, 75, 85),
	Color3.fromRGB(235, 180, 65),
	Color3.fromRGB(80, 200, 130)
}
for idx, col in ipairs(dotColors) do
	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(8, 8)
	dot.Position = UDim2.fromOffset(12 + ((idx - 1) * 13), 17)
	dot.BackgroundColor3 = col
	dot.BorderSizePixel = 0
	dot.ZIndex = 156
	dot.Parent = TopBar

	local dCorner = Instance.new("UICorner")
	dCorner.CornerRadius = UDim.new(1, 0)
	dCorner.Parent = dot
end

local LogoHeader = nil
if ResolvedLogoImage ~= "" then
	LogoHeader = Instance.new("ImageLabel")
	LogoHeader.Size = UDim2.fromOffset(115, 28)
	LogoHeader.Position = UDim2.fromOffset(56, 7)
	LogoHeader.BackgroundTransparency = 1
	LogoHeader.Image = ResolvedLogoImage
	LogoHeader.ScaleType = Enum.ScaleType.Fit
	LogoHeader.ZIndex = 156
	LogoHeader.Parent = TopBar
end

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -95, 1, 0)
TitleLabel.Position = UDim2.fromOffset(LogoHeader and 175 or 56, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = LogoHeader and "" or "LAZARUS // AIM"
TitleLabel.TextColor3 = Color3.fromRGB(245, 240, 245)
TitleLabel.Font = Enum.Font.Fondamento
TitleLabel.TextSize = 16
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 156
TitleLabel.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(26, 26)
CloseBtn.Position = UDim2.new(1, -33, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(34, 30, 38)
CloseBtn.BackgroundTransparency = 0.15
CloseBtn.TextColor3 = Color3.fromRGB(235, 225, 230)
CloseBtn.Text = "×"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.ZIndex = 156
CloseBtn.Parent = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

-- Contenedor con desplazamiento suave para todas las opciones
local Container = Instance.new("ScrollingFrame")
Container.Size = UDim2.new(1, -18, 1, -54)
Container.Position = UDim2.fromOffset(12, 48)
Container.BackgroundTransparency = 1
Container.BorderSizePixel = 0
Container.ScrollBarThickness = 3
Container.ScrollBarImageColor3 = AccentCrimson
Container.CanvasSize = UDim2.new(0, 0, 0, 0)
Container.AutomaticCanvasSize = Enum.AutomaticSize.Y
Container.ZIndex = 155
Container.Parent = MainFrame

local ContainerPad = Instance.new("UIPadding")
ContainerPad.PaddingRight = UDim.new(0, 6)
ContainerPad.PaddingBottom = UDim.new(0, 6)
ContainerPad.Parent = Container

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 8)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = Container

-- Helper para crear switches (Toggle)
local function createToggle(text, defaultState, order, callback)
	local state = defaultState
	local Row = Instance.new("Frame")
	Row.Size = UDim2.new(1, 0, 0, 34)
	Row.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
	Row.BackgroundTransparency = 0.25
	Row.LayoutOrder = order
	Row.ZIndex = 155
	Row.Parent = Container

	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0, 7)
	Corner.Parent = Row

	local RowStroke = Instance.new("UIStroke")
	RowStroke.Color = Color3.fromRGB(75, 55, 68)
	RowStroke.Thickness = 0.8
	RowStroke.Transparency = 0.4
	RowStroke.Parent = Row

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1, -60, 1, 0)
	Label.Position = UDim2.fromOffset(10, 0)
	Label.BackgroundTransparency = 1
	Label.Text = text
	Label.TextColor3 = Color3.fromRGB(235, 232, 238)
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 12
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.ZIndex = 156
	Label.Parent = Row

	local Switch = Instance.new("TextButton")
	Switch.Size = UDim2.fromOffset(40, 20)
	Switch.Position = UDim2.new(1, -48, 0.5, -10)
	Switch.BackgroundColor3 = state and Color3.fromRGB(70, 140, 255) or Color3.fromRGB(45, 45, 52)
	Switch.Text = ""
	Switch.ZIndex = 156
	Switch.Parent = Row

	local SwitchCorner = Instance.new("UICorner")
	SwitchCorner.CornerRadius = UDim.new(1, 0)
	SwitchCorner.Parent = Switch

	local Knob = Instance.new("Frame")
	Knob.Size = UDim2.fromOffset(16, 16)
	Knob.Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
	Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Knob.ZIndex = 157
	Knob.Parent = Switch

	local KnobCorner = Instance.new("UICorner")
	KnobCorner.CornerRadius = UDim.new(1, 0)
	KnobCorner.Parent = Knob

	local function refresh()
		TweenService:Create(Switch, TweenInfo.new(0.15), {
			BackgroundColor3 = state and Color3.fromRGB(70, 140, 255) or Color3.fromRGB(45, 45, 52)
		}):Play()
		TweenService:Create(Knob, TweenInfo.new(0.15), {
			Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
		}):Play()
		callback(state)
	end

	Switch.MouseButton1Click:Connect(function()
		state = not state
		refresh()
	end)
end

-- Helper para botones de ciclo
local function createCycleButton(prefix, values, startIndex, order, callback)
	local idx = startIndex
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, 0, 0, 34)
	Btn.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
	Btn.BackgroundTransparency = 0.25
	Btn.TextColor3 = Color3.fromRGB(235, 232, 238)
	Btn.Font = Enum.Font.GothamMedium
	Btn.TextSize = 12
	Btn.LayoutOrder = order
	Btn.Text = prefix .. ": " .. tostring(values[idx])
	Btn.ZIndex = 156
	Btn.Parent = Container

	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0, 7)
	Corner.Parent = Btn

	local BtnStroke = Instance.new("UIStroke")
	BtnStroke.Color = Color3.fromRGB(75, 55, 68)
	BtnStroke.Thickness = 0.8
	BtnStroke.Transparency = 0.4
	BtnStroke.Parent = Btn

	Btn.MouseButton1Click:Connect(function()
		idx = (idx % #values) + 1
		local val = values[idx]
		Btn.Text = prefix .. ": " .. tostring(val)
		callback(val)
	end)
end

--// Opciones del menú
createToggle("Aimbot", Config.AimbotEnabled, 1, function(v)
	Config.AimbotEnabled = v
end)

createToggle("Aimbot Fuerte", Config.StrongAimbot, 2, function(v)
	Config.StrongAimbot = v
end)

createToggle("Silent Aim", Config.SilentAim, 3, function(v)
	Config.SilentAim = v
end)

createToggle("ESP Lines", Config.ESPLines, 4, function(v)
	Config.ESPLines = v
	if not v then
		hideAllTracers()
	end
end)

createToggle("ESP Skeleton", Config.ESPSkeleton, 5, function(v)
	Config.ESPSkeleton = v
	if not v then
		hideAllSkeletons()
	end
end)

createToggle("Team Check", Config.TeamCheck, 6, function(v)
	Config.TeamCheck = v
end)

createToggle("Mostrar FOV", Config.ShowFOV, 7, function(v)
	Config.ShowFOV = v
end)

createToggle("Rainbow FOV", Config.RainbowFOV, 8, function(v)
	Config.RainbowFOV = v
end)

createCycleButton("Radio FOV", {80, 130, 180, 240}, 2, 9, function(val)
	Config.FOVRadius = val
end)

createCycleButton("Fuerza Extra", {0.55, 0.85, 1.0}, 2, 10, function(val)
	Config.AimStrength = val
end)

createCycleButton("Suavizado", {0.08, 0.18, 0.35, 1.0}, 2, 11, function(val)
	Config.Smoothness = val
end)

--// Selector de jugador único para fijar aimbot solo en él
local PlayerPickerBtn = Instance.new("TextButton")
PlayerPickerBtn.Size = UDim2.new(1, 0, 0, 34)
PlayerPickerBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
PlayerPickerBtn.BackgroundTransparency = 0.25
PlayerPickerBtn.TextColor3 = Color3.fromRGB(235, 232, 238)
PlayerPickerBtn.Font = Enum.Font.GothamMedium
PlayerPickerBtn.TextSize = 12
PlayerPickerBtn.LayoutOrder = 12
PlayerPickerBtn.Text = "Objetivo: Todos (FOV)"
PlayerPickerBtn.ZIndex = 156
PlayerPickerBtn.Parent = Container

local PickerCorner = Instance.new("UICorner")
PickerCorner.CornerRadius = UDim.new(0, 7)
PickerCorner.Parent = PlayerPickerBtn

local PickerStroke = Instance.new("UIStroke")
PickerStroke.Color = Color3.fromRGB(75, 55, 68)
PickerStroke.Thickness = 0.8
PickerStroke.Transparency = 0.4
PickerStroke.Parent = PlayerPickerBtn

local PlayerListPopup = Instance.new("Frame")
PlayerListPopup.Name = "PlayerListPopup"
PlayerListPopup.Size = UDim2.fromOffset(220, 220)
PlayerListPopup.Position = UDim2.new(0.5, 245, 0.5, -110)
PlayerListPopup.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
PlayerListPopup.BackgroundTransparency = 0.06
PlayerListPopup.BorderSizePixel = 0
PlayerListPopup.ClipsDescendants = true
PlayerListPopup.Visible = false
PlayerListPopup.ZIndex = 175
PlayerListPopup.Parent = ScreenGui

local PopupCorner = Instance.new("UICorner")
PopupCorner.CornerRadius = UDim.new(0, 10)
PopupCorner.Parent = PlayerListPopup

local PopupStroke = Instance.new("UIStroke")
PopupStroke.Color = AccentCrimson
PopupStroke.Thickness = 1.1
PopupStroke.Parent = PlayerListPopup

local PopupTitle = Instance.new("TextLabel")
PopupTitle.Size = UDim2.new(1, -16, 0, 30)
PopupTitle.Position = UDim2.fromOffset(8, 4)
PopupTitle.BackgroundTransparency = 1
PopupTitle.Text = "JUGADORES"
PopupTitle.TextColor3 = Color3.fromRGB(245, 240, 245)
PopupTitle.Font = Enum.Font.GothamBold
PopupTitle.TextSize = 12
PopupTitle.ZIndex = 176
PopupTitle.Parent = PlayerListPopup

local PlayerScroll = Instance.new("ScrollingFrame")
PlayerScroll.Size = UDim2.new(1, -12, 1, -40)
PlayerScroll.Position = UDim2.fromOffset(6, 34)
PlayerScroll.BackgroundTransparency = 1
PlayerScroll.BorderSizePixel = 0
PlayerScroll.ScrollBarThickness = 3
PlayerScroll.ScrollBarImageColor3 = AccentCrimson
PlayerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
PlayerScroll.ZIndex = 176
PlayerScroll.Parent = PlayerListPopup

local PlayerListLayout = Instance.new("UIListLayout")
PlayerListLayout.Padding = UDim.new(0, 5)
PlayerListLayout.SortOrder = Enum.SortOrder.LayoutOrder
PlayerListLayout.Parent = PlayerScroll

local function refreshPickerLabel()
	if Config.SelectedPlayerName then
		PlayerPickerBtn.Text = "Objetivo: " .. Config.SelectedPlayerName
	else
		PlayerPickerBtn.Text = "Objetivo: Todos (FOV)"
	end
end

local function rebuildPlayerList()
	for _, child in ipairs(PlayerScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local allBtn = Instance.new("TextButton")
	allBtn.Size = UDim2.new(1, -4, 0, 28)
	allBtn.BackgroundColor3 = (Config.SelectedPlayerName == nil) and Color3.fromRGB(70, 140, 255) or Color3.fromRGB(26, 26, 34)
	allBtn.TextColor3 = Color3.fromRGB(245, 245, 250)
	allBtn.Font = Enum.Font.GothamBold
	allBtn.TextSize = 11
	allBtn.LayoutOrder = 0
	allBtn.Text = "Todos (FOV)"
	allBtn.ZIndex = 177
	allBtn.Parent = PlayerScroll

	local allCorner = Instance.new("UICorner")
	allCorner.CornerRadius = UDim.new(0, 6)
	allCorner.Parent = allBtn

	allBtn.MouseButton1Click:Connect(function()
		Config.SelectedPlayerName = nil
		refreshPickerLabel()
		PlayerListPopup.Visible = false
		rebuildPlayerList()
	end)

	local orderIdx = 1
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			orderIdx += 1
			local isSelected = (Config.SelectedPlayerName == plr.Name)
			local pBtn = Instance.new("TextButton")
			pBtn.Size = UDim2.new(1, -4, 0, 28)
			pBtn.BackgroundColor3 = isSelected and Color3.fromRGB(195, 45, 75) or Color3.fromRGB(26, 26, 34)
			pBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
			pBtn.Font = Enum.Font.GothamMedium
			pBtn.TextSize = 11
			pBtn.LayoutOrder = orderIdx
			pBtn.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
			pBtn.ZIndex = 177
			pBtn.Parent = PlayerScroll

			local pCorner = Instance.new("UICorner")
			pCorner.CornerRadius = UDim.new(0, 6)
			pCorner.Parent = pBtn

			pBtn.MouseButton1Click:Connect(function()
				Config.SelectedPlayerName = plr.Name
				refreshPickerLabel()
				PlayerListPopup.Visible = false
				rebuildPlayerList()
			end)
		end
	end
end

PlayerPickerBtn.MouseButton1Click:Connect(function()
	local nextVisible = not PlayerListPopup.Visible
	if nextVisible then
		rebuildPlayerList()
	end
	PlayerListPopup.Visible = nextVisible
end)

Players.PlayerAdded:Connect(function()
	if PlayerListPopup.Visible then
		rebuildPlayerList()
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	if Config.SelectedPlayerName == plr.Name then
		Config.SelectedPlayerName = nil
		refreshPickerLabel()
	end
	if PlayerListPopup.Visible then
		rebuildPlayerList()
	end
end)

--// Sistema para arrastrar ventanas (táctil y mouse)
local function makeDraggable(dragHandle, targetFrame)
	local dragging = false
	local dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

makeDraggable(TopBar, MainFrame)
makeDraggable(ToggleButton, ToggleButton)

local function setMenuVisible(visible)
	Config.MenuOpen = visible
	MainFrame.Visible = visible
	if not visible then
		PlayerListPopup.Visible = false
	end
end

CloseBtn.MouseButton1Click:Connect(function()
	setMenuVisible(false)
end)

ToggleButton.MouseButton1Click:Connect(function()
	setMenuVisible(not Config.MenuOpen)
end)

--// Lógica de objetivos, Silent Aim y ESP
local function isValidTarget(player)
	if player == LocalPlayer then return false end
	if Config.SelectedPlayerName and player.Name ~= Config.SelectedPlayerName then
		return false
	end
	if Config.TeamCheck and LocalPlayer.Team and player.Team == LocalPlayer.Team then
		return false
	end

	local character = player.Character
	if not character then return false end
	if character:FindFirstChildOfClass("ForceField") then return false end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return false end

	local part = character:FindFirstChild(Config.TargetPart) or character:FindFirstChild("HumanoidRootPart")
	if not part then return false end

	return true, part
end

local function getClosestTarget()
	Camera = workspace.CurrentCamera
	if not Camera then return nil end

	if Config.SelectedPlayerName then
		local lockedPlayer = Players:FindFirstChild(Config.SelectedPlayerName)
		if lockedPlayer then
			local ok, part = isValidTarget(lockedPlayer)
			if ok and part then
				return part
			end
		end
		return nil
	end

	local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
	local bestPart = nil
	local shortestDist = Config.FOVRadius

	for _, player in ipairs(Players:GetPlayers()) do
		local ok, part = isValidTarget(player)
		if ok and part then
			local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
			if onScreen and screenPos.Z > 0 then
				local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
				if dist <= shortestDist then
					shortestDist = dist
					bestPart = part
				end
			end
		end
	end

	return bestPart
end

--// Hook Silent Aim para juegos básicos de pistolas (Mouse.Hit / Mouse.Target / Raycast)
pcall(function()
	if hookmetamethod and getnamecallmethod then
		local oldIndex
		oldIndex = hookmetamethod(game, "__index", function(self, key)
			if Config.SilentAim and not checkcaller() and self == Mouse then
				if key == "Hit" or key == "Target" then
					local targetPart = getClosestTarget()
					if targetPart then
						if key == "Hit" then
							return targetPart.CFrame
						elseif key == "Target" then
							return targetPart
						end
					end
				end
			end
			return oldIndex(self, key)
		end)

		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()
			if Config.SilentAim and not checkcaller() and self == workspace then
				if method == "Raycast" then
					local args = {...}
					local origin = args[1]
					local direction = args[2]
					if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
						local targetPart = getClosestTarget()
						if targetPart then
							local dist = direction.Magnitude
							args[2] = (targetPart.Position - origin).Unit * math.max(dist, 500)
							return oldNamecall(self, unpack(args))
						end
					end
				elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" then
					local args = {...}
					local ray = args[1]
					if typeof(ray) == "Ray" then
						local targetPart = getClosestTarget()
						if targetPart then
							local newDir = (targetPart.Position - ray.Origin).Unit * math.max(ray.Direction.Magnitude, 500)
							args[1] = Ray.new(ray.Origin, newDir)
							return oldNamecall(self, unpack(args))
						end
					end
				end
			end
			return oldNamecall(self, ...)
		end)
	end
end)

local function updateESPLines(lineColor)
	if not Config.ESPLines then
		hideAllTracers()
		return
	end

	local bottomCenter = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y)
	local tracerIndex = 0

	for _, player in ipairs(Players:GetPlayers()) do
		local ok, part = isValidTarget(player)
		if ok and part then
			local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
			if onScreen and screenPos.Z > 0 then
				tracerIndex += 1
				local line = getSegmentLine(TracerPool, ESPFolder, "Tracer_", tracerIndex, 95)
				updateLineSegment(line, bottomCenter, Vector2.new(screenPos.X, screenPos.Y), lineColor, 1.6)
			end
		end
	end

	for i = tracerIndex + 1, #TracerPool do
		TracerPool[i].Visible = false
	end
end

local function updateESPSkeleton(lineColor)
	if not Config.ESPSkeleton then
		hideAllSkeletons()
		return
	end

	local segIndex = 0

	for _, player in ipairs(Players:GetPlayers()) do
		local ok = isValidTarget(player)
		local character = player.Character
		if ok and character then
			for _, pair in ipairs(SkeletonConnections) do
				local pA = character:FindFirstChild(pair[1])
				local pB = character:FindFirstChild(pair[2])
				if pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
					local posA, visA = Camera:WorldToViewportPoint(pA.Position)
					local posB, visB = Camera:WorldToViewportPoint(pB.Position)
					if visA and visB and posA.Z > 0 and posB.Z > 0 then
						segIndex += 1
						local line = getSegmentLine(SkeletonPool, SkeletonFolder, "Skel_", segIndex, 94)
						updateLineSegment(line, Vector2.new(posA.X, posA.Y), Vector2.new(posB.X, posB.Y), lineColor, 1.5)
					end
				end
			end
		end
	end

	for i = segIndex + 1, #SkeletonPool do
		SkeletonPool[i].Visible = false
	end
	activeSegmentCount = segIndex
end

RunService.RenderStepped:Connect(function()
	Camera = workspace.CurrentCamera
	if not Camera then return end

	FOVFrame.Visible = Config.ShowFOV
	FOVFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)

	local hue = (os.clock() * RainbowSpeed) % 1
	local rainbowColor = Color3.fromHSV(hue, 1, 1)

	-- Solo las letras "Lazarus" del botón flotante cambian en rainbow
	ToggleTextGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHSV(hue, 1, 1)),
		ColorSequenceKeypoint.new(0.5, Color3.fromHSV((hue + 0.33) % 1, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV((hue + 0.66) % 1, 1, 1))
	})

	-- Rainbow en el borde/costados de la ventana principal
	MainBorderGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHSV(hue, 1, 1)),
		ColorSequenceKeypoint.new(0.33, Color3.fromHSV((hue + 0.25) % 1, 1, 1)),
		ColorSequenceKeypoint.new(0.66, Color3.fromHSV((hue + 0.5) % 1, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV((hue + 0.75) % 1, 1, 1))
	})
	MainBorderGradient.Rotation = (os.clock() * 45) % 360

	if Config.RainbowFOV then
		FOVStroke.Color = rainbowColor
	else
		FOVStroke.Color = StaticFOVColor
	end

	local espColor = Config.RainbowFOV and rainbowColor or StaticESPColor
	updateESPLines(espColor)
	updateESPSkeleton(espColor)

	if Config.AimbotEnabled then
		local targetPart = getClosestTarget()
		if targetPart then
			local currentCF = Camera.CFrame
			local targetCF = CFrame.new(currentCF.Position, targetPart.Position)
			local baseAlpha = math.clamp(Config.Smoothness, 0.01, 1)

			if Config.StrongAimbot then
				local boostedAlpha = math.clamp(math.max(baseAlpha, Config.AimStrength), 0.01, 1)
				local step1 = currentCF:Lerp(targetCF, boostedAlpha)
				Camera.CFrame = step1:Lerp(targetCF, math.clamp(Config.AimStrength * 0.65, 0, 1))
			else
				Camera.CFrame = currentCF:Lerp(targetCF, baseAlpha)
			end
		end
	end
end)
