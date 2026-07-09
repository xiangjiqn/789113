local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
WindUI:SetTheme("Dark")
WindUI.TransparencyValue = 0.12
local Window = WindUI:CreateWindow({
    Title = "TM",
    Icon = "cube",
    Folder = "TM_ChestTP",
    Size = UDim2.fromOffset(560, 380),
    SideBarWidth = 160
})
local GrabTab = Window:Section({Title = "宝箱拉取", Opened = true}):Tab({Title = "控制"})
local InvTab = Window:Section({Title = "宝箱库存", Opened = true}):Tab({Title = "列表"})
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local HRP = nil
local ChestCache = {}
local function RefreshHRP()
    local Char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    HRP = Char:WaitForChild("HumanoidRootPart")
end
RefreshHRP()
LocalPlayer.CharacterAdded:Connect(RefreshHRP)
local function ScanAllChests()
    ChestCache = {}
    for _, Obj in ipairs(workspace:GetDescendants()) do
        local LowName = string.lower(Obj.Name)
        if string.find(LowName, "chest") and Obj:IsA("Model") then
            table.insert(ChestCache, Obj)
        end
    end
end
local function RefreshInventoryUI()
    InvTab:ClearElements()
    ScanAllChests()
    if #ChestCache == 0 then
        InvTab:Paragraph({Title = "无宝箱", Desc = "当前地图未刷新任何Chest宝箱"})
        return
    end
    for _, ChestModel in ipairs(ChestCache) do
        InvTab:Paragraph({Title = ChestModel.Name, Desc = "可传送宝箱"})
        InvTab:Divider()
    end
    WindUI:Notify({
        Title = "TM 列表刷新",
        Content = "检测宝箱总数：" .. #ChestCache,
        Duration = 1.2
    })
end
local function TeleportAllChest()
    if not HRP then
        WindUI:Notify({Title = "TM 错误", Content = "未加载角色，请等待重生", Icon = "x"})
        return
    end
    ScanAllChests()
    local MoveCount = 0
    local ForwardOffset = HRP.CFrame.LookVector * 3.8
    local TargetPos = HRP.Position + ForwardOffset + Vector3.new(0, 1.2, 0)
    local TargetCFrame = CFrame.new(TargetPos, HRP.Position + ForwardOffset)
    for _, ChestModel in ipairs(ChestCache) do
        ChestModel:PivotTo(TargetCFrame)
        MoveCount += 1
    end
    RefreshInventoryUI()
    WindUI:Notify({
        Title = "全部传送完成",
        Content = "成功移动宝箱：" .. MoveCount,
        Icon = "check"
    })
end
local runChest = true
local function TeleportAutoChest()
    runChest = not runChest
    if runChest then
        task.spawn(function()
            while runChest do
                for _,m in ipairs(workspace.ChestFolderThing:GetChildren()) do
                    if not runChest then break end
                    game.Players.LocalPlayer.Character:PivotTo(m:GetPivot())
                    task.wait(0.3)
                    fireproximityprompt(m.Handle.ProximityPrompt)
                    task.wait(0.3)
                end
            end
        end)
        WindUI:Notify({Title = "传送捡箱",Content = "已开启自动循环开箱",Icon = "check"})
    else
        WindUI:Notify({Title = "传送捡箱",Content = "已关闭自动循环开箱",Icon = "x"})
    end
end
GrabTab:Button({
    Title = "全部宝箱传送至身前",
    Variant = "Primary",
    Callback = TeleportAllChest
})
GrabTab:Button({
    Title = "传送捡箱",
    Callback = TeleportAutoChest
})
InvTab:Button({
    Title = "刷新宝箱列表",
    Callback = RefreshInventoryUI
})
Window:Paragraph({Title = "作者QQ：3939753831",Desc = "自动宝箱拾取工具"})
