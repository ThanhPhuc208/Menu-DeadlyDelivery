local scriptSource = [[
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local tpWalkSpeed = 0 
local tpConnection = nil
local espConnection = nil
local godConnection = nil

player.CharacterAdded:Connect(function(newCharacter)
	character = newCharacter
	humanoid = newCharacter:WaitForChild("Humanoid")
	rootPart = newCharacter:WaitForChild("HumanoidRootPart")
end)

-- Thuật toán tìm kiếm buồng thang máy thực tế dựa trên bảng số tiền hiển thị
local function getAbsoluteElevator()
	-- Quét tìm mô hình thang máy chính dựa trên cấu trúc đặt tên của game
	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("BasePart") and (v.Name == "ElevatorFloor" or v.Name == "LiftFloor" or v.Name == "SpawnPlatform") then
			return v
		end
	end
	-- Quét tìm vùng không gian dựa trên mô hình bảng điện tử hiển thị tiền (Goal)
	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("Model") and (v.Name:lower():match("elevator") or v.Name:lower():match("lift")) then
			local mainPart = v:FindFirstChild("Floor") or v:FindFirstChild("Main") or v:FindFirstChildOfClass("BasePart")
			if mainPart then return mainPart end
		end
	end
	return nil
end

local function applyESP(model)
	if model:FindFirstChild("MonsterESP") then return end
	if model.Name:lower():match("package") or model.Name:lower():match("letter") or model.Name:lower():match("egg") then return end
	
	local box = Instance.new("BoxHandleAdornment")
	box.Name = "MonsterESP"
	box.Size = model:GetExtentsSize() + Vector3.new(0.5, 0.5, 0.5)
	box.Color3 = Color3.fromRGB(255, 0, 0)
	box.AlwaysOnTop = true
	box.ZIndex = 5
	box.Adornee = model:FindFirstChildOfClass("BasePart") or model
	box.Transparency = 0.4
	box.Parent = model
	
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "MonsterTag"
	billboard.Size = UDim2.new(0, 100, 0, 30)
	billboard.AlwaysOnTop = true
	billboard.ExtentsOffset = Vector3.new(0, 3, 0)
	billboard.Parent = model
	
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "QUÁI VẬT!"
	label.TextColor3 = Color3.fromRGB(255, 65, 65)
	label.TextSize = 12
	label.Font = Enum.Font.SourceSansBold
	label.Parent = billboard
	
	task.spawn(function()
		while model.Parent and rootPart do
			local part = model:FindFirstChildOfClass("BasePart")
			if part then
				local dist = math.floor((rootPart.Position - part.Position).Magnitude)
				label.Text = "QUÁI VẬT [" .. dist .. "m]"
			end
			task.wait(0.2)
		end
	end)
end

local function startMonsterESP()
	if espConnection then espConnection:Disconnect() end
	local function checkAndApply(v)
		if v:IsA("Model") and v ~= character and not Players:GetPlayerFromCharacter(v) then
			local hum = v:FindFirstChildOfClass("Humanoid")
			if hum or v.Name:lower():match("monster") or v.Name:lower():match("bot") or v.Name:lower():match("killer") or v.Name:lower():match("crocodile") then
				applyESP(v)
			end
		end
	end
	for _, v in pairs(workspace:GetDescendants()) do checkAndApply(v) end
	espConnection = workspace.DescendantAdded:Connect(function(v) task.wait(0.5) checkAndApply(v) end)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeadlyDeliveryFinalFix"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 280)
MainFrame.Position = UDim2.new(0.5, -130, 0.4, -140)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = true 
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "DEADLY DELIVERY REMASTERED"
Title.TextColor3 = Color3.fromRGB(0, 255, 255)
Title.TextSize = 13
Title.Font = Enum.Font.SourceSansBold
Title.Parent = MainFrame

local InputBox = Instance.new("TextBox")
InputBox.Size = UDim2.new(0, 140, 0, 35)
InputBox.Position = UDim2.new(0.5, -70, 0.15, 0)
InputBox.BackgroundColor3 = Color3.fromRGB(45, 30, 30)
InputBox.BorderSizePixel = 0
InputBox.Text = "0"
InputBox.TextColor3 = Color3.fromRGB(255, 200, 0)
InputBox.TextSize = 18
InputBox.Font = Enum.Font.SourceSansBold
InputBox.Parent = MainFrame

local ApplyBtn = Instance.new("TextButton")
ApplyBtn.Size = UDim2.new(0, 140, 0, 35)
ApplyBtn.Position = UDim2.new(0.5, -70, 0.32, 5)
ApplyBtn.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
ApplyBtn.BorderSizePixel = 0
ApplyBtn.Text = "TPWALK: ĐANG TẮT"
ApplyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ApplyBtn.TextSize = 13
ApplyBtn.Font = Enum.Font.SourceSansBold
ApplyBtn.Parent = MainFrame

local EspBtn = Instance.new("TextButton")
EspBtn.Size = UDim2.new(0, 220, 0, 35)
EspBtn.Position = UDim2.new(0.5, -110, 0.50, 5)
EspBtn.BackgroundColor3 = Color3.fromRGB(180, 90, 0)
EspBtn.BorderSizePixel = 0
EspBtn.Text = "BẬT ESP QUÁI VẬT"
EspBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
EspBtn.TextSize = 13
EspBtn.Font = Enum.Font.SourceSansBold
EspBtn.Parent = MainFrame

local GodBtn = Instance.new("TextButton")
GodBtn.Size = UDim2.new(0, 220, 0, 35)
GodBtn.Position = UDim2.new(0.5, -110, 0.66, 5)
GodBtn.BackgroundColor3 = Color3.fromRGB(120, 30, 30)
GodBtn.BorderSizePixel = 0
GodBtn.Text = "BẤT TỬ HARDCORE: TẮT"
GodBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
GodBtn.TextSize = 12
GodBtn.Font = Enum.Font.SourceSansBold
GodBtn.Parent = MainFrame

local TeleportEscBtn = Instance.new("TextButton")
TeleportEscBtn.Size = UDim2.new(0, 220, 0, 35)
TeleportEscBtn.Position = UDim2.new(0.5, -110, 0.82, 5)
TeleportEscBtn.BackgroundColor3 = Color3.fromRGB(0, 110, 180)
TeleportEscBtn.BorderSizePixel = 0
TeleportEscBtn.Text = "TELEPORT RA THANG MÁY"
TeleportEscBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TeleportEscBtn.TextSize = 12
TeleportEscBtn.Font = Enum.Font.SourceSansBold
TeleportEscBtn.Parent = MainFrame

for _, v in pairs({MainFrame, InputBox, ApplyBtn, EspBtn, GodBtn, TeleportEscBtn}) do
	local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = v
end

local function toggleMenu(msg)
	if msg:lower() == "/speed" then MainFrame.Visible = not MainFrame.Visible end
end
player.Chatted:Connect(toggleMenu)
pcall(function()
	TextChatService.MessageReceived:Connect(function(message)
		if message.TextSource and message.TextSource.UserId == player.UserId then toggleMenu(message.Text) end
	end)
end)

local function startTpWalk()
	if tpConnection then tpConnection:Disconnect() end
	tpConnection = RunService.Heartbeat:Connect(function()
		if character and rootPart and humanoid and tpWalkSpeed > 0 then
			if humanoid.MoveDirection.Magnitude > 0 then
				rootPart.CFrame = rootPart.CFrame + (humanoid.MoveDirection * (tpWalkSpeed / 10))
			end
		end
	end)
end

ApplyBtn.MouseButton1Click:Connect(function()
	local speedValue = tonumber(InputBox.Text)
	if speedValue then
		if speedValue <= 0 then
			tpWalkSpeed = 0
			if tpConnection then tpConnection:Disconnect() tpConnection = nil end
			ApplyBtn.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
			ApplyBtn.Text = "TPWALK: ĐANG TẮT"
		else
			if speedValue > 15 then speedValue = 15 InputBox.Text = "15" end
			tpWalkSpeed = speedValue
			startTpWalk()
			ApplyBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
			ApplyBtn.Text = "TPWALK: " .. speedValue
		end
	end
end)

EspBtn.MouseButton1Click:Connect(function()
	startMonsterESP()
	EspBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
	EspBtn.Text = "ESP QUÁI VẬT: ĐÃ BẬT"
end)

-- Sửa đổi cơ chế Bất tử đóng băng thuộc tính máu custom của game
GodBtn.MouseButton1Click:Connect(function()
	if godConnection then
		godConnection:Disconnect()
		godConnection = nil
		GodBtn.BackgroundColor3 = Color3.fromRGB(120, 30, 30)
		GodBtn.Text = "BẤT TỬ HARDCORE: TẮT"
	else
		GodBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
		GodBtn.Text = "BẤT TỬ HARDCORE: BẬT"
		godConnection = RunService.Heartbeat:Connect(function()
			pcall(function()
				if character then
					-- Đóng băng thanh máu vàng tùy biến của game Deadly Delivery
					if character:SetAttribute("Health", 100) then character:SetAttribute("Health", 100) end
					if player:SetAttribute("Health", 100) then player:SetAttribute("Health", 100) end
					if character:FindFirstChild("Health") and character.Health:IsA("NumberValue") then
						character.Health.Value = 100
					end
					
					-- Vô hiệu hóa va chạm sát thương từ quái vật
					for _, part in pairs(character:GetChildren()) do
						if part:IsA("BasePart") then
							part.CanTouch = false
						end
					end
				end
			end)
		end)
	end
end)

TeleportEscBtn.MouseButton1Click:Connect(function()
	if rootPart then
		local realLift = getAbsoluteElevator()
		if realLift then
			-- Cộng thêm 3 đơn vị Y để nhân vật xuất hiện ngay trên mặt sàn thang máy
			rootPart.CFrame = realLift.CFrame + Vector3.new(0, 3, 0)
			TeleportEscBtn.Text = "ĐÃ ĐẾN THANG MÁY!"
			task.wait(1)
			TeleportEscBtn.Text = "TELEPORT RA THANG MÁY"
		else
			TeleportEscBtn.Text = "CHƯA KHỞI TẠO THANG MÁY!"
			task.wait(1.5)
			TeleportEscBtn.Text = "TELEPORT RA THANG MÁY"
		end
	end
end)
]]

assert(loadstring(scriptSource))()

