-- HYBRID MUSIC SNIFFER — UI+DETAILS+ESP EXTENDED (V2.1 FIXED) - LOCALIZED
-- LocalScript -> StarterPlayer > StarterPlayerScripts
-- แก้ไข: Texbox บังจอตอนเปิดกลับมา + แปล UI ตามภาษาเครื่อง

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui", 10)

-- CONFIG
local UPDATE_COOLDOWN = 0.2 
local UI_DISPLAY_ORDER = 10000
local ESP_COLOR = Color3.fromRGB(0, 255, 100) 

-- SIMPLE LOCALIZATION
local function detectLanguage()
	local lang = "en"
	-- try player.LocaleId
	pcall(function()
		if player and player.LocaleId and tostring(player.LocaleId) ~= "" then
			lang = tostring(player.LocaleId)
		end
	end)
	-- fallback to UserInputService locale if available
	pcall(function()
		local uil = UserInputService:GetLocale()
		if uil and tostring(uil) ~= "" then
			lang = tostring(uil)
		end
	end)
	lang = lang:lower()
	if lang:sub(1,2) == "th" then
		return "th"
	else
		return "en"
	end
end

local LANG = detectLanguage()

local texts = {
	en = {
		title = "🎵 SMART SNIFFER DYD (V.2.5)",
		songPrefix = "Song: ",
		idPrefix = "ID: ",
		ownerPrefix = "Owner: ",
		statusInitializing = "Status: Initializing...",
		copyBtn = "Copy ID",
		copied = "Copied!",
		manualCopy = "Manual Copy",
		lockBtn = "Lock",
		locked = "Locked",
		miniBtn = "Mini UI",
		miniBtnFull = "FULL",
		espBtn = "ESP",
		detailsBtn = "i",
		closeBtn = "✕",
		detailsHeader = "Advanced Details",
		systemStatusHeader = "--- SYSTEM STATUS ---",
		currentAudioHeader = "--- CURRENT AUDIO ---",
		noSignalHeader = "--- NO SIGNAL ---",
		manualHeader = "--- MANUAL & HELP ---",
		manualLines = {
			"1. Drag '♪' button freely when minimized.",
			"2. Click 'Lock' to keep current song even if volume drops.",
			"3. Toggle 'ESP' to see green dot on sound source.",
			"4. If ID copy fails, a manual box will appear.",
			"5. Click 'i' to view advanced audio details."
		},
		noMusic = "No music detected nearby.",
		tryCloser = "Try moving closer to speakers.",
		statusConnected = "Status: Connected",
		statusScanning = "Status: Scanning...",
		nameCacheLabel = "Name (Cache) : ",
		assetIdLabel = "Asset ID     : ",
		volumeLabel = "Volume       : ",
		playbackSpeedLabel = "PlaybackSpeed: ",
		timePosLabel = "TimePosition : ",
		loopedLabel = "Looped       : ",
		distanceLabel = "Distance     : ",
		parentClassLabel = "Parent Class : ",
		pathLabel = "Path         : ",
		trackedSoundsLabel = "Tracked Sounds : ",
		playingCandLabel = "Playing Cand.  : ",
		lockedStateLabel = "Locked State   : ",
		updateRateLabel = "Update Rate    : ",
	},

	th = {
		title = "🎵 SMART SNIFFER (ESP)",
		songPrefix = "เพลง: ",
		idPrefix = "รหัส: ",
		ownerPrefix = "เจ้าของ: ",
		statusInitializing = "สถานะ: กำลังเริ่ม...",
		copyBtn = "คัดลอกรหัส",
		copied = "คัดลอกแล้ว!",
		manualCopy = "คัดลอกด้วยตนเอง",
		lockBtn = "ล็อก",
		locked = "ล็อกแล้ว",
		miniBtn = "ย่อ UI",
		miniBtnFull = "เต็ม",
		espBtn = "ESP",
		detailsBtn = "i",
		closeBtn = "✕",
		detailsHeader = "รายละเอียดเชิงลึก",
		systemStatusHeader = "--- สถานะระบบ ---",
		currentAudioHeader = "--- เพลงที่ตรวจจับได้ ---",
		noSignalHeader = "--- ไม่พบสัญญาณ ---",
		manualHeader = "--- คู่มือการใช้งาน ---",
		manualLines = {
			"1. ตอนย่อ UI จะเหลือปุ่ม '♪' สามารถลากไปวางตรงไหนก็ได้",
			"2. ปุ่ม 'ล็อก' ใช้ล็อกเพลงปัจจุบัน ต่อให้เสียงเบาลงก็ไม่เปลี่ยน",
			"3. ปุ่ม 'ESP' ใช้เปิด/ปิด จุดสีเขียวบอกตำแหน่งต้นเสียง",
			"4. ถ้ากดคัดลอกแล้วไม่ติด จะมีช่องให้คัดลอกรหัสเอง",
			"5. กดปุ่ม 'i' เพื่อดูรายละเอียดเชิงลึกของเพลงที่กำลังเล่น"
		},
		noMusic = "ไม่พบเพลงใกล้ๆ",
		tryCloser = "ลองเข้าไปใกล้ลำโพง",
		statusConnected = "สถานะ: เชื่อมต่อ",
		statusScanning = "สถานะ: กำลังสแกน...",
		nameCacheLabel = "ชื่อ (Cache) : ",
		assetIdLabel = "รหัส Asset     : ",
		volumeLabel = "ความดัง       : ",
		playbackSpeedLabel = "ความเร็วเล่น: ",
		timePosLabel = "ตำแหน่งเวลา : ",
		loopedLabel = "วนซ้ำ       : ",
		distanceLabel = "ระยะ     : ",
		parentClassLabel = "ชนิด Parent : ",
		pathLabel = "เส้นทาง         : ",
		trackedSoundsLabel = "จำนวนเสียงที่ตรวจจับ : ",
		playingCandLabel = "ตัวเลือกเล่น  : ",
		lockedStateLabel = "สถานะล็อก   : ",
		updateRateLabel = "อัปเดตทุก   : ",
	}
}

local L = texts[LANG] or texts["en"]

-- STATE
local songNameCache = {}
local requesting = {}
local lastId = nil
local locked = false
local lockedSound = nil
local currentSound = nil
local lastReason = "-"
local lastCandidatesCount = 0
local lastTrackedCount = 0
local lastSwitchTick = 0
local espEnabled = true 
local isMinimized = false

-- DRAGGABLE FUNCTION 
local function makeDraggable(guiObject)
	local dragging
	local dragInput
	local dragStart
	local startPos

	local function update(input)
		local delta = input.Position - dragStart
		guiObject.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end

	guiObject.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = guiObject.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	guiObject.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)
end

-- SAFE GUI CREATE
local function safeCreateScreenGui(name)
	local ok, guiOrErr = pcall(function()
		local g = Instance.new("ScreenGui")
		g.Name = name
		g.ResetOnSpawn = false
		g.DisplayOrder = UI_DISPLAY_ORDER
		pcall(function() g.IgnoreGuiInset = true end)
		g.Enabled = true
		g.Parent = playerGui
		return g
	end)
	if not ok then return nil end
	return guiOrErr
end

-- Build main UI + details
local function buildUI()
	local gui = safeCreateScreenGui("SmartMusicUI_Hybrid_V2_Fixed")
	if not gui then warn("Could not create ScreenGui") return end

	-- MAIN FRAME
	local frame = Instance.new("Frame", gui)
	frame.Name = "MainFrame"
	frame.Size = UDim2.fromScale(0.46, 0.22)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.86)
	frame.BackgroundColor3 = Color3.fromRGB(20,20,23)
	frame.BorderSizePixel = 0
	frame.Active = true
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0,10)
	makeDraggable(frame)

	-- Title
	local title = Instance.new("TextLabel", frame)
	title.Size = UDim2.fromScale(1,0.18)
	title.Position = UDim2.fromScale(0,0)
	title.BackgroundTransparency = 1
	title.Text = L.title
	title.Font = Enum.Font.GothamBold
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255,255,255)

	-- Song / ID / Owner Labels
	local songLabel = Instance.new("TextLabel", frame)
	songLabel.Size = UDim2.fromScale(0.72,0.30)
	songLabel.Position = UDim2.fromScale(0.03,0.19)
	songLabel.BackgroundTransparency = 1
	songLabel.TextXAlignment = Enum.TextXAlignment.Left
	songLabel.TextWrapped = true
	songLabel.Font = Enum.Font.Gotham
	songLabel.TextScaled = true
	songLabel.TextColor3 = Color3.fromRGB(230,230,230)
	songLabel.Text = L.songPrefix .. "-"

	local idLabel = Instance.new("TextLabel", frame)
	idLabel.Size = UDim2.fromScale(0.72,0.16)
	idLabel.Position = UDim2.fromScale(0.03,0.52)
	idLabel.BackgroundTransparency = 1
	idLabel.TextXAlignment = Enum.TextXAlignment.Left
	idLabel.Font = Enum.Font.Gotham
	idLabel.TextScaled = true
	idLabel.TextColor3 = Color3.fromRGB(130,255,130)
	idLabel.Text = L.idPrefix .. "-"

	local ownerLabel = Instance.new("TextLabel", frame)
	ownerLabel.Size = UDim2.fromScale(0.72,0.16)
	ownerLabel.Position = UDim2.fromScale(0.03,0.70)
	ownerLabel.BackgroundTransparency = 1
	ownerLabel.TextXAlignment = Enum.TextXAlignment.Left
	ownerLabel.Font = Enum.Font.Gotham
	ownerLabel.TextScaled = true
	ownerLabel.TextColor3 = Color3.fromRGB(180,180,255)
	ownerLabel.Text = L.ownerPrefix .. "-"

	local statusLabel = Instance.new("TextLabel", frame)
	statusLabel.Size = UDim2.fromScale(0.72,0.10)
	statusLabel.Position = UDim2.fromScale(0.03, -0.03) 
	statusLabel.BackgroundTransparency = 1
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.Font = Enum.Font.Gotham
	statusLabel.TextScaled = true
	statusLabel.TextColor3 = Color3.fromRGB(200,200,120)
	statusLabel.Text = L.statusInitializing

	-- Buttons: Copy / Lock
	local btnCopy = Instance.new("TextButton", frame)
	btnCopy.Name = "btnCopy"
	btnCopy.Size = UDim2.fromScale(0.22,0.26)
	btnCopy.Position = UDim2.fromScale(0.74,0.18)
	btnCopy.Text = L.copyBtn
	btnCopy.Font = Enum.Font.GothamBold
	btnCopy.TextScaled = true
	btnCopy.BackgroundColor3 = Color3.fromRGB(45,45,50)
	btnCopy.TextColor3 = Color3.fromRGB(255,255,255)
	Instance.new("UICorner", btnCopy).CornerRadius = UDim.new(0,6)

	local btnLock = Instance.new("TextButton", frame)
	btnLock.Name = "btnLock"
	btnLock.Size = UDim2.fromScale(0.22,0.26)
	btnLock.Position = UDim2.fromScale(0.74,0.47)
	btnLock.Text = L.lockBtn
	btnLock.Font = Enum.Font.GothamBold
	btnLock.TextScaled = true
	btnLock.BackgroundColor3 = Color3.fromRGB(70,70,70)
	btnLock.TextColor3 = Color3.fromRGB(255,255,255)
	Instance.new("UICorner", btnLock).CornerRadius = UDim.new(0,6)

	-- Mini Button
	local btnMini = Instance.new("TextButton", frame)
	btnMini.Name = "btnMini"
	btnMini.Size = UDim2.fromScale(0.22,0.18)
	btnMini.Position = UDim2.fromScale(0.74,0.76)
	btnMini.Text = L.miniBtn
	btnMini.Font = Enum.Font.GothamBold
	btnMini.TextScaled = true
	btnMini.BackgroundColor3 = Color3.fromRGB(70,70,70)
	btnMini.TextColor3 = Color3.fromRGB(255,255,255)
	Instance.new("UICorner", btnMini).CornerRadius = UDim.new(0,6)

	-- ESP Toggle Button
	local btnEsp = Instance.new("TextButton", frame)
	btnEsp.Name = "btnEsp"
	btnEsp.Size = UDim2.fromScale(0.12,0.12)
	btnEsp.Position = UDim2.fromScale(0.60, 0.76)
	btnEsp.Text = L.espBtn
	btnEsp.Font = Enum.Font.GothamBold
	btnEsp.TextScaled = true
	btnEsp.BackgroundColor3 = ESP_COLOR
	btnEsp.TextColor3 = Color3.fromRGB(0,0,0)
	Instance.new("UICorner", btnEsp).CornerRadius = UDim.new(0,6)

	-- Details toggle
	local btnDetails = Instance.new("TextButton", frame)
	btnDetails.Name = "btnDetails"
	btnDetails.Size = UDim2.fromScale(0.10,0.12)
	btnDetails.Position = UDim2.fromScale(0.88, 0.02)
	btnDetails.AnchorPoint = Vector2.new(1,0)
	btnDetails.Text = L.detailsBtn
	btnDetails.Font = Enum.Font.GothamBold
	btnDetails.TextScaled = true
	btnDetails.BackgroundColor3 = Color3.fromRGB(60,60,60)
	btnDetails.TextColor3 = Color3.fromRGB(255,255,255)
	Instance.new("UICorner", btnDetails).CornerRadius = UDim.new(0,6)

	-- Close to small button
	local btnClose = Instance.new("TextButton", frame)
	btnClose.Name = "btnClose"
	btnClose.Size = UDim2.fromOffset(26,26)
	btnClose.Position = UDim2.fromScale(0.98,0.02)
	btnClose.AnchorPoint = Vector2.new(1,0)
	btnClose.Text = L.closeBtn
	btnClose.Font = Enum.Font.GothamBold
	btnClose.TextScaled = true
	btnClose.BackgroundColor3 = Color3.fromRGB(40,40,40)
	btnClose.TextColor3 = Color3.fromRGB(255,255,255)
	Instance.new("UICorner", btnClose).CornerRadius = UDim.new(0,6)

	-- FALLBACK BOX (แก้ไข: ใส่ชื่อ ManualCopyBox เพื่อไม่ให้โผล่มาบัง)
	local fallbackBox = Instance.new("TextBox", frame)
	fallbackBox.Name = "ManualCopyBox" -- ใส่ชื่อตรงนี้สำคัญมาก!
	fallbackBox.Size = UDim2.fromScale(0.9,0.12)
	fallbackBox.Position = UDim2.fromScale(0.05,0.02)
	fallbackBox.Visible = false
	fallbackBox.TextScaled = true
	fallbackBox.BackgroundTransparency = 0.2
	fallbackBox.BackgroundColor3 = Color3.fromRGB(0,0,0)
	fallbackBox.TextColor3 = Color3.fromRGB(255,255,255)
	fallbackBox.ZIndex = 10 -- ให้อยู่บนสุดถ้าต้องใช้

	-- DETAILS PANEL
	local detailsPanel = Instance.new("Frame", gui)
	detailsPanel.Name = "DetailsPanel"
	detailsPanel.Size = UDim2.fromScale(0.42, 0.45)
	detailsPanel.AnchorPoint = Vector2.new(0.5,1)
	detailsPanel.Position = UDim2.fromScale(0.5, 0.72)
	detailsPanel.BackgroundColor3 = Color3.fromRGB(16,16,18)
	detailsPanel.BorderSizePixel = 0
	detailsPanel.Visible = false
	Instance.new("UICorner", detailsPanel).CornerRadius = UDim.new(0,10)

	local detHeader = Instance.new("TextLabel", detailsPanel)
	detHeader.Size = UDim2.fromScale(1,0.10)
	detHeader.BackgroundTransparency = 1
	detHeader.Text = L.detailsHeader
	detHeader.Font = Enum.Font.GothamBold
	detHeader.TextScaled = true
	detHeader.TextColor3 = Color3.fromRGB(230,230,230)

	local detClose = Instance.new("TextButton", detailsPanel)
	detClose.Size = UDim2.fromOffset(24,24)
	detClose.Position = UDim2.fromScale(0.98,0.02)
	detClose.AnchorPoint = Vector2.new(1,0)
	detClose.Text = L.closeBtn
	detClose.BackgroundColor3 = Color3.fromRGB(40,40,40)
	detClose.TextColor3 = Color3.fromRGB(255,255,255)
	Instance.new("UICorner", detClose).CornerRadius = UDim.new(0,4)

	local scroll = Instance.new("ScrollingFrame", detailsPanel)
	scroll.Size = UDim2.fromScale(1,0.88)
	scroll.Position = UDim2.fromScale(0,0.12)
	scroll.CanvasSize = UDim2.new(0,0,2,0)
	scroll.BackgroundTransparency = 0.5
	scroll.BackgroundColor3 = Color3.fromRGB(10,10,12)

	local content = Instance.new("TextLabel", scroll)
	content.Size = UDim2.new(1, -12, 0, 1000)
	content.Position = UDim2.fromOffset(6,6)
	content.BackgroundTransparency = 1
	content.TextXAlignment = Enum.TextXAlignment.Left
	content.TextYAlignment = Enum.TextYAlignment.Top
	content.TextWrapped = true
	content.Font = Enum.Font.Code 
	content.TextSize = 13
	content.TextColor3 = Color3.fromRGB(220,220,220)
	content.Text = ""

	-- MINIMIZED small button (Draggable)
	local smallBtn = Instance.new("TextButton", gui)
	smallBtn.Name = "SmallBtn"
	smallBtn.Size = UDim2.fromOffset(60,60)
	smallBtn.AnchorPoint = Vector2.new(0.5, 0.5) 
	smallBtn.Position = UDim2.fromScale(0.9,0.8) 
	smallBtn.Text = "♪"
	smallBtn.Font = Enum.Font.GothamBold
	smallBtn.TextScaled = true
	smallBtn.BackgroundColor3 = Color3.fromRGB(35,35,40)
	smallBtn.TextColor3 = Color3.fromRGB(255,255,255)
	smallBtn.AutoButtonColor = false
	Instance.new("UICorner", smallBtn).CornerRadius = UDim.new(1,0)
	Instance.new("UIStroke", smallBtn).Color = Color3.fromRGB(100,100,100)
	Instance.new("UIStroke", smallBtn).Thickness = 2
	smallBtn.Visible = false
	makeDraggable(smallBtn) 

	-- ESP Billboard (Template)
	local espBillboard = Instance.new("BillboardGui")
	espBillboard.Name = "MusicESP"
	espBillboard.Size = UDim2.fromOffset(30,30)
	espBillboard.AlwaysOnTop = true
	espBillboard.Enabled = false

	local espDot = Instance.new("Frame", espBillboard)
	espDot.Size = UDim2.fromScale(0.6,0.6)
	espDot.AnchorPoint = Vector2.new(0.5,0.5)
	espDot.Position = UDim2.fromScale(0.5,0.5)
	espDot.BackgroundColor3 = ESP_COLOR
	Instance.new("UICorner", espDot).CornerRadius = UDim.new(1,0)
	Instance.new("UIStroke", espDot).Color = Color3.new(1,1,1)
	Instance.new("UIStroke", espDot).Thickness = 1
	
	-- Effect วงกระเพื่อม
	local ripple = Instance.new("Frame", espDot)
	ripple.Size = UDim2.fromScale(1,1)
	ripple.Position = UDim2.fromScale(0.5,0.5)
	ripple.AnchorPoint = Vector2.new(0.5,0.5)
	ripple.BackgroundColor3 = ESP_COLOR
	ripple.BackgroundTransparency = 0.6
	Instance.new("UICorner", ripple).CornerRadius = UDim.new(1,0)
	
	task.spawn(function()
		while true do
			ripple.Size = UDim2.fromScale(1,1)
			ripple.BackgroundTransparency = 0.4
			local tw = TweenService:Create(ripple, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromScale(2.5,2.5), BackgroundTransparency = 1})
			tw:Play()
			task.wait(1.2)
		end
	end)

	return {
		gui = gui,
		frame = frame,
		songLabel = songLabel,
		idLabel = idLabel,
		ownerLabel = ownerLabel,
		statusLabel = statusLabel,
		btnCopy = btnCopy,
		btnLock = btnLock,
		btnMini = btnMini,
		btnEsp = btnEsp,
		btnDetails = btnDetails,
		btnClose = btnClose,
		fallbackBox = fallbackBox,
		detailsPanel = detailsPanel,
		detClose = detClose,
		scroll = scroll,
		content = content,
		smallBtn = smallBtn,
		espBillboard = espBillboard
	}
end

local ui = buildUI()
if not ui then return end

-- =================================================================================
-- PART 2: Detection Logic
-- =================================================================================

local trackedSounds = {}
local trackedList = {}

local function addSound(s)
	if not s or type(s) ~= "userdata" then return end
	if not s:IsA("Sound") then return end
	if trackedSounds[s] then return end

	trackedSounds[s] = true
	table.insert(trackedList, s)

	s.AncestryChanged:Connect(function(_, parent)
		if not s:IsDescendantOf(game) then
			trackedSounds[s] = nil
		end
	end)
end

for _,v in ipairs(workspace:GetDescendants()) do if v:IsA("Sound") then addSound(v) end end
for _,v in ipairs(SoundService:GetDescendants()) do if v:IsA("Sound") then addSound(v) end end
workspace.DescendantAdded:Connect(function(obj) if obj:IsA("Sound") then addSound(obj) end end)
SoundService.DescendantAdded:Connect(function(obj) if obj:IsA("Sound") then addSound(obj) end end)

local function extractId(sound)
	if not sound then return nil end
	local sId = tostring(sound.SoundId or "")
	local n = sId:match("rbxassetid://(%d+)") or sId:match("id=(%d+)") or sId:match("(%d+)")
	return n
end

local function fetchNameAsync(id, cb)
	if not id then cb("Unknown"); return end
	if songNameCache[id] then cb(songNameCache[id]); return end
	if requesting[id] then cb("Loading..."); return end
	requesting[id] = true
	task.spawn(function()
		local name = "Unknown"
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(tonumber(id), Enum.InfoType.Asset) end)
		if ok and info and info.Name then name = info.Name end
		songNameCache[id] = name
		requesting[id] = nil
		pcall(function() cb(name) end)
	end)
end

local function findOwner(sound)
	if not sound then return "-" end
	for _,pl in ipairs(Players:GetPlayers()) do
		if pl.Character and sound:IsDescendantOf(pl.Character) then return pl.Name end
	end
	local p = sound.Parent
	while p do
		if p:IsA("Model") and Players:GetPlayerFromCharacter(p) then
			return Players:GetPlayerFromCharacter(p).Name
		end
		p = p.Parent
	end
	return "-"
end

local function getSoundParentPart(sound)
	if not sound then return nil end
	local p = sound.Parent
	while p do
		if p:IsA("BasePart") then return p end
		if p == workspace then break end
		p = p.Parent
	end
	return nil
end

local function getSoundPosition(sound)
	if not sound.Parent then return nil end
	local p = sound.Parent
	if p:IsA("BasePart") then return p.Position end
	if p:IsA("Attachment") and p.WorldPosition then return p.WorldPosition end
	if p:IsA("Model") and p.PrimaryPart then return p.PrimaryPart.Position end
	if p:IsA("Model") then
		local any = p:FindFirstChildWhichIsA("BasePart", true)
		if any then return any.Position end
	end
	return nil
end

local function perceivedLoudness(sound, playerPos)
	local vol = sound.Volume or 0.5
	local pos = getSoundPosition(sound)
	local timeLen = tonumber(sound.TimeLength) or 0
	local timeOK = timeLen > 20

	if not pos or not playerPos then
		return vol * (timeOK and 1.2 or 0.8)
	end

	local dist = (pos - playerPos).Magnitude
	local perceived = vol / (1 + (dist / 20)) 
	if dist < 10 then perceived = perceived * 2 end
	if dist > 300 then perceived = 0 end 

	return perceived
end

local function isLikelyMusic(sound)
	if not sound:IsA("Sound") then return false end
	if not sound.Playing then return false end
	if (sound.Volume or 0) <= 0 then return false end
	return true
end

local function detectBestMusic()
	local char = player.Character
	local playerPos = nil
	if char then
		local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
		if hrp then playerPos = hrp.Position end
	end

	local candidates = {}
	local best, bestVal = nil, -math.huge

	for i = #trackedList, 1, -1 do
		local s = trackedList[i]
		if not s or not s.Parent then
			table.remove(trackedList, i)
			trackedSounds[s] = nil
		else
			if s.Playing and isLikelyMusic(s) then
				table.insert(candidates, s)
				local val = perceivedLoudness(s, playerPos)
				if val > bestVal then
					bestVal = val
					best = s
				end
			end
		end
	end
	
	lastCandidatesCount = #candidates
	lastTrackedCount = #trackedList
	return best, bestVal
end

-- =================================================================================
-- PART 3: UI Updates & ESP Logic
-- =================================================================================

local function updateDetailsContent()
	local t = {}
	table.insert(t, L.systemStatusHeader)
	table.insert(t, string.format("%s%d", L.trackedSoundsLabel or "Tracked Sounds : ", lastTrackedCount))
	table.insert(t, string.format("%s%d", L.playingCandLabel or "Playing Cand.  : ", lastCandidatesCount))
	table.insert(t, string.format("%s%s", L.lockedStateLabel or "Locked State   : ", tostring(locked)))
	table.insert(t, string.format("%s%.2fs", L.updateRateLabel or "Update Rate    : ", UPDATE_COOLDOWN))
	table.insert(t, "")
	
	if currentSound then
		local distStr = "N/A"
		local char = player.Character
		if char and char.PrimaryPart then
			local sPos = getSoundPosition(currentSound)
			if sPos then
				local dist = (char.PrimaryPart.Position - sPos).Magnitude
				distStr = string.format("%.1f studs", dist)
			end
		end

		table.insert(t, L.currentAudioHeader)
		-- remove localized prefix when extracting name
		local displayedName = ui.songLabel.Text:gsub(L.songPrefix, "")
		table.insert(t, string.format("%s%s", L.nameCacheLabel, displayedName))
		table.insert(t, string.format("%s%s", L.assetIdLabel, lastId or "N/A"))
		table.insert(t, string.format("%s%.2f", L.volumeLabel, currentSound.Volume))
		table.insert(t, string.format("%s%.2f", L.playbackSpeedLabel, currentSound.PlaybackSpeed))
		table.insert(t, string.format("%s%.1f / %.1f", L.timePosLabel, currentSound.TimePosition, currentSound.TimeLength))
		table.insert(t, string.format("%s%s", L.loopedLabel, tostring(currentSound.Looped)))
		table.insert(t, string.format("%s%s", L.distanceLabel, distStr))
		table.insert(t, string.format("%s%s", L.parentClassLabel, currentSound.Parent.ClassName))
		table.insert(t, string.format("%s%s", L.pathLabel, currentSound:GetFullName()))
	else
		table.insert(t, L.noSignalHeader)
		table.insert(t, L.noMusic)
		table.insert(t, L.tryCloser)
	end

	table.insert(t, "")
	table.insert(t, L.manualHeader)
	for _, line in ipairs(L.manualLines) do
		table.insert(t, line)
	end

	ui.content.Text = table.concat(t, "\n")
	ui.scroll.CanvasSize = UDim2.new(0,0,0, ui.content.TextBounds.Y + 24)
end

local function updateESP()
	if not espEnabled or not currentSound or not currentSound.Parent then
		ui.espBillboard.Parent = nil
		return
	end
	
	local targetPart = getSoundParentPart(currentSound)
	if targetPart then
		ui.espBillboard.Parent = targetPart
		ui.espBillboard.Adornee = targetPart
		ui.espBillboard.Enabled = true
	else
		ui.espBillboard.Parent = nil
	end
end

-- MAIN LOOP
task.spawn(function()
	while true do
		task.wait(UPDATE_COOLDOWN)

		-- Lock logic
		if locked and lockedSound then
			if not lockedSound.Parent or not lockedSound.Playing then
				locked = false
				lockedSound = nil
				ui.btnLock.Text = L.lockBtn
				ui.btnLock.BackgroundColor3 = Color3.fromRGB(70,70,70)
				lastReason = "Lost signal"
			end
		end

		if not locked then
			local sound, val = detectBestMusic()
			if sound and val > 0.1 then
				if currentSound ~= sound then
					currentSound = sound
					lastSwitchTick = tick()
					lastReason = "Auto-swap"
				end
			else
				currentSound = nil
			end
		else
			currentSound = lockedSound
		end

		-- UI Text Update
		if currentSound then
			local id = extractId(currentSound)
			lastId = id
			ui.idLabel.Text = L.idPrefix .. (id or "?")
			ui.ownerLabel.Text = L.ownerPrefix .. findOwner(currentSound)
			if id then
				fetchNameAsync(id, function(name)
					if currentSound and extractId(currentSound) == id then
						ui.songLabel.Text = L.songPrefix .. (name or "Unknown")
					end
				end)
			else
				ui.songLabel.Text = L.songPrefix .. (currentSound.Name or "Unknown")
			end
			ui.statusLabel.Text = L.statusConnected
			ui.statusLabel.TextColor3 = Color3.fromRGB(100,255,100)
		else
			lastId = nil
			ui.songLabel.Text = L.songPrefix .. "-"
			ui.idLabel.Text = L.idPrefix .. "-"
			ui.ownerLabel.Text = L.ownerPrefix .. "-"
			ui.statusLabel.Text = L.statusScanning
			ui.statusLabel.TextColor3 = Color3.fromRGB(200,200,100)
		end
		
		updateDetailsContent()
		updateESP()
	end
end)

-- =================================================================================
-- PART 4: INTERACTION & ANIMATION
-- =================================================================================

-- 1. Close (Smooth Minimize to Small Button)
ui.btnClose.MouseButton1Click:Connect(function()
	if isMinimized then return end
	isMinimized = true
	
	-- ปิด Details ก่อน
	ui.detailsPanel.Visible = false
	
	-- เตรียม Animation
	local targetPos = ui.smallBtn.Position
	
	local twInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	local tween = TweenService:Create(ui.frame, twInfo, {
		Size = UDim2.new(0,0,0,0),
		Position = targetPos,
		BackgroundTransparency = 1
	})
	
	for _,v in ipairs(ui.frame:GetChildren()) do
		if v:IsA("GuiObject") then v.Visible = false end
	end
	
	tween:Play()
	tween.Completed:Wait()
	
	ui.frame.Visible = false
	ui.frame.Size = UDim2.fromScale(0.46, 0.22)
	ui.frame.Position = UDim2.fromScale(0.5, 0.86)
	ui.frame.BackgroundTransparency = 0
	
	ui.smallBtn.Size = UDim2.fromOffset(0,0)
	ui.smallBtn.Visible = true
	ui.smallBtn:TweenSize(UDim2.fromOffset(60,60), "Out", "Back", 0.3, true)
end)

-- 2. Open (Click Small Button -> Restore Main)
ui.smallBtn.MouseButton1Click:Connect(function()
	if not isMinimized then return end
	
	ui.smallBtn:TweenSize(UDim2.fromOffset(0,0), "In", "Back", 0.2, true)
	task.wait(0.2)
	ui.smallBtn.Visible = false
	
	ui.frame.Visible = true
	ui.frame.Position = ui.smallBtn.Position
	ui.frame.Size = UDim2.new(0,0,0,0)
	
	-- คืนค่าลูกๆ ให้มองเห็น (ยกเว้นกล่อง ManualCopyBox)
	for _,v in ipairs(ui.frame:GetChildren()) do
		if v:IsA("GuiObject") and v.Name ~= "ManualCopyBox" then
			v.Visible = true 
		end
	end
	-- ย้ำอีกทีให้แน่ใจว่าปิดอยู่
	ui.fallbackBox.Visible = false 
	
	local targetSize = UDim2.fromScale(0.46, 0.22)
	local targetPos = UDim2.fromScale(0.5, 0.86)
	
	local twInfo = TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
	local tween = TweenService:Create(ui.frame, twInfo, {
		Size = targetSize,
		Position = targetPos
	})
	tween:Play()
	
	isMinimized = false
end)

-- Copy Logic
ui.btnCopy.MouseButton1Click:Connect(function()
	if not lastId then return end
	local ok = pcall(function() setclipboard(lastId) end)
	if ok then
		ui.btnCopy.Text = L.copied
		task.delay(1, function() ui.btnCopy.Text = L.copyBtn end)
	else
		ui.fallbackBox.Text = lastId
		ui.fallbackBox.Visible = true -- เปิดเฉพาะตอน Copy ไม่ติด
		ui.fallbackBox:CaptureFocus()
		ui.btnCopy.Text = L.manualCopy
		task.delay(5, function() ui.fallbackBox.Visible = false; ui.btnCopy.Text = L.copyBtn end)
	end
end)

-- Lock Logic
ui.btnLock.MouseButton1Click:Connect(function()
	locked = not locked
	if locked and currentSound then
		lockedSound = currentSound
		ui.btnLock.Text = L.locked
		ui.btnLock.BackgroundColor3 = Color3.fromRGB(150,50,50)
	else
		locked = false
		lockedSound = nil
		ui.btnLock.Text = L.lockBtn
		ui.btnLock.BackgroundColor3 = Color3.fromRGB(70,70,70)
	end
end)

-- Mini UI (Internal Minimize)
ui.btnMini.MouseButton1Click:Connect(function()
	if ui.frame.Size.Y.Scale > 0.15 then
		ui.frame:TweenSize(UDim2.fromScale(0.46,0.08), "Out", "Quad", 0.3, true)
		ui.ownerLabel.Visible = false
		ui.idLabel.Visible = false
		ui.btnLock.Visible = false
		ui.btnCopy.Visible = false
		ui.btnEsp.Visible = false
		ui.btnMini.Text = L.miniBtnFull
	else
		ui.frame:TweenSize(UDim2.fromScale(0.46,0.22), "Out", "Back", 0.3, true)
		task.wait(0.2)
		ui.ownerLabel.Visible = true
		ui.idLabel.Visible = true
		ui.btnLock.Visible = true
		ui.btnCopy.Visible = true
		ui.btnEsp.Visible = true
		ui.btnMini.Text = L.miniBtn
	end
end)

-- ESP Toggle
ui.btnEsp.MouseButton1Click:Connect(function()
	espEnabled = not espEnabled
	if espEnabled then
		ui.btnEsp.BackgroundColor3 = ESP_COLOR
		ui.btnEsp.TextColor3 = Color3.new(0,0,0)
	else
		ui.btnEsp.BackgroundColor3 = Color3.fromRGB(60,60,60)
		ui.btnEsp.TextColor3 = Color3.fromRGB(150,150,150)
	end
	updateESP() 
end)

-- Details Panel
ui.btnDetails.MouseButton1Click:Connect(function() ui.detailsPanel.Visible = not ui.detailsPanel.Visible end)
ui.detClose.MouseButton1Click:Connect(function() ui.detailsPanel.Visible = false end)

-- Reset on Respawn
player.CharacterAdded:Connect(function()
	locked = false
	currentSound = nil
	ui.espBillboard.Parent = nil
end)

print("HYBRID SNIFFER V2.1: FIXED BOX BUG - LANG=" .. LANG)
