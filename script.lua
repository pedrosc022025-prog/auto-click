--[[
    AUTO CLICK - VERSÃO CORRIGIDA
    User: amiguinho1706
]]

-- Serviços
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local VirtualInputManager = game:GetService("VirtualInputManager")

-- Verificação de usuário
local player = Players.LocalPlayer
local USERNAME = "amiguinho1706" -- Seu nome já configurado

if player.Name ~= USERNAME then
    StarterGui:SetCore("SendNotification", {
        Title = "Acesso Negado",
        Text = "Script exclusivo para amiguinho1706",
        Duration = 3
    })
    return
end

-- Variáveis de controle
local isActive = false
local isDragging = false
local clickConnection = nil
local clickPosition = Vector2.new(500, 300) -- Posição inicial
local debounce = false -- Evitar múltiplos toques

-- Criar interface
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoClick_" .. player.UserId
screenGui.Parent = CoreGui
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999999

-- Frame principal (fundo semi-transparente para facilitar toque)
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(1, 0, 1, 0)
mainFrame.BackgroundTransparency = 1
mainFrame.Parent = screenGui

-- ALVO (círculo para arrastar) - MAIOR PARA FACILITAR
local target = Instance.new("Frame")
target.Name = "Target"
target.Size = UDim2.new(0, 90, 0, 90) -- Aumentado para 90x90
target.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
target.BackgroundTransparency = 0.4
target.BorderSizePixel = 4
target.BorderColor3 = Color3.fromRGB(255, 255, 255)
target.Parent = mainFrame

-- Círculo interno
local innerCircle = Instance.new("Frame")
innerCircle.Size = UDim2.new(0, 40, 0, 40)
innerCircle.Position = UDim2.new(0.5, -20, 0.5, -20)
innerCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
innerCircle.BackgroundTransparency = 0.3
innerCircle.BorderSizePixel = 0
innerCircle.Parent = target

-- Ponto central
local centerDot = Instance.new("Frame")
centerDot.Size = UDim2.new(0, 12, 0, 12)
centerDot.Position = UDim2.new(0.5, -6, 0.5, -6)
centerDot.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
centerDot.BorderSizePixel = 2
centerDot.BorderColor3 = Color3.fromRGB(255, 255, 255)
centerDot.Parent = innerCircle

-- Texto "ARRASTE"
local dragText = Instance.new("TextLabel")
dragText.Size = UDim2.new(1, 0, 0, 20)
dragText.Position = UDim2.new(0, 0, 1, 5)
dragText.BackgroundTransparency = 1
dragText.Text = "⇦ ARRASTE PARA POSICIONAR ⇨"
dragText.TextColor3 = Color3.fromRGB(255, 255, 255)
dragText.TextScaled = true
dragText.Font = Enum.Font.GothamBold
dragText.TextStrokeTransparency = 0.5
dragText.Parent = target

-- Arredondar elementos
local function makeRounded(frame, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or frame.AbsoluteSize.X/2)
    corner.Parent = frame
end

makeRounded(target, 45)
makeRounded(innerCircle, 20)
makeRounded(centerDot, 6)

-- BOTÃO PRINCIPAL (BEM GRANDE)
local buttonFrame = Instance.new("Frame")
buttonFrame.Size = UDim2.new(0, 140, 0, 140)
buttonFrame.Position = UDim2.new(0.5, -70, 0.8, -70)
buttonFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
buttonFrame.BackgroundTransparency = 0.3
buttonFrame.BorderSizePixel = 3
buttonFrame.BorderColor3 = Color3.fromRGB(255, 255, 255)
buttonFrame.Parent = mainFrame

makeRounded(buttonFrame, 70)

local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.new(0.9, 0, 0.9, 0)
toggleButton.Position = UDim2.new(0.05, 0, 0.05, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
toggleButton.Text = "DESLIGADO"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.TextSize = 18
toggleButton.Font = Enum.Font.GothamBold
toggleButton.BorderSizePixel = 0
toggleButton.Parent = buttonFrame

makeRounded(toggleButton, 60)

-- PAINEL DE STATUS
local statusPanel = Instance.new("Frame")
statusPanel.Size = UDim2.new(0, 160, 0, 40)
statusPanel.Position = UDim2.new(0, 15, 0, 15)
statusPanel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
statusPanel.BackgroundTransparency = 0.3
statusPanel.BorderSizePixel = 2
statusPanel.BorderColor3 = Color3.fromRGB(255, 255, 255)
statusPanel.Parent = mainFrame

makeRounded(statusPanel, 10)

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(1, 0, 1, 0)
statusText.BackgroundTransparency = 1
statusText.Text = "🔴 DESATIVADO"
statusText.TextColor3 = Color3.fromRGB(255, 0, 0)
statusText.TextSize = 18
statusText.Font = Enum.Font.GothamBold
statusText.Parent = statusPanel

-- COORDENADAS
local coordPanel = Instance.new("Frame")
coordPanel.Size = UDim2.new(0, 160, 0, 30)
coordPanel.Position = UDim2.new(0, 15, 0, 60)
coordPanel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
coordPanel.BackgroundTransparency = 0.3
coordPanel.BorderSizePixel = 2
coordPanel.BorderColor3 = Color3.fromRGB(255, 255, 0)
coordPanel.Parent = mainFrame

makeRounded(coordPanel, 8)

local coordText = Instance.new("TextLabel")
coordText.Size = UDim2.new(1, 0, 1, 0)
coordText.BackgroundTransparency = 1
coordText.Text = "X: 500 Y: 300"
coordText.TextColor3 = Color3.fromRGB(255, 255, 0)
coordText.TextSize = 16
coordText.Font = Enum.Font.Gotham
coordText.Parent = coordPanel

-- Função para atualizar interface
local function updateUI()
    -- Atualizar texto do botão e cores
    if isActive then
        statusText.Text = "🟢 ATIVADO"
        statusText.TextColor3 = Color3.fromRGB(0, 255, 0)
        toggleButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        toggleButton.Text = "LIGADO"
        target.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        statusPanel.BorderColor3 = Color3.fromRGB(0, 255, 0)
    else
        statusText.Text = "🔴 DESATIVADO"
        statusText.TextColor3 = Color3.fromRGB(255, 0, 0)
        toggleButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        toggleButton.Text = "DESLIGADO"
        target.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        statusPanel.BorderColor3 = Color3.fromRGB(255, 0, 0)
    end
    
    -- Atualizar coordenadas
    coordText.Text = string.format("X: %d Y: %d", 
        math.floor(clickPosition.X), 
        math.floor(clickPosition.Y))
end

-- SISTEMA DE ARRASTO CORRIGIDO
target.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or 
       input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDragging = true
        target.BackgroundTransparency = 0.2
        target.BorderColor3 = Color3.fromRGB(0, 255, 255)
        dragText.Visible = false -- Esconder texto enquanto arrasta
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isDragging and (input.UserInputType == Enum.UserInputType.Touch or 
                      input.UserInputType == Enum.UserInputType.MouseMovement) then
        
        -- Calcular nova posição (centralizada no toque)
        local newPos = Vector2.new(
            input.Position.X - target.AbsoluteSize.X / 2,
            input.Position.Y - target.AbsoluteSize.Y / 2
        )
        
        -- Limitar à tela
        local maxX = mainFrame.AbsoluteSize.X - target.AbsoluteSize.X
        local maxY = mainFrame.AbsoluteSize.Y - target.AbsoluteSize.Y
        
        newPos = Vector2.new(
            math.clamp(newPos.X, 0, maxX),
            math.clamp(newPos.Y, 0, maxY)
        )
        
        target.Position = UDim2.new(0, newPos.X, 0, newPos.Y)
        
        -- Atualizar posição de clique (centro do alvo)
        clickPosition = Vector2.new(
            newPos.X + target.AbsoluteSize.X / 2,
            newPos.Y + target.AbsoluteSize.Y / 2
        )
        
        updateUI()
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or 
       input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDragging = false
        target.BackgroundTransparency = 0.4
        target.BorderColor3 = Color3.fromRGB(255, 255, 255)
        dragText.Visible = true
        
        -- Feedback de posição salva
        target.BorderColor3 = Color3.fromRGB(0, 255, 0)
        task.wait(0.2)
        target.BorderColor3 = Color3.fromRGB(255, 255, 255)
    end
end)

-- FUNÇÃO DE CLIQUE CORRIGIDA
local function performClick()
    if not isActive then return end
    
    -- Tentar diferentes métodos de clique
    local success, error = pcall(function()
        -- Método 1: VirtualInputManager
        VirtualInputManager:SendMouseButtonEvent(
            clickPosition.X,
            clickPosition.Y,
            0,
            true,
            game,
            1
        )
        
        -- Pequeno delay entre down e up
        task.wait(0.01)
        
        VirtualInputManager:SendMouseButtonEvent(
            clickPosition.X,
            clickPosition.Y,
            0,
            false,
            game,
            1
        )
    end)
    
    -- Feedback visual (piscar)
    target.BackgroundTransparency = 0.8
    task.wait(0.02)
    target.BackgroundTransparency = 0.4
end

-- FUNÇÃO PARA ATIVAR/DESATIVAR (CORRIGIDA)
local function toggleAutoClick()
    -- Prevenir múltiplos toques rápidos
    if debounce then return end
    debounce = true
    
    -- Inverter estado
    isActive = not isActive
    
    if isActive then
        -- ATIVAR
        if clickConnection then
            clickConnection:Disconnect()
        end
        
        -- Conectar clique (a cada 0.03 segundos = ~33 CPS - estável)
        clickConnection = RunService.Heartbeat:Connect(function()
            performClick()
        end)
        
        -- Feedback visual
        target.BorderSizePixel = 6
        target.BorderColor3 = Color3.fromRGB(0, 255, 0)
        
        -- Notificação
        StarterGui:SetCore("SendNotification", {
            Title = "✅ AUTO CLICK",
            Text = "ATIVADO! Clique em: X=" .. math.floor(clickPosition.X) .. " Y=" .. math.floor(clickPosition.Y),
            Duration = 1.5
        })
        
        print("AUTO CLICK ATIVADO")
    else
        -- DESATIVAR
        if clickConnection then
            clickConnection:Disconnect()
            clickConnection = nil
        end
        
        -- Reset visual
        target.BorderSizePixel = 4
        target.BorderColor3 = Color3.fromRGB(255, 255, 255)
        
        -- Notificação
        StarterGui:SetCore("SendNotification", {
            Title = "❌ AUTO CLICK",
            Text = "DESATIVADO!",
            Duration = 1
        })
        
        print("AUTO CLICK DESATIVADO")
    end
    
    updateUI()
    
    -- Reset debounce depois de 0.5 segundos
    task.wait(0.5)
    debounce = false
end

-- Conectar botão (APENAS UMA VEZ)
toggleButton.MouseButton1Click:Connect(toggleAutoClick)
toggleButton.TouchTap:Connect(toggleAutoClick)

-- Tecla X para PC
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.X then
        toggleAutoClick()
    end
end)

-- Posicionar alvo no centro da tela
task.wait(0.5)
local screenSize = mainFrame.AbsoluteSize
clickPosition = Vector2.new(screenSize.X / 2, screenSize.Y / 2)
target.Position = UDim2.new(0, clickPosition.X - 45, 0, clickPosition.Y - 45)
updateUI()

-- Mensagem inicial
StarterGui:SetCore("SendNotification", {
    Title = "⚡ AUTO CLICK - amiguinho1706",
    Text = "Arraste o ALVO e toque no BOTÃO VERMELHO",
    Duration = 3
})

print("===================================")
print(" AUTO CLICK CARREGADO COM SUCESSO")
print(" Usuário: amiguinho1706")
print("===================================")
print(" INSTRUÇÕES:")
print(" 1. Arraste o ALVO para onde quer clicar")
print(" 2. Toque no BOTÃO VERMELHO para ATIVAR")
print(" 3. O botão fica VERDE quando ativo")
print(" 4. Toque novamente para DESATIVAR")
print("===================================")
