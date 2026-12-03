-- سكربت طيران + اختراق جدران + تبويبات (طيران / فويد) لتوفير المساحة + تنفيذ تلقائي + حذف السكربت
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- إعدادات الطيران والثغرة والاستهداف
local flying = false
local flySpeed = 50
local bodyVelocity = nil
local bodyGyro = nil
local savedCFrame = nil
local selectedTarget = nil
local isExecuting = false
local noClipConn = nil
local renderConn = nil
local charAddedConn = nil

-- إنشاء واجهة المستخدم (GUI)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NariProGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

-- زر صغير لإخفاء وإظهار القائمة
local toggleGuiBtn = Instance.new("TextButton")
toggleGuiBtn.Name = "ToggleGuiBtn"
toggleGuiBtn.Size = UDim2.new(0, 42, 0, 42)
toggleGuiBtn.Position = UDim2.new(0.03, 0, 0.15, 0)
toggleGuiBtn.BackgroundColor3 = Color3.fromRGB(130, 50, 220)
toggleGuiBtn.Text = "☰"
toggleGuiBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleGuiBtn.Font = Enum.Font.GothamBold
toggleGuiBtn.TextSize = 20
toggleGuiBtn.Active = true
toggleGuiBtn.Draggable = true
toggleGuiBtn.Parent = screenGui

local toggleGuiCorner = Instance.new("UICorner")
toggleGuiCorner.CornerRadius = UDim.new(1, 0)
toggleGuiCorner.Parent = toggleGuiBtn

-- الإطار الرئيسي للوحة (مضغوط ومرتب)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 245, 0, 255)
mainFrame.Position = UDim2.new(0.5, -122, 0.16, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 12)
uiCorner.Parent = mainFrame

local uiStroke = Instance.new("UIStroke")
uiStroke.Color = Color3.fromRGB(130, 50, 220)
uiStroke.Thickness = 2
uiStroke.Parent = mainFrame

-- أزرار التبويب العلوية: (طيران / فويد)
local flyTabBtn = Instance.new("TextButton")
flyTabBtn.Size = UDim2.new(0.45, 0, 0, 32)
flyTabBtn.Position = UDim2.new(0.04, 0, 0.04, 0)
flyTabBtn.BackgroundColor3 = Color3.fromRGB(130, 50, 220)
flyTabBtn.Text = "طيران"
flyTabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyTabBtn.Font = Enum.Font.GothamBold
flyTabBtn.TextSize = 14
flyTabBtn.Parent = mainFrame

local flyTabCorner = Instance.new("UICorner")
flyTabCorner.CornerRadius = UDim.new(0, 8)
flyTabCorner.Parent = flyTabBtn

local voidTabBtn = Instance.new("TextButton")
voidTabBtn.Size = UDim2.new(0.45, 0, 0, 32)
voidTabBtn.Position = UDim2.new(0.51, 0, 0.04, 0)
voidTabBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 52)
voidTabBtn.Text = "فويد"
voidTabBtn.TextColor3 = Color3.fromRGB(210, 210, 225)
voidTabBtn.Font = Enum.Font.GothamBold
voidTabBtn.TextSize = 14
voidTabBtn.Parent = mainFrame

local voidTabCorner = Instance.new("UICorner")
voidTabCorner.CornerRadius = UDim.new(0, 8)
voidTabCorner.Parent = voidTabBtn

-- ================= قسم ميزات الطيران =================
local flyPage = Instance.new("Frame")
flyPage.Name = "FlyPage"
flyPage.Size = UDim2.new(1, 0, 0, 145)
flyPage.Position = UDim2.new(0, 0, 0.20, 0)
flyPage.BackgroundTransparency = 1
flyPage.Visible = true
flyPage.Parent = mainFrame

local toggleFlyBtn = Instance.new("TextButton")
toggleFlyBtn.Size = UDim2.new(0.9, 0, 0, 40)
toggleFlyBtn.Position = UDim2.new(0.05, 0, 0.05, 0)
toggleFlyBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
toggleFlyBtn.Text = "الطيران + اختراق: طافي"
toggleFlyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleFlyBtn.Font = Enum.Font.GothamBold
toggleFlyBtn.TextSize = 13
toggleFlyBtn.Parent = flyPage

local flyBtnCorner = Instance.new("UICorner")
flyBtnCorner.CornerRadius = UDim.new(0, 8)
flyBtnCorner.Parent = toggleFlyBtn

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.new(0.22, 0, 0, 38)
minusBtn.Position = UDim2.new(0.05, 0, 0.42, 0)
minusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
minusBtn.Text = "-"
minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusBtn.Font = Enum.Font.GothamBold
minusBtn.TextSize = 20
minusBtn.Parent = flyPage

local minusCorner = Instance.new("UICorner")
minusCorner.CornerRadius = UDim.new(0, 8)
minusCorner.Parent = minusBtn

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0.40, 0, 0, 38)
speedBox.Position = UDim2.new(0.30, 0, 0.42, 0)
speedBox.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
speedBox.Text = tostring(flySpeed)
speedBox.PlaceholderText = "السرعة"
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.Font = Enum.Font.GothamBold
speedBox.TextSize = 15
speedBox.Parent = flyPage

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 8)
boxCorner.Parent = speedBox

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0.22, 0, 0, 38)
plusBtn.Position = UDim2.new(0.73, 0, 0.42, 0)
plusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
plusBtn.Text = "+"
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.Font = Enum.Font.GothamBold
plusBtn.TextSize = 20
plusBtn.Parent = flyPage

local plusCorner = Instance.new("UICorner")
plusCorner.CornerRadius = UDim.new(0, 8)
plusCorner.Parent = plusBtn

local flyHintLabel = Instance.new("TextLabel")
flyHintLabel.Size = UDim2.new(0.9, 0, 0, 26)
flyHintLabel.Position = UDim2.new(0.05, 0, 0.74, 0)
flyHintLabel.BackgroundTransparency = 1
flyHintLabel.Text = "وجه الكاميرا وحرك الجويستك للطيران"
flyHintLabel.TextColor3 = Color3.fromRGB(165, 165, 185)
flyHintLabel.Font = Enum.Font.Gotham
flyHintLabel.TextSize = 11
flyHintLabel.Parent = flyPage

-- ================= قسم ميزات الفويد والاستهداف =================
local voidPage = Instance.new("Frame")
voidPage.Name = "VoidPage"
voidPage.Size = UDim2.new(1, 0, 0, 145)
voidPage.Position = UDim2.new(0, 0, 0.20, 0)
voidPage.BackgroundTransparency = 1
voidPage.Visible = false
voidPage.Parent = mainFrame

local targetBox = Instance.new("TextBox")
targetBox.Size = UDim2.new(0.9, 0, 0, 32)
targetBox.Position = UDim2.new(0.05, 0, 0.02, 0)
targetBox.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
targetBox.Text = ""
targetBox.PlaceholderText = "اكتب اسم اللاعب المستهدف..."
targetBox.TextColor3 = Color3.fromRGB(255, 255, 255)
targetBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 170)
targetBox.Font = Enum.Font.Gotham
targetBox.TextSize = 12
targetBox.ClearTextOnFocus = false
targetBox.Parent = voidPage

local targetBoxCorner = Instance.new("UICorner")
targetBoxCorner.CornerRadius = UDim.new(0, 8)
targetBoxCorner.Parent = targetBox

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 22)
statusLabel.Position = UDim2.new(0.05, 0, 0.27, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "الهدف: لا يوجد"
statusLabel.TextColor3 = Color3.fromRGB(220, 180
