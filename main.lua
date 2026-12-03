-- المطور ملك الضلام
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local PLAYER_CUSTOM_NAME = "حسن"
local DEV_TITLE = "المطور ملك الضلام"
local customName = PLAYER_CUSTOM_NAME
local nameSpoofEnabled = true
local originalTexts = {}

pcall(function()
	StarterGui:SetCore("SendNotification", {
		Title = DEV_TITLE,
		Text = "تم تفعيل السكربت بنجاح - اللاعب: " .. PLAYER_CUSTOM_NAME,
		Duration = 5
	})
end)

local function applyCustomPlayerName(newName)
	local cleanName = (newName and string.gsub(newName, "^%s*(.-)%s*$", "%1")) or ""
	customName = (cleanName ~= "") and cleanName or PLAYER_CUSTOM_NAME
	nameSpoofEnabled = true

	local char = player.Character
	if not char then return end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayName = customName
	end

	for _, desc in ipairs(char:GetDescendants()) do
		if desc:IsA("TextLabel") then
			local txt = desc.Text
			if txt == player.Name or txt == player.DisplayName or string.find(txt, player.Name, 1, true) or string.find(txt, player.DisplayName, 1, true) then
				if not originalTexts[desc] then
					originalTexts[desc] = txt
				end
				desc.Text = customName
			end
		end
	end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BillboardGui") and obj.Adornee and obj.Adornee:IsDescendantOf(char) then
			for _, lbl in ipairs(obj:GetDescendants()) do
				if lbl:IsA("TextLabel") then
					if not originalTexts[lbl] then
						originalTexts[lbl] = lbl.Text
					end
					lbl.Text = customName
				end
			end
		end
	end
end

local function restoreOriginalName()
	nameSpoofEnabled = false
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayName = player.DisplayName
	end
	for lbl, oldTxt in pairs(originalTexts) do
		if lbl and lbl.Parent and lbl:IsA("TextLabel") then
			lbl.Text = oldTxt
		end
	end
	table.clear(originalTexts)
end

local flying = false
local flySpeed = 55
local bodyVelocity = nil
local bodyGyro = nil
local selectedTarget = nil
local isBusy = false
local connections = {}

local function trackConn(conn)
	table.insert(connections, conn)
	return conn
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HassanDarkLordGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

local bannerFrame = Instance.new("Frame")
bannerFrame.Size = UDim2.new(0, 260, 0, 36)
bannerFrame.Position = UDim2.new(0.5, -130, 0.04, 0)
bannerFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
bannerFrame.BorderSizePixel = 0
bannerFrame.Parent = screenGui
Instance.new("UICorner", bannerFrame).CornerRadius = UDim.new(0, 10)

local bannerStroke = Instance.new("UIStroke")
bannerStroke.Color = Color3.fromRGB(155, 55, 235)
bannerStroke.Thickness = 1.8
bannerStroke.Parent = bannerFrame

local bannerText = Instance.new("TextLabel")
bannerText.Size = UDim2.new(1, -10, 1, 0)
bannerText.Position = UDim2.new(0, 5, 0, 0)
bannerText.BackgroundTransparency = 1
bannerText.Text = DEV_TITLE
bannerText.TextColor3 = Color3.fromRGB(235, 195, 255)
bannerText.Font = Enum.Font.GothamBold
bannerText.TextSize = 14
bannerText.Parent = bannerFrame

task.delay(4, function()
	if bannerFrame and bannerFrame.Parent then
		bannerFrame:Destroy()
	end
end)

local toggleGuiBtn = Instance.new("TextButton")
toggleGuiBtn.Name = "ToggleGuiBtn"
toggleGuiBtn.Size = UDim2.new(0, 44, 0, 44)
toggleGuiBtn.Position = UDim2.new(0.03, 0, 0.16, 0)
toggleGuiBtn.BackgroundColor3 = Color3.fromRGB(135, 45, 220)
toggleGuiBtn.Text = "☰"
toggleGuiBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleGuiBtn.Font = Enum.Font.GothamBold
toggleGuiBtn.TextSize = 20
toggleGuiBtn.Active = true
toggleGuiBtn.Draggable = true
toggleGuiBtn.Parent = screenGui
Instance.new("UICorner", toggleGuiBtn).CornerRadius = UDim.new(1, 0)

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 265, 0, 295)
mainFrame.Position = UDim2.new(0.5, -132, 0.14, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(135, 45, 220)
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

local devHeader = Instance.new("TextLabel")
devHeader.Size = UDim2.new(1, -12, 0, 22)
devHeader.Position = UDim2.new(0, 6, 0, 4)
devHeader.BackgroundTransparency = 1
devHeader.Text = DEV_TITLE
devHeader.TextColor3 = Color3.fromRGB(195, 130, 255)
devHeader.Font = Enum.Font.GothamBold
devHeader.TextSize = 13
devHeader.Parent = mainFrame

local function makeTab(text, xPos, bgColor)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.30, 0, 0, 28)
	b.Position = UDim2.new(xPos, 0, 0, 30)
	b.BackgroundColor3 = bgColor
	b.Text = text
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Parent = mainFrame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	return b
end

local tabFlyBtn = makeTab("طيران", 0.035, Color3.fromRGB(135, 45, 220))
local tabVoidBtn = makeTab("فويد", 0.35, Color3.fromRGB(40, 40, 52))
local tabExtraBtn = makeTab("إضافات", 0.665, Color3.fromRGB(40, 40, 52))

local flyPage = Instance.new("Frame")
flyPage.Size = UDim2.new(1, 0, 0, 180)
flyPage.Position = UDim2.new(0, 0, 0, 64)
flyPage.BackgroundTransparency = 1
flyPage.Visible = true
flyPage.Parent = mainFrame

local flyToggleBtn = Instance.new("TextButton")
flyToggleBtn.Size = UDim2.new(0.9, 0, 0, 38)
flyToggleBtn.Position = UDim2.new(0.05, 0, 0, 4)
flyToggleBtn.BackgroundColor3 = Color3.fromRGB(205, 50, 55)
flyToggleBtn.Text = "الطيران + اختراق: طافي"
flyToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyToggleBtn.Font = Enum.Font.GothamBold
flyToggleBtn.TextSize = 13
flyToggleBtn.Parent = flyPage
Instance.new("UICorner", flyToggleBtn).CornerRadius = UDim.new(0, 8)

local minusSpdBtn = Instance.new("TextButton")
minusSpdBtn.Size = UDim2.new(0.22, 0, 0, 34)
minusSpdBtn.Position = UDim2.new(0.05, 0, 0, 50)
minusSpdBtn.BackgroundColor3 = Color3.fromRGB(42, 42, 54)
minusSpdBtn.Text = "-"
minusSpdBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusSpdBtn.Font = Enum.Font.GothamBold
minusSpdBtn.TextSize = 18
minusSpdBtn.Parent = flyPage
Instance.new("UICorner", minusSpdBtn).CornerRadius = UDim.new(0, 8)

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0.40, 0, 0, 34)
speedBox.Position = UDim2.new(0.30, 0, 0, 50)
speedBox.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
speedBox.Text = tostring(flySpeed)
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.Font = Enum.Font.GothamBold
speedBox.TextSize = 14
speedBox.Parent = flyPage
Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0, 8)

local plusSpdBtn = Instance.new("TextButton")
plusSpdBtn.Size = UDim2.new(0.22, 0, 0, 34)
plusSpdBtn.Position = UDim2.new(0.73, 0, 0, 50)
plusSpdBtn.BackgroundColor3 = Color3.fromRGB(42, 42, 54)
plusSpdBtn.Text = "+"
plusSpdBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusSpdBtn.Font = Enum.Font.GothamBold
plusSpdBtn.TextSize = 18
plusSpdBtn.Parent = flyPage
Instance.new("UICorner", plusSpdBtn).CornerRadius = UDim.new(0, 8)

local flyInfo = Instance.new("TextLabel")
flyInfo.Size = UDim2.new(0.9, 0, 0, 26)
flyInfo.Position = UDim2.new(0.05, 0, 0, 94)
flyInfo.BackgroundTransparency = 1
flyInfo.Text = "وجه الكاميرا وحرك الجويستك للطيران والاختراق"
flyInfo.TextColor3 = Color3.fromRGB(165, 165, 185)
flyInfo.Font = Enum.Font.Gotham
flyInfo.TextSize = 11
flyInfo.Parent = flyPage

local voidPage = Instance.new("Frame")
voidPage.Size = UDim2.new(1, 0, 0, 180)
voidPage.Position = UDim2.new(0, 0, 0, 64)
voidPage.BackgroundTransparency = 1
voidPage.Visible = false
voidPage.Parent = mainFrame

local targetBox = Instance.new("TextBox")
targetBox.Size = UDim2.new(0.64, 0, 0, 32)
targetBox.Position = UDim2.new(0.05, 0, 0, 2)
targetBox.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
targetBox.Text = ""
targetBox.PlaceholderText = "اسم اللاعب..."
targetBox.TextColor3 = Color3.fromRGB(255, 255, 255)
targetBox.PlaceholderColor3 = Color3.fromRGB(145, 145, 165)
targetBox.Font = Enum.Font.Gotham
targetBox.TextSize = 12
targetBox.ClearTextOnFocus = false
targetBox.Parent = voidPage
Instance.new("UICorner", targetBox).CornerRadius = UDim.new(0, 8)

local nearestBtn = Instance.new("TextButton")
nearestBtn.Size = UDim2.new(0.24, 0, 0, 32)
nearestBtn.Position = UDim2.new(0.71, 0, 0, 2)
nearestBtn.BackgroundColor3 = Color3.fromRGB(55, 115, 205)
nearestBtn.Text = "أقرب"
nearestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
nearestBtn.Font = Enum.Font.GothamBold
nearestBtn.TextSize = 12
nearestBtn.Parent = voidPage
Instance.new("UICorner", nearestBtn).CornerRadius = UDim.new(0, 8)

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.9, 0, 0, 22)
statusLbl.Position = UDim2.new(0.05, 0, 0, 38)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "الهدف: لا يوجد"
statusLbl.TextColor3 = Color3.fromRGB(225, 185, 75)
statusLbl.Font = Enum.Font.GothamBold
statusLbl.TextSize = 11
statusLbl.Parent = voidPage

local runVoidBtn = Instance.new("TextButton")
runVoidBtn.Size = UDim2.new(0.9, 0, 0, 40)
runVoidBtn.Position = UDim2.new(0.05, 0, 0, 64)
runVoidBtn.BackgroundColor3 = Color3.fromRGB(175, 35, 95)
runVoidBtn.Text = "فلنك + تأكد بالعربة + فويد ورمي"
runVoidBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
runVoidBtn.Font = Enum.Font.GothamBold
runVoidBtn.TextSize = 12
runVoidBtn.Parent = voidPage
Instance.new("UICorner", runVoidBtn).CornerRadius = UDim.new(0, 8)

local extraPage = Instance.new("Frame")
extraPage.Size = UDim2.new(1, 0, 0, 180)
extraPage.Position = UDim2.new(0, 0, 0, 64)
extraPage.BackgroundTransparency = 1
extraPage.Visible = false
extraPage.Parent = mainFrame

local nameInputBox = Instance.new("TextBox")
nameInputBox.Size = UDim2.new(0.9, 0, 0, 30)
nameInputBox.Position = UDim2.new(0.05, 0, 0, 2)
nameInputBox.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
nameInputBox.Text = customName
nameInputBox.PlaceholderText = "اكتب الاسم الجديد..."
nameInputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
nameInputBox.Font = Enum.Font.GothamBold
nameInputBox.TextSize = 12
nameInputBox.ClearTextOnFocus = false
nameInputBox.Parent = extraPage
Instance.new("UICorner", nameInputBox).CornerRadius = UDim.new(0, 8)

local applyNameBtn = Instance.new("TextButton")
applyNameBtn.Size = UDim2.new(0.44, 0, 0, 28)
applyNameBtn.Position = UDim2.new(0.05, 0, 0, 36)
applyNameBtn.BackgroundColor3 = Color3.fromRGB(135, 45, 220)
applyNameBtn.Text = "تغيير الاسم"
applyNameBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyNameBtn.Font = Enum.Font.GothamBold
applyNameBtn.TextSize = 11
applyNameBtn.Parent = extraPage
Instance.new("UICorner", applyNameBtn).CornerRadius = UDim.new(0, 7)

local resetNameBtn = Instance.new("TextButton")
resetNameBtn.Size = UDim2.new(0.44, 0, 0, 28)
resetNameBtn.Position = UDim2.new(0.51, 0, 0, 36)
resetNameBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
resetNameBtn.Text = "إرجاع الاسم"
resetNameBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
resetNameBtn.Font = Enum.Font.GothamBold
resetNameBtn.TextSize = 11
resetNameBtn.Parent = extraPage
Instance.new("UICorner", resetNameBtn).CornerRadius = UDim.new(0, 7)

local wsBox = Instance.new("TextBox")
wsBox.Size = UDim2.new(0.44, 0, 0, 30)
wsBox.Position = UDim2.new(0.05, 0, 0, 70)
wsBox.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
wsBox.Text = "مشي: 16"
wsBox.TextColor3 = Color3.fromRGB(255, 255, 255)
wsBox.Font = Enum.Font.GothamBold
wsBox.TextSize = 11
wsBox.Parent = extraPage
Instance.new("UICorner", wsBox).CornerRadius = UDim.new(0, 8)

local jpBox = Instance.new("TextBox")
jpBox.Size = UDim2.new(0.44, 0, 0, 30)
jpBox.Position = UDim2.new(0.51, 0, 0, 70)
jpBox.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
jpBox.Text = "قفز: 50"
jpBox.TextColor3 = Color3.fromRGB(255, 255, 255)
jpBox.Font = Enum.Font.GothamBold
jpBox.TextSize = 11
jpBox.Parent = extraPage
Instance.new("UICorner", jpBox).CornerRadius = UDim.new(0, 8)

local resetMoveBtn = Instance.new("TextButton")
resetMoveBtn.Size = UDim2.new(0.9, 0, 0, 28)
resetMoveBtn.Position = UDim2.new(0.05, 0, 0, 106)
resetMoveBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
resetMoveBtn.Text = "إعادة المشي والقفز للطبيعي"
resetMoveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
resetMoveBtn.Font = Enum.Font.GothamBold
resetMoveBtn.TextSize = 11
resetMoveBtn.Parent = extraPage
Instance.new("UICorner", resetMoveBtn).CornerRadius = UDim.new(0, 7)

local destroyBtn = Instance.new("TextButton")
destroyBtn.Size = UDim2.new(0.9, 0, 0, 34)
destroyBtn.Position = UDim2.new(0.05, 0, 1, -42)
destroyBtn.BackgroundColor3 = Color3.fromRGB(100, 25, 38)
destroyBtn.Text = "حذف السكربت"
destroyBtn.TextColor3 = Color3.fromRGB(255, 175, 175)
destroyBtn.Font = Enum.Font.GothamBold
destroyBtn.TextSize = 13
destroyBtn.Parent = mainFrame
Instance.new("UICorner", destroyBtn).CornerRadius = UDim.new(0, 8)

local function setTab(active)
	flyPage.Visible = (active == "fly")
	voidPage.Visible = (active == "void")
	extraPage.Visible = (active == "extra")

	tabFlyBtn.BackgroundColor3 = (active == "fly") and Color3.fromRGB(135, 45, 220) or Color3.fromRGB(40, 40, 52)
	tabVoidBtn.BackgroundColor3 = (active == "void") and Color3.fromRGB(175, 35, 95) or Color3.fromRGB(40, 40, 52)
	tabExtraBtn.BackgroundColor3 = (active == "extra") and Color3.fromRGB(55, 115, 205) or Color3.fromRGB(40, 40, 52)
end

trackConn(tabFlyBtn.MouseButton1Click:Connect(function() setTab("fly") end))
trackConn(tabVoidBtn.MouseButton1Click:Connect(function() setTab("void") end))
trackConn(tabExtraBtn.MouseButton1Click:Connect(function() setTab("extra") end))
trackConn(toggleGuiBtn.MouseButton1Click:Connect(function() mainFrame.Visible = not mainFrame.Visible end))

trackConn(applyNameBtn.MouseButton1Click:Connect(function()
	applyCustomPlayerName(nameInputBox.Text)
end))
trackConn(nameInputBox.FocusLost:Connect(function()
	applyCustomPlayerName(nameInputBox.Text)
end))
trackConn(resetNameBtn.MouseButton1Click:Connect(function()
	restoreOriginalName()
	nameInputBox.Text = player.DisplayName
end))

local function setNoClip(state)
	local char = player.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = not state
		end
	end
end

local function stopFlying()
	flying = false
	if flyToggleBtn then
		flyToggleBtn.Text = "الطيران + اختراق: طافي"
		flyToggleBtn.BackgroundColor3 = Color3.fromRGB(205, 50, 55)
	end
	if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
	if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
	setNoClip(false)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function startFlying()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end

	flying = true
	flyToggleBtn.Text = "الطيران + اختراق: شغال"
	flyToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 90)
	hum.PlatformStand = true
	setNoClip(true)

	if bodyGyro then bodyGyro:Destroy() end
	if bodyVelocity then bodyVelocity:Destroy() end

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.P = 9e4
	bodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
	bodyGyro.cframe = hrp.CFrame
	bodyGyro.Parent = hrp

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.velocity = Vector3.zero
	bodyVelocity.maxForce = Vector3.new(9e9, 9e9, 9e9)
	bodyVelocity.Parent = hrp
end

local function findPlayerByName(query)
	if not query or query == "" then return nil end
	local q = string.lower(query)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			if string.find(string.lower(plr.Name), q, 1, true) or string.find(string.lower(plr.DisplayName), q, 1, true) then
				return plr
			end
		end
	end
	return nil
end

local function refreshTarget()
	if isBusy then return end
	selectedTarget = findPlayerByName(targetBox.Text)
	if selectedTarget then
		statusLbl.Text = "الهدف: " .. selectedTarget.DisplayName .. " (@" .. selectedTarget.Name .. ")"
		statusLbl.TextColor3 = Color3.fromRGB(80, 225, 125)
	else
		statusLbl.Text = "الهدف: لا يوجد"
		statusLbl.TextColor3 = Color3.fromRGB(225, 185, 75)
	end
end

trackConn(targetBox:GetPropertyChangedSignal("Text"):Connect(refreshTarget))
trackConn(targetBox.FocusLost:Connect(refreshTarget))

trackConn(nearestBtn.MouseButton1Click:Connect(function()
	local myHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not myHrp then return end
	local closest, bestDist = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local tHrp = plr.Character:FindFirstChild("HumanoidRootPart")
			if tHrp then
				local d = (tHrp.Position - myHrp.Position).Magnitude
				if d < bestDist then
					bestDist = d
					closest = plr
				end
			end
		end
	end
	if closest then
		selectedTarget = closest
		targetBox.Text = closest.Name
		statusLbl.Text = "الهدف: " .. closest.DisplayName .. " (" .. math.floor(bestDist) .. "m)"
		statusLbl.TextColor3 = Color3.fromRGB(80, 225, 125)
	end
end))

local function isTargetInCart(targetPlr)
	if not targetPlr or not targetPlr.Character then return false end
	local tChar = targetPlr.Character
	local tHum = tChar:FindFirstChildOfClass("Humanoid")
	local tHrp = tChar:FindFirstChild("HumanoidRootPart")
	local myChar = player.Character
	local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not tHrp or not myHrp then return false end

	if tHum and tHum.SeatPart then
		return true
	end

	for _, obj in ipairs(tChar:GetDescendants()) do
		if obj:IsA("WeldConstraint") or obj:IsA("Weld") then
			if (obj.Part0 and obj.Part0:IsDescendantOf(myChar)) or (obj.Part1 and obj.Part1:IsDescendantOf(myChar)) then
				return true
			end
		end
	end

	local dist = (tHrp.Position - myHrp.Position).Magnitude
	local velDiff = (tHrp.AssemblyLinearVelocity - myHrp.AssemblyLinearVelocity).Magnitude
	if dist <= 7 and velDiff < 15 and tHrp.AssemblyLinearVelocity.Magnitude > 5 then
		return true
	end
	return false
end

local function unequipHeldTools()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local backpack = player:FindFirstChildOfClass("Backpack")
	if hum then hum:UnequipTools() end
	if char then
		for _, item in ipairs(char:GetChildren()) do
			if item:IsA("Tool") then
				item.Parent = backpack or workspace
			end
		end
	end
end

trackConn(runVoidBtn.MouseButton1Click:Connect(function()
	if isBusy then return end
	refreshTarget()

	local myChar = player.Character
	local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local tHrp = selectedTarget and selectedTarget.Character and selectedTarget.Character:FindFirstChild("HumanoidRootPart")
	if not selectedTarget or not myHrp or not tHrp then
		statusLbl.Text = "اختر هدف صحيح أولاً!"
		statusLbl.TextColor3 = Color3.fromRGB(240, 85, 85)
		return
	end

	isBusy = true
	local oldCf = myHrp.CFrame
	local wasFlying = flying
	if wasFlying then stopFlying() end
	setNoClip(true)

	statusLbl.Text = "جاري الفلنكة نحو العربة..."
	statusLbl.TextColor3 = Color3.fromRGB(100, 185, 255)

	for _ = 1, 6 do
		if selectedTarget.Character and selectedTarget.Character:FindFirstChild("HumanoidRootPart") then
			local root = selectedTarget.Character.HumanoidRootPart
			myHrp.CFrame = root.CFrame * CFrame.new(0, 0, -2)
			myHrp.AssemblyLinearVelocity = (root.Position - myHrp.Position).Unit * 65 + Vector3.new(0, 15, 0)
			if isTargetInCart(selectedTarget) then break end
		end
		task.wait(0.12)
	end

	statusLbl.Text = "جاري التأكد من وجوده بالعربة..."
	statusLbl.TextColor3 = Color3.fromRGB(255, 205, 75)

	local inCart = false
	local t0 = os.clock()
	while os.clock() - t0 < 2.2 do
		if isTargetInCart(selectedTarget) then
			inCart = true
			break
		end
		task.wait(0.1)
	end

	if not inCart then
		statusLbl.Text = "لم يثبت بالعربة، تم الرجوع!"
		statusLbl.TextColor3 = Color3.fromRGB(240, 125, 85)
		if myHrp then
			myHrp.AssemblyLinearVelocity = Vector3.zero
			myHrp.CFrame = oldCf + Vector3.new(0, 2, 0)
		end
		task.wait(0.15)
		setNoClip(false)
		if wasFlying then startFlying() end
		isBusy = false
		return
	end

	statusLbl.Text = "تم التأكد! رمي للفويد وإسقاط..."
	statusLbl.TextColor3 = Color3.fromRGB(255, 85, 130)

	if myHrp then
		myHrp.AssemblyLinearVelocity = Vector3.new(0, -350, 0)
		myHrp.CFrame = oldCf * CFrame.new(0, -180, 0)
	end

	task.wait(0.30)
	unequipHeldTools()
	task.wait(0.15)

	if myHrp then
		myHrp.AssemblyLinearVelocity = Vector3.zero
		myHrp.CFrame = oldCf + Vector3.new(0, 3, 0)
	end

	task.wait(0.15)
	setNoClip(false)
	if wasFlying then startFlying() end

	statusLbl.Text = "تم التنفيذ والرجوع بنجاح!"
	statusLbl.TextColor3 = Color3.fromRGB(80, 225, 125)
	isBusy = false
end))

trackConn(flyToggleBtn.MouseButton1Click:Connect(function()
	if flying then stopFlying() else startFlying() end
end))

trackConn(plusSpdBtn.MouseButton1Click:Connect(function()
	flySpeed += 10
	speedBox.Text = tostring(flySpeed)
end))

trackConn(minusSpdBtn.MouseButton1Click:Connect(function()
	flySpeed = math.max(10, flySpeed - 10)
	speedBox.Text = tostring(flySpeed)
end))

trackConn(speedBox.FocusLost:Connect(function()
	local n = tonumber(speedBox.Text)
	if n and n > 0 then
		flySpeed = n
	else
		speedBox.Text = tostring(flySpeed)
	end
end))

trackConn(wsBox.FocusLost:Connect(function()
	local n = tonumber(string.match(wsBox.Text, "%d+"))
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if n and n > 0 and hum then
		hum.WalkSpeed = n
		wsBox.Text = "مشي: " .. tostring(n)
	else
		wsBox.Text = "مشي: 16"
	end
end))

trackConn(jpBox.FocusLost:Connect(function()
	local n = tonumber(string.match(jpBox.Text, "%d+"))
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if n and n > 0 and hum then
		hum.UseJumpPower = true
		hum.JumpPower = n
		jpBox.Text = "قفز: " .. tostring(n)
	else
		jpBox.Text = "قفز: 50"
	end
end))

trackConn(resetMoveBtn.MouseButton1Click:Connect(function()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		hum.UseJumpPower = true
		hum.JumpPower = 50
	end
	wsBox.Text = "مشي: 16"
	jpBox.Text = "قفز: 50"
end))

if player.Character then
	applyCustomPlayerName(customName)
end

trackConn(player.CharacterAdded:Connect(function()
	stopFlying()
	task.wait(0.4)
	if nameSpoofEnabled then
		applyCustomPlayerName(customName)
	end
end))

trackConn(RunService.Stepped:Connect(function()
	if flying and player.Character then
		setNoClip(true)
	end
end))

trackConn(RunService.RenderStepped:Connect(function()
	if flying and player.Character and bodyVelocity and bodyGyro then
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
		local hum = player.Character:FindFirstChildOfClass("Humanoid")
		if hrp and hum then
			bodyGyro.cframe = camera.CFrame
			local d = hum.MoveDirection
			if d.Magnitude > 0 then
				local look = camera.CFrame.LookVector
				local right = camera.CFrame.RightVector
				local f = d:Dot(Vector3.new(look.X, 0, look.Z).Unit)
				local r = d:Dot(Vector3.new(right.X, 0, right.Z).Unit)
				local dir = (look * f) + (right * r)
				bodyVelocity.velocity = dir.Magnitude > 0 and dir.Unit * flySpeed or Vector3.zero
			else
				bodyVelocity.velocity = Vector3.zero
			end
		end
	end
end))

trackConn(destroyBtn.MouseButton1Click:Connect(function()
	isBusy = false
	stopFlying()
	restoreOriginalName()
	for _, c in ipairs(connections) do
		if c and c.Connected then
			c:Disconnect()
		end
	end
	table.clear(connections)
	if screenGui then
		screenGui:Destroy()
	end
end))
