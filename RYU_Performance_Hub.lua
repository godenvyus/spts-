--// =====================================================================
--// RYU HUB v21.30 - HUNT HUD SYNC + WORST DRAG
--// SMART TRAINING + EDITABLE DELAYS + CENTRAL AUTOMATION MANAGER
--// Roblox Luau | Real Executor
--// =====================================================================

local RYU_STATE = {}
RYU_STATE.Players = game:GetService("Players")
RYU_STATE.UserInputService = game:GetService("UserInputService")
RYU_STATE.VirtualUser = game:GetService("VirtualUser")
RYU_STATE.Lighting = game:GetService("Lighting")
RYU_STATE.RunService = game:GetService("RunService")
RYU_STATE.HttpService = game:GetService("HttpService")
RYU_STATE.TweenService = game:GetService("TweenService")
RYU_STATE.GuiService = game:GetService("GuiService")
RYU_STATE.ReplicatedStorage = game:GetService("ReplicatedStorage")
RYU_STATE.ContextActionService = game:GetService("ContextActionService")

RYU_STATE.player = RYU_STATE.Players.LocalPlayer

--// =====================================================================
--// AJUSTES SIMPLES - EDITE SOMENTE ESTA SECAO
--// Edite somente os valores desta tabela. Nao mexa na CONFIGURACAO INTERNA abaixo.
--// As opcoes ON/OFF sao salvas automaticamente no arquivo JSON do Real.
--// =====================================================================

RYU_STATE.AJUSTES = {
    -- TEMPOS PRINCIPAIS
    TEMPO_RESPAWN = 5,                 -- Espera depois que o novo personagem nasce.
    INTERVALO_SALVAR_POSICAO = 1.15,   -- Frequencia de registro da ultima posicao.
    INTERVALO_ANTI_AFK = 25,           -- Input virtual de atividade a cada 25 segundos.
    TAMANHO_LOTE_DEBLOAT = 64,         -- Lotes menores reduzem picos de CPU durante o Debloat.
    PAUSA_LOTE_DEBLOAT = 0.08,        -- Pausa maior suaviza a varredura em mapas grandes.
    ATRASO_INVISIBILIDADE = 2.25,      -- Espera antes de pressionar T depois do spawn.

    -- AUTO EQUIP CHAIN
    CHAIN_ESCOLHIDA = 1,               -- 1=Chain I | 2=Chain II | 3=Chain III | 4=Chain IV.

    -- TREINO INTELIGENTE
    DEATH_GRIND = true,                -- ON: entra a partir de 1/20 do requisito BT. OFF: espera zona segura.
    FATOR_BT_SEGURO_CHAIN = 4.0,       -- Valor conservador para ficar treinando sem morrer repetidamente.
    FATOR_BT_SEGURO_NORMAL = 4.0,      -- Referencia conservadora sem Chain.
    PRIORIDADE_QUEST = "AUTO",        -- AUTO, BT, FS, PSY, MS ou JF.
    TREINAR_BT_PSY_JUNTOS = true,      -- Quando ambas as quests existem, medita na area BT.

    -- ESTADOS INICIAIS (depois, o HUD e o arquivo JSON controlam isso)
    AUTO_RESPAWN = false,
    AUTO_RECONNECT = true,
    AUTO_EXECUTE = false,
    AUTO_EQUIP = false,
    AUTO_EQUIP_CHAIN = false,
    AUTO_AREA_BT = false,
    AUTO_AREA_FS = false,
    AUTO_AREA_PSY = false,
    AUTO_QUEST = false,
    AUTO_CLAIM_QUESTS = false,
    AUTO_INVISIBLE = true,
    ANTI_AFK = true,
    DEBLOAT = false, -- Debloat manual: sempre inicia OFF a cada nova injecao.
    MODO_PRETO_DEBLOAT = false, -- Ativa tela preta + debloat visual maximo.
    AUTO_HUNT = false,
    AUTO_DUMBBELL = false,
    HUNT_SMART_PULL = false,
    HUNT_DANO_TESTE = true,
}

--// CONFIGURACAO INTERNA - NAO PRECISA EDITAR
--// As configuracoes tecnicas ficam separadas para evitar uma lista enorme.
RYU_STATE.CONFIG = {
    RESPAWN_DELAY = RYU_STATE.AJUSTES.TEMPO_RESPAWN,
    POSITION_INTERVAL = RYU_STATE.AJUSTES.INTERVALO_SALVAR_POSICAO,
    ANTI_AFK_INTERVAL = RYU_STATE.AJUSTES.INTERVALO_ANTI_AFK,
    DEBLOAT_BATCH_SIZE = RYU_STATE.AJUSTES.TAMANHO_LOTE_DEBLOAT,
    DEBLOAT_BATCH_PAUSE = RYU_STATE.AJUSTES.PAUSA_LOTE_DEBLOAT,
    WORLD_SCAN_BATCH_SIZE = 500,
    AUTO_INVISIBLE_DELAY = RYU_STATE.AJUSTES.ATRASO_INVISIBILIDADE,
    DASHBOARD_REFRESH_INTERVAL = 5.0,
    UI_ANIMATION_INTERVAL = 0.25,

    DUMBBELL_TOOL_TIP = "Tips: Equip and Train Fist Strength!",
    DUMBBELL_MENU_KEYCODE = 0x36,
    DUMBBELL_MENU_OPEN_DELAY = 0.9,
    DUMBBELL_MENU_TIMEOUT = 2.5,

    WEIGHT_MENU_KEYCODE = 0x34,
    WEIGHT_MENU_OPEN_DELAY = 0.9,
    WEIGHT_MENU_TIMEOUT = 2.0,
    WEIGHT_ACTION_HOLD = 0.35,
    AUTO_AREA_SCAN_INTERVAL = 2.0,
    AUTO_AREA_BT_SCAN_INTERVAL = 0.30,
    BT_POSITION_CORRECTION_INTERVAL = 1.0,
    BT_RESPAWN_REUSE_RADIUS = 160,
    QUEST_SCAN_INTERVAL = 3.5,
    AUTO_CLAIM_SCAN_INTERVAL = 15.0,
    HUNT_SCAN_INTERVAL = 1.5,
    HUNT_ATTACK_INTERVAL = 0.80,
    DUMBBELL_TRAIN_INTERVAL = 1.05,
    HUNT_RESPAWN_WAIT = 2.0,
    HUNT_DAMAGE_TEST_FAST = 3.0,
    HUNT_DAMAGE_TEST_FULL = 5.0,
    HUNT_DAMAGE_THRESHOLD_FAST = 0.30,
    HUNT_DAMAGE_THRESHOLD_FULL = 0.50,
    HUNT_RECOVERY_MULTIPLIER = 1.50,
    HUNT_LOW_HP_PERCENT = 0.40,
    HUNT_PULL_INTERVAL = 1.25,
    QUEST_SATH_COOLDOWN = 10.0,
    QUEST_TRAIN_ACTION_INTERVAL = 1.25,
    QUEST_MENU_TRANSITION_DELAY = 0.55,
    QUEST_CLAIM_CLICK_DELAY = 0.45,
    QUEST_CLAIM_BUTTON_COOLDOWN = 6.0,
    QUEST_KEY_HOLD_DELAY = 0.06,
    QUEST_DIALOG_START_DELAY = 0.60,
    QUEST_DIALOG_STEP_DELAY = 0.65,
    QUEST_DIALOG_MOVE_DELAY = 0.45,
    QUEST_JUMP_INTERVAL = 0.28,
    TOOL_EQUIP_SETTLE_DELAY = 0.20,
    TOOL_EQUIP_RETRY_INTERVAL = 0.25,
    AUTO_INVISIBLE_KEY_HOLD = 0.08,
    HUNT_APPROACH_INTERVAL = 1.0,
    HUNT_APPROACH_DISTANCE = 150, -- Initial ranged stand-off; health loss pushes it farther away.
    HUNT_MIN_SAFE_DISTANCE = 110, -- Only approached gradually when attacks are not landing.
    HUNT_MAX_SAFE_DISTANCE = 320,
    BT_DEATH_GRIND_FACTOR = 0.05,
    BT_SAFE_CHAIN_FACTOR = RYU_STATE.AJUSTES.FATOR_BT_SEGURO_CHAIN,
    BT_SAFE_NORMAL_FACTOR = RYU_STATE.AJUSTES.FATOR_BT_SEGURO_NORMAL,
    DEATH_GRIND = RYU_STATE.AJUSTES.DEATH_GRIND,
    QUEST_PRIORITY = RYU_STATE.AJUSTES.PRIORIDADE_QUEST,
    QUEST_COMBINE_BT_PSY = RYU_STATE.AJUSTES.TREINAR_BT_PSY_JUNTOS,

    AUTO_QUEST = RYU_STATE.AJUSTES.AUTO_QUEST,
    AUTO_CLAIM_QUESTS = RYU_STATE.AJUSTES.AUTO_CLAIM_QUESTS,
    AUTO_HUNT = RYU_STATE.AJUSTES.AUTO_HUNT,
    AUTO_DUMBBELL = RYU_STATE.AJUSTES.AUTO_DUMBBELL,
    HUNT_SMART_PULL = RYU_STATE.AJUSTES.HUNT_SMART_PULL,
    HUNT_DAMAGE_TEST = RYU_STATE.AJUSTES.HUNT_DANO_TESTE,
    HUNT_SELECTED_TIER = 5,
    AUTO_RESPAWN = RYU_STATE.AJUSTES.AUTO_RESPAWN,
    AUTO_RECONNECT = RYU_STATE.AJUSTES.AUTO_RECONNECT,
    AUTO_EXECUTE = RYU_STATE.AJUSTES.AUTO_EXECUTE,
    AUTO_EQUIP = RYU_STATE.AJUSTES.AUTO_EQUIP,
    AUTO_EQUIP_CHAIN = RYU_STATE.AJUSTES.AUTO_EQUIP_CHAIN,
    SELECTED_CHAIN = RYU_STATE.AJUSTES.CHAIN_ESCOLHIDA,
    AUTO_AREA_BT = RYU_STATE.AJUSTES.AUTO_AREA_BT,
    AUTO_AREA_FS = RYU_STATE.AJUSTES.AUTO_AREA_FS,
    AUTO_AREA_PSY = RYU_STATE.AJUSTES.AUTO_AREA_PSY,
    AUTO_INVISIBLE = RYU_STATE.AJUSTES.AUTO_INVISIBLE,
    ANTI_AFK = RYU_STATE.AJUSTES.ANTI_AFK,
    DEBLOAT = RYU_STATE.AJUSTES.DEBLOAT,
    BLACKOUT_DEBLOAT = RYU_STATE.AJUSTES.MODO_PRETO_DEBLOAT,

    WINDOW_WIDTH = 840,
    WINDOW_HEIGHT = 570,
}

--// =====================================================================
--// EXECUTOR API RESOLUTION
--// =====================================================================

local function getExecutorFunction(name)
    local fn = nil

    if type(getgenv) == "function" then
        pcall(function()
            local env = getgenv()
            if type(env) == "table" then
                fn = env[name]
            end
        end)
    end

    if type(fn) ~= "function" then
        pcall(function()
            fn = _G[name]
        end)
    end

    if type(fn) ~= "function" then
        pcall(function()
            fn = getfenv()[name]
        end)
    end

    return type(fn) == "function" and fn or nil
end

RYU_STATE.readFile = getExecutorFunction("readfile")
RYU_STATE.writeFile = getExecutorFunction("writefile")
RYU_STATE.isFile = getExecutorFunction("isfile")
RYU_STATE.mouseMoveRel = getExecutorFunction("mousemoverel")
RYU_STATE.isRbxActive = getExecutorFunction("isrbxactive")
RYU_STATE.keyPress = getExecutorFunction("keypress")
local keyRelease = getExecutorFunction("keyrelease")
RYU_STATE.keyClick = getExecutorFunction("keyclick")
RYU_STATE.queueOnTeleport = getExecutorFunction("queue_on_teleport")
RYU_STATE.fireSignal = getExecutorFunction("firesignal")
RYU_STATE.getConnections = getExecutorFunction("getconnections")
RYU_STATE.mouseMoveAbs = getExecutorFunction("mousemoveabs")
RYU_STATE.hookMetamethod = getExecutorFunction("hookmetamethod")
RYU_STATE.newCClosure = getExecutorFunction("newcclosure")
RYU_STATE.checkCaller = getExecutorFunction("checkcaller")
RYU_STATE.getNamecallMethod = getExecutorFunction("getnamecallmethod")
local mouse1Click = getExecutorFunction("mouse1click")

local function sendVirtualUserKey(hexKeyCode, holdSeconds)
    local virtualUser = RYU_STATE.VirtualUser
    if not virtualUser then return false end
    pcall(function() virtualUser:CaptureController() end)
    local downOk = pcall(function() virtualUser:SetKeyDown(hexKeyCode) end)
    if not downOk then
        pcall(function() virtualUser:SetKeyUp(hexKeyCode) end)
        return false
    end
    task.wait(math.max(0.035, tonumber(holdSeconds) or 0.06))
    local upOk = pcall(function() virtualUser:SetKeyUp(hexKeyCode) end)
    if not upOk then
        pcall(function() virtualUser:SetKeyUp(hexKeyCode) end)
        return false
    end
    return true
end

RYU_STATE.fireProximityPrompt = getExecutorFunction("fireproximityprompt")
RYU_STATE.fireClickDetector = getExecutorFunction("fireclickdetector")

--// =====================================================================
--// PERSISTENT SETTINGS
--// Stored in Real's executor workspace; survives re-execution/rejoin.
--// =====================================================================

RYU_STATE.SETTINGS_FILE = "RYU_Performance_Hub_Settings.json"
RYU_STATE.SETTINGS_VERSION = 20
RYU_STATE.settingsSaveAvailable = type(RYU_STATE.readFile) == "function"
    and type(RYU_STATE.writeFile) == "function"

local function loadSettings()
    if not RYU_STATE.settingsSaveAvailable then
        warn("[RYU] Real readfile/writefile APIs unavailable; using defaults.")
        return nil
    end

    if type(RYU_STATE.isFile) == "function" then
        local ok, exists = pcall(RYU_STATE.isFile, RYU_STATE.SETTINGS_FILE)
        if not ok or not exists then
            return nil
        end
    end

    local okRead, content = pcall(RYU_STATE.readFile, RYU_STATE.SETTINGS_FILE)
    if not okRead or type(content) ~= "string" or content == "" then
        return nil
    end

    local okDecode, data = pcall(function()
        return RYU_STATE.HttpService:JSONDecode(content)
    end)

    if not okDecode or type(data) ~= "table" then
        warn("[RYU] Settings file is invalid; using defaults.")
        return nil
    end

    -- Version 1 settings remain compatible; the new Chain toggle defaults OFF.
    if type(data.Version) ~= "number" or data.Version < 1 or data.Version > RYU_STATE.SETTINGS_VERSION then
        return nil
    end

    return data
end

RYU_STATE.savedSettings = loadSettings()

if RYU_STATE.savedSettings then
    if type(RYU_STATE.savedSettings.AutoQuest) == "boolean" then
        RYU_STATE.CONFIG.AUTO_QUEST = RYU_STATE.savedSettings.AutoQuest
    end
    if type(RYU_STATE.savedSettings.MainQuestLastClaimedTier) == "number" then
        RYU_STATE.CONFIG.MAIN_QUEST_LAST_CLAIMED_TIER = math.clamp(math.floor(RYU_STATE.savedSettings.MainQuestLastClaimedTier), 0, 30)
    end
    if type(RYU_STATE.savedSettings.AutoClaimQuests) == "boolean" then
        RYU_STATE.CONFIG.AUTO_CLAIM_QUESTS = RYU_STATE.savedSettings.AutoClaimQuests
    end
    if type(RYU_STATE.savedSettings.AutoRespawn) == "boolean" then
        RYU_STATE.CONFIG.AUTO_RESPAWN = RYU_STATE.savedSettings.AutoRespawn
    end
    if type(RYU_STATE.savedSettings.AutoReconnect) == "boolean" then
        RYU_STATE.CONFIG.AUTO_RECONNECT = RYU_STATE.savedSettings.AutoReconnect
    end
    -- Version 19 and older could have Auto Execute enabled by default.
    -- Require a manual opt-in after this update; preserve the user's choice from v20 onward.
    if type(RYU_STATE.savedSettings.AutoExecute) == "boolean"
        and (tonumber(RYU_STATE.savedSettings.Version) or 0) >= 20 then
        RYU_STATE.CONFIG.AUTO_EXECUTE = RYU_STATE.savedSettings.AutoExecute
    else
        RYU_STATE.CONFIG.AUTO_EXECUTE = false
    end
    if type(RYU_STATE.savedSettings.AutoEquip) == "boolean" then
        RYU_STATE.CONFIG.AUTO_EQUIP = RYU_STATE.savedSettings.AutoEquip
    end
    if type(RYU_STATE.savedSettings.AutoEquipChain) == "boolean" then
        RYU_STATE.CONFIG.AUTO_EQUIP_CHAIN = RYU_STATE.savedSettings.AutoEquipChain
    end
    if type(RYU_STATE.savedSettings.SelectedChain) == "number"
        and RYU_STATE.savedSettings.SelectedChain >= 1
        and RYU_STATE.savedSettings.SelectedChain <= 4
        and RYU_STATE.savedSettings.SelectedChain % 1 == 0 then
        RYU_STATE.CONFIG.SELECTED_CHAIN = RYU_STATE.savedSettings.SelectedChain
    end
    if type(RYU_STATE.savedSettings.AutoAreaBT) == "boolean" then
        RYU_STATE.CONFIG.AUTO_AREA_BT = RYU_STATE.savedSettings.AutoAreaBT
    end
    if type(RYU_STATE.savedSettings.AutoAreaPsy) == "boolean" then
        RYU_STATE.CONFIG.AUTO_AREA_PSY = RYU_STATE.savedSettings.AutoAreaPsy
    end
    if type(RYU_STATE.savedSettings.AutoAreaFS) == "boolean" then
        RYU_STATE.CONFIG.AUTO_AREA_FS = RYU_STATE.savedSettings.AutoAreaFS
    end
    if type(RYU_STATE.savedSettings.AutoInvisible) == "boolean" then
        RYU_STATE.CONFIG.AUTO_INVISIBLE = RYU_STATE.savedSettings.AutoInvisible
    end
    if type(RYU_STATE.savedSettings.AntiAfk) == "boolean" then
        RYU_STATE.CONFIG.ANTI_AFK = RYU_STATE.savedSettings.AntiAfk
    end
    if type(RYU_STATE.savedSettings.AntiAfkInterval) == "number" then
        RYU_STATE.CONFIG.ANTI_AFK_INTERVAL = math.clamp(RYU_STATE.savedSettings.AntiAfkInterval, 20, 30)
    end
    -- Debloat e uma escolha apenas da sessao atual; nao restaurar ON de um JSON antigo.
    RYU_STATE.CONFIG.DEBLOAT = false
    if type(RYU_STATE.savedSettings.BlackoutDebloat) == "boolean" then
        RYU_STATE.CONFIG.BLACKOUT_DEBLOAT = RYU_STATE.savedSettings.BlackoutDebloat
    end
    if type(RYU_STATE.savedSettings.DeathGrind) == "boolean" then
        RYU_STATE.CONFIG.DEATH_GRIND = RYU_STATE.savedSettings.DeathGrind
    end
    if type(RYU_STATE.savedSettings.QuestPriority) == "string"
        and (RYU_STATE.savedSettings.QuestPriority == "AUTO" or RYU_STATE.savedSettings.QuestPriority == "BT"
            or RYU_STATE.savedSettings.QuestPriority == "FS" or RYU_STATE.savedSettings.QuestPriority == "PSY"
            or RYU_STATE.savedSettings.QuestPriority == "MS" or RYU_STATE.savedSettings.QuestPriority == "JF") then
        RYU_STATE.CONFIG.QUEST_PRIORITY = RYU_STATE.savedSettings.QuestPriority
    end
    if type(RYU_STATE.savedSettings.QuestCombineBtPsy) == "boolean" then
        RYU_STATE.CONFIG.QUEST_COMBINE_BT_PSY = RYU_STATE.savedSettings.QuestCombineBtPsy
    end
    if type(RYU_STATE.savedSettings.AutoHunt) == "boolean" then
        RYU_STATE.CONFIG.AUTO_HUNT = RYU_STATE.savedSettings.AutoHunt
    end
    if type(RYU_STATE.savedSettings.AutoDumbbell) == "boolean" then
        RYU_STATE.CONFIG.AUTO_DUMBBELL = RYU_STATE.savedSettings.AutoDumbbell
    end
    if type(RYU_STATE.savedSettings.HuntSmartPull) == "boolean" then
        RYU_STATE.CONFIG.HUNT_SMART_PULL = RYU_STATE.savedSettings.HuntSmartPull
    end
    if type(RYU_STATE.savedSettings.HuntDamageTest) == "boolean" then
        RYU_STATE.CONFIG.HUNT_DAMAGE_TEST = RYU_STATE.savedSettings.HuntDamageTest
    end
    if type(RYU_STATE.savedSettings.HuntTier) == "number" then
        local restoredTier = math.clamp(math.floor(RYU_STATE.savedSettings.HuntTier), 4, 10)
        RYU_STATE.CONFIG.HUNT_SELECTED_TIER = restoredTier < 5 and 5 or restoredTier
    end
    local savedDelayMap = {
        RespawnDelay = {"RESPAWN_DELAY", 0.5, 60},
        PositionInterval = {"POSITION_INTERVAL", 0.15, 10},
        AutoInvisibleDelay = {"AUTO_INVISIBLE_DELAY", 0.1, 30},
        QuestScanInterval = {"QUEST_SCAN_INTERVAL", 1, 30},
        QuestActionInterval = {"QUEST_TRAIN_ACTION_INTERVAL", 0.2, 10},
        AreaScanInterval = {"AUTO_AREA_SCAN_INTERVAL", 0.25, 15},
        ClaimScanInterval = {"AUTO_CLAIM_SCAN_INTERVAL", 5, 120},
        HuntScanInterval = {"HUNT_SCAN_INTERVAL", 0.5, 15},
        HuntAttackInterval = {"HUNT_ATTACK_INTERVAL", 0.25, 3},
        DumbbellTrainInterval = {"DUMBBELL_TRAIN_INTERVAL", 1.0, 1.5},
        HuntRespawnWait = {"HUNT_RESPAWN_WAIT", 1, 300},
        DebloatBatchPause = {"DEBLOAT_BATCH_PAUSE", 0.005, 0.5},
        DashboardRefreshInterval = {"DASHBOARD_REFRESH_INTERVAL", 1, 30},
        WeightMenuOpenDelay = {"WEIGHT_MENU_OPEN_DELAY", 0.1, 10},
        WeightMenuTimeout = {"WEIGHT_MENU_TIMEOUT", 0.5, 15},
        WeightActionHold = {"WEIGHT_ACTION_HOLD", 0.05, 2},
        QuestSathCooldown = {"QUEST_SATH_COOLDOWN", 1, 60},
        QuestMenuTransitionDelay = {"QUEST_MENU_TRANSITION_DELAY", 0.1, 5},
        QuestClaimClickDelay = {"QUEST_CLAIM_CLICK_DELAY", 0.1, 5},
        QuestClaimButtonCooldown = {"QUEST_CLAIM_BUTTON_COOLDOWN", 1, 60},
        QuestKeyHoldDelay = {"QUEST_KEY_HOLD_DELAY", 0.02, 0.5},
        QuestDialogStartDelay = {"QUEST_DIALOG_START_DELAY", 0.1, 5},
        QuestDialogStepDelay = {"QUEST_DIALOG_STEP_DELAY", 0.1, 5},
        QuestDialogMoveDelay = {"QUEST_DIALOG_MOVE_DELAY", 0.1, 5},
        QuestJumpInterval = {"QUEST_JUMP_INTERVAL", 0.05, 2},
        ToolEquipSettleDelay = {"TOOL_EQUIP_SETTLE_DELAY", 0.05, 3},
        ToolEquipRetryInterval = {"TOOL_EQUIP_RETRY_INTERVAL", 0.05, 3},
        AutoInvisibleKeyHold = {"AUTO_INVISIBLE_KEY_HOLD", 0.03, 0.5},
        AntiAfkInterval = {"ANTI_AFK_INTERVAL", 20, 30},
        HuntDamageTestFast = {"HUNT_DAMAGE_TEST_FAST", 0.5, 15},
        HuntDamageTestFull = {"HUNT_DAMAGE_TEST_FULL", 1, 30},
        HuntPullInterval = {"HUNT_PULL_INTERVAL", 0.25, 10},
        HuntApproachInterval = {"HUNT_APPROACH_INTERVAL", 0.25, 10},
    }
    for savedKey, mapping in pairs(savedDelayMap) do
        local value = RYU_STATE.savedSettings[savedKey]
        if type(value) == "number" then
            RYU_STATE.CONFIG[mapping[1]] = math.clamp(value, mapping[2], mapping[3])
        end
    end
end

-- Performance floor for older persisted configurations.
RYU_STATE.CONFIG.AUTO_AREA_SCAN_INTERVAL = math.max(2.0, RYU_STATE.CONFIG.AUTO_AREA_SCAN_INTERVAL or 2.0)
RYU_STATE.CONFIG.DEBLOAT_BATCH_SIZE = math.min(64, math.max(32, RYU_STATE.CONFIG.DEBLOAT_BATCH_SIZE or 64))
RYU_STATE.CONFIG.DEBLOAT_BATCH_PAUSE = math.max(0.08, RYU_STATE.CONFIG.DEBLOAT_BATCH_PAUSE or 0.08)

-- Chain selector timings are guarded against stale saved settings.

--// =====================================================================
--// EXECUTION CLEANUP
--// =====================================================================

RYU_STATE.environment = _G
pcall(function()
    if type(getgenv) == "function" then
        local env = getgenv()
        if type(env) == "table" then
            RYU_STATE.environment = env
        end
    end
end)

RYU_STATE.CLEANUP_KEY = "RYU_Performance_Hub_Cleanup"

if type(RYU_STATE.environment[RYU_STATE.CLEANUP_KEY]) == "function" then
    pcall(RYU_STATE.environment[RYU_STATE.CLEANUP_KEY])
end

RYU_STATE.connections = {}
RYU_STATE.characterConnections = {}
RYU_STATE.debloatConnections = {}
RYU_STATE.deathConnection = nil
RYU_STATE.antiAfkConnection = nil
RYU_STATE.cleaned = false
RYU_STATE.gui = nil
RYU_STATE.blackoutGui = nil
RYU_STATE.blackoutFrame = nil
RYU_STATE.blackoutLogo = nil
RYU_STATE.renderDisabledByRyu = false
RYU_STATE.originalVisualProperties = setmetatable({}, {__mode = "k"})
RYU_STATE.QUEST_WEIGHT = {lastName = nil, menuBusy = false, motionKey = nil}

local function keepConnection(connection, list)
    table.insert(list or RYU_STATE.connections, connection)
    return connection
end

RYU_STATE.keyInputSerial = {}
keepConnection(RYU_STATE.UserInputService.InputBegan:Connect(function(input)
    local keyCode = input and input.KeyCode
    if keyCode and keyCode ~= Enum.KeyCode.Unknown then
        RYU_STATE.keyInputSerial[keyCode] = (RYU_STATE.keyInputSerial[keyCode] or 0) + 1
    end
end))

local function disconnectList(list)
    for _, connection in ipairs(list) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(list)
end

local function disconnectCharacterConnections()
    disconnectList(RYU_STATE.characterConnections)

    if RYU_STATE.deathConnection then
        pcall(function()
            RYU_STATE.deathConnection:Disconnect()
        end)
        RYU_STATE.deathConnection = nil
    end
end

local function restoreOriginalVisualProperties()
    local restored = 0

    for instance, properties in pairs(RYU_STATE.originalVisualProperties) do
        if instance then
            for property, originalValue in pairs(properties) do
                pcall(function()
                    instance[property] = originalValue
                end)
            end
        end

        restored += 1
        if restored % 200 == 0 then
            task.wait()
        end
    end

    RYU_STATE.originalVisualProperties = setmetatable({}, {__mode = "k"})
end

local function restore3DRendering()
    if not RYU_STATE.renderDisabledByRyu then
        return
    end

    local ok, err = pcall(function()
        RYU_STATE.RunService:Set3dRenderingEnabled(true)
    end)

    if ok then
        RYU_STATE.renderDisabledByRyu = false
        print("[RYU] 3D rendering restored.")
    else
        warn("[RYU] Could not restore 3D rendering:", err)
    end
end

local function cleanup()
    if RYU_STATE.cleaned then return end
    RYU_STATE.cleaned = true
    if RYU_STATE.antiAfkMetrics then
        RYU_STATE.antiAfkMetrics.watchdogSerial += 1
    end

    if RYU_STATE.bubbleDragRenderConnection then
        pcall(function() RYU_STATE.bubbleDragRenderConnection:Disconnect() end)
        RYU_STATE.bubbleDragRenderConnection = nil
    end

    restore3DRendering()
    restoreOriginalVisualProperties()
    if RYU_STATE.HUNT and RYU_STATE.HUNT.RestoreMouseBehavior then
        pcall(RYU_STATE.HUNT.RestoreMouseBehavior)
    end

    if RYU_STATE.QUEST_WEIGHT.releaseMotion then
        pcall(RYU_STATE.QUEST_WEIGHT.releaseMotion)
    end

    disconnectCharacterConnections()
    disconnectList(RYU_STATE.debloatConnections)
    table.clear(RYU_STATE.debloatQueue)
    RYU_STATE.debloatQueueHead = 1
    RYU_STATE.debloatQueueTail = 0
    RYU_STATE.debloatQueued = setmetatable({}, {__mode = "k"})
    disconnectList(RYU_STATE.connections)

    if RYU_STATE.antiAfkConnection then
        pcall(function()
            RYU_STATE.antiAfkConnection:Disconnect()
        end)
        RYU_STATE.antiAfkConnection = nil
    end

    if RYU_STATE.blackoutGui and RYU_STATE.blackoutGui.Parent then
        RYU_STATE.blackoutGui:Destroy()
    end

    if RYU_STATE.gui and RYU_STATE.gui.Parent then
        RYU_STATE.gui:Destroy()
    end

    if RYU_STATE.environment[RYU_STATE.CLEANUP_KEY] then
        RYU_STATE.environment[RYU_STATE.CLEANUP_KEY] = nil
    end
end

RYU_STATE.environment[RYU_STATE.CLEANUP_KEY] = cleanup

--// =====================================================================
--// STATE
--// =====================================================================

RYU_STATE.enabled = RYU_STATE.CONFIG.AUTO_RESPAWN
RYU_STATE.autoEquipEnabled = RYU_STATE.CONFIG.AUTO_EQUIP
RYU_STATE.autoEquipChainEnabled = RYU_STATE.CONFIG.AUTO_EQUIP_CHAIN
RYU_STATE.selectedChainLevel = RYU_STATE.CONFIG.SELECTED_CHAIN
RYU_STATE.autoAreaBTEnabled = RYU_STATE.CONFIG.AUTO_AREA_BT
RYU_STATE.autoAreaFSEnabled = RYU_STATE.CONFIG.AUTO_AREA_FS
RYU_STATE.autoAreaPsyEnabled = RYU_STATE.CONFIG.AUTO_AREA_PSY
RYU_STATE.autoAreaPsyOwnsRespawn = false
RYU_STATE.autoQuestEnabled = RYU_STATE.CONFIG.AUTO_QUEST
RYU_STATE.autoClaimQuestsEnabled = RYU_STATE.CONFIG.AUTO_CLAIM_QUESTS
RYU_STATE.autoHuntEnabled = RYU_STATE.CONFIG.AUTO_HUNT
RYU_STATE.autoDumbbellEnabled = RYU_STATE.CONFIG.AUTO_DUMBBELL
RYU_STATE.huntSmartPullEnabled = RYU_STATE.CONFIG.HUNT_SMART_PULL
RYU_STATE.huntDamageTestEnabled = RYU_STATE.CONFIG.HUNT_DAMAGE_TEST
-- Auto Area BT is the only public switch for BT navigation and automatic Chain selection.
local function setAutoAreaBTEnabled(enabled)
    local active = enabled == true
    RYU_STATE.autoAreaBTEnabled = active
    RYU_STATE.autoEquipChainEnabled = active
    RYU_STATE.autoAreaBTStatusStage = nil
    RYU_STATE.CONFIG.AUTO_AREA_BT = active
    RYU_STATE.CONFIG.AUTO_EQUIP_CHAIN = active
end

-- Only one destination can be active at a time; the character cannot train in two areas simultaneously.
-- Legacy AutoEquipChain values are ignored: the current AutoAreaBT value owns both systems.
if RYU_STATE.autoAreaFSEnabled then
    setAutoAreaBTEnabled(false)
    RYU_STATE.autoAreaPsyEnabled = false
elseif RYU_STATE.autoAreaBTEnabled then
    setAutoAreaBTEnabled(true)
    RYU_STATE.autoAreaPsyEnabled = false
else
    setAutoAreaBTEnabled(false)
end
if RYU_STATE.autoAreaBTEnabled then
    RYU_STATE.autoAreaFSEnabled = false
    RYU_STATE.autoAreaPsyEnabled = false
    RYU_STATE.enabled = false
    RYU_STATE.CONFIG.AUTO_RESPAWN = false
elseif RYU_STATE.autoAreaPsyEnabled then
    RYU_STATE.autoAreaFSEnabled = false
    RYU_STATE.autoAreaPsyOwnsRespawn = true
    RYU_STATE.enabled = false
    RYU_STATE.CONFIG.AUTO_RESPAWN = false
end
RYU_STATE.autoInvisibleEnabled = RYU_STATE.CONFIG.AUTO_INVISIBLE
RYU_STATE.antiAfkEnabled = RYU_STATE.CONFIG.ANTI_AFK
RYU_STATE.debloatEnabled = RYU_STATE.CONFIG.DEBLOAT
RYU_STATE.blackoutDebloatEnabled = RYU_STATE.CONFIG.BLACKOUT_DEBLOAT
RYU_STATE.autoReconnectEnabled = RYU_STATE.CONFIG.AUTO_RECONNECT
RYU_STATE.autoExecuteEnabled = RYU_STATE.CONFIG.AUTO_EXECUTE
RYU_STATE.SMART_TRAINING = {
    DeathGrindEnabled = RYU_STATE.CONFIG.DEATH_GRIND,
    QuestPriorityMode = RYU_STATE.CONFIG.QUEST_PRIORITY,
    QuestCombineBtPsyEnabled = RYU_STATE.CONFIG.QUEST_COMBINE_BT_PSY,
}

RYU_STATE.AUTOMATION_MANAGER = {
    AreaTeleportBusy = false,
    LastBTAreaMode = nil,
    QuestActionAllowsArea = false,
    HuntBusy = false,
    HuntWaiting = false,
}

RYU_STATE.lastAliveCFrame = nil
RYU_STATE.lastEquippedToolName = nil
RYU_STATE.pendingReturn = nil
RYU_STATE.invisibleCharacterDone = nil
RYU_STATE.invisibleScheduleSerial = 0
RYU_STATE.antiAfkBusy = false
RYU_STATE.chainRunBusy = false
RYU_STATE.BODY_TOOL_SWITCH = {LastFamily = nil, LastAt = 0, Delay = 0.8, MenuBusy = nil}
RYU_STATE.forceDumbbellReselect = false
RYU_STATE.autoChainReadyCharacter = nil
RYU_STATE.autoChainReadyLevel = nil
RYU_STATE.chainSelectionReady = true -- Until the selected Chain is unlocked, use normal BT areas.
RYU_STATE.lastNavigatedBTIndex = 0
RYU_STATE.lastNavigatedFSIndex = 0
RYU_STATE.lastNavigatedPsyIndex = 0
RYU_STATE.areaAnchorRetryAt = {}
RYU_STATE.areaAnchorCache = {}
RYU_STATE.lastFSPositionCorrectionAt = 0
RYU_STATE.lastBTPositionCorrectionAt = 0
RYU_STATE.lastPsyPositionCorrectionAt = 0
RYU_STATE.lastAreaDiagnosticAt = {}
RYU_STATE.questActionBusy = false
RYU_STATE.questInteractionBusy = false
RYU_STATE.autoClaimBusy = false
RYU_STATE.lastQuestActionAt = 0
RYU_STATE.lastSathInteractionAt = 0
RYU_STATE.lastQuestMenuOpenAt = 0
RYU_STATE.lastQuestDiagnosticAt = 0
RYU_STATE.lastSathObjectiveSignature = nil
RYU_STATE.cachedSathModel = nil
RYU_STATE.questTrainingAnchorName = nil
RYU_STATE.lastQuestAnchorCorrectionAt = 0
RYU_STATE.questDialogAdvanceSerial = 0
RYU_STATE.claimedButtonTimes = setmetatable({}, {__mode = "k"})
RYU_STATE.questSavedAreaBT = RYU_STATE.autoAreaBTEnabled
RYU_STATE.questSavedAreaFS = RYU_STATE.autoAreaFSEnabled
RYU_STATE.questSavedAreaPsy = RYU_STATE.autoAreaPsyEnabled
RYU_STATE.questSavedAreaPsyOwnsRespawn = RYU_STATE.autoAreaPsyOwnsRespawn
RYU_STATE.MAIN_QUEST = {
    LastClaimedTier = math.clamp(math.floor(RYU_STATE.CONFIG.MAIN_QUEST_LAST_CLAIMED_TIER or 0), 0, 30),
    ActiveTier = nil,
    TierHint = nil,
    LastTierInferenceAt = 0,
}
RYU_STATE.HUNT_TIER_OPTIONS = {
    [4] = {Name = "SCARFACE", Area = "Storm Island", InternalIndex = 4, AreaKey = "stormisland"},
    [5] = {Name = "THE BOLT", Area = "Old Runic", InternalIndex = 5, AreaKey = "oldrunic", FixedRAutoFire = true},
    [6] = {Name = "PRIMAL", Area = "Sky Hideout", InternalIndex = 6, AreaKey = "skyhideout", FixedRAutoFire = true},
    [7] = {Name = "ROGUE", Area = "Fire and Ice", InternalIndex = 7, AreaKey = "fireandice", FixedRAutoFire = true},
    [8] = {Name = "SLAYER + ROGUE", Area = "Fire and Ice", InternalIndex = 9, AreaKey = "fireandice", FixedRAutoFire = true},
    [9] = {Name = "CHAMPION", Area = "Volcano", InternalIndex = 10, AreaKey = "volcano"},
    [10] = {Name = "OVERLORD", Area = "Volcano", InternalIndex = 11, AreaKey = "volcano"},
}

RYU_STATE.huntDamageTestEnabled = false
RYU_STATE.huntSmartPullEnabled = false
RYU_STATE.HUNT = {
    Enabled = RYU_STATE.autoHuntEnabled,
    SmartPull = false,
    DamageTest = false,
    Cache = {},
    CacheSet = setmetatable({}, {__mode = "k"}),
    CacheBuilt = false,
    CacheBuilding = false,
    TooTough = {},
    Target = nil,
    Tier = nil,
    Test = nil,
    NextScanAt = 0,
    NextAttackAt = 0,
    NextFSAttackAt = 0,
    NextPullAt = 0,
    NextMoveAt = 0,
    NextFaceAt = 0,
    SafeDistance = RYU_STATE.CONFIG.HUNT_APPROACH_DISTANCE,
    LastPlayerHealth = nil,
    OriginalMouseBehavior = nil,
    MouseLockApplied = false,
    WindowActive = true,
    SilentAimEnabled = true,
    SilentAimHookReady = false,
    SilentAimIndexHookReady = false,
    SilentAimNamecallHookReady = false,
    SilentAimHookMode = "UNAVAILABLE",
    SilentAimTarget = nil,
    SilentAimInputWindowUntil = 0,
    MouseObject = nil,
    SelectedTier = math.clamp(math.floor(tonumber(RYU_STATE.CONFIG.HUNT_SELECTED_TIER) or 5), 4, 10),
    NextRPressAt = 0,
    RStationaryTier5 = false,
    BringNpcEnabled = RYU_STATE.savedSettings and RYU_STATE.savedSettings.HuntBring == true or false,
    BringOnlySelected = RYU_STATE.savedSettings and RYU_STATE.savedSettings.HuntBringOnlySelected == true or false,
    NextBringAt = 0,
    LastBringCount = 0,
    RFixedPosition = nil,
    RFixedInitialized = false,
    AutoAnchorCFrame = CFrame.new(-2386.635, 244.000, 1469.835)
        * CFrame.Angles(0, math.rad(-92.127), 0),
    AnchorCameraDistance = nil,
    AnchorCameraHeight = nil,
    OriginalAutoRotate = nil,
    StationaryLastAimAt = 0,
    StationaryLastCountAt = 0,
    NextAreaTeleportAt = 0,
    NextCacheRescanAt = 0,
    CacheRescanBusy = false,
    TierAreaAnchors = {},
    TierAreaAnchorCheckedAt = {},
    MaxTestTier = 4, -- Legacy Auto Quest combat fallback; Auto Hunt uses SelectedTier.
    TargetValidated = false,
    WaitUntil = 0,
    FallbackTier = nil,
    RechallengeTier = nil,
    RechallengeFS = nil,
    RechallengePP = nil,
    Status = "IDLE",
    QuestOwned = false,
    QuestTier = nil,
    DeathRecorded = false,
    DiagnosticAt = 0,
    CurrentTargetLabel = "Nenhum",
    Remote = nil,
}

-- Fixed R anchors: Tier 5 legacy, Tier 6 Primal and Tier 7 Rogue.
RYU_STATE.HUNT.TierAutoAnchors = {
    [5] = RYU_STATE.HUNT.AutoAnchorCFrame,
    [6] = CFrame.new(740.613, 2677.087, -2845.988)
        * CFrame.Angles(0, math.rad(-37.569), 0), -- LOOK: 0.610, 0.000, -0.793
    [7] = CFrame.new(1127.191, 246.615, -2264.187)
        * CFrame.Angles(0, math.rad(72.906), 0), -- YAW: 72.906 | LOOK: -0.956, 0.000, -0.294
    [8] = CFrame.new(979.945, 247.553, -2296.693)
        * CFrame.Angles(0, math.rad(33.278), 0), -- YAW: 33.278 | LOOK: -0.549, 0.000, -0.836
}

RYU_STATE.disabledEffects = 0
RYU_STATE.disabledShadows = 0
RYU_STATE.debloatQueue = {}
RYU_STATE.debloatQueueHead = 1
RYU_STATE.debloatQueueTail = 0
RYU_STATE.debloatQueued = setmetatable({}, {__mode = "k"})
RYU_STATE.debloatQueueRunning = false
RYU_STATE.debloatScanRunning = false
RYU_STATE.debloatRescanRequested = false
RYU_STATE.persistenceStatus = RYU_STATE.settingsSaveAvailable and (RYU_STATE.savedSettings and "RESTORED" or "READY") or "UNAVAILABLE"

--// CENTRAL AUTOMATION MANAGER
--// Respawn/Chain/Sath/Quest Claim operations take precedence over area navigation.
RYU_STATE.AUTOMATION_MANAGER.IsBlocked = function(operation)
    if RYU_STATE.cleaned then return true end

    if operation == "AREA" then
        return RYU_STATE.pendingReturn ~= nil
            or RYU_STATE.chainRunBusy
            or RYU_STATE.questInteractionBusy
            or RYU_STATE.autoClaimBusy
            or RYU_STATE.AUTOMATION_MANAGER.AreaTeleportBusy
            or (RYU_STATE.AUTOMATION_MANAGER.HuntBusy and not RYU_STATE.AUTOMATION_MANAGER.HuntWaiting)
            or (RYU_STATE.questActionBusy and not RYU_STATE.AUTOMATION_MANAGER.QuestActionAllowsArea)
    elseif operation == "QUEST" then
        return RYU_STATE.pendingReturn ~= nil
            or RYU_STATE.chainRunBusy
            or RYU_STATE.questInteractionBusy
            or RYU_STATE.autoClaimBusy
            or RYU_STATE.AUTOMATION_MANAGER.AreaTeleportBusy
            or (RYU_STATE.AUTOMATION_MANAGER.HuntBusy and not RYU_STATE.HUNT.QuestOwned)
    elseif operation == "CLAIM" then
        return RYU_STATE.pendingReturn ~= nil
            or RYU_STATE.chainRunBusy
            or RYU_STATE.questActionBusy
            or RYU_STATE.questInteractionBusy
            or RYU_STATE.AUTOMATION_MANAGER.AreaTeleportBusy
            or RYU_STATE.AUTOMATION_MANAGER.HuntBusy
    elseif operation == "SATH" then
        return RYU_STATE.pendingReturn ~= nil
            or RYU_STATE.chainRunBusy
            or RYU_STATE.questActionBusy
            or RYU_STATE.autoClaimBusy
            or RYU_STATE.AUTOMATION_MANAGER.AreaTeleportBusy
            or RYU_STATE.AUTOMATION_MANAGER.HuntBusy
    elseif operation == "HUNT" then
        return RYU_STATE.pendingReturn ~= nil
            or RYU_STATE.chainRunBusy
            or RYU_STATE.questInteractionBusy
            or RYU_STATE.autoClaimBusy
            or RYU_STATE.AUTOMATION_MANAGER.AreaTeleportBusy
            or (RYU_STATE.questActionBusy and not RYU_STATE.HUNT.QuestOwned)
    end

    return false
end

RYU_STATE.AUTOMATION_MANAGER.GetOwner = function()
    if RYU_STATE.pendingReturn then return "RESPAWN" end
    if RYU_STATE.chainRunBusy then return "CHAIN" end
    if RYU_STATE.questInteractionBusy then return "SATH" end
    if RYU_STATE.questActionBusy then return "QUEST" end
    if RYU_STATE.autoClaimBusy then return "CLAIM" end
    if RYU_STATE.AUTOMATION_MANAGER.HuntBusy then return "HUNT" end
    if RYU_STATE.AUTOMATION_MANAGER.AreaTeleportBusy then return "AREA" end
    if RYU_STATE.autoQuestEnabled or RYU_STATE.autoAreaBTEnabled or RYU_STATE.autoAreaFSEnabled or RYU_STATE.autoAreaPsyEnabled or RYU_STATE.autoClaimQuestsEnabled then
        return "MONITORANDO"
    end
    return "IDLE"
end
--// =====================================================================
--// SAVE SETTINGS
--// =====================================================================

local function saveSettings()
    if not RYU_STATE.settingsSaveAvailable then
        RYU_STATE.persistenceStatus = "UNAVAILABLE"
        return false
    end

    local data = {
        Version = RYU_STATE.SETTINGS_VERSION,
        AutoQuest = RYU_STATE.autoQuestEnabled,
        AutoClaimQuests = RYU_STATE.autoClaimQuestsEnabled,
        AutoRespawn = RYU_STATE.enabled,
        AutoEquip = RYU_STATE.autoEquipEnabled,
        AutoAreaBT = RYU_STATE.autoAreaBTEnabled,
        AutoAreaFS = RYU_STATE.autoAreaFSEnabled,
        AutoAreaPsy = RYU_STATE.autoAreaPsyEnabled,
        MainQuestLastClaimedTier = RYU_STATE.MAIN_QUEST and RYU_STATE.MAIN_QUEST.LastClaimedTier or 0,
        AutoInvisible = RYU_STATE.autoInvisibleEnabled,
        AntiAfk = RYU_STATE.antiAfkEnabled,
        AntiAfkInterval = RYU_STATE.CONFIG.ANTI_AFK_INTERVAL,
        Debloat = RYU_STATE.debloatEnabled,
        BlackoutDebloat = RYU_STATE.blackoutDebloatEnabled,
        DeathGrind = RYU_STATE.SMART_TRAINING.DeathGrindEnabled,
        QuestPriority = RYU_STATE.SMART_TRAINING.QuestPriorityMode,
        QuestCombineBtPsy = RYU_STATE.SMART_TRAINING.QuestCombineBtPsyEnabled,
        AutoHunt = RYU_STATE.autoHuntEnabled,
        AutoDumbbell = RYU_STATE.autoDumbbellEnabled,
        AutoReconnect = RYU_STATE.autoReconnectEnabled,
        AutoExecute = RYU_STATE.autoExecuteEnabled,
        HuntSmartPull = RYU_STATE.huntSmartPullEnabled,
        HuntDamageTest = false,
        HuntTier = RYU_STATE.HUNT and RYU_STATE.HUNT.SelectedTier or 5,
        HuntBring = RYU_STATE.HUNT and RYU_STATE.HUNT.BringNpcEnabled == true or false,
        HuntBringOnlySelected = RYU_STATE.HUNT and RYU_STATE.HUNT.BringOnlySelected == true or false,
        RespawnDelay = RYU_STATE.CONFIG.RESPAWN_DELAY,
        PositionInterval = RYU_STATE.CONFIG.POSITION_INTERVAL,
        AutoInvisibleDelay = RYU_STATE.CONFIG.AUTO_INVISIBLE_DELAY,
        QuestScanInterval = RYU_STATE.CONFIG.QUEST_SCAN_INTERVAL,
        QuestActionInterval = RYU_STATE.CONFIG.QUEST_TRAIN_ACTION_INTERVAL,
        AreaScanInterval = RYU_STATE.CONFIG.AUTO_AREA_SCAN_INTERVAL,
        ClaimScanInterval = RYU_STATE.CONFIG.AUTO_CLAIM_SCAN_INTERVAL,
        HuntScanInterval = RYU_STATE.CONFIG.HUNT_SCAN_INTERVAL,
        HuntAttackInterval = RYU_STATE.CONFIG.HUNT_ATTACK_INTERVAL,
        DumbbellTrainInterval = RYU_STATE.CONFIG.DUMBBELL_TRAIN_INTERVAL,
        HuntRespawnWait = RYU_STATE.CONFIG.HUNT_RESPAWN_WAIT,
        DebloatBatchPause = RYU_STATE.CONFIG.DEBLOAT_BATCH_PAUSE,
        DashboardRefreshInterval = RYU_STATE.CONFIG.DASHBOARD_REFRESH_INTERVAL,
        WeightMenuOpenDelay = RYU_STATE.CONFIG.WEIGHT_MENU_OPEN_DELAY,
        WeightMenuTimeout = RYU_STATE.CONFIG.WEIGHT_MENU_TIMEOUT,
        WeightActionHold = RYU_STATE.CONFIG.WEIGHT_ACTION_HOLD,
        QuestSathCooldown = RYU_STATE.CONFIG.QUEST_SATH_COOLDOWN,
        QuestMenuTransitionDelay = RYU_STATE.CONFIG.QUEST_MENU_TRANSITION_DELAY,
        QuestClaimClickDelay = RYU_STATE.CONFIG.QUEST_CLAIM_CLICK_DELAY,
        QuestClaimButtonCooldown = RYU_STATE.CONFIG.QUEST_CLAIM_BUTTON_COOLDOWN,
        QuestKeyHoldDelay = RYU_STATE.CONFIG.QUEST_KEY_HOLD_DELAY,
        QuestDialogStartDelay = RYU_STATE.CONFIG.QUEST_DIALOG_START_DELAY,
        QuestDialogStepDelay = RYU_STATE.CONFIG.QUEST_DIALOG_STEP_DELAY,
        QuestDialogMoveDelay = RYU_STATE.CONFIG.QUEST_DIALOG_MOVE_DELAY,
        QuestJumpInterval = RYU_STATE.CONFIG.QUEST_JUMP_INTERVAL,
        ToolEquipSettleDelay = RYU_STATE.CONFIG.TOOL_EQUIP_SETTLE_DELAY,
        ToolEquipRetryInterval = RYU_STATE.CONFIG.TOOL_EQUIP_RETRY_INTERVAL,
        AutoInvisibleKeyHold = RYU_STATE.CONFIG.AUTO_INVISIBLE_KEY_HOLD,
        HuntDamageTestFast = RYU_STATE.CONFIG.HUNT_DAMAGE_TEST_FAST,
        HuntDamageTestFull = RYU_STATE.CONFIG.HUNT_DAMAGE_TEST_FULL,
        HuntPullInterval = RYU_STATE.CONFIG.HUNT_PULL_INTERVAL,
        HuntApproachInterval = RYU_STATE.CONFIG.HUNT_APPROACH_INTERVAL,
    }

    local okEncode, encoded = pcall(function()
        return RYU_STATE.HttpService:JSONEncode(data)
    end)

    if not okEncode then
        RYU_STATE.persistenceStatus = "SAVE ERROR"
        warn("[RYU] Could not encode settings:", encoded)
        return false
    end

    local okWrite, err = pcall(RYU_STATE.writeFile, RYU_STATE.SETTINGS_FILE, encoded)

    if not okWrite then
        RYU_STATE.persistenceStatus = "SAVE ERROR"
        warn("[RYU] Could not write settings:", err)
        return false
    end

    RYU_STATE.persistenceStatus = "SAVED"
    print("[RYU] Settings saved to", RYU_STATE.SETTINGS_FILE)
    return true
end

--// =====================================================================
--// AUTO EXECUTE • REAL TELEPORT QUEUE
--// A fila valida o estado salvo antes de recarregar o arquivo permanente.
--// =====================================================================

local autoExecuteUniverseId = tonumber(game.GameId) or 0
RYU_STATE.AUTO_EXECUTE_SOURCE = ([=[
local expectedUniverseId = __RYU_UNIVERSE_ID__
if expectedUniverseId <= 0 or tonumber(game.GameId) ~= expectedUniverseId then
    return
end

local enabled = false
pcall(function()
    if type(readfile) ~= "function" then return end
    local raw = readfile("RYU_Performance_Hub_Settings.json")
    local saved = game:GetService("HttpService"):JSONDecode(raw)
    enabled = type(saved) == "table" and saved.AutoExecute == true
end)
if not enabled then return end

local url = "https://raw.githubusercontent.com/godenvyus/spts-/main/RYU_Performance_Hub.lua"
local ok, err = pcall(function()
    local source = game:HttpGet(url)
    local execute = loadstring(source)
    if type(execute) ~= "function" then
        error("loadstring nao retornou uma funcao")
    end
    execute()
end)
if not ok then
    warn("[RYU AUTO EXECUTE] Falha ao recarregar o Hub:", err)
end
]=]):gsub("__RYU_UNIVERSE_ID__", tostring(autoExecuteUniverseId), 1)

local function armAutoExecuteQueue()
    if not RYU_STATE.autoExecuteEnabled then return false end
    if not RYU_STATE.settingsSaveAvailable then
        warn("[RYU AUTO EXECUTE] readfile/writefile indisponiveis.")
        return false
    end
    local okRead, rawSettings = pcall(RYU_STATE.readFile, RYU_STATE.SETTINGS_FILE)
    if not okRead or type(rawSettings) ~= "string" then
        warn("[RYU AUTO EXECUTE] Nao foi possivel validar as configuracoes salvas.")
        return false
    end
    local okDecode, saved = pcall(function()
        return RYU_STATE.HttpService:JSONDecode(rawSettings)
    end)
    if not okDecode or type(saved) ~= "table" or saved.AutoExecute ~= true then
        warn("[RYU AUTO EXECUTE] A opcao nao esta confirmada como ON no JSON do Real.")
        return false
    end
    if type(RYU_STATE.queueOnTeleport) ~= "function" then
        warn("[RYU AUTO EXECUTE] queue_on_teleport indisponivel neste executor.")
        return false
    end

    local ok, err = pcall(RYU_STATE.queueOnTeleport, RYU_STATE.AUTO_EXECUTE_SOURCE)
    if not ok then
        warn("[RYU AUTO EXECUTE] Nao foi possivel armar a fila:", err)
        return false
    end
    print("[RYU AUTO EXECUTE] Fila armada para o proximo teleporte.")
    return true
end

-- Atualiza o JSON antes de a fila consultar AutoExecute apos o teleporte.
saveSettings()
if RYU_STATE.autoExecuteEnabled then
    task.defer(armAutoExecuteQueue)
end

--// =====================================================================
--// RYU v18 ASH DASHBOARD
--// Visual direction based on the public WORST loader: monochrome ash stroke,
--// rising ash, bottom glow, ghost drag, compact dark cards and pop transitions.
--// All RYU automation references are preserved; only the presentation is rebuilt.
--// =====================================================================

RYU_STATE.CHAIN_ROMANS = RYU_STATE.CHAIN_ROMANS or {"I", "II", "III", "IV"}

RYU_STATE.COLORS = {
    Background = Color3.fromRGB(8, 8, 8),
    Header = Color3.fromRGB(15, 15, 15),
    Card = Color3.fromRGB(25, 25, 25),
    Field = Color3.fromRGB(30, 30, 30),
    Accent = Color3.fromRGB(145, 145, 145),
    Text = Color3.fromRGB(242, 242, 242),
    Sub = Color3.fromRGB(190, 190, 190),
    Green = Color3.fromRGB(82, 132, 98),
    Gray = Color3.fromRGB(42, 42, 42),
    Amber = Color3.fromRGB(174, 139, 82),
    Stroke = Color3.fromRGB(75, 75, 75),
}

RYU_STATE.UI_FONT_SCALE = 1.20
RYU_STATE.uiCreate = function(class, properties, parent)
    local object = Instance.new(class)
    for property, value in pairs(properties) do
        if property == "TextSize"
            and (class == "TextLabel" or class == "TextButton" or class == "TextBox")
            and type(value) == "number" then
            value = math.floor(value * RYU_STATE.UI_FONT_SCALE + 0.5)
        end
        object[property] = value
    end
    object.Parent = parent
    return object
end

RYU_STATE.uiRound = function(instance, radius)
    return RYU_STATE.uiCreate("UICorner", {
        CornerRadius = UDim.new(0, radius or 12),
    }, instance)
end

RYU_STATE.uiStroke = function(instance, color, thickness, transparency)
    return RYU_STATE.uiCreate("UIStroke", {
        Color = color or RYU_STATE.COLORS.Stroke,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, instance)
end

RYU_STATE.uiTween = function(instance, properties, duration, style, direction)
    local tween = RYU_STATE.TweenService:Create(
        instance,
        TweenInfo.new(
            duration or 0.2,
            style or Enum.EasingStyle.Quad,
            direction or Enum.EasingDirection.Out
        ),
        properties
    )
    tween:Play()
    return tween
end

RYU_STATE.uiLabel = function(parent, text, position, size, textSize, color, font, alignment)
    return RYU_STATE.uiCreate("TextLabel", {
        Position = position,
        Size = size,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or RYU_STATE.COLORS.Text,
        TextSize = textSize or 12,
        Font = font or Enum.Font.GothamMedium,
        TextXAlignment = alignment or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = false,
        RichText = true,
    }, parent)
end

RYU_STATE.uiSpinEntries = {}
RYU_STATE.uiAshParticles = {}
RYU_STATE.applyAshStroke = function(stroke, speed)
    stroke.Color = Color3.new(1, 1, 1)
    local gradient = RYU_STATE.uiCreate("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(35, 35, 35)),
            ColorSequenceKeypoint.new(0.30, Color3.fromRGB(48, 48, 48)),
            ColorSequenceKeypoint.new(0.46, Color3.fromRGB(125, 125, 125)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(238, 238, 238)),
            ColorSequenceKeypoint.new(0.54, Color3.fromRGB(125, 125, 125)),
            ColorSequenceKeypoint.new(0.70, Color3.fromRGB(48, 48, 48)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(35, 35, 35)),
        }),
    }, stroke)
    table.insert(RYU_STATE.uiSpinEntries, {
        Gradient = gradient,
        Rotation = math.random() * 360,
        Speed = speed or 65,
    })
    return stroke
end

RYU_STATE.uiButtonFX = function(button)
    local scale = RYU_STATE.uiCreate("UIScale", {Scale = 1}, button)
    local hoverBaseColor = button.BackgroundColor3
    keepConnection(button.MouseEnter:Connect(function()
        hoverBaseColor = button.BackgroundColor3
        RYU_STATE.uiTween(button, {BackgroundColor3 = hoverBaseColor:Lerp(Color3.new(1, 1, 1), 0.075)}, 0.12)
    end))
    keepConnection(button.MouseLeave:Connect(function()
        RYU_STATE.uiTween(button, {BackgroundColor3 = hoverBaseColor}, 0.16)
        RYU_STATE.uiTween(scale, {Scale = 1}, 0.18, Enum.EasingStyle.Back)
    end))
    keepConnection(button.MouseButton1Down:Connect(function()
        RYU_STATE.uiTween(scale, {Scale = 0.975}, 0.07)
    end))
    keepConnection(button.MouseButton1Up:Connect(function()
        RYU_STATE.uiTween(scale, {Scale = 1}, 0.2, Enum.EasingStyle.Back)
    end))
    return scale
end

RYU_STATE.guiParent = RYU_STATE.player:WaitForChild("PlayerGui")
RYU_STATE.previousGui = RYU_STATE.guiParent:FindFirstChild("RYU_AutoRespawn")
if RYU_STATE.previousGui then
    RYU_STATE.previousGui:Destroy()
end

RYU_STATE.gui = RYU_STATE.uiCreate("ScreenGui", {
    Name = "RYU_AutoRespawn",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 100001,
}, RYU_STATE.guiParent)

-- Blackout layer sits below the RYU panel so the controls remain accessible.
RYU_STATE.blackoutGui = RYU_STATE.uiCreate("ScreenGui", {
    Name = "RYU_BlackoutOverlay",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100000,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, RYU_STATE.guiParent)

RYU_STATE.blackoutFrame = RYU_STATE.uiCreate("Frame", {
    Name = "BlackScreen",
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(0, 0),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Active = false,
    Selectable = false,
    Visible = false,
    ZIndex = 1,
}, RYU_STATE.blackoutGui)

RYU_STATE.blackoutLogo = RYU_STATE.uiCreate("TextLabel", {
    Name = "RYULogo",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(280, 76),
    BackgroundTransparency = 1,
    Text = "RYU",
    TextColor3 = Color3.fromRGB(32, 32, 32),
    TextTransparency = 0.08,
    TextSize = 46,
    Font = Enum.Font.GothamBlack,
    ZIndex = 2,
}, RYU_STATE.blackoutFrame)

RYU_STATE.blackoutModeLabel = RYU_STATE.uiCreate("TextLabel", {
    Name = "ModeLabel",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.56),
    Size = UDim2.fromOffset(280, 20),
    BackgroundTransparency = 1,
    Text = "PERFORMANCE MODE",
    TextColor3 = Color3.fromRGB(24, 24, 24),
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    ZIndex = 2,
}, RYU_STATE.blackoutFrame)

-- Main window: responsive scale, centered, rounded, ash outline.
RYU_STATE.window = RYU_STATE.uiCreate("Frame", {
    Name = "Window",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(RYU_STATE.CONFIG.WINDOW_WIDTH, RYU_STATE.CONFIG.WINDOW_HEIGHT),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = RYU_STATE.COLORS.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Active = true,
}, RYU_STATE.gui)
RYU_STATE.uiRound(RYU_STATE.window, 24)
RYU_STATE.windowStroke = RYU_STATE.uiStroke(RYU_STATE.window, Color3.new(1, 1, 1), 2.5, 0.02)
RYU_STATE.applyAshStroke(RYU_STATE.windowStroke, 65)

RYU_STATE.windowScale = RYU_STATE.uiCreate("UIScale", {Scale = 0.94}, RYU_STATE.window)
RYU_STATE.windowShade = RYU_STATE.uiCreate("Frame", {
    Name = "WindowShade",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 45,
}, RYU_STATE.window)
RYU_STATE.uiRound(RYU_STATE.windowShade, 24)

RYU_STATE.bottomGlow = RYU_STATE.uiCreate("Frame", {
    Name = "BottomGlow",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.fromScale(0.5, 1),
    Size = UDim2.new(1, 0, 0, 150),
    BackgroundColor3 = Color3.fromRGB(230, 230, 230),
    BackgroundTransparency = 0.92,
    BorderSizePixel = 0,
    ZIndex = 1,
}, RYU_STATE.window)
RYU_STATE.uiCreate("UIGradient", {
    Rotation = 90,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.58, 0.92),
        NumberSequenceKeypoint.new(1, 0.25),
    }),
}, RYU_STATE.bottomGlow)

-- A small, bounded ash field. It sleeps while the window is minimized.
for index = 1, 5 do
    RYU_STATE.uiAshParticles[index] = {
        Frame = RYU_STATE.uiCreate("Frame", {
            Name = "Ash" .. index,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(index % 3 == 0 and 4 or 3, index % 3 == 0 and 4 or 3),
            BackgroundColor3 = Color3.fromRGB(205 + (index % 4) * 10, 205 + (index % 4) * 10, 205 + (index % 4) * 10),
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            ZIndex = 2,
        }, RYU_STATE.window),
        Time = math.random() * 8,
        Life = 6 + math.random() * 4,
        X = math.random(),
        Sway = math.random() * 12,
    }
    RYU_STATE.uiRound(RYU_STATE.uiAshParticles[index].Frame, 99)
end

-- Header
RYU_STATE.header = RYU_STATE.uiCreate("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 50),
    BackgroundColor3 = RYU_STATE.COLORS.Header,
    BorderSizePixel = 0,
    Active = true,
    ZIndex = 10,
}, RYU_STATE.window)
RYU_STATE.uiRound(RYU_STATE.header, 22)

RYU_STATE.logoLetter = RYU_STATE.uiCreate("TextLabel", {
    Position = UDim2.fromOffset(16, 5),
    Size = UDim2.fromOffset(38, 40),
    BackgroundTransparency = 1,
    Text = "R",
    TextColor3 = RYU_STATE.COLORS.Text,
    TextSize = 34,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Center,
    ZIndex = 12,
}, RYU_STATE.header)
RYU_STATE.uiCreate("UIGradient", {
    Rotation = 90,
    Color = ColorSequence.new(Color3.fromRGB(55, 55, 55), Color3.fromRGB(245, 245, 245)),
}, RYU_STATE.logoLetter)

RYU_STATE.uiLabel(RYU_STATE.header, "RYU", UDim2.fromOffset(60, 8), UDim2.fromOffset(95, 20), 16, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
RYU_STATE.uiLabel(RYU_STATE.header, "PERFORMANCE HUB", UDim2.fromOffset(61, 27), UDim2.fromOffset(180, 14), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)
RYU_STATE.playerIdentityLabel = RYU_STATE.uiLabel(
    RYU_STATE.header,
    tostring(RYU_STATE.player.DisplayName) .. "  •  @" .. tostring(RYU_STATE.player.Name),
    UDim2.fromOffset(250, 15),
    UDim2.new(1, -500, 0, 18),
    8,
    RYU_STATE.COLORS.Sub,
    Enum.Font.GothamMedium
)
RYU_STATE.playerIdentityLabel.TextTruncate = Enum.TextTruncate.AtEnd

RYU_STATE.headerStatus = RYU_STATE.uiCreate("TextLabel", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -110, 0.5, 0),
    Size = UDim2.fromOffset(180, 22),
    BackgroundTransparency = 1,
    Text = "SPTS  /  CLIENT ACTIVE",
    TextColor3 = RYU_STATE.COLORS.Sub,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 12,
}, RYU_STATE.header)

RYU_STATE.minimizeButton = RYU_STATE.uiCreate("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -54, 0.5, 0),
    Size = UDim2.fromOffset(26, 26),
    BackgroundColor3 = RYU_STATE.COLORS.Gray,
    Text = "—",
    TextColor3 = RYU_STATE.COLORS.Text,
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    ZIndex = 13,
}, RYU_STATE.header)
RYU_STATE.uiRound(RYU_STATE.minimizeButton, 8)
RYU_STATE.uiStroke(RYU_STATE.minimizeButton, RYU_STATE.COLORS.Stroke, 1, 0.25)

RYU_STATE.closeButton = RYU_STATE.uiCreate("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -16, 0.5, 0),
    Size = UDim2.fromOffset(26, 26),
    BackgroundColor3 = RYU_STATE.COLORS.Gray,
    Text = "X",
    TextColor3 = RYU_STATE.COLORS.Text,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    ZIndex = 13,
}, RYU_STATE.header)
RYU_STATE.uiRound(RYU_STATE.closeButton, 8)
RYU_STATE.uiStroke(RYU_STATE.closeButton, RYU_STATE.COLORS.Stroke, 1, 0.25)
RYU_STATE.uiButtonFX(RYU_STATE.minimizeButton)
RYU_STATE.uiButtonFX(RYU_STATE.closeButton)

-- Dedicated transparent drag region on the titlebar; minimize/close remain uncovered.
RYU_STATE.headerDragHandle = RYU_STATE.uiCreate("TextButton", {
    Name = "RYU_HeaderDragHandle",
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, -96, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    Active = true,
    Selectable = false,
    ZIndex = 100,
}, RYU_STATE.header)

-- Minimized bubble
RYU_STATE.bubble = RYU_STATE.uiCreate("TextButton", {
    Name = "RYU_Minimized",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(54, 54),
    Position = UDim2.fromScale(0.09, 0.18),
    BackgroundColor3 = RYU_STATE.COLORS.Background,
    Text = "RYU",
    TextColor3 = RYU_STATE.COLORS.Text,
    TextSize = 12,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = false,
    Visible = false,
    Active = true,
    ZIndex = 100,
}, RYU_STATE.gui)
RYU_STATE.uiRound(RYU_STATE.bubble, 99)
RYU_STATE.bubbleStroke = RYU_STATE.uiStroke(RYU_STATE.bubble, Color3.new(1, 1, 1), 2, 0.02)
RYU_STATE.applyAshStroke(RYU_STATE.bubbleStroke, 95)
RYU_STATE.bubbleScale = RYU_STATE.uiCreate("UIScale", {Scale = 1}, RYU_STATE.bubble)

-- Sidebar and navigation
RYU_STATE.sidebar = RYU_STATE.uiCreate("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(14, 62),
    Size = UDim2.fromOffset(142, 454),
    BackgroundColor3 = Color3.fromRGB(13, 13, 13),
    BorderSizePixel = 0,
    ZIndex = 5,
}, RYU_STATE.window)
RYU_STATE.uiRound(RYU_STATE.sidebar, 16)
RYU_STATE.uiStroke(RYU_STATE.sidebar, Color3.fromRGB(48, 48, 48), 1, 0.2)

RYU_STATE.sidebarCaption = RYU_STATE.uiLabel(
    RYU_STATE.sidebar, "NAVIGATION", UDim2.fromOffset(12, 12), UDim2.fromOffset(116, 16), 9,
    RYU_STATE.COLORS.Sub, Enum.Font.GothamBold
)

RYU_STATE.pages = {}
RYU_STATE.navButtons = {}
RYU_STATE.activePage = "TREINO"

RYU_STATE.makePage = function(key)
    local page = RYU_STATE.uiCreate("ScrollingFrame", {
        Name = key .. "Page",
        Position = UDim2.fromOffset(170, 62),
        Size = UDim2.new(1, -184, 1, -132),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Color3.fromRGB(150, 150, 150),
        ScrollingEnabled = true,
        Active = true,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 5,
    }, RYU_STATE.window)
    RYU_STATE.uiCreate("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 3),
        PaddingRight = UDim.new(0, 7),
    }, page)
    RYU_STATE.uiCreate("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    RYU_STATE.pages[key] = page
    return page
end

RYU_STATE.makeSection = function(parent, title, subtitle, order)
    local holder = RYU_STATE.uiCreate("Frame", {
        LayoutOrder = order or 1,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    RYU_STATE.uiLabel(holder, title, UDim2.fromOffset(4, 1), UDim2.new(1, -8, 0, 18), 13, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
    if subtitle and subtitle ~= "" then
        RYU_STATE.uiLabel(holder, subtitle, UDim2.fromOffset(4, 20), UDim2.new(1, -8, 0, 15), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)
    end
    return holder
end

RYU_STATE.makeCard = function(parent, order, height)
    local card = RYU_STATE.uiCreate("Frame", {
        LayoutOrder = order or 1,
        Size = UDim2.new(1, 0, 0, height or 70),
        BackgroundColor3 = RYU_STATE.COLORS.Card,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        ZIndex = 6,
    }, parent)
    RYU_STATE.uiRound(card, 15)
    RYU_STATE.uiStroke(card, Color3.fromRGB(58, 58, 58), 1, 0.18)
    return card
end

RYU_STATE.makeControlButton = function(text, parent, width)
    local button = RYU_STATE.uiCreate("TextButton", {
        Size = UDim2.fromOffset(width or 146, 32),
        BackgroundColor3 = RYU_STATE.COLORS.Gray,
        Text = text,
        TextColor3 = RYU_STATE.COLORS.Text,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        ZIndex = 12,
    }, parent)
    RYU_STATE.uiRound(button, 9)
    RYU_STATE.uiStroke(button, Color3.fromRGB(82, 82, 82), 1, 0.2)
    RYU_STATE.uiButtonFX(button)
    return button
end

RYU_STATE.makeControlRow = function(parent, order, title, description, button)
    local row = RYU_STATE.makeCard(parent, order, 72)
    RYU_STATE.uiLabel(row, title, UDim2.fromOffset(14, 10), UDim2.new(1, -190, 0, 19), 11, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
    local detail = RYU_STATE.uiLabel(row, description, UDim2.fromOffset(14, 31), UDim2.new(1, -190, 0, 30), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)
    detail.TextWrapped = true
    detail.TextYAlignment = Enum.TextYAlignment.Top
    button.Parent = row
    button.AnchorPoint = Vector2.new(1, 0.5)
    button.Position = UDim2.new(1, -12, 0.5, 0)
    button.Size = UDim2.fromOffset(150, 32)
    button.ZIndex = 12
    return row
end

RYU_STATE.makeInfoRow = function(parent, order, title, description, valueText)
    local row = RYU_STATE.makeCard(parent, order, 66)
    RYU_STATE.uiLabel(row, title, UDim2.fromOffset(14, 9), UDim2.new(1, -28, 0, 18), 10, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
    local value = RYU_STATE.uiLabel(row, valueText or description or "--", UDim2.fromOffset(14, 30), UDim2.new(1, -28, 0, 26), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)
    value.TextWrapped = true
    value.TextYAlignment = Enum.TextYAlignment.Top
    return row, value
end

RYU_STATE.makeStatCard = function(parent, key, title, order)
    local card = RYU_STATE.uiCreate("Frame", {
        Name = "Stat_" .. key,
        LayoutOrder = order,
        BackgroundColor3 = Color3.fromRGB(20, 20, 20),
        BorderSizePixel = 0,
        ZIndex = 7,
    }, parent)
    RYU_STATE.uiRound(card, 12)
    RYU_STATE.uiStroke(card, Color3.fromRGB(54, 54, 54), 1, 0.15)
    RYU_STATE.uiLabel(card, title, UDim2.fromOffset(10, 7), UDim2.new(1, -20, 0, 15), 8, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
    RYU_STATE.statValueLabels[key] = RYU_STATE.uiLabel(card, "--", UDim2.fromOffset(10, 22), UDim2.new(1, -20, 0, 25), 16, RYU_STATE.COLORS.Text, Enum.Font.GothamBlack)
    if key == "SHARDS" then
        RYU_STATE.dashboardShardCheckLabel = RYU_STATE.uiLabel(
            card, "NEXT CHECK: 5:00", UDim2.fromOffset(10, 47), UDim2.new(1, -20, 0, 11),
            7, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold
        )
    elseif key == "MOBS_KILLED" then
        RYU_STATE.dashboardMobsMetaLabel = RYU_STATE.uiLabel(
            card, "SESSION • TRACKED KILLS", UDim2.fromOffset(10, 47), UDim2.new(1, -20, 0, 11),
            7, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold
        )
    end
    return card
end

-- Pages
RYU_STATE.homePage = RYU_STATE.makePage("HOME")
RYU_STATE.trainPage = RYU_STATE.makePage("TREINO")
RYU_STATE.questPage = RYU_STATE.makePage("QUESTS")
RYU_STATE.systemPage = RYU_STATE.makePage("SISTEMA")

-- Home dashboard
RYU_STATE.makeSection(RYU_STATE.homePage, "PLAYER OVERVIEW", "Atributos, recursos e progresso em tempo real", 1)
RYU_STATE.statValueLabels = {}
RYU_STATE.statGrid = RYU_STATE.uiCreate("Frame", {
    Name = "StatGrid",
    LayoutOrder = 2,
    Size = UDim2.new(1, 0, 0, 272),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, RYU_STATE.homePage)
RYU_STATE.uiCreate("UIGridLayout", {
    CellSize = UDim2.new(0.5, -6, 0, 62),
    CellPadding = UDim2.fromOffset(10, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, RYU_STATE.statGrid)
RYU_STATE.makeStatCard(RYU_STATE.statGrid, "BT", "BODY TOUGHNESS", 1)
RYU_STATE.makeStatCard(RYU_STATE.statGrid, "FS", "FIST STRENGTH", 2)
RYU_STATE.makeStatCard(RYU_STATE.statGrid, "PSY", "PSYCHIC POWER", 3)
RYU_STATE.makeStatCard(RYU_STATE.statGrid, "MS", "MOVEMENT SPEED", 4)
RYU_STATE.makeStatCard(RYU_STATE.statGrid, "JF", "JUMP FORCE", 5)
RYU_STATE.makeStatCard(RYU_STATE.statGrid, "SHARDS", "SHARDS", 6)
RYU_STATE.makeStatCard(RYU_STATE.statGrid, "MOBS_KILLED", "MOBS KILLED", 7)

RYU_STATE.dashboardProgressRow = RYU_STATE.uiCreate("Frame", {
    Name = "ProgressRow",
    LayoutOrder = 3,
    Size = UDim2.new(1, 0, 0, 82),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, RYU_STATE.homePage)

RYU_STATE.dashboardBTCard = RYU_STATE.makeCard(RYU_STATE.dashboardProgressRow, 1, 82)
RYU_STATE.dashboardBTCard.Position = UDim2.fromOffset(0, 0)
RYU_STATE.dashboardBTCard.Size = UDim2.new(0.5, -6, 1, 0)
RYU_STATE.uiLabel(RYU_STATE.dashboardBTCard, "BODY TOUGHNESS PROGRESSION", UDim2.fromOffset(14, 7), UDim2.new(1, -28, 0, 16), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
RYU_STATE.areaBTStatusLabel = RYU_STATE.uiLabel(RYU_STATE.dashboardBTCard, "BT: AGUARDANDO", UDim2.fromOffset(14, 27), UDim2.new(1, -28, 0, 26), 9, RYU_STATE.COLORS.Text, Enum.Font.GothamMedium)
RYU_STATE.areaBTStatusLabel.TextWrapped = true
RYU_STATE.BTProgressTrack = RYU_STATE.uiCreate("Frame", {
    Position = UDim2.fromOffset(14, 61),
    Size = UDim2.new(1, -28, 0, 7),
    BackgroundColor3 = Color3.fromRGB(45, 45, 45),
    BorderSizePixel = 0,
}, RYU_STATE.dashboardBTCard)
RYU_STATE.uiRound(RYU_STATE.BTProgressTrack, 6)
RYU_STATE.BTProgressFill = RYU_STATE.uiCreate("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(172, 172, 172),
    BorderSizePixel = 0,
}, RYU_STATE.BTProgressTrack)
RYU_STATE.uiRound(RYU_STATE.BTProgressFill, 6)

RYU_STATE.dashboardPSYCard = RYU_STATE.makeCard(RYU_STATE.dashboardProgressRow, 2, 82)
RYU_STATE.dashboardPSYCard.Position = UDim2.new(0.5, 6, 0, 0)
RYU_STATE.dashboardPSYCard.Size = UDim2.new(0.5, -6, 1, 0)
RYU_STATE.uiLabel(RYU_STATE.dashboardPSYCard, "PSYCHIC POWER PROGRESSION", UDim2.fromOffset(14, 7), UDim2.new(1, -28, 0, 16), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
RYU_STATE.areaPsyStatusLabel = RYU_STATE.uiLabel(RYU_STATE.dashboardPSYCard, "PSY: AGUARDANDO", UDim2.fromOffset(14, 27), UDim2.new(1, -28, 0, 26), 9, RYU_STATE.COLORS.Text, Enum.Font.GothamMedium)
RYU_STATE.areaPsyStatusLabel.TextWrapped = true
RYU_STATE.PSYProgressTrack = RYU_STATE.uiCreate("Frame", {
    Position = UDim2.fromOffset(14, 61),
    Size = UDim2.new(1, -28, 0, 7),
    BackgroundColor3 = Color3.fromRGB(45, 45, 45),
    BorderSizePixel = 0,
}, RYU_STATE.dashboardPSYCard)
RYU_STATE.uiRound(RYU_STATE.PSYProgressTrack, 6)
RYU_STATE.PSYProgressFill = RYU_STATE.uiCreate("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(172, 172, 172),
    BorderSizePixel = 0,
}, RYU_STATE.PSYProgressTrack)
RYU_STATE.uiRound(RYU_STATE.PSYProgressFill, 6)

-- Fist Strength progression follows the same dumbbell thresholds used by Auto Dumbbell.
RYU_STATE.dashboardFSProgressRow = RYU_STATE.uiCreate("Frame", {
    Name = "FistStrengthProgressRow",
    LayoutOrder = 4,
    Size = UDim2.new(1, 0, 0, 82),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, RYU_STATE.homePage)

RYU_STATE.dashboardFSCard = RYU_STATE.makeCard(RYU_STATE.dashboardFSProgressRow, 1, 82)
RYU_STATE.dashboardFSCard.Position = UDim2.fromOffset(0, 0)
RYU_STATE.dashboardFSCard.Size = UDim2.new(1, 0, 1, 0)
RYU_STATE.uiLabel(
    RYU_STATE.dashboardFSCard,
    "FIST STRENGTH • DUMBBELL PROGRESSION",
    UDim2.fromOffset(14, 7),
    UDim2.new(1, -28, 0, 16),
    9,
    RYU_STATE.COLORS.Sub,
    Enum.Font.GothamBold
)
RYU_STATE.dashboardFSStatusLabel = RYU_STATE.uiLabel(
    RYU_STATE.dashboardFSCard,
    "FS: AGUARDANDO",
    UDim2.fromOffset(14, 27),
    UDim2.new(1, -28, 0, 26),
    9,
    RYU_STATE.COLORS.Text,
    Enum.Font.GothamMedium
)
RYU_STATE.dashboardFSStatusLabel.TextWrapped = true
RYU_STATE.FSProgressTrack = RYU_STATE.uiCreate("Frame", {
    Position = UDim2.fromOffset(14, 61),
    Size = UDim2.new(1, -28, 0, 7),
    BackgroundColor3 = Color3.fromRGB(45, 45, 45),
    BorderSizePixel = 0,
}, RYU_STATE.dashboardFSCard)
RYU_STATE.uiRound(RYU_STATE.FSProgressTrack, 6)
RYU_STATE.FSProgressFill = RYU_STATE.uiCreate("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(172, 172, 172),
    BorderSizePixel = 0,
}, RYU_STATE.FSProgressTrack)
RYU_STATE.uiRound(RYU_STATE.FSProgressFill, 6)

RYU_STATE.dashboardInfoRow = RYU_STATE.uiCreate("Frame", {
    Name = "OverviewInfoRow",
    LayoutOrder = 5,
    Size = UDim2.new(1, 0, 0, 130),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, RYU_STATE.homePage)

RYU_STATE.dashboardRuntimeCard = RYU_STATE.makeCard(RYU_STATE.dashboardInfoRow, 1, 130)
RYU_STATE.dashboardRuntimeCard.Position = UDim2.fromOffset(0, 0)
RYU_STATE.dashboardRuntimeCard.Size = UDim2.new(0.38, -6, 1, 0)
RYU_STATE.uiLabel(RYU_STATE.dashboardRuntimeCard, "DOING NOW", UDim2.fromOffset(14, 8), UDim2.new(1, -28, 0, 16), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
RYU_STATE.dashboardTaskLabel = RYU_STATE.uiLabel(RYU_STATE.dashboardRuntimeCard, "IDLE • NOTHING QUEUED", UDim2.fromOffset(14, 29), UDim2.new(1, -28, 0, 55), 9, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
RYU_STATE.dashboardTaskLabel.TextWrapped = true
RYU_STATE.dashboardTaskLabel.TextYAlignment = Enum.TextYAlignment.Top
RYU_STATE.dashboardChainLabel = RYU_STATE.uiLabel(RYU_STATE.dashboardRuntimeCard, "CHAIN I • AGUARDANDO", UDim2.fromOffset(14, 91), UDim2.new(1, -28, 0, 30), 8, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)
RYU_STATE.dashboardChainLabel.TextWrapped = true

RYU_STATE.dashboardQuestCard = RYU_STATE.makeCard(RYU_STATE.dashboardInfoRow, 2, 130)
RYU_STATE.dashboardQuestCard.Position = UDim2.new(0.38, 6, 0, 0)
RYU_STATE.dashboardQuestCard.Size = UDim2.new(0.62, -6, 1, 0)
RYU_STATE.uiLabel(RYU_STATE.dashboardQuestCard, "CURRENT QUEST", UDim2.fromOffset(14, 8), UDim2.new(1, -28, 0, 15), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
RYU_STATE.dashboardQuestLabel = RYU_STATE.uiLabel(RYU_STATE.dashboardQuestCard, "MAIN QUEST • AGUARDANDO", UDim2.fromOffset(14, 28), UDim2.new(1, -28, 0, 18), 9, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
RYU_STATE.dashboardQuestLabel.TextTruncate = Enum.TextTruncate.AtEnd
RYU_STATE.dashboardActiveObjectiveLabel = RYU_STATE.uiLabel(
    RYU_STATE.dashboardQuestCard,
    "AGUARDANDO LEITURA DOS OBJETIVOS",
    UDim2.fromOffset(14, 51),
    UDim2.new(1, -28, 0, 38),
    8,
    RYU_STATE.COLORS.Sub,
    Enum.Font.GothamMedium
)
RYU_STATE.dashboardActiveObjectiveLabel.TextWrapped = true
RYU_STATE.dashboardQuestEtaLabel = RYU_STATE.uiLabel(
    RYU_STATE.dashboardQuestCard,
    "TIME TO FINISH • CALCULANDO",
    UDim2.fromOffset(14, 93),
    UDim2.new(1, -28, 0, 15),
    8,
    RYU_STATE.COLORS.Text,
    Enum.Font.GothamBold
)

-- The Overview keeps the original RYU/WORST monochrome HUD language.
RYU_STATE.overviewPanel = RYU_STATE.uiCreate("Frame", {
    Name = "RYU_OverviewPanel",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(860, 660),
    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
    BorderSizePixel = 0,
    ClipsDescendants = false,
    ZIndex = 3,
}, RYU_STATE.blackoutFrame)
RYU_STATE.uiRound(RYU_STATE.overviewPanel, 18)
RYU_STATE.uiStroke(RYU_STATE.overviewPanel, Color3.fromRGB(68, 68, 68), 1, 0.12)
RYU_STATE.overviewScale = RYU_STATE.uiCreate("UIScale", {Scale = 1}, RYU_STATE.overviewPanel)

local overviewViewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
-- Keep the same responsive fit, but render the entire Overview at 72% of its former size.
-- This changes only presentation scale; all cards, text, counters and interactions stay intact.
local overviewCompactScale = 0.72
local overviewFitScale = math.clamp(
    math.min((overviewViewport.X - 36) / 860, (overviewViewport.Y - 36) / 660),
    0.55,
    1
)
local overviewDefaultScale = overviewFitScale * overviewCompactScale
RYU_STATE.overviewScale.Scale = overviewDefaultScale
RYU_STATE.overviewResizeMinScale = 0.20

RYU_STATE.overviewResizeGrip = RYU_STATE.uiCreate("TextButton", {
    Name = "OverviewResizeGrip",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = Color3.fromRGB(30, 30, 30),
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
    Text = "◢",
    TextColor3 = Color3.fromRGB(190, 190, 190),
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    Active = true,
    ZIndex = 50,
}, RYU_STATE.blackoutFrame)
RYU_STATE.uiRound(RYU_STATE.overviewResizeGrip, 6)
RYU_STATE.uiStroke(RYU_STATE.overviewResizeGrip, Color3.fromRGB(82, 82, 82), 1, 0.18)

local function updateOverviewResizeGripPosition()
    local panel = RYU_STATE.overviewPanel
    local grip = RYU_STATE.overviewResizeGrip
    if not panel or not grip then return end
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or overviewViewport
    local handleSize = math.clamp(30 * RYU_STATE.overviewScale.Scale, 20, 72)
    grip.Size = UDim2.fromOffset(handleSize, handleSize)
    local panelCorner = panel.AbsolutePosition + panel.AbsoluteSize - Vector2.new(7, 7)
    local x = math.clamp(panelCorner.X, handleSize + 4, viewport.X - 4)
    local y = math.clamp(panelCorner.Y, handleSize + 4, viewport.Y - 4)
    grip.Position = UDim2.fromOffset(x, y)
end

RYU_STATE.overviewResizeDragging = false
RYU_STATE.overviewResizeStart = nil
RYU_STATE.overviewResizeStartScale = nil

keepConnection(RYU_STATE.overviewResizeGrip.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    RYU_STATE.overviewResizeDragging = true
    RYU_STATE.overviewResizeStart = input.Position
    RYU_STATE.overviewResizeStartScale = RYU_STATE.overviewScale.Scale
end))

keepConnection(RYU_STATE.UserInputService.InputChanged:Connect(function(input)
    if not RYU_STATE.overviewResizeDragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local delta = input.Position - RYU_STATE.overviewResizeStart
    local scaleDelta = (delta.X + delta.Y) / 900
    RYU_STATE.overviewScale.Scale = math.max(
        RYU_STATE.overviewResizeMinScale,
        RYU_STATE.overviewResizeStartScale + scaleDelta
    )
    updateOverviewResizeGripPosition()
end))

keepConnection(RYU_STATE.UserInputService.InputEnded:Connect(function(input)
    if not RYU_STATE.overviewResizeDragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    RYU_STATE.overviewResizeDragging = false
    RYU_STATE.overviewResizeStart = nil
    RYU_STATE.overviewResizeStartScale = nil
end))

keepConnection(RYU_STATE.overviewResizeGrip.MouseButton2Click:Connect(function()
    RYU_STATE.overviewScale.Scale = overviewDefaultScale
    updateOverviewResizeGripPosition()
end))
task.defer(updateOverviewResizeGripPosition)

RYU_STATE.overviewTitle = RYU_STATE.uiLabel(
    RYU_STATE.overviewPanel,
    "RYU  •  PLAYER OVERVIEW",
    UDim2.fromOffset(22, 11),
    UDim2.new(1, -44, 0, 22),
    15,
    RYU_STATE.COLORS.Text,
    Enum.Font.GothamBlack
)
RYU_STATE.overviewSubtitle = RYU_STATE.uiLabel(
    RYU_STATE.overviewPanel,
    "LIVE GAME DATA",
    UDim2.fromOffset(23, 34),
    UDim2.new(1, -46, 0, 13),
    8,
    RYU_STATE.COLORS.Sub,
    Enum.Font.GothamBold
)
RYU_STATE.overviewDivider = RYU_STATE.uiCreate("Frame", {
    Position = UDim2.fromOffset(20, 54),
    Size = UDim2.new(1, -40, 0, 1),
    BackgroundColor3 = Color3.fromRGB(54, 54, 54),
    BorderSizePixel = 0,
    ZIndex = 4,
}, RYU_STATE.overviewPanel)

-- Overview lives inside the black-screen layer, not in the main hub window.
RYU_STATE.homePage.Parent = RYU_STATE.overviewPanel
RYU_STATE.homePage.Position = UDim2.fromOffset(18, 64)
RYU_STATE.homePage.Size = UDim2.new(1, -36, 1, -78)
RYU_STATE.homePage.Visible = RYU_STATE.blackoutDebloatEnabled
RYU_STATE.homePage.ScrollBarThickness = 2
RYU_STATE.homePage.ScrollBarImageColor3 = Color3.fromRGB(145, 145, 145)
RYU_STATE.blackoutLogo.Visible = false
if RYU_STATE.blackoutModeLabel then
    RYU_STATE.blackoutModeLabel.Visible = false
end

-- Train page
RYU_STATE.makeSection(RYU_STATE.trainPage, "TRAINING CONTROL", "Escolha uma rotina. O gerenciador impede conflitos de teleporte.", 1)
RYU_STATE.respawnButton = RYU_STATE.makeControlButton("RESPAWN AUTOMATICO: OFF", RYU_STATE.trainPage)
RYU_STATE.equipButton = RYU_STATE.makeControlButton("EQUIPAR ITEM: OFF", RYU_STATE.trainPage)
RYU_STATE.invisibleButton = RYU_STATE.makeControlButton("INVISIBILIDADE AUTO: ON", RYU_STATE.trainPage)
RYU_STATE.chainButton = RYU_STATE.makeControlButton("EQUIPAR CHAIN: OFF", RYU_STATE.trainPage, 144)
RYU_STATE.chainSelectButton = RYU_STATE.makeControlButton("CHAIN I  v", RYU_STATE.trainPage, 118)
RYU_STATE.autoAreaBTButton = RYU_STATE.makeControlButton("AREA BT AUTOMATICA: OFF", RYU_STATE.trainPage)
RYU_STATE.autoAreaFSButton = RYU_STATE.makeControlButton("AREA FS AUTOMATICA: OFF", RYU_STATE.trainPage)
RYU_STATE.autoAreaPsyButton = RYU_STATE.makeControlButton("AREA PSY AUTOMATICA: OFF", RYU_STATE.trainPage)
RYU_STATE.deathGrindButton = RYU_STATE.makeControlButton("DEATH GRIND: ON", RYU_STATE.trainPage)
RYU_STATE.autoDumbbellButton = RYU_STATE.makeControlButton("AUTO DUMBBELL: OFF", RYU_STATE.trainPage)

RYU_STATE.makeControlRow(RYU_STATE.trainPage, 2, "Auto Respawn", "Volta a posicao registrada depois do respawn.", RYU_STATE.respawnButton)
RYU_STATE.makeControlRow(RYU_STATE.trainPage, 3, "Auto Equip", "Reequipa a ferramenta que estava na mao antes da morte.", RYU_STATE.equipButton)
RYU_STATE.makeControlRow(RYU_STATE.trainPage, 4, "Auto Invisible", "Pressiona T depois que o personagem nasce.", RYU_STATE.invisibleButton)

RYU_STATE.chainRow = RYU_STATE.makeCard(RYU_STATE.trainPage, 5, 82)
RYU_STATE.uiLabel(RYU_STATE.chainRow, "BODY CHAINS", UDim2.fromOffset(14, 9), UDim2.new(1, -28, 0, 18), 11, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
RYU_STATE.uiLabel(RYU_STATE.chainRow, "Escolha I, II, III ou IV. A selecao fica salva.", UDim2.fromOffset(14, 31), UDim2.new(1, -28, 0, 16), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)
RYU_STATE.chainButton.Parent = RYU_STATE.chainRow
RYU_STATE.chainButton.AnchorPoint = Vector2.new(0, 0)
RYU_STATE.chainButton.Position = UDim2.fromOffset(14, 49)
RYU_STATE.chainButton.Size = UDim2.fromOffset(205, 27)
RYU_STATE.chainButton.TextSize = 11
RYU_STATE.chainSelectButton.Parent = RYU_STATE.chainRow
RYU_STATE.chainSelectButton.AnchorPoint = Vector2.new(1, 0)
RYU_STATE.chainSelectButton.Position = UDim2.new(1, -14, 0, 49)
RYU_STATE.chainSelectButton.Size = UDim2.fromOffset(110, 27)
RYU_STATE.chainSelectButton.TextSize = 10

RYU_STATE.makeControlRow(RYU_STATE.trainPage, 5, "Auto Area BT", "Um unico botao: detecta e equipa a Chain correta, escolhe a melhor area BT, mostra a proxima meta e retorna sozinho apos morrer.", RYU_STATE.autoAreaBTButton)
RYU_STATE.makeControlRow(RYU_STATE.trainPage, 6, "Auto Area FS", "Escolhe Rock, Crystal ou God Star conforme FS e desbloqueios.", RYU_STATE.autoAreaFSButton)
RYU_STATE.makeControlRow(RYU_STATE.trainPage, 7, "Auto Area PSY", "Seleciona a maior area Psychic ja desbloqueada.", RYU_STATE.autoAreaPsyButton)
RYU_STATE.makeControlRow(RYU_STATE.trainPage, 8, "Death Grind", "O Auto Area BT sempre respeita os limites de entrada configurados para cada area; este ajuste nao libera uma area antes do requisito.", RYU_STATE.deathGrindButton)
RYU_STATE.makeControlRow(RYU_STATE.trainPage, 9, "Auto Dumbbell", "Equipa o maior dumbbell que seu FS suporta e ativa o treino automaticamente.", RYU_STATE.autoDumbbellButton)
RYU_STATE.areaFSStatusCard = RYU_STATE.makeCard(RYU_STATE.trainPage, 10, 48)
RYU_STATE.uiLabel(RYU_STATE.areaFSStatusCard, "FIST STRENGTH PROGRESSION", UDim2.fromOffset(12, 5), UDim2.new(1, -24, 0, 14), 8, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
RYU_STATE.areaFSStatusLabel = RYU_STATE.uiLabel(RYU_STATE.areaFSStatusCard, "FS: AGUARDANDO", UDim2.fromOffset(12, 22), UDim2.new(1, -24, 0, 20), 9, RYU_STATE.COLORS.Text, Enum.Font.GothamMedium)
RYU_STATE.areaFSStatusLabel.TextWrapped = true
RYU_STATE.dumbbellStatusCard = RYU_STATE.makeCard(RYU_STATE.trainPage, 11, 48)
RYU_STATE.uiLabel(RYU_STATE.dumbbellStatusCard, "AUTO DUMBBELL STATUS", UDim2.fromOffset(12, 5), UDim2.new(1, -24, 0, 14), 8, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
RYU_STATE.dumbbellStatusLabel = RYU_STATE.uiLabel(RYU_STATE.dumbbellStatusCard, "DUMBBELL: AGUARDANDO", UDim2.fromOffset(12, 22), UDim2.new(1, -24, 0, 20), 9, RYU_STATE.COLORS.Text, Enum.Font.GothamMedium)
RYU_STATE.dumbbellStatusLabel.TextWrapped = true

RYU_STATE.chainDropdown = RYU_STATE.uiCreate("Frame", {
    Name = "ChainDropdown",
    Position = UDim2.fromOffset(660, 245),
    Size = UDim2.fromOffset(145, 112),
    BackgroundColor3 = RYU_STATE.COLORS.Header,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 80,
}, RYU_STATE.window)
RYU_STATE.uiRound(RYU_STATE.chainDropdown, 12)
RYU_STATE.uiStroke(RYU_STATE.chainDropdown, Color3.fromRGB(150, 150, 150), 1.2, 0.12)
RYU_STATE.uiCreate("UIPadding", {
    PaddingTop = UDim.new(0, 5),
    PaddingBottom = UDim.new(0, 5),
    PaddingLeft = UDim.new(0, 5),
    PaddingRight = UDim.new(0, 5),
}, RYU_STATE.chainDropdown)
RYU_STATE.uiCreate("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, RYU_STATE.chainDropdown)
RYU_STATE.chainOptionButtons = {}
for level = 1, 4 do
    RYU_STATE.chainOptionButtons[level] = RYU_STATE.uiCreate("TextButton", {
        Name = "ChainOption" .. (RYU_STATE.CHAIN_ROMANS[level] or tostring(level)),
        LayoutOrder = level,
        Size = UDim2.new(1, 0, 0, 21),
        BackgroundColor3 = RYU_STATE.COLORS.Gray,
        Text = "CHAIN " .. (RYU_STATE.CHAIN_ROMANS[level] or tostring(level)),
        TextColor3 = RYU_STATE.COLORS.Text,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        ZIndex = 82,
    }, RYU_STATE.chainDropdown)
    RYU_STATE.uiRound(RYU_STATE.chainOptionButtons[level], 7)
    RYU_STATE.uiStroke(RYU_STATE.chainOptionButtons[level], RYU_STATE.COLORS.Stroke, 1, 0.2)
    RYU_STATE.uiButtonFX(RYU_STATE.chainOptionButtons[level])
end

-- Legacy selectors are detached from the visible HUD; Auto Area BT controls Chain automatically.
RYU_STATE.chainRow.Parent = nil
RYU_STATE.chainDropdown.Parent = nil

-- Quests page
RYU_STATE.makeSection(RYU_STATE.questPage, "QUEST AUTOMATION", "Main, Daily e Weekly com leitura de objetivos visiveis.", 1)
RYU_STATE.autoQuestButton = RYU_STATE.makeControlButton("AUTO QUEST: OFF", RYU_STATE.questPage)
RYU_STATE.autoClaimQuestsButton = RYU_STATE.makeControlButton("AUTO CLAIM: OFF", RYU_STATE.questPage)
RYU_STATE.makeControlRow(RYU_STATE.questPage, 2, "Auto Quest", "Executa objetivos suportados e conversa com Sath ao concluir.", RYU_STATE.autoQuestButton)
RYU_STATE.makeControlRow(RYU_STATE.questPage, 3, "Auto Claim Daily + Weekly", "Coleta apenas recompensas visiveis e marcadas como concluidas.", RYU_STATE.autoClaimQuestsButton)

RYU_STATE.questPriorityCard = RYU_STATE.makeCard(RYU_STATE.questPage, 4, 78)
RYU_STATE.uiLabel(RYU_STATE.questPriorityCard, "PRIORIDADE DE QUEST", UDim2.fromOffset(14, 9), UDim2.new(1, -180, 0, 18), 10, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
RYU_STATE.uiLabel(RYU_STATE.questPriorityCard, "Alterna AUTO, BT, FS, PSY, MS e JF.", UDim2.fromOffset(14, 31), UDim2.new(1, -180, 0, 25), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)
RYU_STATE.questPriorityButton = RYU_STATE.makeControlButton("PRIORIDADE: AUTO", RYU_STATE.questPriorityCard, 156)
RYU_STATE.questPriorityButton.AnchorPoint = Vector2.new(1, 0.5)
RYU_STATE.questPriorityButton.Position = UDim2.new(1, -12, 0.5, 0)

RYU_STATE.questStatusCard = RYU_STATE.makeCard(RYU_STATE.questPage, 5, 72)
RYU_STATE.uiLabel(RYU_STATE.questStatusCard, "STATUS DAS MISSOES", UDim2.fromOffset(14, 8), UDim2.new(1, -28, 0, 16), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
RYU_STATE.questStatusLabel = RYU_STATE.uiLabel(RYU_STATE.questStatusCard, "MISSOES: DESATIVADAS", UDim2.fromOffset(14, 30), UDim2.new(1, -28, 0, 31), 9, RYU_STATE.COLORS.Text, Enum.Font.GothamMedium)
RYU_STATE.questStatusLabel.TextWrapped = true

RYU_STATE.claimStatusLabel = RYU_STATE.uiLabel(RYU_STATE.questPage, "AUTO CLAIM VERIFICA DAILY/WEEKLY EM INTERVALOS BAIXOS.", UDim2.fromOffset(5, 0), UDim2.new(1, -12, 0, 24), 8, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)
RYU_STATE.claimStatusLabel.LayoutOrder = 6

RYU_STATE.activeQuestCard = RYU_STATE.makeCard(RYU_STATE.questPage, 7, 82)
RYU_STATE.uiLabel(RYU_STATE.activeQuestCard, "QUEST ATIVA DETECTADA", UDim2.fromOffset(14, 8), UDim2.new(1, -28, 0, 16), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
RYU_STATE.activeQuestNameLabel = RYU_STATE.uiLabel(RYU_STATE.activeQuestCard, "AGUARDANDO LEITURA DO PAINEL ATIVO", UDim2.fromOffset(14, 29), UDim2.new(1, -28, 0, 20), 10, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
RYU_STATE.activeQuestNameLabel.TextWrapped = true
RYU_STATE.activeQuestProgressLabel = RYU_STATE.uiLabel(RYU_STATE.activeQuestCard, "PROGRESSO: --", UDim2.fromOffset(14, 53), UDim2.new(1, -28, 0, 18), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)

-- System page
RYU_STATE.makeSection(RYU_STATE.systemPage, "SYSTEM & PERFORMANCE", "Ajustes locais, interface e manutencao do cliente.", 1)
RYU_STATE.antiAfkButton = RYU_STATE.makeControlButton("ANTI-AFK: ON", RYU_STATE.systemPage)
RYU_STATE.debloatButton = RYU_STATE.makeControlButton("DEBLOAT: OFF", RYU_STATE.systemPage)
RYU_STATE.performanceModeButton = RYU_STATE.makeControlButton("TELA PRETA + DEBLOAT MAXIMO: OFF", RYU_STATE.systemPage)
RYU_STATE.makeControlRow(RYU_STATE.systemPage, 2, "Anti-AFK", "Move o mouse virtual dentro do Roblox, inclusive minimizado; watchdog + Player.Idled.", RYU_STATE.antiAfkButton)
RYU_STATE.makeControlRow(RYU_STATE.systemPage, 3, "Debloat", "Reduz efeitos visuais e sombras locais. Inicia OFF; ative manualmente quando quiser.", RYU_STATE.debloatButton)
RYU_STATE.makeControlRow(RYU_STATE.systemPage, 4, "Tela Preta + Debloat Maximo", "Desativa a renderizacao 3D e usa a camada preta RYU.", RYU_STATE.performanceModeButton)
RYU_STATE.systemInfoCard = RYU_STATE.makeCard(RYU_STATE.systemPage, 5, 158)
RYU_STATE.uiLabel(RYU_STATE.systemInfoCard, "CONFIGURACOES SALVAS", UDim2.fromOffset(14, 9), UDim2.new(1, -28, 0, 17), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
RYU_STATE.persistenceLabel = RYU_STATE.uiLabel(RYU_STATE.systemInfoCard, "STATUS: " .. tostring(RYU_STATE.persistenceStatus or "READY"), UDim2.fromOffset(14, 32), UDim2.new(1, -28, 0, 16), 10, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
RYU_STATE.uiLabel(RYU_STATE.systemInfoCard, "O Debloat manual sempre inicia OFF ao injetar. As demais opcoes ficam salvas no JSON do Real.", UDim2.fromOffset(14, 53), UDim2.new(1, -28, 0, 26), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium).TextWrapped = true
RYU_STATE.antiAfkStatusLabel = RYU_STATE.uiLabel(RYU_STATE.systemInfoCard, "ANTI-AFK: AGUARDANDO", UDim2.fromOffset(14, 91), UDim2.new(1, -28, 0, 17), 9, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
RYU_STATE.autoReconnectStatusLabel = RYU_STATE.uiLabel(RYU_STATE.systemInfoCard, "AUTO RECONNECT: ON", UDim2.fromOffset(14, 111), UDim2.new(1, -28, 0, 15), 8, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
RYU_STATE.autoExecuteStatusLabel = RYU_STATE.uiLabel(RYU_STATE.systemInfoCard, "AUTO EXECUTE: OFF", UDim2.fromOffset(14, 130), UDim2.new(1, -28, 0, 15), 8, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)

-- Editable timing controls are visible in the HUD; no source editing is required.
RYU_STATE.makeDelayControl = function(parent, order, title, description, configKey, minimum, maximum)
    local row = RYU_STATE.makeCard(parent, order, 66)
    RYU_STATE.uiLabel(row, title, UDim2.fromOffset(12, 8), UDim2.new(1, -110, 0, 18), 9, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
    local detail = RYU_STATE.uiLabel(row, description, UDim2.fromOffset(12, 29), UDim2.new(1, -110, 0, 28), 8, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)
    detail.TextWrapped = true
    detail.TextYAlignment = Enum.TextYAlignment.Top
    local box = RYU_STATE.uiCreate("TextBox", {
        Name = "Delay_" .. configKey,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(82, 30),
        BackgroundColor3 = RYU_STATE.COLORS.Gray,
        Text = string.format("%.2f", tonumber(RYU_STATE.CONFIG[configKey]) or 1),
        PlaceholderText = "segundos",
        TextColor3 = RYU_STATE.COLORS.Text,
        PlaceholderColor3 = RYU_STATE.COLORS.Sub,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        ClearTextOnFocus = false,
        ZIndex = 13,
    }, row)
    RYU_STATE.uiRound(box, 8)
    RYU_STATE.uiStroke(box, RYU_STATE.COLORS.Stroke, 1, 0.25)
    local connection = box.FocusLost:Connect(function()
        local parsed = tonumber((box.Text or ""):gsub(",", "."))
        if not parsed then
            box.Text = string.format("%.2f", RYU_STATE.CONFIG[configKey] or 1)
            return
        end
        parsed = math.clamp(parsed, minimum, maximum)
        RYU_STATE.CONFIG[configKey] = parsed
        box.Text = string.format("%.2f", parsed)
        saveSettings()
        setStatus(title .. " ATUALIZADO: " .. tostring(parsed) .. "s", RYU_STATE.COLORS.Green)
    end)
    keepConnection(connection)
    return box
end

RYU_STATE.delaySection = RYU_STATE.makeSection(RYU_STATE.systemPage, "TEMPOS E INTERVALOS", "Edite os valores aqui; as alteracoes ficam salvas automaticamente.", 6)
RYU_STATE.delaySection.LayoutOrder = 6
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 7, "Atraso do respawn", "Tempo depois que o personagem nasce antes de voltar.", "RESPAWN_DELAY", 0.5, 60)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 8, "Salvar posicao", "Intervalo entre leituras da posicao enquanto vivo.", "POSITION_INTERVAL", 0.15, 10)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 13, "Auto Invisible", "Espera depois do spawn antes de pressionar T.", "AUTO_INVISIBLE_DELAY", 0.1, 30)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 14, "Leitura Auto Quest", "Intervalo de deteccao da quest ativa.", "QUEST_SCAN_INTERVAL", 1, 30)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 15, "Acao de treino Quest", "Pausa minima entre comandos de treino.", "QUEST_TRAIN_ACTION_INTERVAL", 0.2, 10)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 16, "Leitura Auto Area", "Intervalo para detectar a proxima area.", "AUTO_AREA_SCAN_INTERVAL", 0.25, 15)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 17, "Leitura Auto Claim", "Intervalo entre verificacoes Daily/Weekly.", "AUTO_CLAIM_SCAN_INTERVAL", 5, 120)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 18, "Leitura NPC Hunt", "Intervalo de busca de NPCs.", "HUNT_SCAN_INTERVAL", 0.5, 15)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 19, "Ritmo do Auto Hunt (R)", "Intervalo minimo entre acionamentos de Energy Sphere (R).", "HUNT_ATTACK_INTERVAL", 0.25, 3)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 20, "Espera apos abate", "Pausa antes de procurar outro NPC; o Auto Hunt limita a pausa a 1,5 s.", "HUNT_RESPAWN_WAIT", 1, 300)

RYU_STATE.extraDelaySection = RYU_STATE.makeSection(RYU_STATE.systemPage, "AJUSTES AVANCADOS DE TEMPO", "Ajustes de pesos, quests, Anti-AFK e desempenho.", 21)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 22, "Anti-AFK", "Intervalo entre movimentos virtuais de atividade.", "ANTI_AFK_INTERVAL", 20, 30)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 23, "Pausa dos lotes Debloat", "Pausa entre lotes de objetos para reduzir picos.", "DEBLOAT_BATCH_PAUSE", 0.005, 0.5)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 24, "Atualizar Overview", "Intervalo de leitura dos status na tela preta.", "DASHBOARD_REFRESH_INTERVAL", 1, 30)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 33, "Abrir menu de pesos", "Espera depois de abrir o menu da tecla 4.", "WEIGHT_MENU_OPEN_DELAY", 0.1, 10)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 34, "Localizar peso", "Tempo maximo para encontrar o peso desejado.", "WEIGHT_MENU_TIMEOUT", 0.5, 15)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 35, "Acao do peso", "Duracao do acionamento de peso.", "WEIGHT_ACTION_HOLD", 0.05, 2)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 36, "Cooldown Sath", "Tempo minimo entre conversas com Sath.", "QUEST_SATH_COOLDOWN", 1, 60)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 37, "Troca de pagina Quest", "Espera para a pagina Daily/Weekly abrir.", "QUEST_MENU_TRANSITION_DELAY", 0.1, 5)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 38, "Clique Claim", "Pausa entre reivindicacoes de recompensas.", "QUEST_CLAIM_CLICK_DELAY", 0.1, 5)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 39, "Cooldown Claim", "Tempo antes de tentar a mesma recompensa novamente.", "QUEST_CLAIM_BUTTON_COOLDOWN", 1, 60)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 40, "Dialogo Sath", "Espera inicial para a caixa de dialogo aparecer.", "QUEST_DIALOG_START_DELAY", 0.1, 5)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 41, "Avanco dialogo Sath", "Pausa entre avancos das falas.", "QUEST_DIALOG_STEP_DELAY", 0.1, 5)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 42, "Mover ate Sath", "Tempo depois de se aproximar do NPC.", "QUEST_DIALOG_MOVE_DELAY", 0.1, 5)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 43, "Intervalo dos saltos", "Pausa entre saltos para quest de Jump Force.", "QUEST_JUMP_INTERVAL", 0.05, 2)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 44, "Estabilizar ferramenta", "Espera depois de equipar uma ferramenta.", "TOOL_EQUIP_SETTLE_DELAY", 0.05, 3)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 45, "Tentar ferramenta novamente", "Intervalo entre buscas da ferramenta.", "TOOL_EQUIP_RETRY_INTERVAL", 0.05, 3)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 46, "Teste de dano rapido", "Tempo da primeira avaliacao de dano do NPC.", "HUNT_DAMAGE_TEST_FAST", 0.5, 15)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 47, "Teste de dano completo", "Tempo limite total do teste de dano.", "HUNT_DAMAGE_TEST_FULL", 1, 30)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 48, "Aproximar NPC", "Intervalo entre comandos de caminhada ate o alvo.", "HUNT_APPROACH_INTERVAL", 0.25, 10)
RYU_STATE.makeDelayControl(RYU_STATE.systemPage, 49, "Puxar NPC", "Intervalo entre tentativas de Smart Pull.", "HUNT_PULL_INTERVAL", 0.25, 10)

RYU_STATE.recoverySection = RYU_STATE.makeSection(
    RYU_STATE.systemPage,
    "RECUPERACAO DE SESSAO",
    "Reconexao do Roblox e retomada do RYU depois de um teleporte.",
    60
)
RYU_STATE.autoReconnectButton = RYU_STATE.makeControlButton("AUTO RECONNECT: ON", RYU_STATE.systemPage)
RYU_STATE.autoExecuteButton = RYU_STATE.makeControlButton("AUTO EXECUTE: OFF", RYU_STATE.systemPage)
RYU_STATE.makeControlRow(
    RYU_STATE.systemPage,
    61,
    "Auto Reconnect",
    "Aciona o botao Reconnect do prompt nativo se o cliente continuar aberto.",
    RYU_STATE.autoReconnectButton
)
RYU_STATE.makeControlRow(
    RYU_STATE.systemPage,
    62,
    "Auto Execute",
    "Inicia OFF. Ative manualmente para recarregar o RYU somente ao teleportar dentro desta experiencia SPTS.",
    RYU_STATE.autoExecuteButton
)

-- Hunt page
RYU_STATE.huntPage = RYU_STATE.makePage("HUNT")
RYU_STATE.makeSection(
    RYU_STATE.huntPage,
    "NPC HUNT",
    "TELEPORTE FIXO • TIERS 5–8 • TIER 8 COM SLAYER + ROGUE • R AUTOMATICO.",
    1
)
RYU_STATE.autoHuntButton = RYU_STATE.makeControlButton("AUTO HUNT: OFF", RYU_STATE.huntPage)
RYU_STATE.pullNpcButton = RYU_STATE.makeControlButton("TIER 5 • THE BOLT", RYU_STATE.huntPage)
RYU_STATE.rFixedFarmButton = RYU_STATE.makeControlButton("AUTO R: OFF", RYU_STATE.huntPage)
RYU_STATE.bringNpcButton = RYU_STATE.makeControlButton("BRING NPC: OFF", RYU_STATE.huntPage)
RYU_STATE.bringOnlySelectedButton = RYU_STATE.makeControlButton("ONLY TIER: OFF", RYU_STATE.huntPage)

RYU_STATE.huntControlRow = RYU_STATE.makeCard(RYU_STATE.huntPage, 2, 76)
RYU_STATE.uiLabel(
    RYU_STATE.huntControlRow,
    "AUTO HUNT / TIER",
    UDim2.fromOffset(14, 8),
    UDim2.new(1, -275, 0, 18),
    11,
    RYU_STATE.COLORS.Text,
    Enum.Font.GothamBold
)
local huntControlDescription = RYU_STATE.uiLabel(
    RYU_STATE.huntControlRow,
    "Teleporta para o ponto salvo do tier selecionado (The Bolt, Primal ou Rogue), mantem o boneco parado e repete R sem alterar a camera. Tambem ativa o seletor automatico de Dumbbell.",
    UDim2.fromOffset(14, 31),
    UDim2.new(1, -275, 0, 32),
    9,
    RYU_STATE.COLORS.Sub,
    Enum.Font.GothamMedium
)
huntControlDescription.TextWrapped = true
huntControlDescription.TextYAlignment = Enum.TextYAlignment.Top

RYU_STATE.autoHuntButton.Parent = RYU_STATE.huntControlRow
RYU_STATE.autoHuntButton.AnchorPoint = Vector2.new(1, 0.5)
RYU_STATE.autoHuntButton.Position = UDim2.new(1, -12, 0.5, 0)
RYU_STATE.autoHuntButton.Size = UDim2.fromOffset(126, 32)

RYU_STATE.pullNpcButton.Parent = RYU_STATE.huntControlRow
RYU_STATE.pullNpcButton.AnchorPoint = Vector2.new(1, 0.5)
RYU_STATE.pullNpcButton.Position = UDim2.new(1, -146, 0.5, 0)
RYU_STATE.pullNpcButton.Size = UDim2.fromOffset(126, 32)

RYU_STATE.makeControlRow(
    RYU_STATE.huntPage,
    3,
    "AUTO R • ATAQUE AUTOMATICO",
    "Quando o Auto Hunt esta ativo e o tier tem R automatico, este indicador acompanha o disparo real da tecla R.",
    RYU_STATE.rFixedFarmButton
)
RYU_STATE.makeControlRow(
    RYU_STATE.huntPage,
    4,
    "BRING NPC • FORMAÇÃO",
    "Puxa até 8 NPCs vivos para uma linha à frente do personagem, sem travar sua movimentação. Ativo durante Auto Hunt.",
    RYU_STATE.bringNpcButton
)
RYU_STATE.makeControlRow(
    RYU_STATE.huntPage,
    5,
    "APENAS TIER SELECIONADO",
    "ON: puxa somente o tier atual. OFF: prioriza o tier atual e também pode trazer outros NPCs próximos.",
    RYU_STATE.bringOnlySelectedButton
)
RYU_STATE.huntStatusCard = RYU_STATE.makeCard(RYU_STATE.huntPage, 6, 92)
RYU_STATE.uiLabel(RYU_STATE.huntStatusCard, "HUNT STATUS", UDim2.fromOffset(14, 8), UDim2.new(1, -28, 0, 16), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamBold)
RYU_STATE.huntTargetLabel = RYU_STATE.uiLabel(RYU_STATE.huntStatusCard, "ALVO: NENHUM", UDim2.fromOffset(14, 30), UDim2.new(1, -28, 0, 18), 10, RYU_STATE.COLORS.Text, Enum.Font.GothamBold)
RYU_STATE.huntDetailLabel = RYU_STATE.uiLabel(RYU_STATE.huntStatusCard, "STATUS: DESATIVADO", UDim2.fromOffset(14, 54), UDim2.new(1, -28, 0, 28), 9, RYU_STATE.COLORS.Sub, Enum.Font.GothamMedium)
RYU_STATE.huntDetailLabel.TextWrapped = true

-- Sidebar nav buttons
RYU_STATE.NAV_ITEMS = {
    {Key = "TREINO", Label = "TRAIN", Number = "01"},
    {Key = "QUESTS", Label = "QUESTS", Number = "02"},
    {Key = "HUNT", Label = "HUNT", Number = "03"},
    {Key = "SISTEMA", Label = "SYSTEM", Number = "04"},
}

RYU_STATE.switchPage = function(key)
    if key == "HOME" then
        key = "TREINO"
    end
    RYU_STATE.activePage = key
    for pageKey, page in pairs(RYU_STATE.pages) do
        if pageKey == "HOME" then
            page.Visible = RYU_STATE.blackoutDebloatEnabled == true
        else
            page.Visible = pageKey == key
        end
    end
    for navKey, nav in pairs(RYU_STATE.navButtons) do
        local active = navKey == key
        nav.Button.BackgroundColor3 = active and Color3.fromRGB(49, 49, 49) or Color3.fromRGB(17, 17, 17)
        nav.Button.TextColor3 = active and RYU_STATE.COLORS.Text or RYU_STATE.COLORS.Sub
        nav.Bar.Visible = active
        nav.Number.TextColor3 = active and Color3.fromRGB(235, 235, 235) or Color3.fromRGB(105, 105, 105)
    end
    if key ~= "TREINO" then
        RYU_STATE.chainDropdown.Visible = false
    end
end

-- A drag gesture must not also activate the button underneath the pointer.
RYU_STATE.dragGestureConsumed = false
RYU_STATE.dragGestureSerial = 0

local function ignoreClickAfterWindowDrag()
    if RYU_STATE.draggingArmed == true then
        local startedAt = tonumber(RYU_STATE.dragStartedAt) or 0
        if startedAt > 0 and os.clock() - startedAt < 2.0 then
            return true
        end
        -- Recover from a missed InputEnded so the HUD cannot remain click-locked.
        RYU_STATE.draggingArmed = false
        RYU_STATE.draggingActive = false
        RYU_STATE.dragStartedAt = nil
    end
    if RYU_STATE.dragGestureConsumed ~= true then return false end
    RYU_STATE.dragGestureConsumed = false
    return true
end

for index, item in ipairs(RYU_STATE.NAV_ITEMS) do
    local navButton = RYU_STATE.uiCreate("TextButton", {
        Name = "Nav_" .. item.Key,
        Position = UDim2.fromOffset(7, 43 + (index - 1) * 43),
        Size = UDim2.new(1, -14, 0, 36),
        BackgroundColor3 = Color3.fromRGB(17, 17, 17),
        Text = "   " .. item.Label,
        TextColor3 = RYU_STATE.COLORS.Sub,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        ZIndex = 8,
    }, RYU_STATE.sidebar)
    RYU_STATE.uiRound(navButton, 9)
    local navStroke = RYU_STATE.uiStroke(navButton, Color3.fromRGB(48, 48, 48), 1, 0.45)
    local bar = RYU_STATE.uiCreate("Frame", {
        Position = UDim2.fromOffset(5, 8),
        Size = UDim2.fromOffset(3, 20),
        BackgroundColor3 = Color3.fromRGB(220, 220, 220),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 9,
    }, navButton)
    RYU_STATE.uiRound(bar, 3)
    local numberLabel = RYU_STATE.uiLabel(navButton, item.Number, UDim2.new(1, -30, 0, 0), UDim2.fromOffset(24, 36), 8, Color3.fromRGB(105, 105, 105), Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    numberLabel.ZIndex = 9
    RYU_STATE.navButtons[item.Key] = {Button = navButton, Bar = bar, Number = numberLabel, Stroke = navStroke}
    keepConnection(navButton.MouseButton1Click:Connect(function()
        if ignoreClickAfterWindowDrag() then return end
        RYU_STATE.switchPage(item.Key)
    end))
    RYU_STATE.uiButtonFX(navButton)
end

-- Overview is reserved for Black Screen + Debloat mode.
RYU_STATE.updateOverviewAvailability = function()
    local showOverview = RYU_STATE.blackoutDebloatEnabled == true
    if RYU_STATE.homePage then
        RYU_STATE.homePage.Visible = showOverview
    end
    -- Overview has no navigation button; it is permanently embedded in the blackout layer.
    for index, item in ipairs(RYU_STATE.NAV_ITEMS) do
        local nav = RYU_STATE.navButtons[item.Key]
        if nav and nav.Button then
            nav.Button.Position = UDim2.fromOffset(7, 43 + (index - 1) * 43)
            nav.Button.Visible = true
        end
    end
    if RYU_STATE.activePage == "HOME" then
        RYU_STATE.switchPage("TREINO")
    end
end
RYU_STATE.updateOverviewAvailability()

-- Bottom status strip
RYU_STATE.footerLabel = RYU_STATE.uiLabel(
    RYU_STATE.window,
    "DEBLOAT: ON  •  TASK: IDLE  •  CONFIG: READY",
    UDim2.fromOffset(174, 535),
    UDim2.new(1, -190, 0, 18),
    8,
    RYU_STATE.COLORS.Sub,
    Enum.Font.GothamMedium
)
RYU_STATE.footerLabel.ZIndex = 12

RYU_STATE.statusLabel = RYU_STATE.uiCreate("TextLabel", {
    Position = UDim2.fromOffset(174, 515),
    Size = UDim2.new(1, -238, 0, 16),
    BackgroundTransparency = 1,
    Text = "STATUS: PRONTO",
    TextColor3 = RYU_STATE.COLORS.Sub,
    TextSize = 8,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 12,
}, RYU_STATE.window)

RYU_STATE.statusCopyButton = RYU_STATE.uiCreate("TextButton", {
    Position = UDim2.new(1, -58, 0, 515),
    Size = UDim2.fromOffset(42, 16),
    BackgroundColor3 = RYU_STATE.COLORS.Gray,
    BorderSizePixel = 0,
    Text = "COPIAR",
    TextColor3 = RYU_STATE.COLORS.Sub,
    TextSize = 7,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    ZIndex = 13,
}, RYU_STATE.window)
RYU_STATE.uiRound(RYU_STATE.statusCopyButton, 5)
RYU_STATE.uiStroke(RYU_STATE.statusCopyButton, RYU_STATE.COLORS.Stroke, 1, 0.25)

-- Drag ghost: only an outline moves until mouse/touch is released.
RYU_STATE.dragGhost = RYU_STATE.uiCreate("Frame", {
    Name = "RYU_DragGhost",
    AnchorPoint = RYU_STATE.window.AnchorPoint,
    Size = RYU_STATE.window.Size,
    Position = RYU_STATE.window.Position,
    BackgroundColor3 = Color3.fromRGB(235, 235, 235),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
    Active = false,
    ZIndex = 300,
}, RYU_STATE.gui)
RYU_STATE.uiRound(RYU_STATE.dragGhost, 24)
RYU_STATE.dragGhostStroke = RYU_STATE.uiStroke(RYU_STATE.dragGhost, Color3.new(1, 1, 1), 2.5, 1)
RYU_STATE.applyAshStroke(RYU_STATE.dragGhostStroke, 150)
RYU_STATE.dragGhostScale = RYU_STATE.uiCreate("UIScale", {Scale = 1}, RYU_STATE.dragGhost)

-- A one-time fit for smaller screens. The GUI does not resize every frame.
RYU_STATE.viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
RYU_STATE.fitScale = math.min(
    1,
    math.max(0.55, (RYU_STATE.viewport.X - 24) / RYU_STATE.CONFIG.WINDOW_WIDTH),
    math.max(0.55, (RYU_STATE.viewport.Y - 24) / RYU_STATE.CONFIG.WINDOW_HEIGHT)
)
RYU_STATE.windowScale.Scale = 0.94 * RYU_STATE.fitScale
RYU_STATE.uiTween(RYU_STATE.windowScale, {Scale = RYU_STATE.fitScale}, 0.48, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

-- UI motion is paced by a sleeping task instead of a Heartbeat callback.
-- The panel keeps subtle motion at 4 updates/second with no per-frame listener.
RYU_STATE.CONFIG.UI_ANIMATION_INTERVAL = 0.25
task.spawn(function()
    local lastUpdateAt = os.clock()
    while not RYU_STATE.cleaned do
        task.wait(RYU_STATE.CONFIG.UI_ANIMATION_INTERVAL)
        local now = os.clock()
        local dt = math.clamp(now - lastUpdateAt, 0, 0.5)
        lastUpdateAt = now

        if not RYU_STATE.blackoutDebloatEnabled
            and RYU_STATE.window and RYU_STATE.window.Visible then
        for _, entry in ipairs(RYU_STATE.uiSpinEntries) do
            if entry.Gradient and entry.Gradient.Parent then
                entry.Rotation = (entry.Rotation + dt * entry.Speed) % 360
                entry.Gradient.Rotation = entry.Rotation
            end
        end
    
        RYU_STATE.uiAshClock = (RYU_STATE.uiAshClock or 0) + dt
        local windowScale = math.max(RYU_STATE.windowScale.Scale, 0.01)
        local width = RYU_STATE.window.AbsoluteSize.X / windowScale
        local height = RYU_STATE.window.AbsoluteSize.Y / windowScale
    
        for _, particle in ipairs(RYU_STATE.uiAshParticles) do
            particle.Time += dt
            if particle.Time > particle.Life then
                particle.Time = 0
                particle.X = math.random()
            end
            local progress = particle.Time / particle.Life
            particle.Frame.Position = UDim2.fromOffset(
                particle.X * width + math.sin(RYU_STATE.uiAshClock + particle.X * 9) * particle.Sway,
                height - progress * height * 0.78
            )
            particle.Frame.BackgroundTransparency = 1 - math.min(progress / 0.15, 1) * (1 - progress) * 0.58
        end
    
        RYU_STATE.bottomGlow.BackgroundTransparency = 0.92 + math.sin(RYU_STATE.uiAshClock * 0.6) * 0.02
    
        end
    end
end)

-- Small status helpers used by all existing automation systems.
local function setStatus(message, color)
    if RYU_STATE.statusLabel and RYU_STATE.statusLabel.Parent then
        RYU_STATE.statusLabel.Text = "STATUS: " .. tostring(message)
        RYU_STATE.statusLabel.TextColor3 = color or RYU_STATE.COLORS.Sub
    end
end

keepConnection(RYU_STATE.statusCopyButton.MouseButton1Click:Connect(function()
    local statusText = tostring(
        RYU_STATE.statusLabel and RYU_STATE.statusLabel.Text or "STATUS: INDISPONIVEL"
    )
    local clipboardWriter = setclipboard or toclipboard or writeclipboard
    if type(clipboardWriter) ~= "function" and type(syn) == "table" then
        clipboardWriter = syn.write_clipboard
    end

    local copied = false
    if type(clipboardWriter) == "function" then
        local ok, result = pcall(clipboardWriter, statusText)
        copied = ok and result ~= false
    end

    RYU_STATE.statusCopyButton.Text = copied and "COPIADO" or "SEM CLIP"
    task.delay(1.2, function()
        if RYU_STATE.statusCopyButton and RYU_STATE.statusCopyButton.Parent then
            RYU_STATE.statusCopyButton.Text = "COPIAR"
        end
    end)
    if not copied then
        warn("[RYU] Clipboard API indisponivel neste executor.")
    end
end))

local function refreshFooter()
    local debloatText = RYU_STATE.debloatEnabled and "ON" or "OFF"
    local blackText = RYU_STATE.blackoutDebloatEnabled and "ON" or "OFF"
    local owner = RYU_STATE.AUTOMATION_MANAGER.GetOwner()
    RYU_STATE.footerLabel.Text = "DEBLOAT: " .. debloatText .. "  •  PRETO: " .. blackText
        .. "  •  TASK: " .. tostring(owner) .. "  •  CONFIG: " .. tostring(RYU_STATE.persistenceStatus)
    if RYU_STATE.persistenceLabel then
        RYU_STATE.persistenceLabel.Text = "STATUS: " .. tostring(RYU_STATE.persistenceStatus)
    end
end

local function refreshToggle(button, label, state)
    button.Text = label .. ": " .. (state and "ON" or "OFF")
    button.BackgroundColor3 = state and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Gray
end

-- The hunt worker reads HUNT.Enabled and the selected profile. Keep the HUD
-- tied to those runtime values instead of the older mirrored toggle variables.
local function refreshHuntToggleStates()
    local hunt = RYU_STATE.HUNT
    local huntActive = hunt and hunt.Enabled == true or false
    local selectedTier = math.clamp(math.floor(tonumber(hunt and hunt.SelectedTier) or 5), 4, 10)
    local profile = RYU_STATE.HUNT_TIER_OPTIONS and RYU_STATE.HUNT_TIER_OPTIONS[selectedTier]
    local autoRActive = huntActive and profile ~= nil and profile.FixedRAutoFire == true

    RYU_STATE.autoHuntEnabled = huntActive
    refreshToggle(RYU_STATE.autoHuntButton, "AUTO HUNT", huntActive)
    refreshToggle(RYU_STATE.rFixedFarmButton, "AUTO R T" .. tostring(selectedTier), autoRActive)
end

local function updateAllToggles()
    refreshToggle(RYU_STATE.respawnButton, "RESPAWN AUTOMATICO", RYU_STATE.enabled)
    refreshToggle(RYU_STATE.equipButton, "AUTO EQUIP", RYU_STATE.autoEquipEnabled)
    refreshToggle(RYU_STATE.invisibleButton, "AUTO INVISIBLE", RYU_STATE.autoInvisibleEnabled)
    refreshToggle(RYU_STATE.antiAfkButton, "ANTI-AFK", RYU_STATE.antiAfkEnabled)
    refreshToggle(RYU_STATE.autoAreaBTButton, "AUTO AREA BT", RYU_STATE.autoAreaBTEnabled)
    refreshToggle(RYU_STATE.autoAreaFSButton, "AUTO AREA FS", RYU_STATE.autoAreaFSEnabled)
    refreshToggle(RYU_STATE.autoAreaPsyButton, "AUTO AREA PSY", RYU_STATE.autoAreaPsyEnabled)
    refreshToggle(RYU_STATE.autoQuestButton, "AUTO QUEST", RYU_STATE.autoQuestEnabled)
    refreshToggle(RYU_STATE.autoClaimQuestsButton, "AUTO CLAIM", RYU_STATE.autoClaimQuestsEnabled)
    refreshHuntToggleStates()
    refreshToggle(RYU_STATE.autoDumbbellButton, "AUTO DUMBBELL", RYU_STATE.autoDumbbellEnabled)
    refreshToggle(RYU_STATE.bringNpcButton, "BRING NPC", RYU_STATE.HUNT and RYU_STATE.HUNT.BringNpcEnabled == true)
    refreshToggle(RYU_STATE.bringOnlySelectedButton, "ONLY TIER", RYU_STATE.HUNT and RYU_STATE.HUNT.BringOnlySelected == true)
    local tierOptions = RYU_STATE.HUNT_TIER_OPTIONS or {}
    local selectedHuntTier = math.clamp(math.floor(tonumber(RYU_STATE.HUNT and RYU_STATE.HUNT.SelectedTier) or 5), 4, 10)
    local selectedHuntProfile = tierOptions[selectedHuntTier]
    RYU_STATE.pullNpcButton.Text = selectedHuntProfile
        and ("TIER " .. tostring(selectedHuntTier) .. " • " .. selectedHuntProfile.Name)
        or ("TIER " .. tostring(selectedHuntTier))
    RYU_STATE.pullNpcButton.BackgroundColor3 = RYU_STATE.COLORS.Green
    refreshToggle(RYU_STATE.debloatButton, "DEBLOAT", RYU_STATE.debloatEnabled)
    refreshToggle(RYU_STATE.performanceModeButton, "TELA PRETA + DEBLOAT MAXIMO", RYU_STATE.blackoutDebloatEnabled)
    refreshToggle(RYU_STATE.deathGrindButton, "DEATH GRIND", RYU_STATE.SMART_TRAINING.DeathGrindEnabled)
    refreshToggle(RYU_STATE.autoReconnectButton, "AUTO RECONNECT", RYU_STATE.autoReconnectEnabled)
    refreshToggle(RYU_STATE.autoExecuteButton, "AUTO EXECUTE", RYU_STATE.autoExecuteEnabled)
    if RYU_STATE.autoReconnectStatusLabel then
        RYU_STATE.autoReconnectStatusLabel.Text = "AUTO RECONNECT: " .. (RYU_STATE.autoReconnectEnabled and "ON" or "OFF")
    end
    if RYU_STATE.autoExecuteStatusLabel then
        RYU_STATE.autoExecuteStatusLabel.Text = "AUTO EXECUTE: " .. (RYU_STATE.autoExecuteEnabled and "ON" or "OFF")
    end

    local priorityLabels = {
        AUTO = "AUTO", BT = "BODY TOUGHNESS", FS = "FIST STRENGTH",
        PSY = "PSYCHIC POWER", MS = "MOVEMENT SPEED", JF = "JUMP FORCE",
    }
    RYU_STATE.questPriorityButton.Text = "PRIORIDADE: " .. (priorityLabels[RYU_STATE.SMART_TRAINING.QuestPriorityMode] or "AUTO")

    RYU_STATE.chainDropdown.Visible = false
    local roman = (RYU_STATE.CHAIN_ROMANS or {"I", "II", "III", "IV"})[RYU_STATE.selectedChainLevel] or "I"
    local chainReady = RYU_STATE.autoChainReadyCharacter == RYU_STATE.player.Character
        and RYU_STATE.autoChainReadyLevel == RYU_STATE.selectedChainLevel
    local chainHudState = RYU_STATE.autoAreaBTEnabled
        and (chainReady and "CHAIN CONFIRMADA" or "DETECTANDO CHAIN")
        or "AUTO AREA BT OFF"
    RYU_STATE.dashboardChainLabel.Text = chainHudState .. " • CHAIN " .. roman
    RYU_STATE.dashboardTaskLabel.Text = "CONTROLADOR: " .. tostring(RYU_STATE.AUTOMATION_MANAGER.GetOwner())
    refreshFooter()
end

-- The hunt worker runs independently of GUI callbacks; refresh its two indicators
-- on a short cadence so deaths, tier changes and automatic R activation stay visible.
task.spawn(function()
    while not RYU_STATE.cleaned do
        if RYU_STATE.autoHuntButton and RYU_STATE.autoHuntButton.Parent
            and RYU_STATE.rFixedFarmButton and RYU_STATE.rFixedFarmButton.Parent then
            local ok, err = pcall(refreshHuntToggleStates)
            if not ok then warn("[RYU HUD] Hunt toggle refresh error:", err) end
        end
        task.wait(0.20)
    end
end)

-- Minimize / restore: stable v20.8 card behavior; bubble is placed below the pointer.
RYU_STATE.minimizePointerPosition = nil
RYU_STATE.bubbleDragArmed = false
RYU_STATE.bubbleDragMoved = false
RYU_STATE.bubbleDragStart = nil
RYU_STATE.bubbleDragTarget = nil
RYU_STATE.bubbleDragRenderConnection = nil

local function getHudViewportSize()
    local camera = workspace.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(1280, 720)
end

local function clampBubbleCenter(center)
    local viewport = getHudViewportSize()
    local radiusX = RYU_STATE.bubble.AbsoluteSize.X * 0.5
    local radiusY = RYU_STATE.bubble.AbsoluteSize.Y * 0.5
    return Vector2.new(
        math.clamp(center.X, radiusX + 6, math.max(radiusX + 6, viewport.X - radiusX - 6)),
        math.clamp(center.Y, radiusY + 6, math.max(radiusY + 6, viewport.Y - radiusY - 6))
    )
end

local function clampWindowCenter(center)
    local viewport = getHudViewportSize()
    local halfWidth = math.min(RYU_STATE.window.AbsoluteSize.X * 0.5, math.max(1, viewport.X * 0.5 - 8))
    local halfHeight = math.min(RYU_STATE.window.AbsoluteSize.Y * 0.5, math.max(1, viewport.Y * 0.5 - 8))
    return Vector2.new(
        math.clamp(center.X, halfWidth + 8, math.max(halfWidth + 8, viewport.X - halfWidth - 8)),
        math.clamp(center.Y, halfHeight + 8, math.max(halfHeight + 8, viewport.Y - halfHeight - 8))
    )
end

keepConnection(RYU_STATE.minimizeButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        RYU_STATE.minimizePointerPosition = input.Position
    end
end))

keepConnection(RYU_STATE.minimizeButton.MouseButton1Click:Connect(function()
    local pointer = RYU_STATE.minimizePointerPosition
    RYU_STATE.minimizePointerPosition = nil
    if pointer then
        local radiusY = RYU_STATE.bubble.AbsoluteSize.Y * 0.5
        local target = clampBubbleCenter(Vector2.new(pointer.X, pointer.Y + radiusY + 12))
        RYU_STATE.bubble.Position = UDim2.fromOffset(target.X, target.Y)
    else
        local center = RYU_STATE.window.AbsolutePosition + (RYU_STATE.window.AbsoluteSize * 0.5)
        local target = clampBubbleCenter(center)
        RYU_STATE.bubble.Position = UDim2.fromOffset(target.X, target.Y)
    end

    RYU_STATE.uiTween(RYU_STATE.windowScale, {Scale = RYU_STATE.fitScale * 0.88}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.delay(0.19, function()
        if RYU_STATE.cleaned then return end
        RYU_STATE.window.Visible = false
        RYU_STATE.bubble.Visible = true
        RYU_STATE.bubbleScale.Scale = 0.72
        RYU_STATE.uiTween(RYU_STATE.bubbleScale, {Scale = 1}, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end)
end))

local function stopBubbleDragSmoothing(snapToTarget)
    if RYU_STATE.bubbleDragRenderConnection then
        RYU_STATE.bubbleDragRenderConnection:Disconnect()
        RYU_STATE.bubbleDragRenderConnection = nil
    end
    if snapToTarget and RYU_STATE.bubbleDragTarget then
        local target = clampBubbleCenter(RYU_STATE.bubbleDragTarget)
        RYU_STATE.bubble.Position = UDim2.fromOffset(target.X, target.Y)
    end
end

keepConnection(RYU_STATE.bubble.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    RYU_STATE.bubbleDragArmed = true
    RYU_STATE.bubbleDragMoved = false
    RYU_STATE.bubbleDragStart = input.Position
    local center = RYU_STATE.bubble.AbsolutePosition + (RYU_STATE.bubble.AbsoluteSize * 0.5)
    RYU_STATE.bubbleDragTarget = Vector2.new(center.X, center.Y)
end))

keepConnection(RYU_STATE.UserInputService.InputChanged:Connect(function(input)
    if not RYU_STATE.bubbleDragArmed then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end

    local delta = input.Position - RYU_STATE.bubbleDragStart
    if not RYU_STATE.bubbleDragMoved and delta.Magnitude < 6 then return end
    RYU_STATE.bubbleDragMoved = true
    local radiusY = RYU_STATE.bubble.AbsoluteSize.Y * 0.5
    RYU_STATE.bubbleDragTarget = clampBubbleCenter(Vector2.new(input.Position.X, input.Position.Y + radiusY + 12))

    if not RYU_STATE.bubbleDragRenderConnection then
        RYU_STATE.bubbleDragRenderConnection = RYU_STATE.RunService.RenderStepped:Connect(function(dt)
            if RYU_STATE.cleaned or not RYU_STATE.bubbleDragArmed or not RYU_STATE.bubble.Visible then
                stopBubbleDragSmoothing(false)
                return
            end
            local target = RYU_STATE.bubbleDragTarget
            if not target then return end
            local current = RYU_STATE.bubble.AbsolutePosition + (RYU_STATE.bubble.AbsoluteSize * 0.5)
            local alpha = 1 - math.exp(-22 * math.clamp(dt, 0, 0.1))
            local nextCenter = current:Lerp(target, alpha)
            RYU_STATE.bubble.Position = UDim2.fromOffset(nextCenter.X, nextCenter.Y)
        end)
    end
end))

keepConnection(RYU_STATE.UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    if not RYU_STATE.bubbleDragArmed then return end

    local shouldRestore = not RYU_STATE.bubbleDragMoved
    RYU_STATE.bubbleDragArmed = false
    stopBubbleDragSmoothing(true)
    RYU_STATE.bubbleDragMoved = false
    RYU_STATE.bubbleDragStart = nil
    RYU_STATE.bubbleDragTarget = nil

    if shouldRestore then
        local bubbleCenter = RYU_STATE.bubble.AbsolutePosition + (RYU_STATE.bubble.AbsoluteSize * 0.5)
        local windowHalfHeight = RYU_STATE.window.AbsoluteSize.Y * 0.5
        local radiusY = RYU_STATE.bubble.AbsoluteSize.Y * 0.5
        local targetCenter = clampWindowCenter(Vector2.new(
            bubbleCenter.X,
            bubbleCenter.Y + radiusY + windowHalfHeight + 12
        ))
        RYU_STATE.window.Position = UDim2.fromOffset(targetCenter.X, targetCenter.Y)
        RYU_STATE.bubble.Visible = false
        RYU_STATE.window.Visible = true
        RYU_STATE.windowScale.Scale = RYU_STATE.fitScale * 0.88
        RYU_STATE.uiTween(RYU_STATE.windowScale, {Scale = RYU_STATE.fitScale}, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    end
end))

RYU_STATE.switchPage("TREINO")

--// =====================================================================
--// DEBLOAT
--// =====================================================================

RYU_STATE.EFFECT_CLASSES = {
    ParticleEmitter = true,
    Trail = true,
    Beam = true,
    Smoke = true,
    Fire = true,
    Sparkles = true,
    BloomEffect = true,
    BlurEffect = true,
    ColorCorrectionEffect = true,
    DepthOfFieldEffect = true,
    SunRaysEffect = true,
    PointLight = true,
    SpotLight = true,
    SurfaceLight = true,
    Highlight = true,
    BillboardGui = true,
    SurfaceGui = true,
}

local function setSavedVisualProperty(instance, property, value)
    if not instance then return false end

    local okRead, originalValue = pcall(function()
        return instance[property]
    end)

    if not okRead then
        return false
    end

    local propertyMap = RYU_STATE.originalVisualProperties[instance]
    if not propertyMap then
        propertyMap = {}
        RYU_STATE.originalVisualProperties[instance] = propertyMap
    end

    if propertyMap[property] == nil then
        propertyMap[property] = originalValue
    end

    local okWrite = pcall(function()
        instance[property] = value
    end)

    return okWrite
end

local function setDebloatProperty(instance, property, value)
    return setSavedVisualProperty(instance, property, value)
end

local function optimizeInstance(instance)
    if RYU_STATE.cleaned
        or (not RYU_STATE.debloatEnabled and not RYU_STATE.blackoutDebloatEnabled)
        or not instance
        or (RYU_STATE.blackoutDebloatEnabled and RYU_STATE.renderDisabledByRyu) then
        return
    end

    local className = instance.ClassName

    if RYU_STATE.EFFECT_CLASSES[className] then
        local ok, current = pcall(function()
            return instance.Enabled
        end)

        if ok and current then
            local changed = setDebloatProperty(instance, "Enabled", false)
            if changed then
                RYU_STATE.disabledEffects += 1
            end
        end
    end

    if instance:IsA("BasePart") then
        local ok, current = pcall(function()
            return instance.CastShadow
        end)

        if ok and current then
            local changed = setDebloatProperty(instance, "CastShadow", false)
            if changed then
                RYU_STATE.disabledShadows += 1
            end
        end

        if RYU_STATE.blackoutDebloatEnabled then
            setSavedVisualProperty(instance, "LocalTransparencyModifier", 1)
        end
    elseif RYU_STATE.blackoutDebloatEnabled and (instance:IsA("Decal") or instance:IsA("Texture")) then
        setSavedVisualProperty(instance, "Transparency", 1)
    elseif RYU_STATE.blackoutDebloatEnabled and instance:IsA("Atmosphere") then
        setSavedVisualProperty(instance, "Density", 0)
        setSavedVisualProperty(instance, "Haze", 0)
        setSavedVisualProperty(instance, "Glare", 0)
    elseif RYU_STATE.blackoutDebloatEnabled and instance:IsA("Clouds") then
        setSavedVisualProperty(instance, "Cover", 0)
        setSavedVisualProperty(instance, "Density", 0)
    elseif RYU_STATE.blackoutDebloatEnabled and instance:IsA("Sky") then
        setSavedVisualProperty(instance, "CelestialBodiesShown", false)
        setSavedVisualProperty(instance, "StarCount", 0)
    elseif RYU_STATE.blackoutDebloatEnabled and (instance:IsA("SelectionBox") or instance:IsA("SelectionSphere")) then
        setSavedVisualProperty(instance, "Visible", false)
    end
end

local function applyEnvironmentDebloat()
    if not RYU_STATE.blackoutDebloatEnabled then return end

    setSavedVisualProperty(RYU_STATE.Lighting, "GlobalShadows", false)
    setSavedVisualProperty(RYU_STATE.Lighting, "EnvironmentDiffuseScale", 0)
    setSavedVisualProperty(RYU_STATE.Lighting, "EnvironmentSpecularScale", 0)
    setSavedVisualProperty(RYU_STATE.Lighting, "Brightness", 0)
    setSavedVisualProperty(RYU_STATE.Lighting, "Ambient", Color3.new(0, 0, 0))
    setSavedVisualProperty(RYU_STATE.Lighting, "OutdoorAmbient", Color3.new(0, 0, 0))
    setSavedVisualProperty(RYU_STATE.Lighting, "FogColor", Color3.new(0, 0, 0))
    setSavedVisualProperty(RYU_STATE.Lighting, "FogStart", 0)
    setSavedVisualProperty(RYU_STATE.Lighting, "FogEnd", 1)

    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        setSavedVisualProperty(terrain, "Decoration", false)
        setSavedVisualProperty(terrain, "WaterWaveSize", 0)
        setSavedVisualProperty(terrain, "WaterWaveSpeed", 0)
        setSavedVisualProperty(terrain, "WaterReflectance", 0)
        setSavedVisualProperty(terrain, "WaterTransparency", 1)
    end
end

-- DescendantAdded is queued instead of optimized synchronously, avoiding a burst
-- of property writes when StreamingEnabled inserts a large group of instances.
RYU_STATE.enqueueDebloatInstance = function(instance)
    if RYU_STATE.cleaned or not instance or RYU_STATE.debloatQueued[instance] then
        return
    end
    RYU_STATE.debloatQueued[instance] = true
    RYU_STATE.debloatQueueTail += 1
    RYU_STATE.debloatQueue[RYU_STATE.debloatQueueTail] = instance

    if RYU_STATE.debloatQueueRunning then return end
    RYU_STATE.debloatQueueRunning = true

    task.spawn(function()
        while not RYU_STATE.cleaned do
            local processed = 0
            local limit = math.max(1, RYU_STATE.CONFIG.DEBLOAT_BATCH_SIZE)

            while RYU_STATE.debloatQueueHead <= RYU_STATE.debloatQueueTail
                and processed < limit
                and not RYU_STATE.cleaned do

                local queued = RYU_STATE.debloatQueue[RYU_STATE.debloatQueueHead]
                RYU_STATE.debloatQueue[RYU_STATE.debloatQueueHead] = nil
                RYU_STATE.debloatQueueHead += 1

                if queued then
                    RYU_STATE.debloatQueued[queued] = nil
                    optimizeInstance(queued)
                end
                processed += 1
            end

            if processed == 0 then
                break
            end

            task.wait(RYU_STATE.CONFIG.DEBLOAT_BATCH_PAUSE)
        end

        table.clear(RYU_STATE.debloatQueue)
        RYU_STATE.debloatQueueHead = 1
        RYU_STATE.debloatQueueTail = 0
        RYU_STATE.debloatQueueRunning = false
    end)
end

local function scanRoot(root)
    local stack = root:GetChildren()
    local processed = 0

    while #stack > 0
        and not RYU_STATE.cleaned
        and (RYU_STATE.debloatEnabled or RYU_STATE.blackoutDebloatEnabled)
        and not (RYU_STATE.blackoutDebloatEnabled and RYU_STATE.renderDisabledByRyu) do
        local instance = stack[#stack]
        stack[#stack] = nil

        if instance and instance.Parent then
            optimizeInstance(instance)

            local ok, children = pcall(function()
                return instance:GetChildren()
            end)

            if ok then
                for _, child in ipairs(children) do
                    stack[#stack + 1] = child
                end
            end
        end

        processed += 1
        if processed % RYU_STATE.CONFIG.DEBLOAT_BATCH_SIZE == 0 then
            task.wait(RYU_STATE.CONFIG.DEBLOAT_BATCH_PAUSE)
        end
    end
end

local function startDebloat()
    if RYU_STATE.cleaned or (not RYU_STATE.debloatEnabled and not RYU_STATE.blackoutDebloatEnabled) then return end

    if RYU_STATE.blackoutDebloatEnabled then
        applyEnvironmentDebloat()
        if RYU_STATE.renderDisabledByRyu then
            disconnectList(RYU_STATE.debloatConnections)
            print("[RYU] 3D rendering is disabled; world scan is unnecessary.")
            return
        end
    else
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            setSavedVisualProperty(terrain, "Decoration", false)
        end
    end

    if #RYU_STATE.debloatConnections == 0 then
        keepConnection(workspace.DescendantAdded:Connect(RYU_STATE.enqueueDebloatInstance), RYU_STATE.debloatConnections)
        keepConnection(RYU_STATE.Lighting.DescendantAdded:Connect(RYU_STATE.enqueueDebloatInstance), RYU_STATE.debloatConnections)
    end

    if RYU_STATE.debloatScanRunning then
        RYU_STATE.debloatRescanRequested = true
        return
    end

    RYU_STATE.debloatScanRunning = true
    task.spawn(function()
        repeat
            RYU_STATE.debloatRescanRequested = false
            scanRoot(workspace)
            if RYU_STATE.cleaned then break end
            scanRoot(RYU_STATE.Lighting)
        until not RYU_STATE.debloatRescanRequested

        RYU_STATE.debloatScanRunning = false
        if not RYU_STATE.cleaned then
            print("[RYU] Debloat scan complete. Effects:", RYU_STATE.disabledEffects, "Shadows:", RYU_STATE.disabledShadows)
        end
    end)
end

local function setDebloatEnabled(state, persist)
    if RYU_STATE.cleaned then return end

    RYU_STATE.debloatEnabled = state == true
    RYU_STATE.CONFIG.DEBLOAT = RYU_STATE.debloatEnabled

    if RYU_STATE.debloatEnabled then
        startDebloat()
        setStatus("DEBLOAT ATIVADO", RYU_STATE.COLORS.Green)
    else
        if not RYU_STATE.blackoutDebloatEnabled then
            disconnectList(RYU_STATE.debloatConnections)
            task.spawn(function()
                while not RYU_STATE.cleaned
                    and (RYU_STATE.debloatScanRunning or RYU_STATE.debloatQueueRunning) do
                    task.wait(0.05)
                end

                if not RYU_STATE.cleaned
                    and not RYU_STATE.debloatEnabled
                    and not RYU_STATE.blackoutDebloatEnabled then
                    restoreOriginalVisualProperties()
                    RYU_STATE.disabledEffects = 0
                    RYU_STATE.disabledShadows = 0
                end
            end)
        end
        setStatus("DEBLOAT DESATIVADO • RESTAURANDO VISUAIS", RYU_STATE.COLORS.Sub)
    end

    if persist then
        updateAllToggles()
        saveSettings()
    end
end

local function setPerformanceMode(state, persist)
    if RYU_STATE.cleaned then return end

    local previousOverviewState = RYU_STATE.blackoutDebloatEnabled == true
    RYU_STATE.blackoutDebloatEnabled = state == true
    if previousOverviewState ~= RYU_STATE.blackoutDebloatEnabled
        and type(RYU_STATE.setOverviewMobCounterActive) == "function" then
        RYU_STATE.setOverviewMobCounterActive(RYU_STATE.blackoutDebloatEnabled)
    end

    if RYU_STATE.blackoutFrame then
        RYU_STATE.blackoutFrame.Visible = RYU_STATE.blackoutDebloatEnabled
    end
    if RYU_STATE.homePage then
        RYU_STATE.homePage.Visible = RYU_STATE.blackoutDebloatEnabled
    end
    if RYU_STATE.blackoutLogo then RYU_STATE.blackoutLogo.Visible = false end
    if RYU_STATE.blackoutModeLabel then RYU_STATE.blackoutModeLabel.Visible = false end

    if RYU_STATE.bottomGlow then
        RYU_STATE.bottomGlow.Visible = not RYU_STATE.blackoutDebloatEnabled
    end
    for _, particle in ipairs(RYU_STATE.uiAshParticles) do
        if particle.Frame then
            particle.Frame.Visible = not RYU_STATE.blackoutDebloatEnabled
        end
    end

    if RYU_STATE.updateOverviewAvailability then
        RYU_STATE.updateOverviewAvailability()
    end

    if RYU_STATE.blackoutDebloatEnabled then
        -- Leave the Overview on the black layer and minimize the editable panel.
        RYU_STATE.homePage.Visible = true
        RYU_STATE.window.Visible = false
        RYU_STATE.bubble.Visible = true
        applyEnvironmentDebloat()

        local ok, err = pcall(function()
            RYU_STATE.RunService:Set3dRenderingEnabled(false)
        end)

        RYU_STATE.renderDisabledByRyu = ok

        if ok then
            disconnectList(RYU_STATE.debloatConnections)
            print("[RYU] 3D rendering disabled. Scripts/UI remain active where the client permits.")
        else
            warn("[RYU] Set3dRenderingEnabled blocked; using local visual fallback:", err)
        end

        startDebloat()
        setStatus(
            RYU_STATE.renderDisabledByRyu and "MODO PRETO: 3D OFF + DEBLOAT" or "MODO PRETO: DEBLOAT LOCAL",
            RYU_STATE.COLORS.Green
        )
    else
        restore3DRendering()

        if RYU_STATE.activePage == "HOME" then
            RYU_STATE.switchPage("TREINO")
        end
        if RYU_STATE.homePage then RYU_STATE.homePage.Visible = false end
        if RYU_STATE.updateOverviewAvailability then
            RYU_STATE.updateOverviewAvailability()
        end

        task.spawn(function()
            restoreOriginalVisualProperties()
            if RYU_STATE.debloatEnabled then
                startDebloat()
            end
        end)

        setStatus("MODO PRETO DESATIVADO", RYU_STATE.COLORS.Sub)
    end

    if persist then
        updateAllToggles()
        saveSettings()
    end
end

if RYU_STATE.blackoutDebloatEnabled then
    setPerformanceMode(true, false)
elseif RYU_STATE.debloatEnabled then
    startDebloat()
end

--// =====================================================================
--// ANTI-AFK v21.28 - TARGETED VIRTUAL MOUSE INPUT + BACKGROUND SUPPORT
--// Uses mouse movement instead of F13 (which may not reset Roblox idle state).
--// All game-targeted virtual input routes remain usable while Roblox is minimized.
--// =====================================================================

RYU_STATE.antiAfkMetrics = {
    attempts = 0,
    inputRequests = 0,
    failedAttempts = 0,
    lastAttemptAt = 0,
    lastResult = "AGUARDANDO",
    lastRoute = "NONE",
    watchdogSerial = 0,
    pendingTrigger = nil,
}

RYU_STATE.setAntiAfkStatus = function(message, success)
    RYU_STATE.antiAfkMetrics.lastResult = tostring(message or "AGUARDANDO")
    if RYU_STATE.antiAfkStatusLabel and RYU_STATE.antiAfkStatusLabel.Parent then
        pcall(function()
            RYU_STATE.antiAfkStatusLabel.Text = "ANTI-AFK: " .. tostring(message or "AGUARDANDO")
            RYU_STATE.antiAfkStatusLabel.TextColor3 = success
                and RYU_STATE.COLORS.Green
                or RYU_STATE.COLORS.Sub
        end)
    end
end

local function getAntiAfkMousePosition()
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
    local position = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)

    -- Reuse the current in-game pointer when it is inside the viewport.
    local mouseOk, mousePosition = pcall(function()
        return RYU_STATE.UserInputService:GetMouseLocation()
    end)
    if mouseOk and typeof(mousePosition) == "Vector2"
        and mousePosition.X >= 8 and mousePosition.Y >= 8
        and mousePosition.X <= viewport.X - 8 and mousePosition.Y <= viewport.Y - 8 then
        position = mousePosition
    end

    return Vector2.new(
        math.floor(math.clamp(position.X, 8, math.max(8, viewport.X - 8))),
        math.floor(math.clamp(position.Y, 8, math.max(8, viewport.Y - 8)))
    )
end

local function tryModernVirtualInputMouseMove(position)
    local virtualInput = RYU_STATE.antiAfkVirtualInput
    if not virtualInput then
        local createOk, created = pcall(function()
            return RYU_STATE.UserInputService:CreateVirtualInput()
        end)
        if createOk and created then
            virtualInput = created
            RYU_STATE.antiAfkVirtualInput = created
        end
    end
    if not virtualInput then
        return false, "VIRTUALINPUT UNAVAILABLE"
    end

    local movedOut = pcall(function()
        virtualInput:SendMousePosition(position + Vector2.new(2, 0))
    end)
    if not movedOut then
        return false, "VIRTUALINPUT MOVE REJECTED"
    end

    task.wait(0.035)
    local movedBack = pcall(function()
        virtualInput:SendMousePosition(position)
    end)
    if movedBack then
        return true, "VIRTUALINPUT MOUSE MOVE"
    end
    return false, "VIRTUALINPUT RETURN FAILED"
end

local function tryVirtualInputManagerMouseMove(position)
    local serviceOk, virtualInputManager = pcall(function()
        return game:GetService("VirtualInputManager")
    end)
    if not serviceOk or not virtualInputManager then
        return false, "VIM UNAVAILABLE"
    end

    local x = math.floor(position.X)
    local y = math.floor(position.Y)
    local firstOk = pcall(function()
        virtualInputManager:SendMouseMoveEvent(x + 2, y, game)
    end)
    if not firstOk then
        return false, "VIM MOUSE MOVE REJECTED"
    end

    task.wait(0.035)
    local secondOk = pcall(function()
        virtualInputManager:SendMouseMoveEvent(x, y, game)
    end)
    if secondOk then
        return true, "VIM MOUSE MOVE"
    end
    return false, "VIM MOUSE RETURN FAILED"
end

local function tryVirtualUserMouseMove(position)
    local virtualUser = RYU_STATE.VirtualUser
    if not virtualUser then
        return false, "VIRTUALUSER UNAVAILABLE"
    end

    pcall(function()
        virtualUser:CaptureController()
    end)

    local camera = workspace.CurrentCamera
    local cameraCFrame = camera and camera.CFrame or CFrame.new()
    local movedOut = pcall(function()
        virtualUser:MoveMouse(position + Vector2.new(2, 0), cameraCFrame)
    end)
    if not movedOut then
        return false, "VIRTUALUSER MOVE REJECTED"
    end

    task.wait(0.035)
    local movedBack = pcall(function()
        virtualUser:MoveMouse(position, cameraCFrame)
    end)
    if movedBack then
        return true, "VIRTUALUSER MOUSE MOVE"
    end
    return false, "VIRTUALUSER RETURN FAILED"
end

local function tryVirtualUserRightClick(position)
    local virtualUser = RYU_STATE.VirtualUser
    if not virtualUser then
        return false, "VIRTUALUSER UNAVAILABLE"
    end

    pcall(function()
        virtualUser:CaptureController()
    end)

    local camera = workspace.CurrentCamera
    local cameraCFrame = camera and camera.CFrame or CFrame.new()
    local downOk = pcall(function()
        virtualUser:Button2Down(position, cameraCFrame)
    end)
    if not downOk then
        return false, "VIRTUALUSER BUTTON2 DOWN FAILED"
    end

    task.wait(0.06)
    local upOk = pcall(function()
        virtualUser:Button2Up(position, cameraCFrame)
    end)
    if not upOk then
        -- Always try to release the virtual button, including after an error.
        pcall(function()
            virtualUser:Button2Up(position, cameraCFrame)
        end)
        return false, "VIRTUALUSER BUTTON2 UP FAILED"
    end
    return true, "VIRTUALUSER RIGHT CLICK"
end

local function tryExecutorMouseMove(position, isForeground)
    if not isForeground or type(RYU_STATE.mouseMoveRel) ~= "function" then
        return false, "EXECUTOR MOUSE MOVE SKIPPED"
    end

    local firstOk = pcall(RYU_STATE.mouseMoveRel, 2, 0)
    if not firstOk then
        return false, "EXECUTOR MOUSE MOVE FAILED"
    end
    task.wait(0.035)
    local secondOk = pcall(RYU_STATE.mouseMoveRel, -2, 0)
    if secondOk then
        return true, "EXECUTOR MOUSE MOVE"
    end
    return false, "EXECUTOR MOUSE RETURN FAILED"
end

local sendAntiAfkInput
sendAntiAfkInput = function(idleTime, trigger)
    if RYU_STATE.cleaned or not RYU_STATE.antiAfkEnabled then
        return
    end

    if RYU_STATE.antiAfkBusy then
        RYU_STATE.antiAfkMetrics.pendingTrigger = {
            IdleTime = tonumber(idleTime) or 0,
            Trigger = tostring(trigger or "Queued"),
        }
        return
    end

    local now = os.clock()
    if now - (RYU_STATE.antiAfkMetrics.lastAttemptAt or 0) < 4 then
        return
    end

    RYU_STATE.antiAfkBusy = true
    RYU_STATE.antiAfkMetrics.lastAttemptAt = now
    RYU_STATE.antiAfkMetrics.attempts += 1

    task.spawn(function()
        local workerOk, workerError = pcall(function()
            local focusKnown = type(RYU_STATE.isRbxActive) == "function"
            local isForeground = false
            if focusKnown then
                local focusOk, focusResult = pcall(RYU_STATE.isRbxActive)
                isForeground = focusOk and focusResult == true
            end
            local focusLabel = isForeground and "FOREGROUND"
                or (focusKnown and "BACKGROUND/MINIMIZED" or "FOCUS API AUSENTE")

            local position = getAntiAfkMousePosition()
            local inputSent = false
            local route = "NONE"
            local attempts = {
                function() return tryModernVirtualInputMouseMove(position) end,
                function() return tryVirtualInputManagerMouseMove(position) end,
                function() return tryVirtualUserMouseMove(position) end,
                function() return tryVirtualUserRightClick(position) end,
                function() return tryExecutorMouseMove(position, isForeground) end,
            }

            -- Game-targeted routes are attempted regardless of window focus.
            -- Only the executor mouse API is restricted to the foreground window.
            for _, attempt in ipairs(attempts) do
                if RYU_STATE.cleaned or not RYU_STATE.antiAfkEnabled then break end
                local ok, sent, method = pcall(attempt)
                if ok and sent then
                    inputSent = true
                    route = tostring(method or "VIRTUAL INPUT")
                    break
                end
            end

            RYU_STATE.antiAfkMetrics.lastRoute = route
            if inputSent then
                RYU_STATE.antiAfkMetrics.inputRequests += 1
                RYU_STATE.setAntiAfkStatus("INPUT ENVIADO • " .. route .. " • " .. focusLabel, true)
            else
                RYU_STATE.antiAfkMetrics.failedAttempts += 1
                RYU_STATE.setAntiAfkStatus("FALHA • " .. focusLabel .. " • " .. tostring(route), false)
            end

            print(string.format(
                "[RYU] Anti-AFK #%d | trigger=%s | idle=%.0fs | focus=%s | route=%s | request=%s",
                RYU_STATE.antiAfkMetrics.attempts,
                tostring(trigger or "Idled"),
                tonumber(idleTime) or 0,
                focusLabel,
                route,
                inputSent and "SENT" or "FAILED"
            ))
        end)

        if not workerOk then
            RYU_STATE.antiAfkMetrics.failedAttempts += 1
            RYU_STATE.setAntiAfkStatus("ERRO • " .. tostring(workerError), false)
            warn("[RYU] Anti-AFK worker error:", workerError)
        end

        RYU_STATE.antiAfkBusy = false

        local pending = RYU_STATE.antiAfkMetrics.pendingTrigger
        RYU_STATE.antiAfkMetrics.pendingTrigger = nil
        if pending and not RYU_STATE.cleaned and RYU_STATE.antiAfkEnabled then
            task.delay(0.35, function()
                sendAntiAfkInput(pending.IdleTime, pending.Trigger)
            end)
        end
    end)
end

local function startAntiAfk()
    if RYU_STATE.cleaned or not RYU_STATE.antiAfkEnabled then
        return
    end

    if not RYU_STATE.antiAfkConnection then
        RYU_STATE.antiAfkConnection = RYU_STATE.player.Idled:Connect(function(idleTime)
            sendAntiAfkInput(idleTime, "Player.Idled")
        end)
    end

    RYU_STATE.antiAfkMetrics.watchdogSerial += 1
    local watchdogToken = RYU_STATE.antiAfkMetrics.watchdogSerial
    local interval = math.clamp(tonumber(RYU_STATE.CONFIG.ANTI_AFK_INTERVAL) or 25, 20, 30)

    task.spawn(function()
        local nextAttemptAt = os.clock() + interval
        while not RYU_STATE.cleaned
            and RYU_STATE.antiAfkEnabled
            and watchdogToken == RYU_STATE.antiAfkMetrics.watchdogSerial do

            local remaining = nextAttemptAt - os.clock()
            if remaining > 0 then
                task.wait(math.min(1, remaining))
            else
                sendAntiAfkInput(0, "Watchdog " .. tostring(interval) .. "s")
                nextAttemptAt = os.clock() + interval
            end
        end
    end)

    RYU_STATE.setAntiAfkStatus(
        "ARMADO • MOUSE VIRTUAL + IDLED • " .. tostring(interval) .. "s",
        true
    )
    print("[RYU] Anti-AFK v21.28 enabled. Targeted virtual mouse routes; interval:", interval)
end

local function stopAntiAfk()
    RYU_STATE.antiAfkMetrics.watchdogSerial += 1
    RYU_STATE.antiAfkMetrics.pendingTrigger = nil

    if RYU_STATE.antiAfkConnection then
        pcall(function()
            RYU_STATE.antiAfkConnection:Disconnect()
        end)
        RYU_STATE.antiAfkConnection = nil
    end

    RYU_STATE.setAntiAfkStatus("DESATIVADO", false)
    print("[RYU] Anti-AFK v21.28 disabled.")
end

if RYU_STATE.antiAfkEnabled then
    startAntiAfk()
else
    RYU_STATE.setAntiAfkStatus("DESATIVADO", false)
end

-- Track server teleports initiated by the game/platform. The hub has no
-- TeleportService call of its own; this event identifies external transitions.
pcall(function()
    local teleportSignal = RYU_STATE.player.OnTeleport
    if teleportSignal then
        keepConnection(teleportSignal:Connect(function(state, placeId, spawnName)
            local stateText = tostring(state)
            print(string.format(
                "[RYU] Player.OnTeleport | state=%s | placeId=%s | spawn=%s",
                stateText,
                tostring(placeId),
                tostring(spawnName)
            ))
            if stateText:find("RequestedFromServer") or stateText:find("Started")
                or stateText:find("WaitingForServer") or stateText:find("InProgress") then
                RYU_STATE.setAntiAfkStatus("TELEPORTE INICIADO PELO JOGO/PLATAFORMA", false)
            elseif stateText:find("Failed") then
                RYU_STATE.setAntiAfkStatus("TELEPORTE FALHOU • VER CONSOLE", false)
            end
        end))
    end
end)

--// AUTO INVISIBLE
--// Presses T once per character spawn while enabled.
--// =====================================================================

local function scheduleAutoInvisible(character, humanoid)
    if RYU_STATE.cleaned or not RYU_STATE.autoInvisibleEnabled then return end
    if RYU_STATE.invisibleCharacterDone == character then return end

    RYU_STATE.invisibleScheduleSerial += 1
    local serial = RYU_STATE.invisibleScheduleSerial

    task.delay(RYU_STATE.CONFIG.AUTO_INVISIBLE_DELAY, function()
        if RYU_STATE.cleaned
            or not RYU_STATE.autoInvisibleEnabled
            or serial ~= RYU_STATE.invisibleScheduleSerial
            or RYU_STATE.player.Character ~= character
            or not humanoid
            or humanoid.Health <= 0 then
            return
        end

        local active = true
        if type(RYU_STATE.isRbxActive) == "function" then
            local ok, result = pcall(RYU_STATE.isRbxActive)
            active = ok and result == true
        end

        if not active then
            warn("[RYU] Auto Invisible skipped: Roblox is not the foreground window.")
            return
        end

        if type(RYU_STATE.keyPress) ~= "function" or type(keyRelease) ~= "function" then
            warn("[RYU] Auto Invisible unavailable: Real keypress/keyrelease APIs missing.")
            return
        end

        local pressOk = pcall(RYU_STATE.keyPress, 0x54)
        task.wait(RYU_STATE.CONFIG.AUTO_INVISIBLE_KEY_HOLD)
        local releaseOk = pcall(keyRelease, 0x54)

        if pressOk and releaseOk then
            RYU_STATE.invisibleCharacterDone = character
            setStatus("AUTO INVISIBLE: T PRESSED", RYU_STATE.COLORS.Green)
            print("[RYU] Auto Invisible: T pressed.")
        else
            warn("[RYU] Auto Invisible key input failed.")
        end
    end)
end

--// =====================================================================
--// TOOL DETECTION / EQUIP
--// =====================================================================

local function getEquippedToolName(character)
    if not character then return nil end

    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then
            return child.Name
        end
    end

    return nil
end

local function findToolByName(character, toolName)
    if not toolName then return nil end

    if character then
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") and child.Name == toolName then
                return child
            end
        end
    end

    local backpack = RYU_STATE.player:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, child in ipairs(backpack:GetChildren()) do
            if child:IsA("Tool") and child.Name == toolName then
                return child
            end
        end
    end

    return nil
end

local function equipSavedTool(character, toolName)
    if not RYU_STATE.autoEquipEnabled or not toolName then
        return false
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false end

    local deadline = os.clock() + 10

    while not RYU_STATE.cleaned
        and RYU_STATE.autoEquipEnabled
        and RYU_STATE.player.Character == character
        and humanoid.Health > 0
        and os.clock() < deadline do

        local tool = findToolByName(character, toolName)

        if tool then
            local ok = pcall(function()
                humanoid:EquipTool(tool)
            end)

            if ok then
                task.wait(RYU_STATE.CONFIG.TOOL_EQUIP_SETTLE_DELAY)
                if tool.Parent == character then
                    RYU_STATE.lastEquippedToolName = toolName
                    return true
                end
            end
        end

        task.wait(0.25)
    end

    return false
end

--// =====================================================================
--// AUTO EQUIP CHAIN I-IV
--// BTWeight e localizado pelo nome exato e equipado diretamente com Humanoid:EquipTool.
--// =====================================================================

RYU_STATE.CHAIN_ROMANS = {"I", "II", "III", "IV"}

local function getChainLevelFromText(value)
    if type(value) ~= "string" or value == "" then
        return nil
    end

    -- SPTS labels are plural: "Chains I", "Chains II", etc.
    -- Normalize whitespace/Unicode, then match a complete label token so
    -- Chain I can never be confused with Chain II/III/IV.
    local text = string.lower(value)
        :gsub("Ⅳ", "iv")
        :gsub("Ⅲ", "iii")
        :gsub("Ⅱ", "ii")
        :gsub("Ⅰ", "i")
        :gsub("[%c]", " ")
        :gsub("%s+", " ")
        :gsub("^%s+", "")
        :gsub("%s+$", "")

    local function containsWholeLabel(label)
        local first = 1
        while true do
            local a, b = text:find(label, first, true)
            if not a then
                return false
            end

            local before = a > 1 and text:sub(a - 1, a - 1) or ""
            local after = b < #text and text:sub(b + 1, b + 1) or ""
            local beforeIsWord = before ~= "" and before:match("[%w]") ~= nil
            local afterIsWord = after ~= "" and after:match("[%w]") ~= nil

            if not beforeIsWord and not afterIsWord then
                return true
            end

            first = b + 1
        end
    end

    for level = 4, 1, -1 do
        local roman = string.lower(RYU_STATE.CHAIN_ROMANS[level])
        local labels = {
            "chains " .. roman,
            "chain " .. roman,
            "chains" .. roman,
            "chain" .. roman,
            "chains " .. tostring(level),
            "chain " .. tostring(level),
            "chains" .. tostring(level),
            "chain" .. tostring(level),
        }

        for _, label in ipairs(labels) do
            if containsWholeLabel(label) then
                return level
            end
        end
    end

    -- Exact compact instance names, e.g. ChainsIButton / Chain3Option.
    local compact = text:gsub("[^%w]", "")
    local compactNames = {
        chainsi = 1, chaini = 1, chains1 = 1, chain1 = 1,
        chainsii = 2, chainii = 2, chains2 = 2, chain2 = 2,
        chainsiii = 3, chainiii = 3, chains3 = 3, chain3 = 3,
        chainsiv = 4, chainiv = 4, chains4 = 4, chain4 = 4,
    }

    if compactNames[compact] then
        return compactNames[compact]
    end

    for name, level in pairs(compactNames) do
        if compact:sub(1, #name) == name then
            local suffix = compact:sub(#name + 1)
            if suffix == "button" or suffix == "option" or suffix == "item"
                or suffix == "slot" or suffix == "entry" or suffix == "select" then
                return level
            end
        end
    end

    return nil
end

local function getDirectChainLevelFromGuiObject(object)
    if not object then
        return nil
    end

    -- Never parse every descendant as one string: a parent panel containing
    -- all four options would always resolve to the first/highest Roman label.
    local ownName = object.Name or ""
    local level = getChainLevelFromText(ownName)
    if level then
        return level
    end

    if object:IsA("TextButton") or object:IsA("TextLabel") or object:IsA("TextBox") then
        level = getChainLevelFromText(object.Text or "")
        if level then
            return level
        end
    end

    -- SPTS uses a button with a direct child TextLabel for the visible
    -- captions "Chains I" through "Chains IV".
    for _, child in ipairs(object:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") or child:IsA("TextBox") then
            level = getChainLevelFromText(child.Text or "")
            if level then
                return level
            end
        end
    end

    return nil
end

local function isGuiVisible(object)
    if not object or not object:IsA("GuiObject") then
        return false
    end

    local current = object
    while current do
        if current:IsA("GuiObject") and not current.Visible then
            return false
        end
        if current:IsA("LayerCollector") and not current.Enabled then
            return false
        end
        current = current.Parent
    end

    local ok, size = pcall(function()
        return object.AbsoluteSize
    end)

    return ok and size.X > 0 and size.Y > 0
end

local function isGuiTreeVisible(object)
    if not object or not object:IsA("GuiObject") then
        return false
    end

    local current = object
    while current do
        if current:IsA("GuiObject") and not current.Visible then
            return false
        end
        if current:IsA("LayerCollector") and not current.Enabled then
            return false
        end
        current = current.Parent
    end

    return true
end


-- SPTS 1.21: Body Chain e Dumbbell precisam de 2s entre familias de treino.
local function waitForBodyToolSwitch(nextFamily, character)
    local state = RYU_STATE.BODY_TOOL_SWITCH
    local previous = state and state.LastFamily
    if not previous or previous == nextFamily then return true end

    local remaining = (tonumber(state.Delay) or 2.0)
        - (os.clock() - (tonumber(state.LastAt) or 0))
    while remaining > 0 do
        if RYU_STATE.cleaned or RYU_STATE.player.Character ~= character then return false end
        if nextFamily == "CHAIN" and not RYU_STATE.autoEquipChainEnabled then return false end
        if nextFamily == "DUMBBELL" and not RYU_STATE.autoDumbbellEnabled then return false end
        task.wait(math.min(0.10, remaining))
        remaining = (tonumber(state.Delay) or 2.0)
            - (os.clock() - (tonumber(state.LastAt) or 0))
    end
    return true
end

local function markBodyToolFamily(family)
    RYU_STATE.BODY_TOOL_SWITCH.LastFamily = family
    RYU_STATE.BODY_TOOL_SWITCH.LastAt = os.clock()
end

-- Short-lived hierarchy snapshots avoid rebuilding large descendant arrays
-- for each stat/quest lookup. Instance properties (Text/Value) are still read live.
RYU_STATE.descendantSnapshotCache = setmetatable({}, {__mode = "k"})
RYU_STATE.getCachedDescendants = function(root, ttl)
    if not root then return {} end

    local now = os.clock()
    local cache = RYU_STATE.descendantSnapshotCache[root]
    local maxAge = math.max(0.05, tonumber(ttl) or 0.5)
    if cache and cache.Items and now - cache.At <= maxAge then
        return cache.Items
    end

    local ok, descendants = pcall(function()
        return root:GetDescendants()
    end)
    if not ok or type(descendants) ~= "table" then
        return {}
    end

    RYU_STATE.descendantSnapshotCache[root] = {At = now, Items = descendants}
    return descendants
end

local function collectGuiText(object)
    local parts = {object.Name or ""}

    if object:IsA("TextButton") or object:IsA("TextLabel") or object:IsA("TextBox") then
        table.insert(parts, object.Text or "")
    end

    for _, descendant in ipairs(RYU_STATE.getCachedDescendants(object, 0.20)) do
        if descendant:IsA("GuiObject") then
            table.insert(parts, descendant.Name or "")
        end
        if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
            table.insert(parts, descendant.Text or "")
        end
    end

    return table.concat(parts, " ")
end

local function getAncestorGuiText(object, root)
    local parts = {}
    local current = object.Parent

    while current and current ~= root do
        table.insert(parts, current.Name or "")
        if current:IsA("TextButton") or current:IsA("TextLabel") or current:IsA("TextBox") then
            table.insert(parts, current.Text or "")
        end
        current = current.Parent
    end

    table.insert(parts, collectGuiText(object))
    return table.concat(parts, " ")
end

local function getGameGuiRoots()
    local roots = {}
    local okPlayerGui, playerGui = pcall(function()
        return RYU_STATE.player:FindFirstChildOfClass("PlayerGui")
    end)

    if okPlayerGui and playerGui then
        table.insert(roots, playerGui)
    end

    local okCoreGui, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)

    if okCoreGui and coreGui then
        table.insert(roots, coreGui)
    end

    return roots
end

--// Detecta somente o prompt nativo de conexao do Roblox e seu botao de retry.
local function findReconnectActionButton()
    local coreGui
    local ok = pcall(function()
        coreGui = game:GetService("CoreGui")
    end)
    if not ok or not coreGui then return nil, nil end

    local promptGui = coreGui:FindFirstChild("RobloxPromptGui")
    local overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
    if not overlay or not overlay:IsA("GuiObject") or not isGuiTreeVisible(overlay) then
        return nil, nil
    end

    local context = string.lower(collectGuiText(overlay))
    local isConnectionPrompt = context:find("disconnect", 1, true)
        or context:find("connection", 1, true)
        or context:find("reconnect", 1, true)
        or context:find("desconect", 1, true)
        or context:find("conex", 1, true)
    if not isConnectionPrompt then return nil, context end

    for _, item in ipairs(RYU_STATE.getCachedDescendants(overlay, 0.20)) do
        if (item:IsA("TextButton") or item:IsA("ImageButton")) and isGuiVisible(item) then
            local text = string.lower(collectGuiText(item))
            local name = string.lower(item.Name or "")
            local retry = text:find("reconnect", 1, true)
                or text:find("reconectar", 1, true)
                or text:find("try again", 1, true)
                or text:find("tentar novamente", 1, true)
                or text:find("retry", 1, true)
                or name:find("reconnect", 1, true)
                or name:find("reconectar", 1, true)
            local leave = text:find("leave", 1, true)
                or text:find("sair", 1, true)
                or text:find("cancel", 1, true)
                or text:find("cancelar", 1, true)

            local active, interactable = true, true
            pcall(function() active = item.Active end)
            pcall(function() interactable = item.Interactable end)
            if retry and not leave and active and interactable then
                return item, text
            end
        end
    end
    return nil, context
end

local function activateReconnectButton(button)
    if not button or not button.Parent then return false, "botao removido" end

    if type(RYU_STATE.fireSignal) == "function" then
        for _, signalName in ipairs({"Activated", "MouseButton1Click"}) do
            local okSignal, signal = pcall(function() return button[signalName] end)
            if okSignal and signal then
                local fired = pcall(RYU_STATE.fireSignal, signal)
                if fired then return true, "firesignal/" .. signalName end
            end
        end
    end

    local okActivate, err = pcall(function() button:Activate() end)
    if okActivate then return true, "GuiButton:Activate" end
    return false, tostring(err)
end

--// Chain picker can be rendered as a BillboardGui/SurfaceGui attached to
--// the BT-area world model instead of living under PlayerGui. Cache those
--// roots once, and track newly-created world GUIs without rescanning the
--// entire Workspace on every poll.
RYU_STATE.chainWorldGuiCache = {}
RYU_STATE.chainWorldGuiCacheBuilt = false
RYU_STATE.chainWorldGuiCacheBuilding = false

keepConnection(workspace.DescendantAdded:Connect(function(instance)
    if instance:IsA("BillboardGui") or instance:IsA("SurfaceGui") then
        RYU_STATE.chainWorldGuiCache[instance] = true
    end
end))

local function buildChainWorldGuiCache()
    if RYU_STATE.chainWorldGuiCacheBuilt or RYU_STATE.chainWorldGuiCacheBuilding then
        return
    end

    RYU_STATE.chainWorldGuiCacheBuilding = true

    local ok, descendants = pcall(function()
        return workspace:GetDescendants()
    end)

    if ok and type(descendants) == "table" then
        for index, instance in ipairs(descendants) do
            if instance:IsA("BillboardGui") or instance:IsA("SurfaceGui") then
                RYU_STATE.chainWorldGuiCache[instance] = true
            end

            -- Yield in batches: the Workspace tree is traversed once only.
            if index % 700 == 0 then
                task.wait()
                if RYU_STATE.cleaned then break end
            end
        end
    else
        warn("[RYU] Could not enumerate world GUI roots; PlayerGui/CoreGui scanning remains enabled.")
    end

    RYU_STATE.chainWorldGuiCacheBuilding = false
    RYU_STATE.chainWorldGuiCacheBuilt = true
end

-- Start the one-time world GUI index before a respawn needs the Chain picker.
task.defer(buildChainWorldGuiCache)

local function getChainGuiRoots()
    local roots = getGameGuiRoots()

    if not RYU_STATE.chainWorldGuiCacheBuilt and not RYU_STATE.chainWorldGuiCacheBuilding then
        task.spawn(buildChainWorldGuiCache)
    end

    for instance in pairs(RYU_STATE.chainWorldGuiCache) do
        if instance and instance.Parent then
            table.insert(roots, instance)
        else
            RYU_STATE.chainWorldGuiCache[instance] = nil
        end
    end

    return roots
end

local function getQuestGuiRoots()
    local ok, playerGui = pcall(function()
        return RYU_STATE.player:FindFirstChildOfClass("PlayerGui")
    end)

    if ok and playerGui then
        return {playerGui}
    end

    return {}
end

local function isRYUOwnedChainGuiObject(object)
    if not object then return false end

    if RYU_STATE.gui and object:IsDescendantOf(RYU_STATE.gui) then
        return true
    end
    if RYU_STATE.blackoutGui and object:IsDescendantOf(RYU_STATE.blackoutGui) then
        return true
    end

    return false
end

local function collectChainMenuTargets()
    local targets = {}

    for _, root in ipairs(getChainGuiRoots()) do
        local descendants = RYU_STATE.getCachedDescendants(root, 0.12)

        -- Pass 1: accept only real game buttons, never controls/text from RYU.
        for _, object in ipairs(descendants) do
            if object:IsA("GuiButton")
                and not isRYUOwnedChainGuiObject(object)
                and isGuiVisible(object) then

                local level = getDirectChainLevelFromGuiObject(object)
                if level and not targets[level] then
                    targets[level] = object
                end
            end
        end

        -- Pass 2: resolve a caption only when it belongs to a real clickable
        -- ancestor. A standalone TextLabel (such as the Overview BT status)
        -- is information, not a selectable Chain option.
        for _, object in ipairs(descendants) do
            if object:IsA("TextLabel")
                and not isRYUOwnedChainGuiObject(object)
                and isGuiVisible(object) then

                local level = getChainLevelFromText(object.Text or "")
                if level and not targets[level] then
                    local target = nil
                    local parent = object.Parent

                    while parent and parent ~= root do
                        if parent:IsA("GuiButton")
                            and not isRYUOwnedChainGuiObject(parent)
                            and isGuiVisible(parent) then
                            target = parent
                            break
                        end
                        parent = parent.Parent
                    end

                    if target then
                        targets[level] = target
                    end
                end
            end
        end
    end

    return targets
end

local function findChainMenuTarget(level)
    level = math.clamp(tonumber(level) or 1, 1, 4)
    local targets = collectChainMenuTargets()
    return targets[level]
end

local function scanChainMenuState(level)
    level = math.clamp(tonumber(level) or 1, 1, 4)

    -- One GUI traversal per poll discovers all four options. The previous
    -- implementation rescanned the complete GUI tree once per Chain level.
    local targets = collectChainMenuTargets()
    local target = targets[level]

    if target then
        return {
            IsOpen = true,
            Target = target,
            Targets = targets,
            Container = target.Parent,
            Source = "EXACT_SPTS_CHAINS_LABEL",
        }
    end

    for otherLevel = 1, 4 do
        if otherLevel ~= level and targets[otherLevel] then
            return {
                IsOpen = true,
                Target = nil,
                Targets = targets,
                Container = targets[otherLevel].Parent,
                Source = "EXACT_SPTS_CHAIN_PICKER_OTHER_OPTION",
            }
        end
    end

    return {
        IsOpen = false,
        Target = nil,
        Targets = targets,
        Container = nil,
        Source = nil,
    }
end

--// DETECCAO DO HUD DE CHAINS E SELECAO DIRETA DO BOTAO
--// O equipamento de BTWeight abre o seletor; firesignal permite acionar o botao
--// sem simular teclado/mouse fisico quando o executor oferece essa API.
RYU_STATE.robloxWindowFocused = true
pcall(function()
    keepConnection(RYU_STATE.UserInputService.WindowFocused:Connect(function()
        RYU_STATE.robloxWindowFocused = true
    end))
    keepConnection(RYU_STATE.UserInputService.WindowFocusReleased:Connect(function()
        RYU_STATE.robloxWindowFocused = false
    end))
end)

local function isRobloxWindowActive()
    if type(RYU_STATE.isRbxActive) == "function" then
        local ok, active = pcall(RYU_STATE.isRbxActive)
        if ok and type(active) == "boolean" then
            -- A real false from isrbxactive must override stale WindowFocused state.
            RYU_STATE.robloxWindowFocused = active
            return active
        end
    end
    return RYU_STATE.robloxWindowFocused == true
end

local function waitForKeyInputEvent(enumKeyCode, baseline, timeout)
    if not enumKeyCode then return false end
    local deadline = os.clock() + math.max(0.03, tonumber(timeout) or 0.16)
    repeat
        if (RYU_STATE.keyInputSerial[enumKeyCode] or 0) > baseline then
            return true
        end
        task.wait(0.015)
    until os.clock() >= deadline
    return false
end

local function sendRobloxKeyInput(keyCode, enumKeyCode, virtualUserCode, holdSeconds)
    local hold = math.max(0.035, tonumber(holdSeconds) or 0.06)

    local function baseline()
        return enumKeyCode and (RYU_STATE.keyInputSerial[enumKeyCode] or 0) or 0
    end

    local function confirm(before, method)
        if not enumKeyCode or waitForKeyInputEvent(enumKeyCode, before, 0.16) then
            return true, method .. " • InputBegan confirmado"
        end
        return false, method .. " • executor aceitou, mas InputBegan nao chegou ao Roblox"
    end

    -- Use real OS keyboard APIs only while the Roblox window is truly active.
    if isRobloxWindowActive() then
        if type(RYU_STATE.keyPress) == "function" and type(keyRelease) == "function" then
            local before = baseline()
            local downOk, downResult = pcall(RYU_STATE.keyPress, keyCode)
            if downOk and downResult ~= false then
                task.wait(hold)
                local upOk, upResult = pcall(keyRelease, keyCode)
                pcall(keyRelease, keyCode)
                if upOk and upResult ~= false then
                    local confirmed, reason = confirm(before, "Real keypress/keyrelease")
                    if confirmed then return true, reason end
                end
            end
        end

        if type(RYU_STATE.keyClick) == "function" then
            local before = baseline()
            local clickOk, clickResult = pcall(RYU_STATE.keyClick, keyCode)
            if clickOk and clickResult ~= false then
                local confirmed, reason = confirm(before, "Real keyClick")
                if confirmed then return true, reason end
            end
        end
    end

    -- Background-capable executor paths are attempted and verified one by one.
    if virtualUserCode then
        local before = baseline()
        if sendVirtualUserKey(virtualUserCode, hold) then
            local confirmed, reason = confirm(before, "VirtualUser")
            if confirmed then return true, reason end
        end
    end

    if enumKeyCode then
        local virtualOk, virtualInputManager = pcall(function()
            return game:GetService("VirtualInputManager")
        end)
        if virtualOk and virtualInputManager then
            local before = baseline()
            local downOk = pcall(function()
                virtualInputManager:SendKeyEvent(true, enumKeyCode, false, game)
            end)
            if downOk then
                task.wait(hold)
                local upOk = pcall(function()
                    virtualInputManager:SendKeyEvent(false, enumKeyCode, false, game)
                end)
                if upOk then
                    local confirmed, reason = confirm(before, "VirtualInputManager")
                    if confirmed then return true, reason end
                end
            end
        end
    end

    return false, isRobloxWindowActive()
        and "nenhuma API de teclado gerou InputBegan"
        or "Roblox minimizado: APIs virtuais nao geraram InputBegan"
end

local function ensureCharacterStanding(humanoid, timeout)
    if not humanoid or humanoid.Health <= 0 then return false end

    local deadline = os.clock() + math.max(0.25, timeout or 1.5)
    repeat
        local state = humanoid:GetState()
        local seated = humanoid.Sit
            or humanoid.SeatPart ~= nil
            or state == Enum.HumanoidStateType.Seated

        if not seated and not humanoid.PlatformStand then break end

        pcall(function()
            humanoid.Sit = false
            humanoid.PlatformStand = false
            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
        task.wait(0.15)
    until os.clock() >= deadline or humanoid.Health <= 0

    if humanoid.Health > 0 then
        pcall(function()
            humanoid.Sit = false
            humanoid.PlatformStand = false
            humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end)
    end

    return humanoid.Health > 0 and not humanoid.Sit and not humanoid.PlatformStand
end

local function hasChainSelectedMarker(target)
    if not target then return false end
    local markerText = string.lower(collectGuiText(target))
    if markerText:find("equipped", 1, true)
        or markerText:find("selected", 1, true)
        or markerText:find("✓", 1, true)
        or markerText:find("✔", 1, true)
        or markerText:find("☑", 1, true) then return true end

    local function hasMarkerAttribute(instance)
        local ok, attributes = pcall(function() return instance:GetAttributes() end)
        if not ok then return false end
        for key, value in pairs(attributes) do
            local name = string.lower(tostring(key))
            if (name:find("selected", 1, true)
                or name:find("equipped", 1, true)
                or name == "active") and value == true then return true end
        end
        return false
    end
    if hasMarkerAttribute(target) then return true end
    for _, descendant in ipairs(target:GetDescendants()) do
        local name = string.lower(descendant.Name or "")
        if (name:find("selected", 1, true)
            or name:find("equipped", 1, true)
            or name:find("check", 1, true))
            and descendant:IsA("GuiObject") and descendant.Visible == true then return true end
        if hasMarkerAttribute(descendant) then return true end
    end
    return false
end

local function clickChainMenuTarget(target)
    if not target or not isGuiVisible(target) then return false, "opcao Chain nao esta visivel" end
    if target:IsA("GuiButton") and type(RYU_STATE.fireSignal) == "function" then
        for _, signalName in ipairs({"Activated", "MouseButton1Click"}) do
            local okSignal, signal = pcall(function() return target[signalName] end)
            if okSignal and signal then
                local fired = pcall(RYU_STATE.fireSignal, signal)
                if fired then
                    print("[RYU CHAIN] Clique enviado por firesignal:", signalName)
                    return true
                end
            end
        end
    end
    if not isRobloxWindowActive() then
        return false, "Roblox minimizado e firesignal indisponivel para a Chain"
    end
    if type(RYU_STATE.mouseMoveAbs) == "function" and type(mouse1Click) == "function" then
        local okPosition, position, size = pcall(function() return target.AbsolutePosition, target.AbsoluteSize end)
        if okPosition then
            local moved = pcall(RYU_STATE.mouseMoveAbs, position.X + size.X * 0.5, position.Y + size.Y * 0.5)
            if moved then
                task.wait(0.06)
                if pcall(mouse1Click) then return true end
            end
        end
    end
    return false, "nenhum metodo de clique disponivel para a Chain"
end

local function equipBTWeightForChain(character)
    if RYU_STATE.cleaned or not RYU_STATE.autoEquipChainEnabled
        or not character or RYU_STATE.player.Character ~= character then
        return false, nil, "equipamento cancelado"
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return false, nil, "Humanoid indisponivel"
    end

    local backpack = RYU_STATE.player:FindFirstChildOfClass("Backpack")
    local tool = backpack and backpack:FindFirstChild("BTWeight")
    if not tool or not tool:IsA("Tool") then
        tool = character:FindFirstChild("BTWeight")
    end
    if not tool or not tool:IsA("Tool") then
        return false, nil, "Tool BTWeight nao encontrada na Backpack"
    end

    local wasEquipped = tool.Parent == character
    if wasEquipped then
        pcall(function() humanoid:UnequipTools() end)
        task.wait(0.06)
    end

    local equipOk, equipError = pcall(function()
        humanoid:EquipTool(tool)
    end)
    if not equipOk then
        return false, nil, "Humanoid:EquipTool falhou: " .. tostring(equipError)
    end
    if tool.Parent ~= character then
        return false, nil, "BTWeight nao permaneceu equipada no personagem"
    end
    RYU_STATE.lastEquippedToolName = tool.Name
    return true, tool, wasEquipped
        and "BTWeight re-equipada para abrir o seletor"
        or "Humanoid:EquipTool enviado"
end

-- Aguarda o seletor aparecer depois de equipar BTWeight.
local function waitForChainMenu(character, selectedLevel, timeout)
    local deadline = os.clock() + math.max(0.1, tonumber(timeout) or 1.8)
    repeat
        if RYU_STATE.cleaned or not RYU_STATE.autoEquipChainEnabled
            or RYU_STATE.player.Character ~= character then
            return false, nil, "abertura cancelada"
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            return false, nil, "personagem indisponivel"
        end
        local state = scanChainMenuState(selectedLevel)
        if state.IsOpen then return true, state, "HUD de Chains detectado" end
        task.wait(0.10)
    until os.clock() >= deadline
    return false, nil, "HUD de Chains nao apareceu depois de equipar BTWeight"
end

local function openChainMenu(character, selectedLevel)
    -- If a previous attempt left the picker open, reuse it. Do not unequip
    -- and re-equip BTWeight on every retry while the menu is already visible.
    local existingState = scanChainMenuState(selectedLevel)
    if existingState.IsOpen then
        return true, existingState, "HUD de Chains ja estava aberto"
    end

    local equipped, tool, equipReason = equipBTWeightForChain(character)
    if not equipped then return false, nil, equipReason end

    print("[RYU CHAIN] BTWeight equipado diretamente:", tostring(equipReason))

    -- Poll the HUD as soon as BTWeight is equipped instead of always sleeping 0.85s.
    -- The short polling interval catches early GUI creation without a slow fixed delay.
    local deadline = os.clock() + 2.0
    repeat
        if RYU_STATE.cleaned or not RYU_STATE.autoEquipChainEnabled
            or RYU_STATE.player.Character ~= character then
            return false, nil, "abertura cancelada"
        end
        if not tool or tool.Parent ~= character then
            return false, nil, "BTWeight nao permaneceu equipada no personagem"
        end

        local state = scanChainMenuState(selectedLevel)
        if state.IsOpen then
            return true, state, "HUD detectado por leitura rapida"
        end
        task.wait(0.08)
    until os.clock() >= deadline

    local current = scanChainMenuState(selectedLevel)
    if current.IsOpen then return true, current, "HUD detectado na leitura final" end
    return false, nil, "HUD de Chains nao apareceu depois de equipar BTWeight"
end

local function verifyChainSelection(character, selectedLevel, clickedTarget)
    local deadline = os.clock() + 1.0
    local closedSamples = 0
    while not RYU_STATE.cleaned and RYU_STATE.autoEquipChainEnabled
        and RYU_STATE.player.Character == character and os.clock() < deadline do
        if clickedTarget and clickedTarget.Parent and hasChainSelectedMarker(clickedTarget) then
            return true, "marcador de selecao detectado"
        end
        local state = scanChainMenuState(selectedLevel)
        if not state.IsOpen then
            closedSamples += 1
            if closedSamples >= 2 then return true, "HUD fechou apos selecionar" end
        else
            closedSamples = 0
            local selectedTarget = state.Targets and state.Targets[selectedLevel]
            if selectedTarget and hasChainSelectedMarker(selectedTarget) then
                return true, "Chain marcada como selecionada"
            end
        end
        task.wait(0.08)
    end
    return false, "o jogo nao confirmou a selecao da Chain"
end

local function selectChainLevel(character, selectedLevel)
    if RYU_STATE.BODY_TOOL_SWITCH.MenuBusy then
        return false, "seletor de equipamento ocupado por " .. tostring(RYU_STATE.BODY_TOOL_SWITCH.MenuBusy)
    end
    RYU_STATE.BODY_TOOL_SWITCH.MenuBusy = "CHAIN"
    local runOk, selected, reason = pcall(function()
        local selectedRoman = RYU_STATE.CHAIN_ROMANS[selectedLevel] or tostring(selectedLevel)
        local opened, state, openReason = openChainMenu(character, selectedLevel)
        if not opened then return false, openReason end

        local deadline = os.clock() + 2.5
        local target = state and state.Target or nil
        repeat
            state = scanChainMenuState(selectedLevel)
            target = state.Target or findChainMenuTarget(selectedLevel) or target
            if target and target.Parent then break end
            task.wait(0.10)
        until os.clock() >= deadline or RYU_STATE.cleaned
            or not RYU_STATE.autoEquipChainEnabled or RYU_STATE.player.Character ~= character

        if RYU_STATE.cleaned or not RYU_STATE.autoEquipChainEnabled
            or RYU_STATE.player.Character ~= character then
            return false, "selecao cancelada"
        end
        if not target or not target.Parent then
            return false, "opcao Chain " .. selectedRoman .. " nao encontrada no HUD"
        end
        if hasChainSelectedMarker(target) then
            return true, "Chain " .. selectedRoman .. " ja estava selecionada"
        end

        setStatus("SELECIONANDO CHAIN " .. selectedRoman .. "...", RYU_STATE.COLORS.Amber)
        local clicked, clickError = clickChainMenuTarget(target)
        if not clicked then return false, clickError or "nao foi possivel acionar a Chain" end
        local verified, verifyReason = verifyChainSelection(character, selectedLevel, target)
        if not verified then return false, verifyReason end
        return true, "Chain " .. selectedRoman .. " confirmada"
    end)

    if RYU_STATE.BODY_TOOL_SWITCH.MenuBusy == "CHAIN" then
        RYU_STATE.BODY_TOOL_SWITCH.MenuBusy = nil
    end
    if not runOk then return false, tostring(selected) end
    return selected == true, reason
end

local getBestAutoChainLevel

--// STAT READER + AUTOMATIC TRAINING AREA PROGRESSION
--// Requirements refreshed from the SPTS Wiki (Dec 1, 2026).
--// Body Toughness thresholds depend on the selected Chain I-IV.
--// Psychic Power has 10 areas, through Crescent Moon.
--// =====================================================================

RYU_STATE.STAT_SUFFIX_POWERS = {
    [""] = 0,
    K = 3, M = 6, B = 9, T = 12,
    QA = 15, QI = 18, SX = 21, SP = 24,
    OC = 27, NO = 30, DC = 33, UD = 36, DD = 39,
}

local function parseStatNumber(raw)
    if type(raw) == "number" then
        if raw == raw and raw ~= math.huge and raw ~= -math.huge then
            return raw
        end
        return nil
    end

    if type(raw) ~= "string" then
        return nil
    end

    local upper = raw:upper():gsub("_", " ")
    local numericPart, suffix = upper:match("([%+%-]?%d[%d%.,]*)%s*([A-Z]*)")
    if not numericPart then
        return nil
    end

    if numericPart:find(",", 1, true) and numericPart:find(".", 1, true) then
        local lastComma = numericPart:match(".*(),") or 0
        local lastDot = numericPart:match(".*()%.%d*") or 0
        if lastComma > lastDot then
            numericPart = numericPart:gsub("%.", ""):gsub(",", ".")
        else
            numericPart = numericPart:gsub(",", "")
        end
    elseif numericPart:find(",", 1, true) then
        local commaCount = select(2, numericPart:gsub(",", ""))
        local tail = numericPart:match(",(%d+)$")
        if (suffix ~= "" and commaCount == 1) or (tail and #tail <= 2) then
            -- Abbreviated stats commonly use a comma as the decimal mark
            -- in Portuguese, e.g. 1,232Qa = 1.232 quadrillion.
            numericPart = numericPart:gsub(",", ".")
        else
            numericPart = numericPart:gsub(",", "")
        end
    end

    local number = tonumber(numericPart)
    if not number then
        return nil
    end

    local power = RYU_STATE.STAT_SUFFIX_POWERS[(suffix or ""):gsub("%s", "")]
    if power == nil then
        return number
    end

    return number * (10 ^ power)
end

local function normalizeStatName(value)
    return tostring(value or ""):lower():gsub("[^%w]", "")
end

RYU_STATE.STAT_ALIASES = {
    FS = {"fiststrength", "fist", "fs"},
    BT = {"bodytoughness", "bodytough", "bt"},
    PSY = {"psychicpower", "psychic", "psy", "pp"},
    MS = {"movementspeed", "movespeed", "ms"},
    JF = {"jumpforce", "jumppower", "jump", "jf"},
}

local function nameMatchesStat(name, statKey)
    local normalized = normalizeStatName(name)
    for _, alias in ipairs(RYU_STATE.STAT_ALIASES[statKey]) do
        if normalized == alias or (#alias > 2 and normalized:find(alias, 1, true)) then
            return true
        end
    end
    return false
end

local function readValueObject(object)
    if object:IsA("NumberValue") or object:IsA("IntValue") then
        return tonumber(object.Value)
    elseif object:IsA("StringValue") then
        return parseStatNumber(object.Value)
    end
    return nil
end

local function readPlayerStatValue(statKey)
    local containerNames = {"leaderstats", "Stats", "Data", "PlayerStats", "Values", "PlayerData"}

    -- First: named numeric/string values in the common stat containers.
    for _, containerName in ipairs(containerNames) do
        local container = RYU_STATE.player:FindFirstChild(containerName)
        if container then
            for _, object in ipairs(RYU_STATE.getCachedDescendants(container, 0.75)) do
                if nameMatchesStat(object.Name, statKey) then
                    local value = readValueObject(object)
                    if value ~= nil then
                        return value
                    end
                end
            end
        end
    end

    -- Second: player attributes.
    for attributeName, attributeValue in pairs(RYU_STATE.player:GetAttributes()) do
        if nameMatchesStat(attributeName, statKey) then
            local value = parseStatNumber(attributeValue)
            if value ~= nil then
                return value
            end
        end
    end

    -- Third: scan direct player descendants for values missed by custom folders.
    for _, object in ipairs(RYU_STATE.getCachedDescendants(RYU_STATE.player, 0.75)) do
        if (object:IsA("NumberValue") or object:IsA("IntValue") or object:IsA("StringValue"))
            and nameMatchesStat(object.Name, statKey) then
            local value = readValueObject(object)
            if value ~= nil then
                return value
            end
        end
    end

    -- Last fallback: visible stat labels. Only read labels that identify the stat.
    local pGui = RYU_STATE.player:FindFirstChildOfClass("PlayerGui")
    if pGui then
        local phraseAliases = {
            FS = {"fist strength", "fiststrength"},
            BT = {"body toughness", "bodytoughness"},
            PSY = {"psychic power", "psychicpower"},
            MS = {"movement speed", "movementspeed"},
            JF = {"jump force", "jumpforce", "jump power"},
        }
        phraseAliases = phraseAliases[statKey] or {}

        for _, label in ipairs(RYU_STATE.getCachedDescendants(pGui, 0.50)) do
            if label:IsA("TextLabel") or label:IsA("TextBox") then
                local nameText = normalizeStatName(label.Name)
                local text = tostring(label.Text or "")
                local normalizedText = " " .. text:lower() .. " "
                local matches = nameMatchesStat(nameText, statKey)

                if not matches then
                    for _, phrase in ipairs(phraseAliases) do
                        if normalizedText:find(phrase, 1, true) then
                            matches = true
                            break
                        end
                    end
                end

                if matches then
                    local value = parseStatNumber(text)
                    if value ~= nil then
                        return value
                    end
                end
            end
        end
    end

    return nil
end

-- Reuse each stat result briefly inside the same automation cycle. This avoids
-- rescanning leaderstats/Player descendants dozens of times during tier inference.
RYU_STATE._readPlayerStatValueUncached = readPlayerStatValue
RYU_STATE.statReadCache = {}
readPlayerStatValue = function(statKey)
    local now = os.clock()
    local cached = RYU_STATE.statReadCache[statKey]
    if cached and now - cached.At <= 0.40 then
        if cached.Value == false then return nil end
        return cached.Value
    end

    local value = RYU_STATE._readPlayerStatValueUncached(statKey)
    local storedValue = value
    if storedValue == nil then storedValue = false end
    RYU_STATE.statReadCache[statKey] = {At = now, Value = storedValue}
    return value
end

local function formatStatNumber(value)
    if type(value) ~= "number" then
        return "--"
    end

    local suffixes = {
        {1e39, "DD"}, {1e36, "UD"}, {1e33, "DC"},
        {1e30, "NO"}, {1e27, "OC"}, {1e24, "SP"},
        {1e21, "SX"}, {1e18, "QI"}, {1e15, "QA"},
        {1e12, "T"}, {1e9, "B"}, {1e6, "M"}, {1e3, "K"},
    }

    local absolute = math.abs(value)
    for _, entry in ipairs(suffixes) do
        if absolute >= entry[1] then
            local scaled = value / entry[1]
            return string.format("%.3g%s", scaled, entry[2])
        end
    end

    return string.format("%.3g", value)
end

local BT_AREA_LOCATIONS = {
    ["Ice Bath"] = {
        Position = Vector3.new(366.693, 249.731, -445.029),
        LookVector = Vector3.new(-1.000, 0.000, 0.021),
    },
    ["Fire Bath"] = {
        Position = Vector3.new(360.149, 263.717, -489.095),
        LookVector = Vector3.new(-0.976, 0.000, 0.216),
    },
    ["Iceberg"] = {
        Position = Vector3.new(1632.526, 259.836, 2247.816),
        LookVector = Vector3.new(0.998, 0.000, 0.061),
    },
    ["Tornado"] = {
        Position = Vector3.new(-2297.189, 977.237, 1071.872),
        LookVector = Vector3.new(0.307, 0.000, -0.952),
    },
    ["Volcano"] = {
        Position = Vector3.new(-2030.250, 714.274, -1891.322),
        LookVector = Vector3.new(-0.757, 0.000, 0.653),
    },
    ["Hell Fire Pit"] = {
        Position = Vector3.new(-247.931, 286.790, 981.683),
        LookVector = Vector3.new(-0.910, 0.000, 0.414),
    },
    ["Green Acid Pool"] = {
        Position = Vector3.new(-274.266, 281.420, 992.404),
        LookVector = Vector3.new(-0.946, 0.000, 0.324),
    },
    ["Red Acid Pool"] = {
        Position = Vector3.new(-276.839, 281.420, 1006.882),
        LookVector = Vector3.new(-0.065, 0.000, 0.998),
    },
}

RYU_STATE.CHAIN_BODY_AREAS = {
    [1] = {
        {Name = "Ice Bath", Requirement = 25e12, Position = BT_AREA_LOCATIONS["Ice Bath"].Position, LookVector = BT_AREA_LOCATIONS["Ice Bath"].LookVector},
        {Name = "Fire Bath", Requirement = 66.25e12, Position = BT_AREA_LOCATIONS["Fire Bath"].Position, LookVector = BT_AREA_LOCATIONS["Fire Bath"].LookVector},
        {Name = "Iceberg", Requirement = 175.5e12, Position = BT_AREA_LOCATIONS["Iceberg"].Position, LookVector = BT_AREA_LOCATIONS["Iceberg"].LookVector},
        {Name = "Tornado", Requirement = 465.2e12, Position = BT_AREA_LOCATIONS["Tornado"].Position, LookVector = BT_AREA_LOCATIONS["Tornado"].LookVector},
        {Name = "Volcano", Requirement = 1.232e15, Position = BT_AREA_LOCATIONS["Volcano"].Position, LookVector = BT_AREA_LOCATIONS["Volcano"].LookVector},
        {Name = "Hell Fire Pit", Requirement = 3.267e15, Position = BT_AREA_LOCATIONS["Hell Fire Pit"].Position, LookVector = BT_AREA_LOCATIONS["Hell Fire Pit"].LookVector},
        {Name = "Green Acid Pool", Requirement = 8.657e15, Position = BT_AREA_LOCATIONS["Green Acid Pool"].Position, LookVector = BT_AREA_LOCATIONS["Green Acid Pool"].LookVector},
        {Name = "Red Acid Pool", Requirement = 22.94e15, Position = BT_AREA_LOCATIONS["Red Acid Pool"].Position, LookVector = BT_AREA_LOCATIONS["Red Acid Pool"].LookVector},
    },
    [2] = {
        {Name = "Ice Bath", Requirement = 60e15, Position = BT_AREA_LOCATIONS["Ice Bath"].Position, LookVector = BT_AREA_LOCATIONS["Ice Bath"].LookVector},
        {Name = "Fire Bath", Requirement = 159e15, Position = BT_AREA_LOCATIONS["Fire Bath"].Position, LookVector = BT_AREA_LOCATIONS["Fire Bath"].LookVector},
        {Name = "Iceberg", Requirement = 421.3e15, Position = BT_AREA_LOCATIONS["Iceberg"].Position, LookVector = BT_AREA_LOCATIONS["Iceberg"].LookVector},
        {Name = "Tornado", Requirement = 1.116e18, Position = BT_AREA_LOCATIONS["Tornado"].Position, LookVector = BT_AREA_LOCATIONS["Tornado"].LookVector},
        {Name = "Volcano", Requirement = 2.958e18, Position = BT_AREA_LOCATIONS["Volcano"].Position, LookVector = BT_AREA_LOCATIONS["Volcano"].LookVector},
        {Name = "Hell Fire Pit", Requirement = 7.841e18, Position = BT_AREA_LOCATIONS["Hell Fire Pit"].Position, LookVector = BT_AREA_LOCATIONS["Hell Fire Pit"].LookVector},
        {Name = "Green Acid Pool", Requirement = 20.77e18, Position = BT_AREA_LOCATIONS["Green Acid Pool"].Position, LookVector = BT_AREA_LOCATIONS["Green Acid Pool"].LookVector},
        {Name = "Red Acid Pool", Requirement = 55.06e18, Position = BT_AREA_LOCATIONS["Red Acid Pool"].Position, LookVector = BT_AREA_LOCATIONS["Red Acid Pool"].LookVector},
    },
    [3] = {
        {Name = "Ice Bath", Requirement = 150e18, AutoEntryRequirement = 150e18, EntryDecimals = 0, Position = BT_AREA_LOCATIONS["Ice Bath"].Position, LookVector = BT_AREA_LOCATIONS["Ice Bath"].LookVector},
        {Name = "Fire Bath", Requirement = 397.5e18, AutoEntryRequirement = 398e18, EntryDecimals = 0, Position = BT_AREA_LOCATIONS["Fire Bath"].Position, LookVector = BT_AREA_LOCATIONS["Fire Bath"].LookVector},
        {Name = "Iceberg", Requirement = 1.053e21, AutoEntryRequirement = 1.060e21, EntryDecimals = 3, Position = BT_AREA_LOCATIONS["Iceberg"].Position, LookVector = BT_AREA_LOCATIONS["Iceberg"].LookVector},
        {Name = "Tornado", Requirement = 2.791e21, AutoEntryRequirement = 2.791e21, EntryDecimals = 3, Position = BT_AREA_LOCATIONS["Tornado"].Position, LookVector = BT_AREA_LOCATIONS["Tornado"].LookVector},
        {Name = "Volcano", Requirement = 7.397e21, AutoEntryRequirement = 7.4e21, EntryDecimals = 1, Position = BT_AREA_LOCATIONS["Volcano"].Position, LookVector = BT_AREA_LOCATIONS["Volcano"].LookVector},
        {Name = "Hell Fire Pit", Requirement = 19.60e21, AutoEntryRequirement = 19.7e21, EntryDecimals = 1, Position = BT_AREA_LOCATIONS["Hell Fire Pit"].Position, LookVector = BT_AREA_LOCATIONS["Hell Fire Pit"].LookVector},
        {Name = "Green Acid Pool", Requirement = 51.94e21, AutoEntryRequirement = 52.00e21, EntryDecimals = 2, Position = BT_AREA_LOCATIONS["Green Acid Pool"].Position, LookVector = BT_AREA_LOCATIONS["Green Acid Pool"].LookVector},
        {Name = "Red Acid Pool", Requirement = 137.6e21, AutoEntryRequirement = 138e21, EntryDecimals = 0, Position = BT_AREA_LOCATIONS["Red Acid Pool"].Position, LookVector = BT_AREA_LOCATIONS["Red Acid Pool"].LookVector},
    },
    [4] = {
        {Name = "Ice Bath", Requirement = 399.9e21, Position = BT_AREA_LOCATIONS["Ice Bath"].Position, LookVector = BT_AREA_LOCATIONS["Ice Bath"].LookVector},
        {Name = "Fire Bath", Requirement = 1.059e24, Position = BT_AREA_LOCATIONS["Fire Bath"].Position, LookVector = BT_AREA_LOCATIONS["Fire Bath"].LookVector},
        {Name = "Iceberg", Requirement = 2.808e24, Position = BT_AREA_LOCATIONS["Iceberg"].Position, LookVector = BT_AREA_LOCATIONS["Iceberg"].LookVector},
        {Name = "Tornado", Requirement = 7.443e24, Position = BT_AREA_LOCATIONS["Tornado"].Position, LookVector = BT_AREA_LOCATIONS["Tornado"].LookVector},
        {Name = "Volcano", Requirement = 19.72e24, Position = BT_AREA_LOCATIONS["Volcano"].Position, LookVector = BT_AREA_LOCATIONS["Volcano"].LookVector},
        {Name = "Hell Fire Pit", Requirement = 52.27e24, Position = BT_AREA_LOCATIONS["Hell Fire Pit"].Position, LookVector = BT_AREA_LOCATIONS["Hell Fire Pit"].LookVector},
        {Name = "Green Acid Pool", Requirement = 138.5e24, Position = BT_AREA_LOCATIONS["Green Acid Pool"].Position, LookVector = BT_AREA_LOCATIONS["Green Acid Pool"].LookVector},
        {Name = "Red Acid Pool", Requirement = 367.0e24, Position = BT_AREA_LOCATIONS["Red Acid Pool"].Position, LookVector = BT_AREA_LOCATIONS["Red Acid Pool"].LookVector},
    },
}

-- Standard Body Toughness progression used before the selected Chain unlocks.
-- Coordinates are from the user's original RYU location table.
RYU_STATE.SMART_TRAINING.NormalBodyAreas = {
    {Name = "100 BT", Requirement = 100, Position = BT_AREA_LOCATIONS["Ice Bath"].Position, LookVector = BT_AREA_LOCATIONS["Ice Bath"].LookVector},
    {Name = "10K BT", Requirement = 10e3, Position = BT_AREA_LOCATIONS["Fire Bath"].Position, LookVector = BT_AREA_LOCATIONS["Fire Bath"].LookVector},
    {Name = "100K BT", Requirement = 100e3, Position = BT_AREA_LOCATIONS["Iceberg"].Position, LookVector = BT_AREA_LOCATIONS["Iceberg"].LookVector},
    {Name = "1M BT", Requirement = 1e6, Position = BT_AREA_LOCATIONS["Tornado"].Position, LookVector = BT_AREA_LOCATIONS["Tornado"].LookVector},
    {Name = "10M BT", Requirement = 10e6, Position = BT_AREA_LOCATIONS["Volcano"].Position, LookVector = BT_AREA_LOCATIONS["Volcano"].LookVector},
    {Name = "1B BT", Requirement = 1e9, Position = BT_AREA_LOCATIONS["Hell Fire Pit"].Position, LookVector = BT_AREA_LOCATIONS["Hell Fire Pit"].LookVector},
    {Name = "100B BT", Requirement = 100e9, Position = BT_AREA_LOCATIONS["Green Acid Pool"].Position, LookVector = BT_AREA_LOCATIONS["Green Acid Pool"].LookVector},
    {Name = "10T BT", Requirement = 10e12, Position = BT_AREA_LOCATIONS["Red Acid Pool"].Position, LookVector = BT_AREA_LOCATIONS["Red Acid Pool"].LookVector},
}

RYU_STATE.SMART_TRAINING.ChainUnlockRequirements = {
    [1] = 25e12,
    [2] = 60e15,
    [3] = 150e18,
    [4] = 399.9e21,
}
RYU_STATE.SMART_TRAINING.ChainCanEquipRequirements = {
    [1] = 25e12,
    [2] = 30e15,
    [3] = 75e18,
    [4] = 200e21,
}

for chainLevel, chainAreas in pairs(RYU_STATE.CHAIN_BODY_AREAS) do
    for _, area in ipairs(chainAreas) do
        area.IsChain = true
        area.ChainLevel = chainLevel
    end
end

-- Auto Equip Chain keeps its independent 1% unlock safety margin.
-- Auto Area BT adds one last displayed digit by default; Chain III uses the explicit
-- rounded entry gates configured in its area table above.
local CHAIN_EQUIP_UNLOCK_MARGIN = 1.01

local BT_REQUIREMENT_SUFFIXES = {
    {1e39, "DD"}, {1e36, "UD"}, {1e33, "DC"},
    {1e30, "NO"}, {1e27, "OC"}, {1e24, "SP"},
    {1e21, "SX"}, {1e18, "QI"}, {1e15, "QA"},
    {1e12, "T"}, {1e9, "B"}, {1e6, "M"}, {1e3, "K"},
}

local function getBTRequirementFormat(requirement, decimalsOverride)
    local absolute = math.abs(tonumber(requirement) or 0)
    local scale, suffix = 1, ""

    for _, entry in ipairs(BT_REQUIREMENT_SUFFIXES) do
        if absolute >= entry[1] then
            scale, suffix = entry[1], entry[2]
            break
        end
    end

    local decimals = decimalsOverride
    if type(decimals) ~= "number" then
        local mantissaText = string.format("%.15g", absolute / scale)
        local fraction = mantissaText:match("%.(%d+)")
        decimals = fraction and #fraction or 0
    end

    decimals = math.clamp(math.floor(decimals), 0, 8)
    return scale, suffix, decimals
end

local function getBTOneDigitStep(requirement, decimalsOverride)
    local scale, _, decimals = getBTRequirementFormat(requirement, decimalsOverride)
    return scale * (10 ^ -decimals)
end

local function formatBTRequirementValue(value, baseRequirement, decimalsOverride)
    local scale, suffix, decimals = getBTRequirementFormat(baseRequirement, decimalsOverride)
    return string.format("%." .. tostring(decimals) .. "f%s", value / scale, suffix)
end

getBestAutoChainLevel = function(btValue)
    if type(btValue) ~= "number" then return nil end
    for chainLevel = 4, 1, -1 do
        local chainAreas = RYU_STATE.CHAIN_BODY_AREAS[chainLevel]
        local firstArea = chainAreas and chainAreas[1]
        if firstArea then
            local threshold = tonumber(firstArea.AutoEntryRequirement)
            if not threshold then
                local requirement = tonumber(firstArea.Requirement)
                if requirement then
                    threshold = requirement + getBTOneDigitStep(requirement, firstArea.EntryDecimals)
                end
            end
            if threshold then
                local tolerance = math.max(math.abs(threshold) * 1e-12, 1e-12)
                if btValue + tolerance >= threshold then return chainLevel end
            end
        end
    end
    return nil
end
RYU_STATE.SMART_TRAINING.GetBestAutoChainLevel = getBestAutoChainLevel

RYU_STATE.SMART_TRAINING.IsSelectedChainUnlocked = function(btValue)
    if type(btValue) ~= "number" then return false end
    if RYU_STATE.autoEquipChainEnabled then return getBestAutoChainLevel(btValue) ~= nil end
    local selectedLevel = math.clamp(math.floor(tonumber(RYU_STATE.selectedChainLevel) or 1), 1, 4)
    local required = RYU_STATE.SMART_TRAINING.ChainUnlockRequirements[selectedLevel]
    return required ~= nil and btValue >= required + getBTOneDigitStep(required)
end

RYU_STATE.SMART_TRAINING.GetActiveBodyAreaList = function(btValue)
    local selectedLevel = math.clamp(math.floor(tonumber(RYU_STATE.selectedChainLevel) or 1), 1, 4)
    if RYU_STATE.autoEquipChainEnabled and type(btValue) == "number" then
        selectedLevel = getBestAutoChainLevel(btValue) or 0
    end
    if type(btValue) == "number" and selectedLevel > 0 then
        for chainLevel = selectedLevel, 1, -1 do
            local chainAreas = RYU_STATE.CHAIN_BODY_AREAS[chainLevel]
            local firstArea = chainAreas and chainAreas[1]
            if firstArea then
                local threshold = tonumber(firstArea.AutoEntryRequirement)
                if not threshold then
                    local requirement = tonumber(firstArea.Requirement)
                    if requirement then
                        threshold = requirement + getBTOneDigitStep(requirement, firstArea.EntryDecimals)
                    end
                end
                if threshold then
                    local tolerance = math.max(math.abs(threshold) * 1e-12, 1e-12)
                    if btValue + tolerance >= threshold then
                        return chainAreas, "CHAIN", chainLevel
                    end
                end
            end
        end
    end
    return RYU_STATE.SMART_TRAINING.NormalBodyAreas, "NORMAL", nil
end

RYU_STATE.PSY_AREAS = {
    {Name = "First Lawn", Requirement = 1e6, Position = Vector3.new(-2529.599, 5486.411, -534.620), Yaw = -29.962, LookVector = Vector3.new(0.499, 0, -0.866)},
    {Name = "Second Lawn", Requirement = 1e9, Position = Vector3.new(-2564.722, 5501.093, -440.435), Yaw = -89.785, LookVector = Vector3.new(1.000, 0, -0.004)},
    {Name = "Bridge", Requirement = 1e12, Position = Vector3.new(-2581.933, 5516.429, -502.570), Yaw = -112.139, LookVector = Vector3.new(0.926, 0, 0.377)},
    {Name = "Waterfall", Requirement = 1e15, Position = Vector3.new(-2549.090, 5412.568, -494.149), Yaw = -111.929, LookVector = Vector3.new(0.928, 0, 0.373)},
    {Name = "Spirit Lantern", Requirement = 100e15, Position = Vector3.new(-2565.590, 5522.473, -543.406), Yaw = -107.660, LookVector = Vector3.new(0.953, 0, 0.303)},
    {Name = "Yin Yang Lawn", Requirement = 10e18, EntryRequirement = 10.1e18, Position = Vector3.new(-2600.099, 5517.555, -448.706), Yaw = -111.730, LookVector = Vector3.new(0.929, 0, 0.370)},
    {Name = "Life Tree", Requirement = 1e21, Position = Vector3.new(-2604.809, 5554.050, -560.948), Yaw = -105.009, LookVector = Vector3.new(0.966, 0, 0.259)},
    {Name = "Mind Moai", Requirement = 250e21, Position = Vector3.new(-2642.591, 5570.654, -429.501), Yaw = -101.590, LookVector = Vector3.new(0.980, 0, 0.201)},
    {Name = "Spirit Gate", Requirement = 60e24, Position = Vector3.new(-2636.047, 5550.704, -504.029), Yaw = -105.400, LookVector = Vector3.new(0.964, 0, 0.266)},
    {Name = "Crescent Moon", Requirement = 15e27, Position = Vector3.new(-2736.453, 5628.827, -556.844), Yaw = -104.600, LookVector = Vector3.new(0.968, 0, 0.252)},
}

-- Fist Strength areas: requirements/multipliers follow the current SPTS wiki.
-- Positions reuse the user's original RYU coordinates.
RYU_STATE.FS_AREAS = {
    {Name = "Rock", Requirement = 0, Position = Vector3.new(408, 272, 984), Unlock = "TIER3", Multiplier = 10},
    {Name = "Crystal", Requirement = 0, Position = Vector3.new(-2276, 1943, 1058), Unlock = "FLY", Multiplier = 100},
    {Name = "Blue God Star", Requirement = 1e9, Position = Vector3.new(1190, 4783, -2299), Unlock = "FLY", Multiplier = 2000},
    {Name = "Green God Star", Requirement = 100e9, Position = Vector3.new(1379, 9262, 1629), Unlock = "FLY", Multiplier = 40000},
    {Name = "Red God Star", Requirement = 10e12, Position = Vector3.new(-385, 15648, 25), Unlock = "FLY", Multiplier = 800000},
}

RYU_STATE.SMART_TRAINING.HasTier3ForRock = function()
    local fs = readPlayerStatValue("FS") or 0
    local bt = readPlayerStatValue("BT") or 0
    local ms = readPlayerStatValue("MS") or 0
    local jf = readPlayerStatValue("JF") or 0
    local psy = readPlayerStatValue("PSY") or 0
    return RYU_STATE.MAIN_QUEST.LastClaimedTier >= 3
        or (fs >= 20 and bt >= 20 and ms >= 20 and jf >= 20 and psy >= 100)
end

RYU_STATE.SMART_TRAINING.HasFlyForCrystal = function()
    -- Fly is unlocked by Main Quest Tier 9 after 10K PSY and 10K JF.
    local psy = readPlayerStatValue("PSY") or 0
    local jf = readPlayerStatValue("JF") or 0
    return psy >= 10e3 and jf >= 10e3
end

RYU_STATE.SMART_TRAINING.GetBestFSAreaIndex = function(fsValue)
    if type(fsValue) ~= "number" or not RYU_STATE.SMART_TRAINING.HasTier3ForRock() then
        return 0
    end

    local bestIndex = 1
    if RYU_STATE.SMART_TRAINING.HasFlyForCrystal() then
        bestIndex = 2
    end
    if bestIndex >= 2 and fsValue >= 1e9 then bestIndex = 3 end
    if bestIndex >= 3 and fsValue >= 100e9 then bestIndex = 4 end
    if bestIndex >= 4 and fsValue >= 10e12 then bestIndex = 5 end
    return bestIndex
end

local function getAreaEntryRequirement(statKey, area)
    if statKey == "BT" then
        return area.AutoEntryRequirement
            or (area.Requirement + getBTOneDigitStep(area.Requirement, area.EntryDecimals))
    elseif statKey == "PSY" then
        return area.EntryRequirement or area.Requirement
    end
    return area.Requirement
end

local function getBestUnlockedAreaIndex(statValue, areaList, statKey)
    local bestIndex = 0
    if type(statValue) ~= "number" then
        return bestIndex
    end

    for index, area in ipairs(areaList) do
        local threshold = getAreaEntryRequirement(statKey, area)
        local reached
        if statKey == "BT" then
            local tolerance = math.max(math.abs(threshold) * 1e-12, 1e-12)
            reached = statValue + tolerance >= threshold
        else
            reached = statValue >= threshold
        end
        if reached then
            bestIndex = index
        else
            break
        end
    end

    return bestIndex
end

local function normalizeAreaName(value)
    return tostring(value or ""):lower():gsub("[^%w]", "")
end

-- The God Star coordinates are area search centers, not safe standing points.
-- Resolve the nearby spherical orb and return a position directly above its top.
local function resolveFSStarTopPosition(area)
    if not area or not area.Position then
        return nil
    end

    local cacheKey = "FS_STAR_TOP_" .. tostring(area.Name)
    local cached = RYU_STATE.areaAnchorCache[cacheKey]
    if cached then
        return cached
    end

    local now = os.clock()
    if now < (RYU_STATE.areaAnchorRetryAt[cacheKey] or 0) then
        return nil
    end
    -- Prevent a failed spatial lookup from triggering a full Workspace scan
    -- every Auto Area cycle while StreamingEnabled is still loading the orb.
    RYU_STATE.areaAnchorRetryAt[cacheKey] = now + 15

    local character = RYU_STATE.player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then
        return nil
    end

    local expectedColor = ""
    local normalizedAreaName = normalizeAreaName(area.Name)
    if normalizedAreaName:find("green", 1, true) then
        expectedColor = "green"
    elseif normalizedAreaName:find("red", 1, true) then
        expectedColor = "red"
    elseif normalizedAreaName:find("blue", 1, true) then
        expectedColor = "blue"
    end

    local overlapParams = OverlapParams.new()
    overlapParams.FilterType = Enum.RaycastFilterType.Exclude
    overlapParams.FilterDescendantsInstances = {character}
    overlapParams.MaxParts = 0

    local parts = {}
    local queryOk, nearbyParts = pcall(function()
        return workspace:GetPartBoundsInRadius(area.Position, 450, overlapParams)
    end)
    if queryOk and nearbyParts then
        parts = nearbyParts
    else
        -- Fallback for clients/places where the radius query is unavailable.
        local descendantsOk, descendants = pcall(function()
            return workspace:GetDescendants()
        end)
        if descendantsOk then
            for _, descendant in ipairs(descendants) do
                if descendant:IsA("BasePart")
                    and (descendant.Position - area.Position).Magnitude <= 450 then
                    parts[#parts + 1] = descendant
                end
            end
        end
    end

    local bestPart = nil
    local bestScore = -math.huge

    local function considerStarPart(part)
        if not part:IsA("BasePart") or not part.Parent then
            return
        end

        local size = part.Size
        local largest = math.max(size.X, size.Y, size.Z)
        local smallest = math.min(size.X, size.Y, size.Z)
        local isBall = part:IsA("Part") and part.Shape == Enum.PartType.Ball
        local isRoundMesh = largest > 0 and (smallest / largest) >= 0.72
            and largest >= 4 and largest <= 450

        if not isBall and not isRoundMesh then
            return
        end

        local partColor = part.Color
        local colorMatches = false
        if expectedColor == "green" then
            colorMatches = partColor.G >= 0.30
                and partColor.G > partColor.R * 1.10
                and partColor.G > partColor.B * 1.03
        elseif expectedColor == "red" then
            colorMatches = partColor.R >= 0.30
                and partColor.R > partColor.G * 1.10
                and partColor.R > partColor.B * 1.03
        elseif expectedColor == "blue" then
            colorMatches = partColor.B >= 0.30
                and partColor.B > partColor.R * 1.10
                and partColor.B > partColor.G * 1.03
        end

        local partName = normalizeAreaName(part.Name)
        local hasOrbName = partName:find("ball", 1, true)
            or partName:find("orb", 1, true)
            or partName:find("sphere", 1, true)
            or partName:find("star", 1, true)
            or partName:find("god", 1, true)
        local distance = (part.Position - area.Position).Magnitude
        local score = isBall and 12000 or 9000
        if colorMatches then score += 6500 end
        if hasOrbName then score += 2500 end
        if part.Material == Enum.Material.Neon then score += 150 end
        score -= distance * 8

        if score > bestScore then
            bestScore = score
            bestPart = part
        end
    end

    for _, part in ipairs(parts) do
        considerStarPart(part)
    end

    -- Some places disable spatial-query visibility on decorative meshes. If
    -- the local query found no orb, scan descendants and keep the same radius.
    if not bestPart then
        local descendantsOk, descendants = pcall(function()
            return workspace:GetDescendants()
        end)
        if descendantsOk then
            local processed = 0
            for _, descendant in ipairs(descendants) do
                if descendant:IsA("BasePart")
                    and (descendant.Position - area.Position).Magnitude <= 450 then
                    considerStarPart(descendant)
                end
                processed += 1
                if processed % RYU_STATE.CONFIG.WORLD_SCAN_BATCH_SIZE == 0 then
                    task.wait()
                end
            end
        end
    end

    if not bestPart then
        warn("[RYU] God Star orb not found near area coordinate:", area.Name, area.Position)
        return nil
    end

    -- Raycast only against the selected orb. The resulting hit is its real
    -- top surface, not the center/pivot of a surrounding model or decorative mesh.
    local surfaceY = bestPart.Position.Y + (bestPart.Size.Y * 0.5)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Include
    rayParams.FilterDescendantsInstances = {bestPart}
    rayParams.IgnoreWater = true

    local rayOrigin = Vector3.new(
        bestPart.Position.X,
        bestPart.Position.Y + bestPart.Size.Y + 64,
        bestPart.Position.Z
    )
    local rayLength = math.max(bestPart.Size.Y * 3 + 128, 256)
    local rayOk, rayResult = pcall(function()
        return workspace:Raycast(rayOrigin, Vector3.new(0, -rayLength, 0), rayParams)
    end)
    if rayOk and rayResult then
        surfaceY = rayResult.Position.Y
    end

    local standingClearance = humanoid.HipHeight + (root.Size.Y * 0.5) + 1.5
    local destination = Vector3.new(
        bestPart.Position.X,
        surfaceY + standingClearance,
        bestPart.Position.Z
    )

    RYU_STATE.areaAnchorCache[cacheKey] = destination
    RYU_STATE.areaAnchorRetryAt[cacheKey] = nil
    print(
        "[RYU] FS star top resolved:",
        area.Name,
        "part:", bestPart:GetFullName(),
        "position:", destination
    )
    return destination
end

local function resolveDynamicAreaPosition(area)
    if area.Name and tostring(area.Name):find("God Star", 1, true) then
        return resolveFSStarTopPosition(area)
    end

    if area.Position then
        return area.Position
    end

    if RYU_STATE.areaAnchorCache[area.Name] then
        return RYU_STATE.areaAnchorCache[area.Name]
    end

    if os.clock() < (RYU_STATE.areaAnchorRetryAt[area.Name] or 0) then
        return nil
    end
    local retryInterval = math.max(1, tonumber(area.AnchorRetryInterval) or 12)
    RYU_STATE.areaAnchorRetryAt[area.Name] = os.clock() + retryInterval

    local aliases = area.AnchorNames or {}
    local bestPosition = nil
    local bestScore = -math.huge

    -- One bounded-by-feature scan only when an unlocked dynamic area needs a locator.
    local stack = workspace:GetChildren()
    local processed = 0

    while #stack > 0 and not RYU_STATE.cleaned do
        local object = stack[#stack]
        stack[#stack] = nil

        local childrenOk, children = pcall(function()
            return object:GetChildren()
        end)
        if childrenOk then
            for _, child in ipairs(children) do
                stack[#stack + 1] = child
            end
        end

        if object:IsA("Model") or object:IsA("BasePart") then
            local objectName = normalizeAreaName(object.Name)
            local matchedAlias = nil

            for _, alias in ipairs(aliases) do
                if objectName == alias or objectName:find(alias, 1, true) then
                    matchedAlias = alias
                    break
                end
            end

            if matchedAlias then
                local candidatePosition = nil
                local score = objectName == matchedAlias and 1000 or 500

                if object:IsA("BasePart") then
                    candidatePosition = object.Position
                    score += math.min(object.Size.X * object.Size.Z, 100000) / 100000
                else
                    local preferredPart = nil
                    local preferredScore = -math.huge

                    for _, child in ipairs(object:GetDescendants()) do
                        if child:IsA("BasePart") then
                            local childName = normalizeAreaName(child.Name)
                            local childScore = child.Size.X * child.Size.Z / 1000

                            if childName:find("floor", 1, true)
                                or childName:find("ground", 1, true)
                                or childName:find("platform", 1, true)
                                or childName:find("center", 1, true)
                                or childName:find("spawn", 1, true)
                                or childName:find("zone", 1, true) then
                                childScore += 1000
                            end

                            if childScore > preferredScore then
                                preferredScore = childScore
                                preferredPart = child
                            end
                        end
                    end

                    if preferredPart then
                        candidatePosition = preferredPart.Position
                        score += math.min(preferredScore, 1000)
                    else
                        local pivotOk, pivot = pcall(function()
                            return object:GetPivot()
                        end)
                        if pivotOk then
                            candidatePosition = pivot.Position
                        end
                    end
                end

                if candidatePosition and score > bestScore then
                    bestScore = score
                    bestPosition = candidatePosition + Vector3.new(0, 4, 0)
                end
            end
        end

        processed += 1
        if processed % RYU_STATE.CONFIG.WORLD_SCAN_BATCH_SIZE == 0 then
            task.wait()
        end
    end

    if bestPosition then
        RYU_STATE.areaAnchorCache[area.Name] = bestPosition
        print("[RYU] Discovered area anchor:", area.Name, bestPosition)
    end

    return bestPosition
end

local function getAreaDestination(area)
    local position = resolveDynamicAreaPosition(area)
    if not position then
        return nil
    end
    local lookVector = area and area.LookVector
    if typeof(lookVector) == "Vector3" and lookVector.Magnitude > 0 then
        return CFrame.lookAt(position, position + lookVector)
    end
    return CFrame.new(position)
end

local function teleportToTrainingArea(statKey, index, area)
    if RYU_STATE.cleaned then return false, "hub finalizado" end
    if RYU_STATE.AUTOMATION_MANAGER.IsBlocked("AREA") then
        return false, "bloqueado por " .. tostring(RYU_STATE.AUTOMATION_MANAGER.GetOwner())
    end
    if statKey == "BT" then
        if not RYU_STATE.autoAreaBTEnabled then return false, "Auto Area BT esta desligado" end
        local activeList, activeMode, activeChainLevel =
            RYU_STATE.SMART_TRAINING.GetActiveBodyAreaList(readPlayerStatValue("BT") or 0)
        if not activeList or activeList[index] ~= area then
            return false, "a area selecionada mudou durante a validacao"
        end
    elseif statKey == "FS" then
        if not RYU_STATE.autoAreaFSEnabled then return false end
        local bestFSIndex = RYU_STATE.SMART_TRAINING.GetBestFSAreaIndex(readPlayerStatValue("FS") or 0)
        if RYU_STATE.FS_AREAS[index] ~= area or index ~= bestFSIndex then return false end
    elseif statKey == "PSY" and not RYU_STATE.autoAreaPsyEnabled then
        return false
    end

    local character = RYU_STATE.player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not character or not humanoid or not root or humanoid.Health <= 0 then
        return false, "personagem, Humanoid ou HumanoidRootPart indisponivel"
    end

    local destination = getAreaDestination(area)
    if RYU_STATE.cleaned then return false end
    if statKey == "BT" then
        local activeList, activeMode, activeChainLevel =
            RYU_STATE.SMART_TRAINING.GetActiveBodyAreaList(readPlayerStatValue("BT") or 0)
        if not RYU_STATE.autoAreaBTEnabled or not activeList or activeList[index] ~= area then
            return false, "a Chain/area mudou antes do teleporte"
        end
    elseif statKey == "FS" then
        local bestFSIndex = RYU_STATE.SMART_TRAINING.GetBestFSAreaIndex(readPlayerStatValue("FS") or 0)
        if not RYU_STATE.autoAreaFSEnabled or RYU_STATE.FS_AREAS[index] ~= area
            or index ~= bestFSIndex then
            return false
        end
    elseif statKey == "PSY" then
        local bestPsyIndex = getBestUnlockedAreaIndex(
            readPlayerStatValue("PSY") or 0,
            RYU_STATE.PSY_AREAS,
            "PSY"
        )
        if not RYU_STATE.autoAreaPsyEnabled
            or RYU_STATE.PSY_AREAS[index] ~= area
            or index ~= bestPsyIndex then
            return false
        end
    end
    if RYU_STATE.player.Character ~= character or humanoid.Health <= 0 or not root.Parent then
        return false, "personagem mudou ou morreu antes do teleporte"
    end
    if RYU_STATE.AUTOMATION_MANAGER.IsBlocked("AREA") then
        return false, "bloqueado antes do PivotTo por " .. tostring(RYU_STATE.AUTOMATION_MANAGER.GetOwner())
    end
    if not destination then
        local areaStatusLabel = statKey == "BT" and RYU_STATE.areaBTStatusLabel or (statKey == "FS" and RYU_STATE.areaFSStatusLabel or RYU_STATE.areaPsyStatusLabel)
        if areaStatusLabel then
            areaStatusLabel.Text = statKey .. ": ANCHOR NOT FOUND - " .. area.Name
            areaStatusLabel.TextColor3 = RYU_STATE.COLORS.Amber
        end

        local lastWarn = RYU_STATE.lastAreaDiagnosticAt[area.Name] or 0
        if os.clock() - lastWarn >= 12 then
            warn("[RYU] Area anchor not found; not guessing a teleport position:", area.Name)
            RYU_STATE.lastAreaDiagnosticAt[area.Name] = os.clock()
        end
        return false, "destino/coordenada nao resolvido para " .. tostring(area and area.Name)
    end

    RYU_STATE.AUTOMATION_MANAGER.AreaTeleportBusy = true
    local ok, err = pcall(function()
        character:PivotTo(destination)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end)
    RYU_STATE.AUTOMATION_MANAGER.AreaTeleportBusy = false

    if not ok then
        warn("[RYU] Area teleport failed:", statKey, area.Name, err)
        return false, "PivotTo falhou: " .. tostring(err)
    end

    -- Seed Auto Respawn's return point immediately, not after the next position sample.
    RYU_STATE.lastAliveCFrame = destination

    if statKey == "BT" then
        RYU_STATE.lastNavigatedBTIndex = index
        RYU_STATE.lastBTPositionCorrectionAt = os.clock()
    elseif statKey == "FS" then
        RYU_STATE.lastNavigatedFSIndex = index
    else
        RYU_STATE.lastNavigatedPsyIndex = index
    end

    print(string.format(
        "[RYU] Auto Area %s -> %s (%s)",
        statKey,
        area.Name,
        formatStatNumber(getAreaEntryRequirement(statKey, area))
    ))
    setStatus("AUTO AREA " .. statKey .. ": " .. area.Name, RYU_STATE.COLORS.Green)
    return true, "teleporte concluido"
end

local function updateAreaStatus(statKey, statValue, areaList, lastIndex, activeChainLevel)
    local statusLabel = statKey == "BT" and RYU_STATE.areaBTStatusLabel
        or (statKey == "FS" and RYU_STATE.areaFSStatusLabel or RYU_STATE.areaPsyStatusLabel)

    if not statusLabel then return end

    if type(statValue) ~= "number" then
        statusLabel.Text = statKey .. ": STAT NOT DETECTED"
        statusLabel.TextColor3 = RYU_STATE.COLORS.Amber
        return
    end

    local bestIndex = statKey == "FS"
        and RYU_STATE.SMART_TRAINING.GetBestFSAreaIndex(statValue)
        or getBestUnlockedAreaIndex(statValue, areaList, statKey)
    local currentName = bestIndex > 0 and areaList[bestIndex].Name or "Nenhuma area liberada"
    local nextArea = areaList[bestIndex + 1]

    if nextArea then
        local threshold = getAreaEntryRequirement(statKey, nextArea)
        local modeLabel = "NORMAL"
        if statKey == "FS" then
            modeLabel = "MULTIPLICADOR x" .. tostring(nextArea.Multiplier or 1)
        elseif statKey == "BT" then
            local chainLevel = activeChainLevel or (areaList[1] and areaList[1].ChainLevel)
            local areaType = chainLevel and ("CHAIN " .. (RYU_STATE.CHAIN_ROMANS[chainLevel] or "?"))
                or "BT NORMAL"
            modeLabel = areaType .. " • GATE +1 DIGITO"
        end
        statusLabel.Text = string.format(
            "%s [%s]: %s | PROX: %s @ %s | FALTAM %s",
            statKey,
            modeLabel,
            currentName,
            nextArea.Name,
            statKey == "BT"
                and formatBTRequirementValue(threshold, nextArea.Requirement, nextArea.EntryDecimals)
                or formatStatNumber(threshold),
            formatStatNumber(math.max(0, threshold - statValue))
        )
    elseif statKey == "BT" then
        local currentChainLevel = activeChainLevel or (areaList[1] and areaList[1].ChainLevel)
        local nextChainLevel = currentChainLevel and (currentChainLevel < 4)
            and (currentChainLevel + 1) or (not currentChainLevel and 1)
        local maxChainLevel = RYU_STATE.autoEquipChainEnabled and 4 or RYU_STATE.selectedChainLevel
        local nextChainAreas = nextChainLevel and RYU_STATE.CHAIN_BODY_AREAS[nextChainLevel]
        local nextChainArea = nextChainAreas and nextChainAreas[1]
        local nextChainRequirement = nextChainArea and getAreaEntryRequirement("BT", nextChainArea)
        local canEquipAt = nextChainLevel
            and RYU_STATE.SMART_TRAINING.ChainCanEquipRequirements[nextChainLevel]

        if nextChainLevel and nextChainLevel <= maxChainLevel and nextChainRequirement then
            local currentAreaType = currentChainLevel
                and ("CHAIN " .. (RYU_STATE.CHAIN_ROMANS[currentChainLevel] or "?"))
                or "BT NORMAL"
            local nextRoman = RYU_STATE.CHAIN_ROMANS[nextChainLevel] or tostring(nextChainLevel)
            if RYU_STATE.autoEquipChainEnabled and canEquipAt then
                statusLabel.Text = string.format(
                    "BT [%s]: %s | PROX CHAIN %s • EQUIPAR %s • AREA %s @ %s • FALTAM %s",
                    currentAreaType, currentName, nextRoman, formatStatNumber(canEquipAt),
                    nextChainArea.Name,
                    formatBTRequirementValue(nextChainRequirement, nextChainArea.Requirement, nextChainArea.EntryDecimals),
                    formatStatNumber(math.max(0, nextChainRequirement - statValue))
                )
            else
                statusLabel.Text = string.format(
                    "BT [%s]: ULTIMA AREA: %s | PROXIMA CHAIN %s / %s",
                    currentAreaType, currentName, nextRoman,
                    formatBTRequirementValue(nextChainRequirement, nextChainArea.Requirement, nextChainArea.EntryDecimals)
                )
            end
        else
            local currentAreaType = currentChainLevel
                and ("CHAIN " .. (RYU_STATE.CHAIN_ROMANS[currentChainLevel] or "?"))
                or "BT NORMAL"
            statusLabel.Text = string.format("BT [%s]: ULTIMA AREA (%s)", currentAreaType, currentName)
        end
    else
        statusLabel.Text = string.format("%s: ULTIMA AREA (%s)", statKey, currentName)
    end

    statusLabel.TextColor3 = bestIndex > lastIndex and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Sub
end

local function setAutoAreaBTStage(stageKey, message, color)
    if RYU_STATE.autoAreaBTStatusStage == stageKey then return end
    RYU_STATE.autoAreaBTStatusStage = stageKey
    setStatus(message, color or RYU_STATE.COLORS.Green)
end

local function evaluateAutoAreaBT(statValue)
    if type(statValue) ~= "number" then
        updateAreaStatus("BT", statValue, RYU_STATE.SMART_TRAINING.NormalBodyAreas, 0)
        if RYU_STATE.autoAreaBTEnabled then
            setAutoAreaBTStage("READ_BT", "AUTO AREA BT • LENDO BODY TOUGHNESS...", RYU_STATE.COLORS.Amber)
        end
        return
    end

    local areaList, areaMode, activeChainLevel = RYU_STATE.SMART_TRAINING.GetActiveBodyAreaList(statValue)
    local modeKey = areaMode == "CHAIN"
        and ("CHAIN_" .. tostring(activeChainLevel or 0))
        or "NORMAL"

    if modeKey ~= RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode then
        RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = modeKey
        RYU_STATE.lastNavigatedBTIndex = 0

        if areaMode == "NORMAL" then
            RYU_STATE.chainSelectionReady = true
        elseif areaMode == "CHAIN" and RYU_STATE.autoEquipChainEnabled then
            RYU_STATE.chainSelectionReady =
                RYU_STATE.autoChainReadyCharacter == RYU_STATE.player.Character
                and RYU_STATE.autoChainReadyLevel == activeChainLevel
                and RYU_STATE.chainSelectionReady == true
        elseif activeChainLevel ~= RYU_STATE.selectedChainLevel then
            RYU_STATE.chainSelectionReady = true
        end
    end

    updateAreaStatus("BT", statValue, areaList, RYU_STATE.lastNavigatedBTIndex, activeChainLevel)
    if not RYU_STATE.autoAreaBTEnabled then return end

    local bestIndex = getBestUnlockedAreaIndex(statValue, areaList, "BT")
    if bestIndex <= 0 then
        setAutoAreaBTStage("NO_AREA", "AUTO AREA BT • BT DETECTADO • NENHUMA AREA LIBERADA", RYU_STATE.COLORS.Amber)
        return
    end

    local targetArea = areaList[bestIndex]
    local chainLabel = activeChainLevel
        and ("CHAIN " .. (RYU_STATE.CHAIN_ROMANS[activeChainLevel] or tostring(activeChainLevel)))
        or "BT NORMAL"

    if bestIndex ~= RYU_STATE.lastNavigatedBTIndex then
        setAutoAreaBTStage(
            "NAVIGATE_" .. modeKey .. "_" .. tostring(bestIndex),
            "AUTO AREA BT • ENTRANDO EM: " .. targetArea.Name,
            RYU_STATE.COLORS.Accent
        )
        print(string.format(
            "[RYU BT] BT=%s | mode=%s | chain=%s | area=%s | index=%d",
            formatStatNumber(statValue), tostring(modeKey),
            tostring(activeChainLevel or "NORMAL"), tostring(targetArea.Name), bestIndex
        ))
        local moved, moveReason = teleportToTrainingArea("BT", bestIndex, targetArea)
        if not moved then
            local detail = tostring(moveReason or "motivo nao informado")
            setAutoAreaBTStage(
                "TELEPORT_FAILED_" .. modeKey .. "_" .. tostring(bestIndex) .. "_" .. detail:gsub("[^%w]", "_"),
                "AUTO AREA BT • TELEPORTE FALHOU: " .. detail,
                RYU_STATE.COLORS.Amber
            )
            warn("[RYU BT] Teleport not executed:", detail)
        end
        return
    end

    -- Continuous guardian: recover from knockback, death spawn, external teleports
    -- and manual movement. Resolve the destination once per cycle and report the live state.
    local character = RYU_STATE.player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or humanoid.Health <= 0 or not root then
        setAutoAreaBTStage("WAIT_CHARACTER", "AUTO AREA BT • AGUARDANDO PERSONAGEM...", RYU_STATE.COLORS.Amber)
        return
    end

    local destination = getAreaDestination(targetArea)
    local distance = destination and (root.Position - destination.Position).Magnitude
    local now = os.clock()
    if distance and distance > 28
        and now - (RYU_STATE.lastBTPositionCorrectionAt or 0) >= RYU_STATE.CONFIG.BT_POSITION_CORRECTION_INTERVAL then
        setAutoAreaBTStage(
            "CORRECT_" .. modeKey .. "_" .. tostring(bestIndex),
            "AUTO AREA BT • RETORNANDO PARA " .. targetArea.Name .. "...",
            RYU_STATE.COLORS.Accent
        )
        RYU_STATE.lastBTPositionCorrectionAt = now
        local recovered, recoverReason = teleportToTrainingArea("BT", bestIndex, targetArea)
        if not recovered then
            RYU_STATE.lastNavigatedBTIndex = 0
            local detail = tostring(recoverReason or "motivo nao informado")
            setAutoAreaBTStage(
                "CORRECTION_FAILED_" .. modeKey .. "_" .. tostring(bestIndex) .. "_" .. detail:gsub("[^%w]", "_"),
                "AUTO AREA BT • RETORNO FALHOU: " .. detail,
                RYU_STATE.COLORS.Amber
            )
            warn("[RYU BT] Position correction failed:", detail)
        end
    elseif distance and distance <= 28 then
        setAutoAreaBTStage(
            "ACTIVE_" .. modeKey .. "_" .. tostring(bestIndex),
            "AUTO AREA BT • " .. chainLabel .. " • " .. targetArea.Name,
            RYU_STATE.COLORS.Green
        )
    elseif not destination then
        setAutoAreaBTStage(
            "ANCHOR_" .. modeKey .. "_" .. tostring(bestIndex),
            "AUTO AREA BT • PROCURANDO LOCALIZADOR: " .. targetArea.Name,
            RYU_STATE.COLORS.Amber
        )
    end
end

local function equipPsyMeditateTool(character)
    character = character or RYU_STATE.player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not humanoid or humanoid.Health <= 0 then
        return false, "personagem/Humanoid indisponivel"
    end

    local tool = findToolByName(character, "Meditate")
    if not tool or not tool:IsA("Tool") then
        return false, "Meditate nao encontrada na Character/Backpack"
    end
    if tool.Parent == character then
        RYU_STATE.lastEquippedToolName = tool.Name
        return true, "Meditate ja equipada"
    end

    local equipOk, equipError = pcall(function()
        humanoid:EquipTool(tool)
    end)
    if not equipOk then
        return false, "Humanoid:EquipTool falhou: " .. tostring(equipError)
    end
    if tool.Parent ~= character then
        return false, "Meditate nao permaneceu equipada"
    end

    RYU_STATE.lastEquippedToolName = tool.Name
    return true, "Meditate equipada e confirmada"
end

local function setAutoAreaPsyStatus(message, color)
    if RYU_STATE.areaPsyStatusLabel and RYU_STATE.areaPsyStatusLabel.Parent then
        RYU_STATE.areaPsyStatusLabel.Text = tostring(message)
        RYU_STATE.areaPsyStatusLabel.TextColor3 = color or RYU_STATE.COLORS.Amber
    end
    setStatus(tostring(message), color or RYU_STATE.COLORS.Amber)
end

local function evaluateAutoAreaPsy(statValue)
    updateAreaStatus("PSY", statValue, RYU_STATE.PSY_AREAS, RYU_STATE.lastNavigatedPsyIndex)
    if not RYU_STATE.autoAreaPsyEnabled then return end

    -- Keep Meditate equipped even before First Lawn is unlocked or while PSY is temporarily unreadable.
    local character = RYU_STATE.player.Character
    local toolReady, toolReason = equipPsyMeditateTool(character)

    if type(statValue) ~= "number" then
        local message = not toolReady
            and ("AUTO AREA PSY • MEDITATE PENDENTE: " .. tostring(toolReason))
            or "AUTO AREA PSY • NAO FOI POSSIVEL LER PSY"
        setAutoAreaPsyStatus(message, RYU_STATE.COLORS.Amber)
        return
    end

    local bestIndex = getBestUnlockedAreaIndex(statValue, RYU_STATE.PSY_AREAS, "PSY")
    if bestIndex <= 0 then
        local firstArea = RYU_STATE.PSY_AREAS[1]
        local message = "AUTO AREA PSY • AGUARDANDO "
            .. formatStatNumber(getAreaEntryRequirement("PSY", firstArea))
        if not toolReady then
            message = message .. " • MEDITATE PENDENTE: " .. tostring(toolReason)
        end
        setAutoAreaPsyStatus(message, RYU_STATE.COLORS.Amber)
        return
    end

    local targetArea = RYU_STATE.PSY_AREAS[bestIndex]

    if bestIndex > RYU_STATE.lastNavigatedPsyIndex then
        local moved, moveReason = teleportToTrainingArea("PSY", bestIndex, targetArea)
        if not moved then
            setAutoAreaPsyStatus(
                "AUTO AREA PSY • TELEPORTE FALHOU: " .. tostring(moveReason or "motivo nao informado"),
                RYU_STATE.COLORS.Amber
            )
            warn("[RYU PSY] Teleport failed:", moveReason)
            return
        end
        toolReady, toolReason = equipPsyMeditateTool(character)
        if not toolReady then
            setAutoAreaPsyStatus("AUTO AREA PSY • MEDITATE PENDENTE: " .. tostring(toolReason), RYU_STATE.COLORS.Amber)
        end
        return
    end

    if bestIndex == RYU_STATE.lastNavigatedPsyIndex then
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local destination = root and getAreaDestination(targetArea)
        local distance = root and destination and (root.Position - destination.Position).Magnitude
        local now = os.clock()
        if distance and distance > 28
            and now - (RYU_STATE.lastPsyPositionCorrectionAt or 0) >= 8 then
            RYU_STATE.lastPsyPositionCorrectionAt = now
            local moved, moveReason = teleportToTrainingArea("PSY", bestIndex, targetArea)
            if not moved then
                setAutoAreaPsyStatus(
                    "AUTO AREA PSY • CORRECAO FALHOU: " .. tostring(moveReason or "motivo nao informado"),
                    RYU_STATE.COLORS.Amber
                )
                warn("[RYU PSY] Position correction failed:", moveReason)
            end
        end
    end

    if not toolReady then
        setAutoAreaPsyStatus("AUTO AREA PSY • MEDITATE PENDENTE: " .. tostring(toolReason), RYU_STATE.COLORS.Amber)
    end
end

local function evaluateAutoAreaFS(statValue)
    updateAreaStatus("FS", statValue, RYU_STATE.FS_AREAS, RYU_STATE.lastNavigatedFSIndex)
    if not RYU_STATE.autoAreaFSEnabled then return end

    local bestIndex = RYU_STATE.SMART_TRAINING.GetBestFSAreaIndex(statValue)
    if bestIndex <= 0 then
        return
    end

    local targetArea = RYU_STATE.FS_AREAS[bestIndex]
    if bestIndex <= RYU_STATE.lastNavigatedFSIndex then
        -- Keep the player centered on the orb if physics slides them down its side.
        local character = RYU_STATE.player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local destination = getAreaDestination(targetArea)
        local now = os.clock()
        local distance = root and destination and (root.Position - destination.Position).Magnitude or 0
        if root and destination and distance > 14
            and now - (RYU_STATE.lastFSPositionCorrectionAt or 0) >= 8 then
            RYU_STATE.lastFSPositionCorrectionAt = now
            teleportToTrainingArea("FS", bestIndex, targetArea)
        end
        return
    end

    teleportToTrainingArea("FS", bestIndex, targetArea)
end

-- Auto Area BT owns the short-cycle verified Chain selection pattern.
local autoChainNextMenuRetryAt = 0
local autoChainLastCharacter = nil

-- Never leave the activation message on screen when another automation owns a lock.
local function getAutoAreaBTBlockReason()
    if RYU_STATE.pendingReturn then return "RETORNO POS-MORTE" end
    if RYU_STATE.chainRunBusy then return "SELECAO DE CHAIN" end
    if RYU_STATE.questInteractionBusy then return "QUEST INTERAGINDO" end
    if RYU_STATE.autoClaimBusy then return "AUTO CLAIM" end
    if RYU_STATE.AUTOMATION_MANAGER.AreaTeleportBusy then return "TELEPORTE EM ANDAMENTO" end
    if RYU_STATE.AUTOMATION_MANAGER.HuntBusy and not RYU_STATE.AUTOMATION_MANAGER.HuntWaiting then
        return "AUTO HUNT"
    end
    if RYU_STATE.questActionBusy and not RYU_STATE.AUTOMATION_MANAGER.QuestActionAllowsArea then
        return "AUTO QUEST"
    end
    if RYU_STATE.BODY_TOOL_SWITCH.MenuBusy then
        return "SELETOR OCUPADO: " .. tostring(RYU_STATE.BODY_TOOL_SWITCH.MenuBusy)
    end
    return nil
end

local function runAutoChainCycle()
    if RYU_STATE.cleaned or not RYU_STATE.autoEquipChainEnabled then return end
    local blockReason = getAutoAreaBTBlockReason()
    if blockReason then
        setAutoAreaBTStage(
            "WAIT_" .. blockReason:gsub("[^%w]", "_"),
            "AUTO AREA BT • AGUARDANDO: " .. blockReason,
            RYU_STATE.COLORS.Amber
        )
        return
    end

    local character = RYU_STATE.player.Character
    if character ~= autoChainLastCharacter then
        autoChainLastCharacter = character
        autoChainNextMenuRetryAt = 0
    end
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not humanoid or humanoid.Health <= 0 then return end

    local currentBT = readPlayerStatValue("BT")
    if currentBT == nil then
        setStatus("AUTO CHAIN • NAO FOI POSSIVEL LER BT", RYU_STATE.COLORS.Amber)
        return
    end

    -- Keep the current Chain until the next Chain's first area is genuinely usable.
    local targetLevel = getBestAutoChainLevel(currentBT)
    if not targetLevel then
        RYU_STATE.chainSelectionReady = true
        setStatus("AUTO CHAIN • AGUARDANDO 25T BT PARA CHAIN I", RYU_STATE.COLORS.Sub)
        return
    end

    if RYU_STATE.selectedChainLevel ~= targetLevel then
        RYU_STATE.selectedChainLevel = targetLevel
        RYU_STATE.autoChainReadyCharacter = nil
        RYU_STATE.autoChainReadyLevel = nil
        RYU_STATE.lastNavigatedBTIndex = 0
        RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = nil
        saveSettings()
        updateAllToggles()
    end

    if RYU_STATE.autoChainReadyCharacter == character
        and RYU_STATE.autoChainReadyLevel == targetLevel then
        RYU_STATE.chainSelectionReady = true
        return
    end

    -- Chain selection is intentionally delayed until the character has reached
    -- the corresponding BT area. Auto Area BT navigates first, then equips BTWeight.
    local targetAreas, targetMode, activeChainLevel =
        RYU_STATE.SMART_TRAINING.GetActiveBodyAreaList(currentBT)
    if targetMode == "CHAIN" and activeChainLevel == targetLevel then
        local bestAreaIndex = getBestUnlockedAreaIndex(currentBT, targetAreas, "BT")
        local targetArea = bestAreaIndex > 0 and targetAreas[bestAreaIndex] or nil
        local destination = targetArea and getAreaDestination(targetArea) or nil
        local root = character:FindFirstChild("HumanoidRootPart")
        if targetArea and destination and root
            and (root.Position - destination.Position).Magnitude > 28 then
            setAutoAreaBTStage(
                "MOVE_BEFORE_CHAIN_" .. tostring(targetLevel) .. "_" .. tostring(bestAreaIndex),
                "AUTO AREA BT • INDO PARA " .. targetArea.Name .. " ANTES DA CHAIN",
                RYU_STATE.COLORS.Accent
            )
            return
        elseif targetArea and not destination then
            setAutoAreaBTStage(
                "AREA_DESTINATION_BEFORE_CHAIN_" .. tostring(targetLevel),
                "AUTO AREA BT • AGUARDANDO LOCALIZADOR DE " .. targetArea.Name,
                RYU_STATE.COLORS.Amber
            )
            return
        end
    end

    if RYU_STATE.BODY_TOOL_SWITCH.MenuBusy or os.clock() < autoChainNextMenuRetryAt then
        local busyReason = RYU_STATE.BODY_TOOL_SWITCH.MenuBusy
            and ("SELETOR OCUPADO: " .. tostring(RYU_STATE.BODY_TOOL_SWITCH.MenuBusy))
            or "INTERVALO DE TROCA DE FERRAMENTA"
        setAutoAreaBTStage(
            "WAIT_TOOL_SWITCH_" .. tostring(RYU_STATE.BODY_TOOL_SWITCH.MenuBusy or "COOLDOWN"),
            "AUTO AREA BT • AGUARDANDO: " .. busyReason,
            RYU_STATE.COLORS.Amber
        )
        return
    end
    if not waitForBodyToolSwitch("CHAIN", character) then
        setAutoAreaBTStage(
            "WAIT_BODY_TOOL_SWITCH",
            "AUTO AREA BT • AGUARDANDO TROCA DE FERRAMENTA",
            RYU_STATE.COLORS.Amber
        )
        return
    end
    if RYU_STATE.cleaned or not RYU_STATE.autoEquipChainEnabled
        or RYU_STATE.player.Character ~= character or humanoid.Health <= 0 then return end

    RYU_STATE.chainRunBusy = true
    RYU_STATE.chainSelectionReady = false
    local roman = RYU_STATE.CHAIN_ROMANS[targetLevel] or tostring(targetLevel)
    setStatus("AUTO CHAIN • SELECIONANDO CHAIN " .. roman, RYU_STATE.COLORS.Amber)
    local callOk, selected, reason = pcall(selectChainLevel, character, targetLevel)
    RYU_STATE.chainRunBusy = false

    if callOk and selected == true then
        RYU_STATE.chainSelectionReady = true
        RYU_STATE.autoChainReadyCharacter = character
        RYU_STATE.autoChainReadyLevel = targetLevel
        RYU_STATE.lastNavigatedBTIndex = 0
        RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = nil
        RYU_STATE.lastBTPositionCorrectionAt = 0
        markBodyToolFamily("CHAIN")
        if RYU_STATE.autoDumbbellEnabled then RYU_STATE.forceDumbbellReselect = true end
        setStatus("CHAIN " .. roman .. " CONFIRMADA • BT " .. formatStatNumber(currentBT), RYU_STATE.COLORS.Green)
        saveSettings()
        updateAllToggles()
        print("[RYU CHAIN] Auto selection confirmed -> Chain " .. roman .. " | BT=" .. formatStatNumber(currentBT))
    else
        autoChainNextMenuRetryAt = os.clock() + 3.0
        RYU_STATE.chainSelectionReady = false
        local failure = callOk and tostring(reason or "selecao nao confirmada") or tostring(selected)
        setStatus("AUTO CHAIN " .. roman .. " • RETRY EM 3s • " .. failure, RYU_STATE.COLORS.Amber)
        warn("[RYU CHAIN] Automatic selection failed:", failure)
    end
end

task.spawn(function()
    while not RYU_STATE.cleaned do
        if RYU_STATE.autoEquipChainEnabled then
            local ok, err = pcall(runAutoChainCycle)
            if not ok then
                RYU_STATE.chainRunBusy = false
                if RYU_STATE.BODY_TOOL_SWITCH.MenuBusy == "CHAIN" then
                    RYU_STATE.BODY_TOOL_SWITCH.MenuBusy = nil
                end
                warn("[RYU CHAIN] Auto cycle error; retrying:", err)
                autoChainNextMenuRetryAt = os.clock() + 3.0
            end
            task.wait(0.20)
        else
            autoChainLastCharacter = nil
            autoChainNextMenuRetryAt = 0
            task.wait(0.65)
        end
    end
end)

-- Auto Area routes stay isolated so one transient Workspace failure cannot kill the monitor.
local areaMonitorLastErrorAt = {}
local function runAreaMonitorRoute(routeName, callback)
    local ok, err = pcall(callback)
    if ok then return true end
    local now = os.clock()
    if now - (areaMonitorLastErrorAt[routeName] or 0) >= 10 then
        areaMonitorLastErrorAt[routeName] = now
        warn("[RYU] Auto Area " .. routeName .. " monitor error; retrying:", err)
    end
    if routeName == "BT" and RYU_STATE.areaBTStatusLabel and RYU_STATE.areaBTStatusLabel.Parent then
        RYU_STATE.areaBTStatusLabel.Text = "BT: MONITOR ERROR • RETRYING"
        RYU_STATE.areaBTStatusLabel.TextColor3 = RYU_STATE.COLORS.Amber
    elseif routeName == "PSY" and RYU_STATE.areaPsyStatusLabel and RYU_STATE.areaPsyStatusLabel.Parent then
        RYU_STATE.areaPsyStatusLabel.Text = "PSY: MONITOR ERROR • RETRYING"
        RYU_STATE.areaPsyStatusLabel.TextColor3 = RYU_STATE.COLORS.Amber
    end
    return false
end

task.spawn(function()
    while not RYU_STATE.cleaned do
        local blocked = RYU_STATE.AUTOMATION_MANAGER.IsBlocked("AREA")
        if blocked and RYU_STATE.autoAreaBTEnabled then
            local blockReason = getAutoAreaBTBlockReason()
            if blockReason then
                setAutoAreaBTStage(
                    "AREA_WAIT_" .. blockReason:gsub("[^%w]", "_"),
                    "AUTO AREA BT • AGUARDANDO: " .. blockReason,
                    RYU_STATE.COLORS.Amber
                )
            end
        end
        if not blocked then
            if RYU_STATE.autoAreaBTEnabled then
                runAreaMonitorRoute("BT", function()
                    evaluateAutoAreaBT(readPlayerStatValue("BT"))
                end)
            end
            if RYU_STATE.autoAreaFSEnabled then
                runAreaMonitorRoute("FS", function()
                    evaluateAutoAreaFS(readPlayerStatValue("FS"))
                end)
            end
            if RYU_STATE.autoAreaPsyEnabled then
                runAreaMonitorRoute("PSY", function()
                    evaluateAutoAreaPsy(readPlayerStatValue("PSY"))
                end)
            end
        end
        local scanInterval = RYU_STATE.autoAreaBTEnabled
            and RYU_STATE.CONFIG.AUTO_AREA_BT_SCAN_INTERVAL
            or RYU_STATE.CONFIG.AUTO_AREA_SCAN_INTERVAL
        task.wait(scanInterval)
    end
end)

--// AUTO QUEST + SATH MAIN QUEST HANDLER
--// Resolves the active Main Quest tier from the 30-tier catalog, saved Sath checkpoint,
--// optional active-tier marker, and live player stats. Stat objective text is not scraped
--// from old quest/history rows; remaining = catalog goal - current stat.
--// Supported stat tasks: FS, BT, PSY, MS and JF. Combat tasks use active kill progress.
--// =====================================================================

RYU_STATE.QUEST_STAT_PRIORITY = {
    BT = 1,
    FS = 2,
    PSY = 3,
    MS = 4,
    JF = 5,
}

RYU_STATE.QUEST_STAT_NAMES = {
    FS = {"fist strength", "fiststrength"},
    BT = {"body toughness", "bodytoughness"},
    PSY = {"psychic power", "psychicpower"},
    MS = {"movement speed", "movementspeed"},
    JF = {"jump force", "jumpforce", "jump power"},
}

RYU_STATE.QUEST_TRAINING_ANCHORS = {
    FS_ROCK = {Name = "Rock", AnchorNames = {"rock", "fistrock", "trainingrock"}},
    FS_CRYSTAL = {Name = "Crystal", AnchorNames = {"crystal", "bluecrystal", "fistcrystal"}},
    FS_BLUE_STAR = {Name = "Blue God Star", AnchorNames = {"bluegodstar", "blue star", "bluestar"}},
    FS_GREEN_STAR = {Name = "Green God Star", AnchorNames = {"greengodstar", "green star", "greenstar"}},
    FS_RED_STAR = {Name = "Red God Star", AnchorNames = {"redgodstar", "red star", "redstar"}},
    MS_TREADMILL = {Name = "Treadmill", AnchorNames = {"treadmill", "speedtreadmill", "movementtreadmill"}},
    JF_TRAMPOLINE = {Name = "Trampoline", AnchorNames = {"trampoline", "jumptrampoline", "jumptraining"}},
}

local function questSetStatus(message, color)
    if RYU_STATE.questStatusLabel and RYU_STATE.questStatusLabel.Parent then
        RYU_STATE.questStatusLabel.Text = "MISSOES: " .. tostring(message)
        RYU_STATE.questStatusLabel.TextColor3 = color or RYU_STATE.COLORS.Sub
    end
end

local function normalizeQuestText(value)
    return tostring(value or ""):lower():gsub("[%c]", " "):gsub("%s+", " ")
end

local function getQuestStatKey(text)
    local normalized = normalizeQuestText(text)
    local bestKey = nil
    local bestPosition = nil

    for statKey, names in pairs(RYU_STATE.QUEST_STAT_NAMES) do
        for _, phrase in ipairs(names) do
            local position = normalized:find(phrase, 1, true)
            if position and (not bestPosition or position < bestPosition) then
                bestPosition = position
                bestKey = statKey
            end
        end
    end

    return bestKey
end

local function parseQuestNumberToken(token)
    if not token then return nil end
    token = tostring(token):gsub("[%s]", "")
    return parseStatNumber(token)
end

local function extractQuestProgressAndGoal(text, statKey)
    local source = tostring(text or "")
    local lower = source:lower()
    local phrases = RYU_STATE.QUEST_STAT_NAMES[statKey] or {}
    local bestPosition, bestPhrase = nil, nil

    for _, phrase in ipairs(phrases) do
        local position = lower:find(phrase, 1, true)
        if position and (not bestPosition or position < bestPosition) then
            bestPosition = position
            bestPhrase = phrase
        end
    end

    if not bestPosition or not bestPhrase then
        return nil, nil, nil
    end

    local nextStatPosition = nil
    for otherKey, otherPhrases in pairs(RYU_STATE.QUEST_STAT_NAMES) do
        if otherKey ~= statKey then
            for _, phrase in ipairs(otherPhrases) do
                local position = lower:find(phrase, bestPosition + #bestPhrase, true)
                if position and (not nextStatPosition or position < nextStatPosition) then
                    nextStatPosition = position
                end
            end
        end
    end

    local segmentEnd = nextStatPosition and (nextStatPosition - 1) or #source
    local before = source:sub(1, bestPosition - 1)
    local after = source:sub(bestPosition + #bestPhrase, segmentEnd)

    local progressToken, goalToken = after:match("([%d][%d%.,]*%s*[A-Za-z]*)%s*/%s*([%d][%d%.,]*%s*[A-Za-z]*)")
    if progressToken and goalToken then
        local progress = parseQuestNumberToken(progressToken)
        local goal = parseQuestNumberToken(goalToken)
        if progress and goal and goal > 0 then
            return progress, goal, goal
        end
    end

    local requiredToken = after:match("[Rr]equired%s*[:%-]?%s*([%d][%d%.,]*%s*[A-Za-z]*)")
        or after:match("^%s*[:%-]?%s*([%d][%d%.,]*%s*[A-Za-z]*)")
        or after:match("[Tt]rain%s+([%d][%d%.,]*%s*[A-Za-z]*)")
        or after:match("[Tt]o%s+([%d][%d%.,]*%s*[A-Za-z]*)")
        or after:match("[Uu]p%s+to%s+([%d][%d%.,]*%s*[A-Za-z]*)")

    if not requiredToken then
        requiredToken = before:match("([%d][%d%.,]*%s*[A-Za-z]*)%s*[Tt]rain%s*$")
            or before:match("([%d][%d%.,]*%s*[A-Za-z]*)%s*$")
    end

    if requiredToken then
        local goal = parseQuestNumberToken(requiredToken)
        if goal and goal > 0 then
            return nil, nil, goal
        end
    end

    return nil, nil, nil
end

RYU_STATE.guiContextCache = setmetatable({}, {__mode = "k"})
local function getNearbyGuiContext(object, maxDepth)
    if not object then return "" end
    local now = os.clock()
    local depthLimit = maxDepth or 4
    local cached = RYU_STATE.guiContextCache[object]
    if cached and cached.Depth == depthLimit and now - cached.At <= 0.30 then
        return cached.Text
    end

    local parts = {}
    local current = object
    local depth = 0

    -- Full path carries internal names such as MainQuestFrame even when
    -- the tracker itself is nested several levels below PlayerGui.
    local okPath, fullName = pcall(function()
        return object:GetFullName()
    end)
    if okPath and fullName then
        table.insert(parts, fullName)
    end

    while current and depth <= (maxDepth or 4) do
        table.insert(parts, current.Name or "")
        if current:IsA("TextLabel") or current:IsA("TextButton") or current:IsA("TextBox") then
            table.insert(parts, current.Text or "")
        end

        local okChildren, children = pcall(function()
            return current:GetChildren()
        end)
        if okChildren then
            -- Sibling text is useful when a task title and its progress label
            -- are separate objects inside the same row.
            for index, child in ipairs(children) do
                if index > 32 then break end
                if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
                    table.insert(parts, child.Text or "")
                    table.insert(parts, child.Name or "")
                end
            end
        end

        local joined = table.concat(parts, " ")
        local lower = joined:lower()
        if lower:find("mainquest", 1, true)
            or lower:find("main quest", 1, true)
            or lower:find("sath", 1, true) then
            break
        end

        current = current.Parent
        depth += 1
    end

    local result = table.concat(parts, " ")
    RYU_STATE.guiContextCache[object] = {At = now, Depth = depthLimit, Text = result}
    return result
end

-- Read only the objective's own row (source + at most two parents).
-- This avoids a completed sibling or an ancestor quest panel marking every
-- objective as complete. Word boundaries also prevent "incomplete" matching.
RYU_STATE.objectiveHasVisibleCompletion = function(source)
    local current = source
    for depth = 1, 2 do
        current = current and current.Parent
        if not current then break end

        local context = collectGuiText(current):lower()
        local explicitlyIncomplete = context:match("%f[%a]incomplete%f[%A]")
            or context:find("not complete", 1, true)
            or context:find("not completed", 1, true)

        if not explicitlyIncomplete then
            if context:find("ready to claim", 1, true)
                or context:match("%f[%a]completed%f[%A]")
                or context:match("%f[%a]claimed%f[%A]")
                or context:find("100%", 1, true) then
                return true
            end
        end

        local descendants = RYU_STATE.getCachedDescendants(current, 0.20)
        if descendants then
            for _, descendant in ipairs(descendants) do
                if descendant:IsA("Frame") then
                    local name = descendant.Name:lower()
                    if name:find("progressfill", 1, true)
                        or name:find("barfill", 1, true)
                        or name == "fill" then
                        local parent = descendant.Parent
                        if parent and parent:IsA("GuiObject") and parent.AbsoluteSize.X > 0 then
                            local ratio = descendant.AbsoluteSize.X / parent.AbsoluteSize.X
                            if ratio >= 0.995 then
                                return true
                            end
                        end
                    end
                end
            end
        end
    end
    return false
end

local function extractCombatProgressAndGoal(text)
    local source = tostring(text or "")
    local progressToken, goalToken = source:match("([%d][%d%.,]*%s*[A-Za-z]*)%s*/%s*([%d][%d%.,]*%s*[A-Za-z]*)")
    if progressToken and goalToken then
        local progress = parseQuestNumberToken(progressToken)
        local goal = parseQuestNumberToken(goalToken)
        if progress and goal and goal > 0 then
            return progress, goal
        end
    end

    local goalTokenOnly = source:match("[Kk]ill%s+([%d][%d%.,]*%s*[A-Za-z]*)")
        or source:match("[Dd]efeat%s+([%d][%d%.,]*%s*[A-Za-z]*)")
        or source:match("[Ee]liminate%s+([%d][%d%.,]*%s*[A-Za-z]*)")
    local goal = parseQuestNumberToken(goalTokenOnly)
    if goal and goal > 0 then
        return nil, goal
    end

    return nil, nil
end

RYU_STATE.MAIN_QUEST_CATALOG = {
    {Tier = 1, Tasks = {{Stat="FS", Goal=20}, {Stat="BT", Goal=20}}},
    {Tier = 2, Tasks = {{Stat="MS", Goal=20}, {Stat="JF", Goal=20}}},
    {Tier = 3, Tasks = {{Stat="PSY", Goal=100}}},
    {Tier = 4, Tasks = {{Stat="FS", Goal=1e3}}},
    {Tier = 5, Tasks = {{Stat="BT", Goal=1e3}}},
    {Tier = 6, Tasks = {{Stat="MS", Goal=1e3}, {Stat="PSY", Goal=1e3}}},
    {Tier = 7, Tasks = {{Stat="JF", Goal=1e3}}},
    {Tier = 8, Tasks = {{Stat="MS", Goal=10e3}}},
    {Tier = 9, Tasks = {{Stat="JF", Goal=10e3}, {Stat="PSY", Goal=10e3}}},
    {Tier = 10, Tasks = {{Stat="FS", Goal=100e3}}},
    {Tier = 11, Tasks = {{Stat="PSY", Goal=100e3}}},
    {Tier = 12, Tasks = {{Stat="FS", Goal=1e6}, {Stat="BT", Goal=1e6}, {Stat="PSY", Goal=1e6}}},
    {Tier = 13, Tasks = {{Stat="BT", Goal=10e6}, {Stat="PSY", Goal=10e6}}},
    {Tier = 14, Tasks = {{Stat="FS", Goal=50e6}, {Stat="MS", Goal=500e3}}},
    {Tier = 15, Tasks = {{Stat="BT", Goal=100e6}, {Stat="KILL", Goal=10, Target="City Bullies"}}},
    {Tier = 16, Tasks = {{Stat="PSY", Goal=500e6}}},
    {Tier = 17, Tasks = {{Stat="MS", Goal=1e6}, {Stat="JF", Goal=1e6}, {Stat="PSY", Goal=1e9}}},
    {Tier = 18, Tasks = {{Stat="FS", Goal=1e9}, {Stat="BT", Goal=1e9}}},
    {Tier = 19, Tasks = {{Stat="PSY", Goal=100e9}}},
    {Tier = 20, Tasks = {{Stat="FS", Goal=10e9}, {Stat="BT", Goal=100e9}}},
    {Tier = 21, Tasks = {{Stat="FS", Goal=100e9}, {Stat="BT", Goal=6e12}, {Stat="PSY", Goal=500e9}}},
    {Tier = 22, Tasks = {{Stat="FS", Goal=1e12}, {Stat="BT", Goal=25e12}, {Stat="PSY", Goal=5e12}}},
    {Tier = 23, Tasks = {{Stat="FS", Goal=250e12}, {Stat="BT", Goal=200e12}, {Stat="PSY", Goal=50e12}}},
    {Tier = 24, Tasks = {{Stat="FS", Goal=5e15}, {Stat="BT", Goal=3e15}, {Stat="PSY", Goal=2e15}}},
    {Tier = 25, Tasks = {{Stat="PSY", Goal=100e15}}},
    {Tier = 26, Tasks = {{Stat="FS", Goal=250e15}, {Stat="PSY", Goal=2e18}, {Stat="MS", Goal=100e6}, {Stat="JF", Goal=100e6}}},
    {Tier = 27, Tasks = {{Stat="BT", Goal=200e15}, {Stat="PSY", Goal=20e18}}},
    {Tier = 28, Tasks = {{Stat="FS", Goal=10e18}, {Stat="BT", Goal=5e18}, {Stat="KILL", Goal=10, Target="Rogue"}}},
    {Tier = 29, Tasks = {{Stat="BT", Goal=250e18}, {Stat="PSY", Goal=1e21}}},
    {Tier = 30, Tasks = {{Stat="FS", Goal=400e18}, {Stat="BT", Goal=2e21}, {Stat="PSY", Goal=25e21}}},
}

RYU_STATE.MAIN_QUEST.ReadTierHint = function()
    for _, root in ipairs(getQuestGuiRoots()) do
        local ok, descendants = true, RYU_STATE.getCachedDescendants(root, 0.35)
        if ok then
            for _, object in ipairs(descendants) do
                if (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox"))
                    and not (RYU_STATE.gui and object:IsDescendantOf(RYU_STATE.gui))
                    and isGuiVisible(object) then
                    local path = ""
                    pcall(function() path = object:GetFullName():lower() end)
                    local compactPath = path:gsub("[^%w]", "")
                    if not compactPath:find("daily", 1, true)
                        and not compactPath:find("weekly", 1, true)
                        and not compactPath:find("history", 1, true)
                        and not compactPath:find("archive", 1, true) then
                        local context = getNearbyGuiContext(object, 2):lower()
                        local isMain = compactPath:find("mainquest", 1, true)
                            or compactPath:find("activequest", 1, true)
                            or compactPath:find("currentquest", 1, true)
                            or compactPath:find("sathquest", 1, true)
                            or context:find("main quest", 1, true)
                            or context:find("mainquest", 1, true)
                        if isMain then
                            local raw = tostring(object.Text or "") .. " " .. context .. " " .. path
                            local tierText = raw:match("[Tt]ier%s*#?%s*(%d+)")
                                or raw:match("[Mm]ain%s*[Qq]uest%s*#?%s*(%d+)")
                            local tier = tonumber(tierText)
                            if tier and tier >= 1 and tier <= 30 then
                                return tier
                            end
                        end
                    end
                end
            end
        end
    end
    return nil
end

RYU_STATE.MAIN_QUEST.ReadKillProgress = function(targetName, expectedGoal)
    local targetKey = normalizeQuestText(targetName):gsub("[^%w]", "")
    local bestProgress = nil
    local bestGoal = expectedGoal
    local bestSource = nil
    local visibleTarget = false

    for _, root in ipairs(getQuestGuiRoots()) do
        local ok, descendants = true, RYU_STATE.getCachedDescendants(root, 0.35)
        if ok then
            for _, object in ipairs(descendants) do
                if (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox"))
                    and not (RYU_STATE.gui and object:IsDescendantOf(RYU_STATE.gui))
                    and isGuiVisible(object) then
                    local path = ""
                    pcall(function() path = object:GetFullName():lower() end)
                    local compactPath = path:gsub("[^%w]", "")
                    if not compactPath:find("daily", 1, true)
                        and not compactPath:find("weekly", 1, true)
                        and not compactPath:find("history", 1, true)
                        and not compactPath:find("archive", 1, true) then
                        local context = getNearbyGuiContext(object, 2)
                        local lower = normalizeQuestText(context .. " " .. tostring(object.Text or ""))
                        local compactText = lower:gsub("[^%w]", "")
                        local isMain = compactPath:find("mainquest", 1, true)
                            or compactPath:find("activequest", 1, true)
                            or compactPath:find("currentquest", 1, true)
                            or compactPath:find("sathquest", 1, true)
                            or lower:find("main quest", 1, true)
                        if isMain and compactText:find(targetKey, 1, true) then
                            visibleTarget = true
                            local progress, goal = extractCombatProgressAndGoal(context .. " " .. tostring(object.Text or ""))
                            if progress ~= nil and goal ~= nil then
                                if not bestProgress or progress > bestProgress then
                                    bestProgress = progress
                                    bestGoal = goal
                                    bestSource = object
                                end
                            elseif RYU_STATE.objectiveHasVisibleCompletion(object) then
                                bestProgress = expectedGoal
                                bestGoal = expectedGoal
                                bestSource = object
                            end
                        end
                    end
                end
            end
        end
    end

    return bestProgress, bestGoal, bestSource, visibleTarget
end

local function findMainQuestObjectives()
    local catalog = RYU_STATE.MAIN_QUEST_CATALOG
    local mainQuest = RYU_STATE.MAIN_QUEST
    local visibleTier = mainQuest.ReadTierHint()
    mainQuest.TierHint = visibleTier

    -- Start from the active tier label when available. Otherwise infer progress
    -- from the first unmet catalog requirement and the saved claim checkpoint.
    local startTier = math.clamp((mainQuest.LastClaimedTier or 0) + 1, 1, 31)
    if visibleTier then
        startTier = math.max(startTier, visibleTier)
    end

    -- Infer already-passed tiers from the live stat values. Kill tiers are only
    -- inferred complete when a later tier's stat requirements are already met
    -- and their kill row is not currently visible in the active Main Quest UI.
    local inferredCompleted = math.max(0, startTier - 1)
    for tierIndex = startTier, #catalog do
        local tier = catalog[tierIndex]
        local tierStatsComplete = true
        local tierKillComplete = true
        for _, taskData in ipairs(tier.Tasks) do
            if taskData.Stat ~= "KILL" then
                local current = readPlayerStatValue(taskData.Stat) or 0
                if current < taskData.Goal then tierStatsComplete = false end
            else
                local progress, goal, source, isVisible = mainQuest.ReadKillProgress(taskData.Target, taskData.Goal)
                if progress ~= nil and goal ~= nil then
                    if progress < goal then tierKillComplete = false end
                elseif isVisible then
                    tierKillComplete = false
                else
                    local nextTier = catalog[tierIndex + 1]
                    local nextTierStatsMet = nextTier ~= nil
                    if nextTier then
                        for _, nextTask in ipairs(nextTier.Tasks) do
                            if nextTask.Stat ~= "KILL" then
                                local nextValue = readPlayerStatValue(nextTask.Stat) or 0
                                if nextValue < nextTask.Goal then nextTierStatsMet = false end
                            end
                        end
                    end
                    tierKillComplete = nextTierStatsMet
                end
            end
        end

        if tierStatsComplete and tierKillComplete then
            inferredCompleted = tier.Tier
        else
            break
        end
    end

    -- Use the later of the explicit tier marker and stat-based inference.
    -- This prevents an old/stale Tier 1 card from dragging an advanced account
    -- back to the beginning when the live attributes already prove later progress.
    local selectedTierNumber = math.max(startTier, inferredCompleted + 1, visibleTier or 0)
    if visibleTier and visibleTier > (mainQuest.LastClaimedTier or 0) + 1 then
        mainQuest.LastClaimedTier = math.clamp(visibleTier - 1, 0, 30)
        RYU_STATE.CONFIG.MAIN_QUEST_LAST_CLAIMED_TIER = mainQuest.LastClaimedTier
        saveSettings()
    end
    if selectedTierNumber > 30 then
        mainQuest.ActiveTier = nil
        RYU_STATE.activeQuestSummary = "MAIN QUEST: TODAS AS 30 TIERS CONCLUIDAS"
        RYU_STATE.activeQuestProgressSummary = "Nao ha requisitos de atributos pendentes no catalogo Main Quest."
        RYU_STATE.activeQuestCompletionSummary = "30/30 TIERS CONCLUIDAS"
        if RYU_STATE.activeQuestNameLabel and RYU_STATE.activeQuestNameLabel.Parent then
            RYU_STATE.activeQuestNameLabel.Text = "TODAS AS MAIN QUESTS CONCLUIDAS"
            RYU_STATE.activeQuestProgressLabel.Text = RYU_STATE.activeQuestProgressSummary
        end
        return {}
    end

    local selectedTier = catalog[selectedTierNumber]
    if not selectedTier then return {} end

    mainQuest.ActiveTier = selectedTier.Tier
    local objectives = {}
    local summaryParts = {}
    local completedCount = 0

    for _, taskData in ipairs(selectedTier.Tasks) do
        local objective = {
            Stat = taskData.Stat,
            Goal = taskData.Goal,
            ProgressGoal = taskData.Goal,
            Text = taskData.Stat == "KILL"
                and ("Defeat " .. tostring(taskData.Goal) .. " " .. taskData.Target)
                or ("Train " .. formatStatNumber(taskData.Goal) .. " " .. taskData.Stat),
            Context = taskData.Stat == "KILL" and taskData.Target or "MAIN QUEST TIER " .. tostring(selectedTier.Tier),
            Tier = selectedTier.Tier,
            Target = taskData.Target,
        }

        if taskData.Stat == "KILL" then
            local progress, goal, source = mainQuest.ReadKillProgress(taskData.Target, taskData.Goal)
            objective.Progress = progress
            objective.ProgressGoal = goal or taskData.Goal
            objective.Source = source
        else
            objective.Progress = readPlayerStatValue(taskData.Stat)
            objective.Remaining = objective.Progress ~= nil
                and math.max(0, taskData.Goal - objective.Progress)
                or nil
        end

        local isComplete = objective.Progress ~= nil
            and objective.ProgressGoal ~= nil
            and objective.Progress >= objective.ProgressGoal
        if not isComplete and objective.Stat ~= "KILL" then
            isComplete = RYU_STATE.objectiveHasVisibleCompletion(objective.Source)
        elseif not isComplete and objective.Stat == "KILL" and objective.Source then
            isComplete = RYU_STATE.objectiveHasVisibleCompletion(objective.Source)
        end

        if isComplete then
            completedCount += 1
        end

        local marker = isComplete and "[OK] " or "[PENDENTE] "
        if objective.Stat == "KILL" then
            table.insert(summaryParts, marker .. objective.Text .. (objective.Progress ~= nil
                and (" " .. tostring(objective.Progress) .. "/" .. tostring(objective.ProgressGoal)) or " • AGUARDANDO CONTADOR"))
        else
            table.insert(summaryParts, marker .. objective.Stat .. " "
                .. formatStatNumber(objective.Progress) .. "/" .. formatStatNumber(objective.Goal)
                .. (isComplete and " • CONCLUIDO"
                    or (objective.Remaining ~= nil and (" • FALTA " .. formatStatNumber(objective.Remaining))
                        or " • STAT NAO DETECTADO")))
        end

        table.insert(objectives, objective)
    end

    table.sort(objectives, function(a, b)
        return (RYU_STATE.QUEST_STAT_PRIORITY[a.Stat] or 99) < (RYU_STATE.QUEST_STAT_PRIORITY[b.Stat] or 99)
    end)

    RYU_STATE.activeQuestSummary = "MAIN QUEST • TIER " .. tostring(selectedTier.Tier)
    RYU_STATE.activeQuestProgressSummary = table.concat(summaryParts, " | ")
    RYU_STATE.activeQuestCompletionSummary = tostring(completedCount) .. "/" .. tostring(#objectives) .. " OBJETIVOS CONCLUIDOS"
    RYU_STATE.HUNT.ActiveQuestSummary = RYU_STATE.activeQuestSummary
    if RYU_STATE.activeQuestNameLabel and RYU_STATE.activeQuestNameLabel.Parent then
        RYU_STATE.activeQuestNameLabel.Text = RYU_STATE.activeQuestSummary
        RYU_STATE.activeQuestProgressLabel.Text = RYU_STATE.activeQuestCompletionSummary .. " • " .. RYU_STATE.activeQuestProgressSummary
    end

    return objectives
end
local function isQuestObjectiveComplete(objective)
    if objective.Progress ~= nil and objective.ProgressGoal ~= nil
        and objective.Progress >= objective.ProgressGoal then
        return true
    end

    if RYU_STATE.objectiveHasVisibleCompletion(objective.Source) then
        return true
    end

    if objective.Stat == "KILL" then
        -- Combat objectives require visible progress or a completed marker.
        return false
    end

    local currentValue = readPlayerStatValue(objective.Stat)
    return currentValue ~= nil and currentValue >= objective.Goal
end

RYU_STATE.QUEST_WEIGHT.chooseQuestObjective = function(incomplete)
    if #incomplete == 0 then return nil end

    if RYU_STATE.SMART_TRAINING.QuestPriorityMode ~= "AUTO" then
        for _, objective in ipairs(incomplete) do
            if objective.Stat == RYU_STATE.SMART_TRAINING.QuestPriorityMode then
                return objective
            end
        end
    end

    -- AUTO preserves the built-in order: BT, FS, PSY, MS, JF.
    table.sort(incomplete, function(a, b)
        return (RYU_STATE.QUEST_STAT_PRIORITY[a.Stat] or 99) < (RYU_STATE.QUEST_STAT_PRIORITY[b.Stat] or 99)
    end)

    return incomplete[1]
end

local function findVisibleButtonByText(terms)
    for _, root in ipairs(getQuestGuiRoots()) do
        local ok, descendants = true, RYU_STATE.getCachedDescendants(root, 0.35)

        if ok then
            for _, object in ipairs(descendants) do
                if object:IsA("GuiButton")
                    and not (RYU_STATE.gui and object:IsDescendantOf(RYU_STATE.gui))
                    and isGuiVisible(object) then

                    local text = collectGuiText(object):lower()
                    local name = (object.Name or ""):lower()
                    for _, term in ipairs(terms) do
                        if text:find(term, 1, true) or name:find(term, 1, true) then
                            return object
                        end
                    end
                end
            end
        end
    end

    return nil
end

local function tryOpenQuestCategory(category)
    local categoryLower = category:lower()
    local button = findVisibleButtonByText({categoryLower .. " quests", categoryLower})

    if button then
        local context = getNearbyGuiContext(button, 4):lower()
        if context:find("quest", 1, true) or button.Name:lower():find("quest", 1, true) then
            return clickChainMenuTarget(button)
        end
    end

    local questButton = findVisibleButtonByText({"quests", "quest"})
    if questButton then
        local clicked = clickChainMenuTarget(questButton)
        if clicked then
            task.wait(RYU_STATE.CONFIG.QUEST_MENU_TRANSITION_DELAY)
            button = findVisibleButtonByText({categoryLower .. " quests", categoryLower})
            if button then
                return clickChainMenuTarget(button)
            end
        end
    end

    return false
end

local function questCardHasCompletedProgress(button)
    local current = button

    for depth = 1, 5 do
        current = current and current.Parent
        if not current then break end

        local context = collectGuiText(current):lower()

        if context:find("complete", 1, true)
            or context:find("completed", 1, true)
            or context:find("100%", 1, true)
            or context:find("ready to claim", 1, true) then
            return true
        end

        local leftToken, rightToken = context:match("([%d][%d%.,]*%s*[A-Za-z]*)%s*/%s*([%d][%d%.,]*%s*[A-Za-z]*)")
        if leftToken and rightToken then
            local leftValue = parseQuestNumberToken(leftToken)
            local rightValue = parseQuestNumberToken(rightToken)
            if leftValue and rightValue and rightValue > 0 and leftValue >= rightValue then
                return true
            end
        end

        local descendants = RYU_STATE.getCachedDescendants(current, 0.20)

        if descendants then
            for _, descendant in ipairs(descendants) do
                if descendant:IsA("Frame") or descendant:IsA("ScrollingFrame") then
                    local name = descendant.Name:lower()
                    if name:find("fill", 1, true) or name:find("progress", 1, true) then
                        local parent = descendant.Parent
                        if parent and parent:IsA("GuiObject") then
                            local parentWidth = parent.AbsoluteSize.X
                            local fillWidth = descendant.AbsoluteSize.X
                            if parentWidth > 0 and fillWidth / parentWidth >= 0.995 then
                                return true
                            end
                        end
                    end
                end
            end
        end
    end

    return false
end

local function collectClaimableQuests(category)
    local claimables = {}
    local categoryLower = category:lower()

    for _, root in ipairs(getQuestGuiRoots()) do
        local ok, descendants = true, RYU_STATE.getCachedDescendants(root, 0.35)

        if ok then
            for _, object in ipairs(descendants) do
                if object:IsA("GuiButton")
                    and not (RYU_STATE.gui and object:IsDescendantOf(RYU_STATE.gui))
                    and isGuiVisible(object)
                    and object.Active then

                    local text = collectGuiText(object):lower()
                    local isClaim = text:find("claim", 1, true) ~= nil
                        and not text:find("claimed", 1, true)

                    if isClaim then
                        local context = getNearbyGuiContext(object, 3):lower()
                        local buttonPath = ""
                        pcall(function()
                            buttonPath = object:GetFullName():lower()
                        end)
                        local hasWrongCategory = (categoryLower == "daily" and buttonPath:find("weekly", 1, true))
                            or (categoryLower == "weekly" and buttonPath:find("daily", 1, true))

                        -- Prefer the active visible page. Only use ancestry-based
                        -- category exclusion when the button path itself identifies it.
                        if not hasWrongCategory and questCardHasCompletedProgress(object) then
                            table.insert(claimables, object)
                        end
                    end
                end
            end
        end
    end

    return claimables
end

local function clickAvailableClaims(category)
    local claimables = collectClaimableQuests(category)
    local clickedCount = 0

    for _, button in ipairs(claimables) do
        if RYU_STATE.cleaned or not RYU_STATE.autoClaimQuestsEnabled then break end

        local lastClick = RYU_STATE.claimedButtonTimes[button] or 0
        if os.clock() - lastClick >= RYU_STATE.CONFIG.QUEST_CLAIM_BUTTON_COOLDOWN then
            local clicked = clickChainMenuTarget(button)
            if clicked then
                RYU_STATE.claimedButtonTimes[button] = os.clock()
                clickedCount += 1
                task.wait(RYU_STATE.CONFIG.QUEST_CLAIM_CLICK_DELAY)
            end
        end
    end

    return clickedCount
end

local function autoClaimCycle()
    if RYU_STATE.cleaned or not RYU_STATE.autoClaimQuestsEnabled or RYU_STATE.autoClaimBusy
        or RYU_STATE.AUTOMATION_MANAGER.IsBlocked("CLAIM") then return end
    RYU_STATE.autoClaimBusy = true

    local okRun, runError = pcall(function()
        local total = 0
        local dailyOpened = tryOpenQuestCategory("Daily")

        if dailyOpened then
            task.wait(RYU_STATE.CONFIG.QUEST_MENU_TRANSITION_DELAY)
            total += clickAvailableClaims("Daily")
        end

        if not RYU_STATE.cleaned and RYU_STATE.autoClaimQuestsEnabled then
            local weeklyOpened = tryOpenQuestCategory("Weekly")
            if weeklyOpened then
                task.wait(RYU_STATE.CONFIG.QUEST_MENU_TRANSITION_DELAY)
                total += clickAvailableClaims("Weekly")
            end

            RYU_STATE.lastQuestMenuOpenAt = 0
            if total > 0 then
                questSetStatus("CLAIMED " .. total .. " DAILY/WEEKLY REWARD(S)", RYU_STATE.COLORS.Green)
                print("[RYU] Auto Claim collected " .. total .. " quest reward(s).")
            elseif dailyOpened or weeklyOpened then
                questSetStatus("SCANNED DAILY + WEEKLY", RYU_STATE.COLORS.Sub)
            else
                questSetStatus("OPEN QUESTS MENU • DAILY + WEEKLY", RYU_STATE.COLORS.Amber)
            end
        end
    end)

    RYU_STATE.autoClaimBusy = false
    if not okRun then
        warn("[RYU] Auto Claim cycle failed:", runError)
        questSetStatus("AUTO CLAIM ERROR", RYU_STATE.COLORS.Accent)
    end
end

local function pressQuestKey(keyCode)
    if type(RYU_STATE.isRbxActive) == "function" then
        local ok, active = pcall(RYU_STATE.isRbxActive)
        if not ok or active ~= true then return false end
    end

    if type(RYU_STATE.keyClick) == "function" then
        local ok = pcall(RYU_STATE.keyClick, keyCode)
        if ok then return true end
    end

    if type(RYU_STATE.keyPress) == "function" and type(keyRelease) == "function" then
        local downOk = pcall(RYU_STATE.keyPress, keyCode)
        task.wait(0.06)
        task.wait(RYU_STATE.CONFIG.QUEST_KEY_HOLD_DELAY)
        local upOk = pcall(keyRelease, keyCode)
        return downOk and upOk
    end

    return false
end

-- Keep the helper implementation in a do-scope: Luau scripts have a finite
-- local-register budget, and the main hub already contains many UI locals.
do
    local function normalizeWeightText(value)
        return tostring(value or ""):lower():gsub("[^%w]", "")
    end

    local weights = {
        {Name = "100 LB", MS = 100, JF = 500},
        {Name = "1 TON", MS = 5000, JF = 10000},
        {Name = "10 TON", MS = 10000, JF = 20000},
        {Name = "100 TON", MS = 50000, JF = 50000},
        {Name = "1K TON", MS = 250000, JF = 250000},
        {Name = "10K TON", MS = 1000000, JF = 1000000},
        {Name = "100K TON", MS = 5000000, JF = 5000000},
        {Name = "1M TON", MS = 25000000, JF = 25000000},
        {Name = "10M TON", MS = 100000000, JF = 100000000},
    }

    local function getBestWeight()
        local movementSpeed = readPlayerStatValue("MS") or 0
        local jumpForce = readPlayerStatValue("JF") or 0
        local selected = nil

        for _, weight in ipairs(weights) do
            if movementSpeed >= weight.MS and jumpForce >= weight.JF then
                selected = weight
            else
                break
            end
        end

        return selected
    end

    local function findWeightMenuTarget(weightName)
        local targetName = normalizeWeightText(weightName)

        for _, root in ipairs(getGameGuiRoots()) do
            local ok, descendants = pcall(function()
                return root:GetDescendants()
            end)

            if ok then
                for _, object in ipairs(descendants) do
                    if object:IsA("GuiButton")
                        and not (RYU_STATE.gui and object:IsDescendantOf(RYU_STATE.gui))
                        and isGuiVisible(object) then

                        local buttonText = normalizeWeightText(collectGuiText(object))
                        local buttonName = normalizeWeightText(object.Name)

                        if buttonText:find(targetName, 1, true)
                            or buttonName:find(targetName, 1, true) then
                            return object
                        end
                    end
                end

                -- Icon-only fallback: use a clearly identified weight menu
                -- and its nine visible choices in visual order.
                for _, container in ipairs(descendants) do
                    if (container:IsA("Frame") or container:IsA("ScrollingFrame"))
                        and not (RYU_STATE.gui and container:IsDescendantOf(RYU_STATE.gui))
                        and isGuiVisible(container) then

                        local context = normalizeWeightText(getAncestorGuiText(container, root))
                        if context:find("weight", 1, true)
                            or context:find("dumbbell", 1, true) then

                            local buttons = {}
                            for _, child in ipairs(container:GetDescendants()) do
                                if child:IsA("GuiButton")
                                    and not (RYU_STATE.gui and child:IsDescendantOf(RYU_STATE.gui))
                                    and isGuiVisible(child) then

                                    local childText = normalizeWeightText(collectGuiText(child))
                                    if not childText:find("close", 1, true)
                                        and not childText:find("exit", 1, true)
                                        and not childText:find("cancel", 1, true) then
                                        table.insert(buttons, child)
                                    end
                                end
                            end

                            if #buttons == #weights then
                                table.sort(buttons, function(a, b)
                                    if a.LayoutOrder ~= b.LayoutOrder
                                        and a.LayoutOrder ~= 0
                                        and b.LayoutOrder ~= 0 then
                                        return a.LayoutOrder < b.LayoutOrder
                                    end
                                    if a.AbsolutePosition.Y ~= b.AbsolutePosition.Y then
                                        return a.AbsolutePosition.Y < b.AbsolutePosition.Y
                                    end
                                    return a.AbsolutePosition.X < b.AbsolutePosition.X
                                end)

                                for index, weight in ipairs(weights) do
                                    if weight.Name == weightName then
                                        return buttons[index]
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        return nil
    end

    RYU_STATE.QUEST_WEIGHT.releaseMotion = function()
        local keyCode = RYU_STATE.QUEST_WEIGHT.motionKey
        if not keyCode then return true end

        local released = false
        if type(keyRelease) == "function" then
            released = pcall(keyRelease, keyCode)
        end

        RYU_STATE.QUEST_WEIGHT.motionKey = nil
        return released
    end

    RYU_STATE.QUEST_WEIGHT.holdMotion = function(keyCode)
        if RYU_STATE.QUEST_WEIGHT.motionKey == keyCode then
            return true
        end

        RYU_STATE.QUEST_WEIGHT.releaseMotion()

        if type(RYU_STATE.isRbxActive) == "function" then
            local activeOk, active = pcall(RYU_STATE.isRbxActive)
            if not activeOk or active ~= true then
                return false
            end
        end

        if type(RYU_STATE.keyPress) ~= "function" or type(keyRelease) ~= "function" then
            return false
        end

        local pressed = pcall(RYU_STATE.keyPress, keyCode)
        if pressed then
            RYU_STATE.QUEST_WEIGHT.motionKey = keyCode
        end
        return pressed
    end

    RYU_STATE.QUEST_WEIGHT.tapKey = function(keyCode, holdSeconds)
        if type(RYU_STATE.isRbxActive) == "function" then
            local activeOk, active = pcall(RYU_STATE.isRbxActive)
            if not activeOk or active ~= true then return false end
        end

        if type(RYU_STATE.keyPress) ~= "function" or type(keyRelease) ~= "function" then
            if type(RYU_STATE.keyClick) == "function" then
                return pcall(RYU_STATE.keyClick, keyCode)
            end
            return false
        end

        local downOk = pcall(RYU_STATE.keyPress, keyCode)
        task.wait(math.max(0.05, holdSeconds or RYU_STATE.CONFIG.WEIGHT_ACTION_HOLD))
        task.wait(RYU_STATE.CONFIG.QUEST_KEY_HOLD_DELAY)
        local upOk = pcall(keyRelease, keyCode)
        return downOk and upOk
    end

    RYU_STATE.QUEST_WEIGHT.jumpBurst = function()
        local taps = 5
        for index = 1, taps do
            if RYU_STATE.cleaned or not RYU_STATE.autoQuestEnabled then
                return false
            end
            if not RYU_STATE.QUEST_WEIGHT.tapKey(0x20, 0.12) then
                return false
            end
            if index < taps then
                task.wait(RYU_STATE.CONFIG.QUEST_JUMP_INTERVAL)
            end
        end
        return true
    end

    RYU_STATE.QUEST_WEIGHT.equipBest = function()
        if RYU_STATE.QUEST_WEIGHT.menuBusy then
            return false, "WEIGHT MENU BUSY"
        end

        local weight = getBestWeight()
        if not weight then
            RYU_STATE.QUEST_WEIGHT.lastName = nil
            return true, "NO WEIGHT"
        end

        if RYU_STATE.QUEST_WEIGHT.lastName == weight.Name then
            return true, weight.Name
        end

        RYU_STATE.QUEST_WEIGHT.menuBusy = true
        local result = false
        local resultName = weight.Name

        local okRun, runError = pcall(function()
            if not pressQuestKey(RYU_STATE.CONFIG.WEIGHT_MENU_KEYCODE) then
                resultName = "WEIGHT MENU INPUT UNAVAILABLE"
                return
            end

            task.wait(RYU_STATE.CONFIG.WEIGHT_MENU_OPEN_DELAY)

            local deadline = os.clock() + RYU_STATE.CONFIG.WEIGHT_MENU_TIMEOUT
            local target = nil

            repeat
                target = findWeightMenuTarget(weight.Name)
                if target then break end
                task.wait(0.1)
            until os.clock() >= deadline or RYU_STATE.cleaned or not RYU_STATE.autoQuestEnabled

            if not target then
                resultName = "WEIGHT OPTION NOT FOUND"
                return
            end

            local clicked = clickChainMenuTarget(target)
            if clicked then
                RYU_STATE.QUEST_WEIGHT.lastName = weight.Name
                result = true
            else
                resultName = "WEIGHT CLICK FAILED"
            end
        end)

        RYU_STATE.QUEST_WEIGHT.menuBusy = false

        if not okRun then
            warn("[RYU] Auto Quest weight selection failed:", runError)
            return false, "WEIGHT SELECT ERROR"
        end

        return result, resultName
    end
end

local function findSathModel()
    if RYU_STATE.cachedSathModel and RYU_STATE.cachedSathModel.Parent then
        return RYU_STATE.cachedSathModel
    end

    local ok, descendants = pcall(function()
        return workspace:GetDescendants()
    end)
    if not ok then return nil end

    for _, object in ipairs(descendants) do
        if object:IsA("Model") then
            local name = normalizeAreaName(object.Name)
            if name == "sath" or name == "sathopian" or name:find("sathopian", 1, true) then
                RYU_STATE.cachedSathModel = object
                return object
            end
        end
    end

    return nil
end

local function getSathRoot(model)
    if not model then return nil end
    return model:FindFirstChild("HumanoidRootPart")
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart", true)
end

local function isSathDialogueVisible()
    for _, root in ipairs(getQuestGuiRoots()) do
        local ok, descendants = true, RYU_STATE.getCachedDescendants(root, 0.35)

        if ok then
            for _, object in ipairs(descendants) do
                if object:IsA("GuiObject") and isGuiVisible(object) then
                    local name = object.Name:lower()
                    if name:find("dialog", 1, true) or name:find("conversation", 1, true) then
                        local context = collectGuiText(object):lower()
                        if context ~= "" then return true end
                    end

                    if object:IsA("TextLabel") or object:IsA("TextButton") then
                        local text = (object.Text or ""):lower()
                        if text:find("click", 1, true) and text:find("continue", 1, true) then
                            return true
                        end
                        if text:find("space to continue", 1, true) then
                            return true
                        end
                    end
                end
            end
        end
    end

    return false
end

local function interactWithSath()
    if RYU_STATE.cleaned or RYU_STATE.questInteractionBusy or RYU_STATE.AUTOMATION_MANAGER.IsBlocked("SATH") then return false end
    if os.clock() - RYU_STATE.lastSathInteractionAt < RYU_STATE.CONFIG.QUEST_SATH_COOLDOWN then return false end

    local model = findSathModel()
    local npcRoot = getSathRoot(model)
    if not model or not npcRoot then
        questSetStatus("SATH NPC NOT FOUND", RYU_STATE.COLORS.Amber)
        local now = os.clock()
        if now - RYU_STATE.lastQuestDiagnosticAt >= 20 then
            RYU_STATE.lastQuestDiagnosticAt = now
            warn("[RYU] Sath model/root not found in Workspace; quest automation is waiting for a detectable NPC.")
        end
        return false
    end

    RYU_STATE.questInteractionBusy = true
    RYU_STATE.lastSathInteractionAt = os.clock()
    local tierBeingClaimed = RYU_STATE.MAIN_QUEST.ActiveTier

    task.spawn(function()
        local okRun, runError = pcall(function()
            local character = RYU_STATE.player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")

            if not character or not humanoid or not root or humanoid.Health <= 0 then
                return
            end

            -- Move next to Sath using the live NPC position, not a guessed coordinate.
            local distance = (root.Position - npcRoot.Position).Magnitude
            if distance > 10 then
                local targetPosition = npcRoot.Position - (npcRoot.CFrame.LookVector * 4)
                local targetCFrame = CFrame.lookAt(targetPosition, npcRoot.Position)
                local moved = pcall(function()
                    character:PivotTo(targetCFrame)
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end)
                if moved then
                    RYU_STATE.lastAliveCFrame = targetCFrame
                    task.wait(RYU_STATE.CONFIG.QUEST_DIALOG_MOVE_DELAY)
                end
            end

            local interactionTriggered = false
            for _, descendant in ipairs(model:GetDescendants()) do
                if descendant:IsA("ProximityPrompt") then
                    if type(RYU_STATE.fireProximityPrompt) == "function" then
                        interactionTriggered = pcall(RYU_STATE.fireProximityPrompt, descendant)
                    else
                        local beginOk = pcall(function() descendant:InputHoldBegin() end)
                        task.wait(math.max(0.1, descendant.HoldDuration))
                        local endOk = pcall(function() descendant:InputHoldEnd() end)
                        interactionTriggered = beginOk and endOk
                    end
                    if interactionTriggered then break end
                elseif descendant:IsA("ClickDetector") and type(RYU_STATE.fireClickDetector) == "function" then
                    interactionTriggered = pcall(RYU_STATE.fireClickDetector, descendant)
                    if interactionTriggered then break end
                end
            end

            if not interactionTriggered then
                interactionTriggered = pressQuestKey(0x45) -- E interaction fallback
            end

            task.wait(RYU_STATE.CONFIG.QUEST_DIALOG_START_DELAY)

            local advanced = 0
            local dialogueDetected = isSathDialogueVisible()

            while not RYU_STATE.cleaned and RYU_STATE.autoQuestEnabled and dialogueDetected and advanced < 12 do
                local continueButton = findVisibleButtonByText({"continue", "next"})
                local advancedStep = false

                if continueButton then
                    advancedStep = clickChainMenuTarget(continueButton)
                else
                    advancedStep = pressQuestKey(0x20) -- Space, only when dialogue is detected
                end

                if not advancedStep then break end
                advanced += 1
                task.wait(RYU_STATE.CONFIG.QUEST_DIALOG_STEP_DELAY)
                dialogueDetected = isSathDialogueVisible()
            end

            if dialogueDetected then
                questSetStatus("SATH DIALOGUE NEEDS REVIEW", RYU_STATE.COLORS.Amber)
            elseif interactionTriggered then
                questSetStatus("SATH INTERACTION SENT", RYU_STATE.COLORS.Green)
            else
                questSetStatus("SATH INTERACTION NOT CONFIRMED", RYU_STATE.COLORS.Amber)
            end

            -- Persist the tier only after an interaction was sent and any detected
            -- dialogue has closed. A visible next-tier marker is stronger evidence.
            if interactionTriggered and not dialogueDetected and type(tierBeingClaimed) == "number" then
                task.wait(0.5)
                local nextVisibleTier = RYU_STATE.MAIN_QUEST.ReadTierHint()
                local claimConfirmed = (nextVisibleTier and nextVisibleTier > tierBeingClaimed)
                    or advanced > 0

                if claimConfirmed then
                    RYU_STATE.MAIN_QUEST.LastClaimedTier = math.max(
                        RYU_STATE.MAIN_QUEST.LastClaimedTier or 0,
                        tierBeingClaimed
                    )
                    RYU_STATE.CONFIG.MAIN_QUEST_LAST_CLAIMED_TIER = RYU_STATE.MAIN_QUEST.LastClaimedTier
                    saveSettings()
                    RYU_STATE.lastSathObjectiveSignature = nil
                    print("[RYU QUEST] Sath tier checkpoint saved:", tierBeingClaimed)
                end
            end

            print("[RYU] Sath interaction attempted. Prompt/input:", interactionTriggered, "dialogue steps:", advanced)
        end)

        RYU_STATE.questInteractionBusy = false
        if not okRun then
            warn("[RYU] Sath interaction error:", runError)
            questSetStatus("SATH INTERACTION ERROR", RYU_STATE.COLORS.Accent)
        end
    end)

    return true
end

-- Quest FS targets are spherical/raised landmarks. Resolve their actual top
-- surface instead of using the model pivot/side position returned by the area
-- locator; this keeps the character above the target and off the lower map.
local function resolveQuestAnchorTopPosition(anchor, character)
    if not anchor or type(anchor.AnchorNames) ~= "table" then
        return nil
    end

    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then
        return nil
    end

    local cacheKey = "QUEST_ANCHOR_TOP_" .. tostring(anchor.Name)
    local bestPosition = RYU_STATE.areaAnchorCache[cacheKey]

    -- This resolver used to walk the entire Workspace every Auto Quest cycle.
    -- Resolve once, then reuse the world-space top point until the script reloads.
    if not bestPosition then
        local now = os.clock()
        if now < (RYU_STATE.areaAnchorRetryAt[cacheKey] or 0) then
            return nil
        end
        RYU_STATE.areaAnchorRetryAt[cacheKey] = now + 15

        local aliases = {}
        for _, alias in ipairs(anchor.AnchorNames) do
            aliases[#aliases + 1] = normalizeAreaName(alias)
        end

        local bestScore = -math.huge
        local stack = workspace:GetChildren()
        local processed = 0

        while #stack > 0 and not RYU_STATE.cleaned do
            local object = stack[#stack]
            stack[#stack] = nil

            local childrenOk, children = pcall(function()
                return object:GetChildren()
            end)
            if childrenOk then
                for _, child in ipairs(children) do
                    stack[#stack + 1] = child
                end
            end

            if object:IsA("Model") or object:IsA("BasePart") then
                local objectName = normalizeAreaName(object.Name)
                local matchedAlias = nil

                for _, alias in ipairs(aliases) do
                    if alias ~= "" and (objectName == alias or objectName:find(alias, 1, true)) then
                        matchedAlias = alias
                        break
                    end
                end

                if matchedAlias then
                    local center, topY
                    local score = (objectName == matchedAlias) and 2000 or 1000

                    if object:IsA("BasePart") then
                        center = object.Position
                        topY = object.Position.Y + object.Size.Y * 0.5
                        score += math.min(object.Size.X * object.Size.Z, 100000) / 100000
                    else
                        local boxOk, boxCFrame, boxSize = pcall(function()
                            return object:GetBoundingBox()
                        end)
                        if boxOk and boxCFrame and boxSize then
                            center = boxCFrame.Position
                            topY = center.Y + boxSize.Y * 0.5
                            score += math.min(boxSize.X * boxSize.Z, 100000) / 100000
                        end
                    end

                    if center and topY and score > bestScore then
                        bestScore = score
                        bestPosition = Vector3.new(center.X, topY, center.Z)
                    end
                end
            end

            processed += 1
            if processed % RYU_STATE.CONFIG.WORLD_SCAN_BATCH_SIZE == 0 then
                task.wait()
            end
        end

        if bestPosition then
            RYU_STATE.areaAnchorCache[cacheKey] = bestPosition
            RYU_STATE.areaAnchorRetryAt[cacheKey] = nil
        end
    end

    if not bestPosition then
        return nil
    end

    local standingClearance = humanoid.HipHeight + (root.Size.Y * 0.5) + 3
    return Vector3.new(bestPosition.X, bestPosition.Y + standingClearance, bestPosition.Z)
end

local function resolveQuestAnchor(anchor, character)
    return resolveQuestAnchorTopPosition(anchor, character)
end

local function teleportQuestAnchor(character, anchor)
    if RYU_STATE.AUTOMATION_MANAGER.IsBlocked("QUEST") then return false end
    if not character or RYU_STATE.player.Character ~= character then return false end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then return false end

    local position = resolveQuestAnchor(anchor, character)
    if not position then
        questSetStatus("ANCHOR NOT FOUND: " .. anchor.Name, RYU_STATE.COLORS.Amber)
        return false
    end

    local destination = CFrame.new(position) * CFrame.Angles(0, math.rad(root.Orientation.Y), 0)
    local now = os.clock()
    local anchorChanged = RYU_STATE.questTrainingAnchorName ~= anchor.Name
    local distanceFromAnchor = (root.Position - position).Magnitude
    local shouldCorrectPosition = distanceFromAnchor > 24
        and now - (RYU_STATE.lastQuestAnchorCorrectionAt or 0) >= 8

    if anchorChanged or shouldCorrectPosition then
        local ok = pcall(function()
            character:PivotTo(destination)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
        if not ok then return false end
        RYU_STATE.lastAliveCFrame = destination
        RYU_STATE.questTrainingAnchorName = anchor.Name
        RYU_STATE.lastQuestAnchorCorrectionAt = now
        print("[RYU] Auto Quest landed above target ->", anchor.Name, "at", position)
    end

    return true
end

local function hasFlyAccess()
    local containers = {
        RYU_STATE.player.Character,
        RYU_STATE.player:FindFirstChildOfClass("Backpack"),
        RYU_STATE.player:FindFirstChildOfClass("PlayerGui"),
    }

    for _, container in ipairs(containers) do
        if container then
            local descendants = {container}
            local found = RYU_STATE.getCachedDescendants(container, 0.50)
            if found then
                for _, object in ipairs(found) do
                    table.insert(descendants, object)
                end
            end

            for _, object in ipairs(descendants) do
                local name = normalizeStatName(object.Name)
                if name == "fly" or name == "flight" or name == "flyskill" then
                    if object:IsA("Tool") then return true end
                    if object:IsA("BoolValue") and object.Value then return true end
                    if object:IsA("StringValue") and tostring(object.Value):lower() == "true" then return true end
                end
            end
        end
    end

    -- Tier 9 unlocks Fly after the player reaches both 10K JF and 10K PSY.
    local psy = readPlayerStatValue("PSY") or 0
    local jf = readPlayerStatValue("JF") or 0
    return psy >= 10e3 and jf >= 10e3
end

local function findTrainingToolForQuest(statKey)
    local aliases = {
        -- "Punch" is intentionally excluded: it is the combat skill, not the FS training punch.
        FS = {"fist training", "fisttraining", "punching", "fist strength training", "fiststrengthtraining"},
        BT = {"push up", "pushup", "body toughness"},
        PSY = {"meditate", "psychic"},
    }

    local names = aliases[statKey]
    if not names then return nil end

    local containers = {RYU_STATE.player.Character, RYU_STATE.player:FindFirstChildOfClass("Backpack")}

    -- Pass 1: exact tool-name match, with Punching first for Fist Strength.
    for _, alias in ipairs(names) do
        for _, container in ipairs(containers) do
            if container then
                for _, child in ipairs(container:GetChildren()) do
                    if child:IsA("Tool") and child.Name:lower() == alias then
                        return child
                    end
                end
            end
        end
    end

    -- Pass 2: safe partial matches; FS still never matches the combat Punch skill.
    for _, alias in ipairs(names) do
        for _, container in ipairs(containers) do
            if container then
                for _, child in ipairs(container:GetChildren()) do
                    if child:IsA("Tool") and child.Name:lower():find(alias, 1, true) then
                        return child
                    end
                end
            end
        end
    end

    return nil
end

local function activateQuestTrainingTool(statKey)
    local character = RYU_STATE.player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not humanoid or humanoid.Health <= 0 then return false end

    local tool = findTrainingToolForQuest(statKey)
    if not tool then return false end

    if tool.Parent ~= character then
        local equipped = pcall(function()
            humanoid:EquipTool(tool)
        end)
        if not equipped then return false end
        task.wait(RYU_STATE.CONFIG.TOOL_EQUIP_SETTLE_DELAY)
    end

    local ok = pcall(function()
        tool:Activate()
    end)
    return ok
end

-- Auto Dumbbell v21.17:
-- Press/equip slot 6, select the highest eligible Weight I-VII, and KEEP slot 6 equipped.
-- Never equip or activate Punching/slot 1. FS is read immediately and every 5 minutes.
do
    local dumbbellRequirements = {
        [1] = 250e12,   -- 250T
        [2] = 30e15,    -- 30Qa
        [3] = 3e18,     -- 3Qi
        [4] = 300e18,   -- 300Qi
        [5] = 35e21,    -- 35Sx
        [6] = 3.5e24,   -- 3.5Sp
        [7] = 400e24,   -- 400Sp
    }
    local romanRanks = {"I", "II", "III", "IV", "V", "VI", "VII"}
    local DUMBBELL_FS_RECHECK_INTERVAL = 300
    local menuBusy = false
    local selectedRank = nil
    local lastCharacter = nil
    local nextMenuRetryAt = 0
    local cachedFSValue = nil
    local nextFsCheckAt = 0

    local function normalizeDumbbellText(value)
        return tostring(value or ""):lower()
            :gsub("Ⅶ", "vii")
            :gsub("Ⅵ", "vi")
            :gsub("Ⅴ", "v")
            :gsub("Ⅳ", "iv")
            :gsub("Ⅲ", "iii")
            :gsub("Ⅱ", "ii")
            :gsub("Ⅰ", "i")
            :gsub("[^%w]", "")
    end

    local function rankLabelMatches(compactText, family, rank)
        local roman = romanRanks[rank]:lower()
        local candidates = {family .. roman, family .. tostring(rank)}
        for _, candidate in ipairs(candidates) do
            local cursor = 1
            while true do
                local first = compactText:find(candidate, cursor, true)
                if not first then break end
                local after = compactText:sub(first + #candidate)
                local validSuffix = after == ""
                    or after:match("^button")
                    or after:match("^option")
                    or after:match("^item")
                    or after:match("^entry")
                    or after:match("^select")
                    or after:match("^frame")
                    or after:match("^icon")
                    or after:match("^locked")
                    or after:match("^unlocked")
                    or after:match("^selected")
                    or after:match("^equipped")
                    or after:match("^x")
                    or after:match("^%d")
                if validSuffix then return true end
                cursor = first + 1
            end
        end
        return false
    end

    local function getDumbbellRankFromText(value)
        local compact = normalizeDumbbellText(value)
        if compact == "" then return nil end

        -- Descending rank order prevents Weight I from matching Weight II-VII.
        for rank = 7, 1, -1 do
            if rankLabelMatches(compact, "dumbbells", rank)
                or rankLabelMatches(compact, "dumbbell", rank)
                or rankLabelMatches(compact, "weights", rank)
                or rankLabelMatches(compact, "weight", rank) then
                return rank
            end
        end
        return nil
    end

    local function getDirectDumbbellRank(object)
        if not object then return nil end
        local rank = getDumbbellRankFromText(object.Name or "")
        if rank then return rank end

        if object:IsA("TextButton") or object:IsA("TextLabel") or object:IsA("TextBox") then
            rank = getDumbbellRankFromText(object.Text or "")
            if rank then return rank end
        end

        for _, child in ipairs(object:GetChildren()) do
            rank = getDumbbellRankFromText(child.Name or "")
            if rank then return rank end
            if child:IsA("TextButton") or child:IsA("TextLabel") or child:IsA("TextBox") then
                rank = getDumbbellRankFromText(child.Text or "")
                if rank then return rank end
            end
        end
        return nil
    end

    local function collectDumbbellMenuTargets()
        local targets = {}
        local roots = getChainGuiRoots()

        for _, root in ipairs(roots) do
            local descendants = RYU_STATE.getCachedDescendants(root, 0.30)

            -- First pass: text/name on the option button itself or its direct caption.
            for _, object in ipairs(descendants) do
                if object:IsA("GuiButton")
                    and not (RYU_STATE.gui and object:IsDescendantOf(RYU_STATE.gui))
                    and isGuiVisible(object) then
                    local rank = getDirectDumbbellRank(object)
                    if rank and not targets[rank] then
                        targets[rank] = object
                    end
                end
            end

            -- Second pass: visible captions inside ImageButtons and nested option cards.
            for _, object in ipairs(descendants) do
                if object:IsA("TextLabel")
                    and not (RYU_STATE.gui and object:IsDescendantOf(RYU_STATE.gui))
                    and isGuiVisible(object) then
                    local rank = getDumbbellRankFromText(object.Text or "")
                    if rank and not targets[rank] then
                        local target = object
                        local parent = object.Parent
                        while parent and parent ~= root do
                            if parent:IsA("GuiButton") and isGuiVisible(parent) then
                                target = parent
                                break
                            end
                            parent = parent.Parent
                        end
                        if target:IsA("GuiButton") then
                            targets[rank] = target
                        end
                    end
                end
            end

            -- Icon-only fallback: accept visual ordering only inside a clearly
            -- named Dumbbell/Weight picker with exactly seven visible choices.
            for _, container in ipairs(descendants) do
                if (container:IsA("Frame") or container:IsA("ScrollingFrame"))
                    and not (RYU_STATE.gui and container:IsDescendantOf(RYU_STATE.gui))
                    and isGuiVisible(container) then
                    local context = normalizeDumbbellText(getAncestorGuiText(container, root))
                    if context:find("dumbbell", 1, true) or context:find("weight", 1, true) then
                        local buttons, seen = {}, {}
                        for _, child in ipairs(container:GetDescendants()) do
                            if child:IsA("GuiButton")
                                and not seen[child]
                                and not (RYU_STATE.gui and child:IsDescendantOf(RYU_STATE.gui))
                                and isGuiVisible(child) then
                                seen[child] = true
                                local childText = normalizeDumbbellText(collectGuiText(child))
                                if not childText:find("close", 1, true)
                                    and not childText:find("cancel", 1, true)
                                    and not childText:find("exit", 1, true) then
                                    table.insert(buttons, child)
                                end
                            end
                        end

                        if #buttons == 7 then
                            table.sort(buttons, function(a, b)
                                if a.LayoutOrder ~= b.LayoutOrder
                                    and a.LayoutOrder ~= 0
                                    and b.LayoutOrder ~= 0 then
                                    return a.LayoutOrder < b.LayoutOrder
                                end
                                if a.AbsolutePosition.Y ~= b.AbsolutePosition.Y then
                                    return a.AbsolutePosition.Y < b.AbsolutePosition.Y
                                end
                                return a.AbsolutePosition.X < b.AbsolutePosition.X
                            end)
                            for rank = 1, 7 do
                                if not targets[rank] then targets[rank] = buttons[rank] end
                            end
                        end
                    end
                end
            end
        end
        return targets
    end

    local function scanDumbbellMenuState()
        local targets = collectDumbbellMenuTargets()
        for rank = 1, 7 do
            if targets[rank] then
                return {
                    IsOpen = true,
                    Targets = targets,
                    Target = targets[rank],
                    Container = targets[rank].Parent,
                    Source = "EXACT_DUMBBELL_WEIGHT_OPTION",
                }
            end
        end
        return {IsOpen = false, Targets = targets, Target = nil, Container = nil, Source = nil}
    end

    local function getBestEligibleRank(currentFS)
        local best = nil
        for rank = 1, 7 do
            if currentFS >= dumbbellRequirements[rank] then
                best = rank
            else
                break
            end
        end
        return best
    end

    local function pressDumbbellMenuKey()
        return sendRobloxKeyInput(
            RYU_STATE.CONFIG.DUMBBELL_MENU_KEYCODE,
            Enum.KeyCode.Six,
            "0x36",
            0.06
        )
    end

    local function waitForDumbbellMenu(character, timeout)
        local deadline = os.clock() + math.max(0.1, timeout or RYU_STATE.CONFIG.DUMBBELL_MENU_TIMEOUT)
        repeat
            if RYU_STATE.cleaned or not RYU_STATE.autoDumbbellEnabled
                or RYU_STATE.player.Character ~= character then
                return false, nil, "abertura cancelada"
            end
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if not humanoid or humanoid.Health <= 0 then
                return false, nil, "personagem indisponivel"
            end
            local state = scanDumbbellMenuState()
            if state.IsOpen then return true, state, "menu detectado" end
            task.wait(0.10)
        until os.clock() >= deadline
        return false, nil, "menu de Dumbbells nao apareceu"
    end

    local function equipDumbbellSelectorTool(character, humanoid, toolName)
        local tool = findToolByName(character, toolName)
        if not tool or not tool:IsA("Tool") then
            return false, nil, toolName .. " nao encontrada"
        end

        -- Re-equipping an already-held selector tool replays its Equipped event.
        if tool.Parent == character then
            pcall(function() humanoid:UnequipTools() end)
            task.wait(0.06)
        end

        local equipOk, equipError = pcall(function()
            humanoid:EquipTool(tool)
        end)
        if not equipOk then
            return false, nil, "EquipTool(" .. toolName .. ") falhou: " .. tostring(equipError)
        end
        if tool.Parent ~= character then
            return false, nil, toolName .. " nao permaneceu equipada"
        end

        local opened, state, reason = waitForDumbbellMenu(
            character,
            math.min(RYU_STATE.CONFIG.DUMBBELL_MENU_TIMEOUT, RYU_STATE.CONFIG.DUMBBELL_MENU_OPEN_DELAY + 0.85)
        )
        if opened then
            print("[RYU DUMBBELL] Seletor aberto por Humanoid:EquipTool(", toolName, ")")
            return true, state, "picker aberto por " .. toolName
        end
        return false, nil, reason
    end

    local function openDumbbellMenu(character, humanoid)
        local current = scanDumbbellMenuState()
        if current.IsOpen then return true, current, "menu ja estava aberto" end

        -- These are the exact Fist Training Tools from the player's Backpack.
        -- The selector is accepted only after the Weight I-VII GUI is detected.
        local previousToolName = getEquippedToolName(character)
        local selectorTools = {"Fist Training2", "Fist Training"}
        local lastToolError = nil

        for _, toolName in ipairs(selectorTools) do
            local opened, state, reason = equipDumbbellSelectorTool(character, humanoid, toolName)
            if opened then return true, state, reason end
            lastToolError = reason
        end

        -- Keep the old hotbar route as a verified fallback for foreground and
        -- executor configurations where direct Tool equip does not open the picker.
        local keySent, keyReason = pressDumbbellMenuKey()
        if keySent then
            local opened, state, reason = waitForDumbbellMenu(
                character,
                RYU_STATE.CONFIG.DUMBBELL_MENU_TIMEOUT
            )
            if opened then return true, state, "picker aberto pelo slot 6 • " .. tostring(keyReason) end
            current = scanDumbbellMenuState()
            if current.IsOpen then return true, current, "picker aberto pelo slot 6" end
            lastToolError = reason
        else
            lastToolError = tostring(lastToolError or "") .. " | slot 6: " .. tostring(keyReason)
        end

        -- Restore the previously selected Tool if none of the selector paths worked.
        if previousToolName then
            local previousTool = findToolByName(character, previousToolName)
            if previousTool and previousTool.Parent ~= character then
                pcall(function() humanoid:EquipTool(previousTool) end)
            end
        end
        return false, nil, lastToolError or "nenhum seletor de Dumbbell foi aberto"
    end

    local function verifyDumbbellSelection(character, target)
        local deadline = os.clock() + 1.4
        local closedSamples = 0
        while not RYU_STATE.cleaned and RYU_STATE.autoDumbbellEnabled
            and RYU_STATE.player.Character == character and os.clock() < deadline do
            if target and target.Parent and hasChainSelectedMarker(target) then
                return true, "marcador de selecao detectado"
            end
            local state = scanDumbbellMenuState()
            if not state.IsOpen then
                closedSamples += 1
                if closedSamples >= 2 then
                    return true, "menu fechou apos selecionar"
                end
            else
                closedSamples = 0
                local matching = state.Targets and target
                    and state.Targets[getDumbbellRankFromText(collectGuiText(target))]
                if matching and hasChainSelectedMarker(matching) then
                    return true, "peso marcado como selecionado"
                end
            end
            task.wait(0.12)
        end
        return false, "o jogo nao confirmou a selecao do peso"
    end

    local function selectDumbbellRank(character, humanoid, rank)
        if menuBusy or RYU_STATE.BODY_TOOL_SWITCH.MenuBusy then
            return false, "seletor de equipamento ocupado por "
                .. tostring(RYU_STATE.BODY_TOOL_SWITCH.MenuBusy)
        end
        menuBusy = true
        RYU_STATE.BODY_TOOL_SWITCH.MenuBusy = "DUMBBELL"
        local okRun, result, reason = pcall(function()
            local opened, state, openReason = openDumbbellMenu(character, humanoid)
            if not opened then return false, openReason end
            local deadline = os.clock() + RYU_STATE.CONFIG.DUMBBELL_MENU_TIMEOUT
            local target = nil
            repeat
                state = scanDumbbellMenuState()
                target = state.Targets and state.Targets[rank]
                if target then break end
                task.wait(0.10)
            until os.clock() >= deadline or RYU_STATE.cleaned or not RYU_STATE.autoDumbbellEnabled
            if not target then
                return false, "opcao Weight " .. romanRanks[rank] .. " nao encontrada no menu do slot 6"
            end
            if hasChainSelectedMarker(target) then
                return true, "Weight " .. romanRanks[rank] .. " ja estava selecionado"
            end
            local clicked, clickError = clickChainMenuTarget(target)
            if not clicked then return false, clickError or "nao foi possivel clicar no peso" end
            local verified, verifyReason = verifyDumbbellSelection(character, target)
            if not verified then return false, verifyReason end
            return true, "Weight " .. romanRanks[rank] .. " confirmado"
        end)
        menuBusy = false
        if RYU_STATE.BODY_TOOL_SWITCH.MenuBusy == "DUMBBELL" then
            RYU_STATE.BODY_TOOL_SWITCH.MenuBusy = nil
        end
        if not okRun then return false, tostring(result) end
        return result == true, reason
    end

    local function buildDumbbellStatus(currentFS, rank)
        if not rank then
            return "FS " .. formatStatNumber(currentFS) .. " / 250T • AGUARDANDO WEIGHT I"
        end
        local text = "WEIGHT " .. romanRanks[rank] .. " • FS " .. formatStatNumber(currentFS) .. " • SLOT 6 ATIVO"
        if rank < 7 then
            text = text .. " • PROXIMO " .. romanRanks[rank + 1]
                .. ": " .. formatStatNumber(dumbbellRequirements[rank + 1])
        else
            text = text .. " • ULTIMO PESO"
        end
        return text
    end

    local function setDumbbellStatus(message, success)
        RYU_STATE.dumbbellStatusText = message
        local label = RYU_STATE.dumbbellStatusLabel
        if label and label.Parent then
            label.Text = "DUMBBELL: " .. tostring(message)
            label.TextColor3 = success and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Sub
        end
    end

    local function runAutoDumbbellCycle()
        if not RYU_STATE.autoDumbbellEnabled or RYU_STATE.cleaned then return end
        if RYU_STATE.pendingReturn or RYU_STATE.chainRunBusy
            or RYU_STATE.BODY_TOOL_SWITCH.MenuBusy
            or RYU_STATE.questInteractionBusy or RYU_STATE.autoClaimBusy or RYU_STATE.questActionBusy then
            setDumbbellStatus("PAUSADO • OUTRA AUTOMACAO ESTA USANDO O PERSONAGEM", false)
            return
        end

        local character = RYU_STATE.player.Character
        if character ~= lastCharacter then
            lastCharacter = character
            selectedRank = nil
            cachedFSValue = nil
            nextFsCheckAt = 0
            nextMenuRetryAt = 0
        end
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not character or not humanoid or humanoid.Health <= 0 then
            setDumbbellStatus("AGUARDANDO PERSONAGEM", false)
            return
        end

        local now = os.clock()
        if cachedFSValue == nil or now >= nextFsCheckAt then
            local observedFS = readPlayerStatValue("FS")
            nextFsCheckAt = now + DUMBBELL_FS_RECHECK_INTERVAL
            if observedFS == nil then
                setDumbbellStatus("NAO FOI POSSIVEL LER FS • NOVA VERIFICACAO EM 5 MIN", false)
                return
            end
            cachedFSValue = observedFS
            print("[RYU DUMBBELL] FS atualizado: " .. formatStatNumber(cachedFSValue)
                .. " | proxima leitura em 300 segundos")
        end
        if RYU_STATE.forceDumbbellReselect then
            selectedRank = nil
            RYU_STATE.forceDumbbellReselect = false
        end

        local currentFS = cachedFSValue

        local desiredRank = getBestEligibleRank(currentFS)
        if not desiredRank then
            selectedRank = nil
            setDumbbellStatus(buildDumbbellStatus(currentFS, nil), false)
            return
        end

        if selectedRank ~= desiredRank then
            if os.clock() < nextMenuRetryAt then return end
            if not waitForBodyToolSwitch("DUMBBELL", character) then return end
            setDumbbellStatus("SELECIONANDO WEIGHT " .. romanRanks[desiredRank]
                .. " • FS " .. formatStatNumber(currentFS), false)
            local selected, reason = selectDumbbellRank(character, humanoid, desiredRank)
            if selected then
                selectedRank = desiredRank
                markBodyToolFamily("DUMBBELL")
                setDumbbellStatus(buildDumbbellStatus(currentFS, selectedRank), true)
                print("[RYU DUMBBELL] Selecao confirmada: Weight " .. romanRanks[selectedRank]
                    .. " | FS=" .. formatStatNumber(currentFS))
            else
                nextMenuRetryAt = os.clock() + 3.0
                setDumbbellStatus("ERRO AO SELECIONAR WEIGHT " .. romanRanks[desiredRank]
                    .. " • " .. tostring(reason), false)
                warn("[RYU DUMBBELL] Selection failed:", reason)
            end
            return
        end

        -- Keep the hotbar selection made with key 6. Do not call Humanoid:EquipTool
        -- or Tool:Activate here: the generic FS tooltip can resolve to Punching/slot 1.
        setDumbbellStatus(buildDumbbellStatus(currentFS, selectedRank), true)
    end

    task.spawn(function()
        while not RYU_STATE.cleaned do
            if RYU_STATE.autoDumbbellEnabled then
                local ok, err = pcall(runAutoDumbbellCycle)
                if not ok then
                    setDumbbellStatus("ERRO • VER CONSOLE", false)
                    warn("[RYU DUMBBELL] Cycle error:", err)
                end
                task.wait(0.35)
            else
                selectedRank = nil
                lastCharacter = nil
                    cachedFSValue = nil
                nextFsCheckAt = 0
                nextMenuRetryAt = 0
                task.wait(0.65)
            end
        end
    end)
end

local function performQuestTrainingStep(objective)
    if RYU_STATE.questActionBusy or os.clock() - RYU_STATE.lastQuestActionAt < RYU_STATE.CONFIG.QUEST_TRAIN_ACTION_INTERVAL then
        return
    end

    local character = RYU_STATE.player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or not root or humanoid.Health <= 0 then return end

    RYU_STATE.questActionBusy = true
    RYU_STATE.AUTOMATION_MANAGER.QuestActionAllowsArea = objective.Stat == "BT" or objective.Stat == "FS" or objective.Stat == "PSY"
    RYU_STATE.lastQuestActionAt = os.clock()

    local statKey = objective.Stat
    local actionOk = false

    local runOk, runError = pcall(function()
    if statKey == "BT" then
        setAutoAreaBTEnabled(true)
        RYU_STATE.autoAreaFSEnabled = false
        RYU_STATE.autoAreaPsyEnabled = false
        if RYU_STATE.autoEquipChainEnabled and not RYU_STATE.chainSelectionReady then
            questSetStatus("WAITING FOR CHAIN " .. (RYU_STATE.CHAIN_ROMANS[RYU_STATE.selectedChainLevel] or "?"), RYU_STATE.COLORS.Amber)
        else
            local toolActivated = activateQuestTrainingTool("BT")
            actionOk = RYU_STATE.autoAreaBTEnabled and (not RYU_STATE.autoEquipChainEnabled or RYU_STATE.chainSelectionReady)
            questSetStatus(
                actionOk and (toolActivated and "BODY TOUGHNESS TOOL ACTIVE" or "AUTO AREA BT ACTIVE")
                    or "WAITING FOR CHAIN / BT AREA",
                actionOk and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Amber
            )
        end

    elseif statKey == "PSY" then
        setAutoAreaBTEnabled(false)
        RYU_STATE.autoAreaFSEnabled = false
        RYU_STATE.autoAreaPsyEnabled = true
        RYU_STATE.autoAreaPsyOwnsRespawn = false
        local toolActivated = activateQuestTrainingTool("PSY")
        actionOk = RYU_STATE.autoAreaPsyEnabled
        questSetStatus(
            actionOk and (toolActivated and "PSYCHIC TOOL ACTIVE" or "AUTO AREA PSY ACTIVE")
                or "PSYCHIC AREA NOT ACTIVE",
            actionOk and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Amber
        )

    elseif statKey == "FS" then
        setAutoAreaBTEnabled(false)
        RYU_STATE.autoAreaFSEnabled = true
        RYU_STATE.autoAreaPsyEnabled = false
        local fsValue = readPlayerStatValue("FS") or 0
        evaluateAutoAreaFS(fsValue)
        actionOk = activateQuestTrainingTool("FS")
        local bestFSIndex = RYU_STATE.SMART_TRAINING.GetBestFSAreaIndex(fsValue)
        local areaName = bestFSIndex > 0 and RYU_STATE.FS_AREAS[bestFSIndex].Name or "AGUARDANDO ROCK / TIER 3"
        questSetStatus(
            actionOk and ("FIST STRENGTH • " .. areaName .. " • " .. formatStatNumber(fsValue) .. "/" .. formatStatNumber(objective.Goal))
                or ("FERRAMENTA PUNCHING NAO DETECTADA • " .. areaName),
            actionOk and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Amber
        )

    elseif statKey == "MS" then
        setAutoAreaBTEnabled(false)
        RYU_STATE.autoAreaFSEnabled = false
        RYU_STATE.autoAreaPsyEnabled = false
        local foundTreadmill = teleportQuestAnchor(character, RYU_STATE.QUEST_TRAINING_ANCHORS.MS_TREADMILL)
        local weightOk, weightName = RYU_STATE.QUEST_WEIGHT.equipBest()
        if weightOk then
            actionOk = RYU_STATE.QUEST_WEIGHT.holdMotion(0x57)
        end
        local locationLabel = foundTreadmill and "TREADMILL" or "CURRENT AREA"
        questSetStatus(
            actionOk and ("RUNNING " .. locationLabel .. " WITH " .. tostring(weightName))
                or ("MS INPUT / WEIGHT NOT READY: " .. tostring(weightName)),
            actionOk and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Amber
        )

    elseif statKey == "JF" then
        setAutoAreaBTEnabled(false)
        RYU_STATE.autoAreaFSEnabled = false
        RYU_STATE.autoAreaPsyEnabled = false
        local foundTrampoline = teleportQuestAnchor(character, RYU_STATE.QUEST_TRAINING_ANCHORS.JF_TRAMPOLINE)
        local weightOk, weightName = RYU_STATE.QUEST_WEIGHT.equipBest()
        if weightOk then
            actionOk = RYU_STATE.QUEST_WEIGHT.jumpBurst()
        end
        local locationLabel = foundTrampoline and "TRAMPOLINE" or "CURRENT AREA"
        questSetStatus(
            actionOk and ("JUMPING " .. locationLabel .. " WITH " .. tostring(weightName))
                or ("JF INPUT / WEIGHT NOT READY: " .. tostring(weightName)),
            actionOk and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Amber
        )
    end
    end)

    RYU_STATE.questActionBusy = false
    RYU_STATE.AUTOMATION_MANAGER.QuestActionAllowsArea = false
    if not runOk then
        warn("[RYU] Quest training action failed:", runError)
        questSetStatus("TRAINING ACTION ERROR", RYU_STATE.COLORS.Accent)
    end

    updateAllToggles()
end

RYU_STATE.QUEST_WEIGHT.performCombinedBTPSYStep = function(btObjective, psyObjective)
    if not RYU_STATE.SMART_TRAINING.QuestCombineBtPsyEnabled or RYU_STATE.questActionBusy
        or os.clock() - RYU_STATE.lastQuestActionAt < RYU_STATE.CONFIG.QUEST_TRAIN_ACTION_INTERVAL then
        return false
    end

    local character = RYU_STATE.player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or not root or humanoid.Health <= 0 then
        return false
    end

    RYU_STATE.questActionBusy = true
    RYU_STATE.AUTOMATION_MANAGER.QuestActionAllowsArea = true
    RYU_STATE.lastQuestActionAt = os.clock()

    setAutoAreaBTEnabled(true)
    RYU_STATE.autoAreaFSEnabled = false
    RYU_STATE.autoAreaPsyEnabled = false

    local chainReady = not RYU_STATE.autoEquipChainEnabled or RYU_STATE.chainSelectionReady
    local meditateReady = false
    local actionOk, actionError = pcall(function()
        if chainReady then
            -- BT stays in the selected BT area while Meditate advances PSY.
            meditateReady = activateQuestTrainingTool("PSY")
        end
    end)

    RYU_STATE.questActionBusy = false
    RYU_STATE.AUTOMATION_MANAGER.QuestActionAllowsArea = false

    if not actionOk then
        warn("[RYU] Combined BT/PSY step failed:", actionError)
        questSetStatus("BT + PSY ACTION ERROR", RYU_STATE.COLORS.Accent)
        updateAllToggles()
        return false
    end

    if not chainReady then
        questSetStatus("BT + PSY: AGUARDANDO CHAIN " .. (RYU_STATE.CHAIN_ROMANS[RYU_STATE.selectedChainLevel] or "?"), RYU_STATE.COLORS.Amber)
    elseif meditateReady then
        questSetStatus(
            "BT + PSY SIMULTANEOS • BT " .. formatStatNumber(readPlayerStatValue("BT") or 0)
                .. " / PSY " .. formatStatNumber(readPlayerStatValue("PSY") or 0),
            RYU_STATE.COLORS.Green
        )
    else
        questSetStatus("BT AREA ATIVA • FERRAMENTA MEDITATE NAO DETECTADA", RYU_STATE.COLORS.Amber)
    end

    updateAllToggles()
    return chainReady and meditateReady
end
--// =====================================================================
--// NPC HUNT - STRONGEST TARGET + DAMAGE TEST + NPC CACHE
--// Inspired by public Aki Test15 cache/SpherePunch patterns and the user's
--// supplied Strongest/Damage Test changelog. No repeated Workspace scans.
--// =====================================================================
do
    local huntTiers = {
        {Name = "Bully", Aliases = {"bully"}},
        {Name = "Gangster", Aliases = {"gangster"}},
        {Name = "Crusher", Aliases = {"crusher"}},
        {Name = "Scarface", Aliases = {"scarface"}},
        {Name = "The Bolt", Aliases = {"thebolt", "bolt"}},
        {Name = "Primal", Aliases = {"primal"}},
        {Name = "Rogue", Aliases = {"rogue"}},
        {Name = "Slayer", Aliases = {"slayer"}},
        {Name = "Rogue + Slayer", Aliases = {"rogue", "slayer"}},
        {Name = "Champion", Aliases = {"champion"}},
        {Name = "Overlord", Aliases = {"overlord"}},
    }

    local function compactName(value)
        return tostring(value or ""):lower():gsub("[^%w]", "")
    end

    local function getTierForModelName(name)
        local compact = compactName(name)
        -- Model identity is always a single gang. The combined "Rogue + Slayer"
        -- tier is a hunt grouping, never the identity of either individual NPC.
        for index, tier in ipairs(huntTiers) do
            if index ~= 9 then
                for _, alias in ipairs(tier.Aliases) do
                    if compact == alias then
                        return index
                    end
                end
            end
        end
        local bestTier, bestAliasLength = nil, 0
        for index, tier in ipairs(huntTiers) do
            if index ~= 9 then
                for _, alias in ipairs(tier.Aliases) do
                    if #alias > bestAliasLength and compact:find(alias, 1, true) then
                        bestTier = index
                        bestAliasLength = #alias
                    end
                end
            end
        end
        return bestTier
    end

    local function getNpcRoot(model)
        return model and (model:FindFirstChild("HumanoidRootPart")
            or model:FindFirstChild("Torso")
            or model:FindFirstChild("UpperTorso")
            or model.PrimaryPart
            or model:FindFirstChildWhichIsA("BasePart", true))
    end

    local function getNpcAimPart(model, root)
        if not model then return root end
        for _, partName in ipairs({"Head", "UpperTorso", "Torso", "HumanoidRootPart"}) do
            local part = model:FindFirstChild(partName, true)
            if part and part:IsA("BasePart") then
                return part
            end
        end
        return root
    end

    local function addNpcModel(model)
        if not model or not model:IsA("Model") or model == RYU_STATE.player.Character then return end
        if RYU_STATE.Players:GetPlayerFromCharacter(model) then return end
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        local function tierFromIdentity(value)
            if type(value) == "number" then
                local numericTier = math.floor(value)
                if numericTier >= 1 and numericTier <= 10 then
                    return numericTier >= 9 and (numericTier + 1) or numericTier
                end
                return nil
            end
            local textValue = tostring(value or "")
            local numericText = textValue:lower():match("tier%s*(%d+)")
                or textValue:lower():match("gang%s*(%d+)")
            local numericTier = tonumber(numericText)
            if numericTier and numericTier >= 1 and numericTier <= 10 then
                numericTier = math.floor(numericTier)
                return numericTier >= 9 and (numericTier + 1) or numericTier
            end
            return getTierForModelName(textValue)
        end

        local tier = tierFromIdentity(model.Name) or tierFromIdentity(humanoid.DisplayName)

        -- NPCs can be generic Models nested under a gang-named folder/model.
        if not tier then
            local ancestor = model.Parent
            local depth = 0
            while ancestor and ancestor ~= workspace and depth < 6 do
                tier = tierFromIdentity(ancestor.Name)
                if tier then break end
                ancestor = ancestor.Parent
                depth += 1
            end
        end

        if not tier then
            for _, attributeName in ipairs({"Tier", "GangTier", "NpcTier", "Gang", "GangName", "NpcName", "NPCName"}) do
                local attributeValue = model:GetAttribute(attributeName)
                tier = tierFromIdentity(attributeValue)
                if tier then break end
            end
        end

        if not tier then
            -- Some releases expose the gang identity as a sign, StringValue,
            -- IntValue or NumberValue below the generic NPC model.
            local okDescendants, descendants = pcall(function() return model:GetDescendants() end)
            if okDescendants then
                for _, child in ipairs(descendants) do
                    if child:IsA("TextLabel") or child:IsA("TextButton") then
                        tier = tierFromIdentity(child.Text)
                    elseif child:IsA("StringValue") then
                        tier = tierFromIdentity(child.Value) or tierFromIdentity(child.Name)
                    elseif child:IsA("IntValue") or child:IsA("NumberValue") then
                        if child.Name == "Tier" or child.Name == "GangTier" or child.Name == "NpcTier" then
                            tier = tierFromIdentity(child.Value)
                        end
                    end
                    if tier then break end
                end
            end
        end
        if not tier then return end

        local root = getNpcRoot(model)
        if not root then return end

        local function bindHealthCounter(entry, targetHumanoid)
            if entry.HealthConnection then
                pcall(function() entry.HealthConnection:Disconnect() end)
                entry.HealthConnection = nil
            end
            entry.Humanoid = targetHumanoid
            entry.AutoHuntHitCount = 0
            entry.AutoHuntLastHealth = targetHumanoid.Health
            entry.AutoHuntTracking = false
            entry.HealthConnection = targetHumanoid.HealthChanged:Connect(function(newHealth)
                local previousHealth = tonumber(entry.AutoHuntLastHealth) or newHealth
                if entry.AutoHuntTracking and newHealth < previousHealth - 0.01 then
                    entry.AutoHuntHitCount = math.min(2, (tonumber(entry.AutoHuntHitCount) or 0) + 1)
                    entry.AutoHuntLastHitAt = os.clock()
                    print(string.format(
                        "[RYU HUNT] ENERGY SPHERE R HIT %d/2 | %s | HP %.1f",
                        entry.AutoHuntHitCount,
                        tostring(entry.Model and entry.Model.Name or "NPC"),
                        tonumber(newHealth) or 0
                    ))
                end
                entry.AutoHuntLastHealth = newHealth
            end)
        end

        local existing = RYU_STATE.HUNT.CacheSet[model]
        if existing then
            if existing.Humanoid ~= humanoid then
                bindHealthCounter(existing, humanoid)
            end
            existing.Root = root
            existing.AimPart = getNpcAimPart(model, root)
            existing.Tier = tier
            existing.NameKey = compactName(model.Name)
            if type(RYU_STATE.bindOverviewNpcEntry) == "function" then
                RYU_STATE.bindOverviewNpcEntry(existing)
            end
            return
        end

        local entry = {
            Model = model,
            Humanoid = humanoid,
            Root = root,
            AimPart = getNpcAimPart(model, root),
            Tier = tier,
            NameKey = compactName(model.Name),
            AutoHuntHitCount = 0,
            AutoHuntLastHealth = humanoid.Health,
            AutoHuntTracking = false,
            AutoHuntSkippedAt = nil,
        }
        bindHealthCounter(entry, humanoid)
        RYU_STATE.HUNT.CacheSet[model] = entry
        table.insert(RYU_STATE.HUNT.Cache, entry)
        if type(RYU_STATE.bindOverviewNpcEntry) == "function" then
            RYU_STATE.bindOverviewNpcEntry(entry)
        end
    end

    local function removeNpcModel(model)
        if not model then return end
        local entry = RYU_STATE.HUNT.CacheSet[model]
        if not entry then return end
        RYU_STATE.HUNT.CacheSet[model] = nil
        entry.AutoHuntTracking = false
        if entry.HealthConnection then
            pcall(function() entry.HealthConnection:Disconnect() end)
            entry.HealthConnection = nil
        end
        for index = #RYU_STATE.HUNT.Cache, 1, -1 do
            if RYU_STATE.HUNT.Cache[index] == entry then
                table.remove(RYU_STATE.HUNT.Cache, index)
                break
            end
        end
        if RYU_STATE.HUNT.Target == entry then
            entry.RemovedAt = os.clock()
        end
    end

    local function rebuildNpcCacheOnce()
        if RYU_STATE.HUNT.CacheBuilt or RYU_STATE.HUNT.CacheBuilding or RYU_STATE.cleaned then
            return
        end
        RYU_STATE.HUNT.CacheBuilding = true
        local ok, descendants = pcall(function() return workspace:GetDescendants() end)
        if not ok then
            RYU_STATE.HUNT.CacheBuilding = false
            warn("[RYU HUNT] Nao foi possivel fazer a leitura inicial dos NPCs.")
            return
        end
        local processed = 0
        for _, object in ipairs(descendants) do
            if RYU_STATE.cleaned then
                RYU_STATE.HUNT.CacheBuilding = false
                return
            end
            if object:IsA("Model") then
                addNpcModel(object)
            end
            processed += 1
            local cacheBatchSize = math.max(200, tonumber(RYU_STATE.CONFIG.WORLD_SCAN_BATCH_SIZE) or 500)
            if processed % cacheBatchSize == 0 then
                task.wait()
            end
        end
        RYU_STATE.HUNT.CacheBuilding = false
        RYU_STATE.HUNT.CacheBuilt = true
        print("[RYU HUNT] Cache inicial de NPCs:", #RYU_STATE.HUNT.Cache)
    end

    RYU_STATE.HUNT.StartCache = rebuildNpcCacheOnce

    keepConnection(workspace.DescendantAdded:Connect(function(object)
        if object:IsA("Humanoid") and object.Parent and object.Parent:IsA("Model") then
            task.defer(addNpcModel, object.Parent)
        elseif object:IsA("Model") then
            task.defer(addNpcModel, object)
        end
    end))
    keepConnection(workspace.DescendantRemoving:Connect(function(object)
        if object:IsA("Model") then
            removeNpcModel(object)
        elseif object:IsA("Humanoid") and object.Parent and object.Parent:IsA("Model") then
            task.defer(function()
                local model = object.Parent
                if model and not model:FindFirstChildOfClass("Humanoid") then
                    removeNpcModel(model)
                end
            end)
        end
    end))

    -- The first full Workspace pass is lazy: it begins only when Auto Hunt or
    -- a Main Quest combat objective actually needs NPCs. DescendantAdded keeps
    -- the cache current after that initial pass.

    -- Auto Hunt no longer locks the camera or moves the visible cursor.
    -- Keep this compatibility shim so cleanup can restore a lock left by an older run.
    local huntMouseLockBindingName = "RYU_HuntAimMouseLock_" .. tostring(RYU_STATE.player.UserId)
    local function setHuntMouseLock(enabled)
        if RYU_STATE.HUNT.MouseLockApplied then
            pcall(function() RYU_STATE.RunService:UnbindFromRenderStep(huntMouseLockBindingName) end)
            local restoreBehavior = RYU_STATE.HUNT.OriginalMouseBehavior or Enum.MouseBehavior.Default
            pcall(function() RYU_STATE.UserInputService.MouseBehavior = restoreBehavior end)
        end
        RYU_STATE.HUNT.OriginalMouseBehavior = nil
        RYU_STATE.HUNT.MouseLockApplied = false
        RYU_STATE.HUNT.WindowActive = true
        if not enabled then
            RYU_STATE.HUNT.SilentAimTarget = nil
            RYU_STATE.HUNT.SilentAimInputWindowUntil = 0
        end
        return true
    end
    RYU_STATE.HUNT.SetMouseLock = setHuntMouseLock
    RYU_STATE.HUNT.RestoreMouseBehavior = function()
        return setHuntMouseLock(false)
    end

    local function updateHuntStatus(status, targetName)
        status = tostring(status or "IDLE")
        if targetName then RYU_STATE.HUNT.CurrentTargetLabel = targetName end
        local currentTarget = tostring(RYU_STATE.HUNT.CurrentTargetLabel or "NENHUM")
        if RYU_STATE.HUNT.LastRenderedStatus == status and RYU_STATE.HUNT.LastRenderedTarget == currentTarget then
            RYU_STATE.HUNT.Status = status
            return
        end
        RYU_STATE.HUNT.Status = status
        RYU_STATE.HUNT.LastRenderedStatus = status
        RYU_STATE.HUNT.LastRenderedTarget = currentTarget
        if RYU_STATE.huntTargetLabel and RYU_STATE.huntTargetLabel.Parent then
            RYU_STATE.huntTargetLabel.Text = "ALVO: " .. currentTarget
        end
        if RYU_STATE.huntDetailLabel and RYU_STATE.huntDetailLabel.Parent then
            RYU_STATE.huntDetailLabel.Text = "STATUS: " .. status
        end
    end
    RYU_STATE.HUNT.UpdateStatus = updateHuntStatus

    local function getAliveEntriesForTier(tierIndex, skipDistanceSort)
        local tier = huntTiers[tierIndex]
        if not tier then return {} end
        local matches = {}
        local writeIndex = 1
        for index = 1, #RYU_STATE.HUNT.Cache do
            local entry = RYU_STATE.HUNT.Cache[index]
            local model = entry.Model
            local humanoid = entry.Humanoid
            local root = entry.Root
            if model and model.Parent and humanoid and humanoid.Parent and humanoid.Health > 0 and root and root.Parent then
                RYU_STATE.HUNT.Cache[writeIndex] = entry
                writeIndex += 1
                local matched
                if tierIndex == 9 then
                    matched = entry.Tier == 7 or entry.Tier == 8
                else
                    matched = entry.Tier == tierIndex
                end
                if matched then table.insert(matches, entry) end
            else
                RYU_STATE.HUNT.CacheSet[model] = nil
                entry.AutoHuntTracking = false
                if entry.HealthConnection then
                    pcall(function() entry.HealthConnection:Disconnect() end)
                    entry.HealthConnection = nil
                end
            end
        end
        for index = writeIndex, #RYU_STATE.HUNT.Cache do
            RYU_STATE.HUNT.Cache[index] = nil
        end
        if not skipDistanceSort then
            local playerCharacter = RYU_STATE.player.Character
            local playerRoot = playerCharacter and playerCharacter:FindFirstChild("HumanoidRootPart")
            table.sort(matches, function(a, b)
                if playerRoot and playerRoot.Parent then
                    local distanceA = (a.Root.Position - playerRoot.Position).Magnitude
                    local distanceB = (b.Root.Position - playerRoot.Position).Magnitude
                    if math.abs(distanceA - distanceB) > 0.01 then
                        return distanceA < distanceB
                    end
                end
                return a.Humanoid.Health < b.Humanoid.Health
            end)
        end
        return matches
    end

    local function getSelectedHuntProfile()
        local selectedTier = math.clamp(math.floor(tonumber(RYU_STATE.HUNT.SelectedTier) or 5), 4, 10)
        return selectedTier, RYU_STATE.HUNT_TIER_OPTIONS[selectedTier]
    end

    local function getConfiguredAutoHuntTier()
        local selectedTier = math.clamp(math.floor(tonumber(RYU_STATE.HUNT.SelectedTier) or 5), 4, 10)
        return RYU_STATE.HUNT.TierAutoAnchors[selectedTier] and selectedTier or 5
    end

    local function getConfiguredAutoHuntAnchor(tier)
        return RYU_STATE.HUNT.TierAutoAnchors[tonumber(tier) or 5]
            or RYU_STATE.HUNT.TierAutoAnchors[5]
    end

    local scheduleNpcCacheRescan


    scheduleNpcCacheRescan = function()
        if RYU_STATE.HUNT.CacheRescanBusy or RYU_STATE.cleaned then return end
        RYU_STATE.HUNT.CacheRescanBusy = true
        task.spawn(function()
            local ok, descendants = pcall(function() return workspace:GetDescendants() end)
            if ok then
                for index, object in ipairs(descendants) do
                    if RYU_STATE.cleaned then break end
                    if object:IsA("Model") then
                        addNpcModel(object)
                    end
                    if index % 400 == 0 then task.wait() end
                end
            end
            RYU_STATE.HUNT.CacheRescanBusy = false
        end)
    end

    local huntRayParams = RaycastParams.new()
    huntRayParams.FilterType = Enum.RaycastFilterType.Exclude
    huntRayParams.IgnoreWater = true
    local huntRayCharacter = nil

    local function getNpcAimPosition(entry)
        local model = entry and entry.Model
        if not model or not model.Parent then return nil end

        -- Aim at the center of the head/helmet. Do not add an upward offset:
        -- the 1.19 Soul Attack hitbox accepts armor, helmets and hair directly.
        local part = entry.AimPart
        if not part or not part.Parent or not part:IsDescendantOf(model) then
            part = getNpcAimPart(model, entry.Root)
            entry.AimPart = part
        end
        if part and part.Parent then return part.Position end
        local root = entry.Root
        return root and root.Parent and root.Position or nil
    end

    -- Install a shared, one-time silent-aim adapter. It only redirects the local
    -- Mouse/MouseLocation reads for a short window around R keypresses. It never
    -- moves the operating-system cursor or changes Camera.CFrame.
    local silentContextKey = "RYU_SilentAim_Context_v3"
    local silentIndexHookKey = "RYU_SilentAim_IndexHook_v3"
    local silentIndexOriginalKey = "RYU_SilentAim_IndexOriginal_v3"
    local silentNamecallHookKey = "RYU_SilentAim_NamecallHook_v2"
    local silentNamecallOriginalKey = "RYU_SilentAim_NamecallOriginal_v2"

    local mouseOk, mouseObject = pcall(function()
        return RYU_STATE.player:GetMouse()
    end)
    if mouseOk then
        RYU_STATE.HUNT.MouseObject = mouseObject
    end

    local function getSilentAimSnapshot()
        local context = RYU_STATE.environment[silentContextKey]
        if type(context) ~= "table" then return nil end
        local hunt = context.Hunt
        if type(hunt) ~= "table" or (not hunt.Enabled and not hunt.QuestOwned) or not hunt.SilentAimEnabled then return nil end
        if os.clock() > (hunt.SilentAimInputWindowUntil or 0) then return nil end
        local entry = hunt.SilentAimTarget
        if not entry or not entry.Model or not entry.Model.Parent
            or not entry.Humanoid or not entry.Humanoid.Parent or entry.Humanoid.Health <= 0 then
            return nil
        end
        local part = entry.AimPart
        if not part or not part.Parent or not part:IsDescendantOf(entry.Model) then
            part = getNpcAimPart(entry.Model, entry.Root)
            entry.AimPart = part
        end
        if not part or not part.Parent then return nil end
        return context, entry, part
    end

    local function getSilentAimScreenPoint(part)
        local camera = workspace.CurrentCamera
        if not camera or not part or not part.Parent then return nil end
        local ok, screenPoint = pcall(function()
            return camera:WorldToScreenPoint(part.Position)
        end)
        if not ok or not screenPoint then return nil end
        return screenPoint
    end

    -- Reexecution updates the context table; the hook itself is installed once.
    RYU_STATE.environment[silentContextKey] = {
        Hunt = RYU_STATE.HUNT,
        MouseObject = RYU_STATE.HUNT.MouseObject,
        UserInputService = RYU_STATE.UserInputService,
    }

    if type(RYU_STATE.hookMetamethod) == "function" and mouseOk then
        if not RYU_STATE.environment[silentIndexHookKey] then
            local indexHook = function(self, key)
                local context = RYU_STATE.environment[silentContextKey]
                -- Equality is the only safe discriminator inside __index; reading
                -- self.ClassName here would recursively invoke this same hook.
                local isMouseObject = type(context) == "table" and self == context.MouseObject
                if isMouseObject then
                    local _, _, part = getSilentAimSnapshot()
                    if part then
                        if key == "Hit" then
                            return part.CFrame
                        elseif key == "Target" then
                            return part
                        elseif key == "UnitRay" then
                            local camera = workspace.CurrentCamera
                            local origin = camera and camera.CFrame.Position or part.Position
                            local direction = part.Position - origin
                            if direction.Magnitude < 0.001 then
                                direction = camera and camera.CFrame.LookVector or Vector3.new(0, 0, -1)
                            end
                            return Ray.new(origin, direction.Unit)
                        elseif key == "X" or key == "Y" then
                            local screenPoint = getSilentAimScreenPoint(part)
                            if screenPoint then
                                return key == "X" and math.floor(screenPoint.X) or math.floor(screenPoint.Y)
                            end
                        end
                    end
                end
                return RYU_STATE.environment[silentIndexOriginalKey](self, key)
            end
            local wrappedIndex = indexHook
            if type(RYU_STATE.newCClosure) == "function" then
                local wrapOk, wrapped = pcall(RYU_STATE.newCClosure, indexHook)
                if wrapOk and type(wrapped) == "function" then wrappedIndex = wrapped end
            end
            local hookOk, original = pcall(RYU_STATE.hookMetamethod, game, "__index", wrappedIndex)
            if hookOk and type(original) == "function" then
                RYU_STATE.environment[silentIndexOriginalKey] = original
                RYU_STATE.environment[silentIndexHookKey] = true
            end
        end
        RYU_STATE.HUNT.SilentAimIndexHookReady = RYU_STATE.environment[silentIndexHookKey] == true
    end

    if type(RYU_STATE.hookMetamethod) == "function"
        and type(RYU_STATE.getNamecallMethod) == "function" then
        if not RYU_STATE.environment[silentNamecallHookKey] then
            local namecallHook = function(self, ...)
                local context = RYU_STATE.environment[silentContextKey]
                if type(context) == "table" and self == context.UserInputService then
                    local methodOk, method = pcall(RYU_STATE.getNamecallMethod)
                    if methodOk and method == "GetMouseLocation" then
                        local _, _, part = getSilentAimSnapshot()
                        local screenPoint = part and getSilentAimScreenPoint(part) or nil
                        if screenPoint then
                            return Vector2.new(screenPoint.X, screenPoint.Y)
                        end
                    end
                end
                return RYU_STATE.environment[silentNamecallOriginalKey](self, ...)
            end
            local wrappedNamecall = namecallHook
            if type(RYU_STATE.newCClosure) == "function" then
                local wrapOk, wrapped = pcall(RYU_STATE.newCClosure, namecallHook)
                if wrapOk and type(wrapped) == "function" then wrappedNamecall = wrapped end
            end
            local hookOk, original = pcall(RYU_STATE.hookMetamethod, game, "__namecall", wrappedNamecall)
            if hookOk and type(original) == "function" then
                RYU_STATE.environment[silentNamecallOriginalKey] = original
                RYU_STATE.environment[silentNamecallHookKey] = true
            end
        end
        RYU_STATE.HUNT.SilentAimNamecallHookReady = RYU_STATE.environment[silentNamecallHookKey] == true
    end

    -- Support both aim APIs used by Roblox clients: legacy Mouse properties and
    -- UserInputService:GetMouseLocation. Either adapter can provide the redirect.
    RYU_STATE.HUNT.SilentAimHookReady = RYU_STATE.HUNT.SilentAimIndexHookReady
        or RYU_STATE.HUNT.SilentAimNamecallHookReady
    RYU_STATE.HUNT.SilentAimHookMode = RYU_STATE.HUNT.SilentAimIndexHookReady
        and (RYU_STATE.HUNT.SilentAimNamecallHookReady and "MOUSE + SCREEN" or "MOUSE PROPERTIES")
        or (RYU_STATE.HUNT.SilentAimNamecallHookReady and "SCREEN LOCATION" or "UNAVAILABLE")
    print("[RYU HUNT] Silent Aim adapter:", RYU_STATE.HUNT.SilentAimHookMode)

    local function aimCursorAtNpc(entry)
        if not entry or not entry.Model or not entry.Model.Parent or not entry.Humanoid
            or entry.Humanoid.Health <= 0 then
            return false, "ALVO NPC INVALIDO PARA SILENT AIM"
        end
        if not RYU_STATE.HUNT.SilentAimEnabled then
            return false, "SILENT AIM R DESATIVADO"
        end
        if not RYU_STATE.HUNT.SilentAimHookReady then
            return false, "EXECUTOR SEM HOOKMETAMETHOD / SILENT AIM INDISPONIVEL"
        end
        local aimPosition = getNpcAimPosition(entry)
        if not aimPosition then
            return false, "POSICAO DO NPC INDISPONIVEL"
        end
        RYU_STATE.HUNT.SilentAimTarget = entry
        return true
    end

    local function fireContextActionButtonForKey(enumKeyCode)
        local contextActions = RYU_STATE.ContextActionService
        if not contextActions then return false, "ContextActionService indisponivel" end

        local okActions, boundActions = pcall(function()
            return contextActions:GetAllBoundActionInfo()
        end)
        if not okActions or type(boundActions) ~= "table" then
            return false, "nao foi possivel ler os bindings do ContextActionService"
        end

        local matchingActions = {}
        for actionName, info in pairs(boundActions) do
            local matchesKey = false
            if type(info) == "table" and type(info.inputTypes) == "table" then
                for _, inputType in pairs(info.inputTypes) do
                    if inputType == enumKeyCode then
                        matchesKey = true
                        break
                    end
                end
            end
            if matchesKey then
                matchingActions[#matchingActions + 1] = {
                    Name = actionName,
                    Priority = tonumber(info.priorityLevel) or 0,
                    StackOrder = tonumber(info.stackOrder) or 0,
                }
            end
        end

        table.sort(matchingActions, function(a, b)
            if a.Priority ~= b.Priority then return a.Priority > b.Priority end
            return a.StackOrder > b.StackOrder
        end)

        for _, action in ipairs(matchingActions) do
            local buttonOk, button = pcall(function()
                return contextActions:GetButton(action.Name)
            end)
            if buttonOk and button and button:IsA("GuiButton") and isGuiVisible(button) then
                local fired, method = clickChainMenuTarget(button)
                if fired then
                    return true, "ContextAction touch button " .. tostring(action.Name) .. " • " .. tostring(method)
                end
            end
        end

        return false, "nenhum botao touch visivel associado a tecla R"
    end

    local function pressHuntKey(keyCode, useSilentAim)
        if keyCode == 0x52 and useSilentAim ~= false then
            RYU_STATE.HUNT.SilentAimInputWindowUntil = os.clock() + 0.75
        elseif keyCode == 0x52 then
            RYU_STATE.HUNT.SilentAimInputWindowUntil = 0
            RYU_STATE.HUNT.SilentAimTarget = nil
        end

        local sent, method = false, nil
        local inputAttempted = false

        -- Fixed Auto Hunt uses the verified R key route first. The touch-button
        -- adapter is only a fallback, so a GUI click cannot mask a missed keypress.
        if keyCode == 0x52 and useSilentAim == false then
            sent, method = sendRobloxKeyInput(0x52, Enum.KeyCode.R, "0x52", 0.10)
            inputAttempted = true
        end

        if not sent and keyCode == 0x52 then
            local buttonSent, buttonMethod = fireContextActionButtonForKey(Enum.KeyCode.R)
            if buttonSent then
                sent = true
                method = "ContextAction fallback • " .. tostring(buttonMethod)
            elseif not method then
                method = buttonMethod
            end
        end

        -- Quest-target combat keeps the ContextAction-first route, then verified input.
        if not sent and not inputAttempted then
            local enumKey = keyCode == 0x52 and Enum.KeyCode.R or nil
            local virtualCode = keyCode == 0x52 and "0x52" or nil
            local keySent, keyMethod = sendRobloxKeyInput(keyCode, enumKey, virtualCode, 0.10)
            sent = keySent
            method = keyMethod or method
        end

        RYU_STATE.HUNT.LastInputMethod = method or "UNAVAILABLE"
        if sent then
            local now = os.clock()
            if not RYU_STATE.HUNT.LastInputLogAt or now - RYU_STATE.HUNT.LastInputLogAt >= 2.0 then
                RYU_STATE.HUNT.LastInputLogAt = now
                print("[RYU HUNT] R enviado por:", tostring(method),
                    "| Roblox em foco:", tostring(isRobloxWindowActive()))
            end
        else
            warn("[RYU HUNT] Falha no R:", tostring(method))
        end
        return sent == true
    end

    local function attackTarget(entry)
        if not entry or not entry.Model or not entry.Model.Parent or not entry.Humanoid
            or entry.Humanoid.Health <= 0 then
            return false, false, "ALVO INVALIDO"
        end
        local targetRoot = entry.Root
        if not targetRoot or not targetRoot.Parent then
            return false, false, "ROOT DO NPC INDISPONIVEL"
        end

        local now = os.clock()
        if now < (RYU_STATE.HUNT.NextFSAttackAt or 0) then
            return true, false, "AGUARDANDO COOLDOWN DE R"
        end

        local aimed, aimError = aimCursorAtNpc(entry)
        if not aimed then
            return false, false, aimError
        end

        local sent = pressHuntKey(0x52) == true -- R / Energy Sphere Punch only.
        if sent then
            local baseInterval = math.max(0.80, tonumber(RYU_STATE.CONFIG.HUNT_ATTACK_INTERVAL) or 0.80)
            RYU_STATE.HUNT.NextFSAttackAt = now + math.max(1.35, baseInterval * 1.8)
            return true, true, "ENERGY SPHERE (R)"
        end

        RYU_STATE.HUNT.NextFSAttackAt = now + 0.75
        return true, false, "FALHA AO ENVIAR ENERGY SPHERE (R)"
    end

    local function moveNearTarget(entry)
        local character = RYU_STATE.player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local targetRoot = entry and entry.Root
        if not character or not humanoid or not root or humanoid.Health <= 0 or not targetRoot or not targetRoot.Parent then
            return false
        end

        local preferredDistance = math.clamp(
            RYU_STATE.HUNT.SafeDistance or RYU_STATE.CONFIG.HUNT_APPROACH_DISTANCE,
            RYU_STATE.CONFIG.HUNT_MIN_SAFE_DISTANCE,
            RYU_STATE.CONFIG.HUNT_MAX_SAFE_DISTANCE
        )
        local distance = (root.Position - targetRoot.Position).Magnitude
        local lowerBound = preferredDistance - 14
        local upperBound = preferredDistance + 18

        if distance >= lowerBound and distance <= upperBound then
            -- Face the mob from the stand-off point so its head/armor remains
            -- inside the camera frame for precise R cursor targeting.
            if os.clock() >= RYU_STATE.HUNT.NextFaceAt then
                RYU_STATE.HUNT.NextFaceAt = os.clock() + 0.8
                local lookAt = Vector3.new(targetRoot.Position.X, root.Position.Y, targetRoot.Position.Z)
                if (lookAt - root.Position).Magnitude > 0.5 then
                    pcall(function()
                        root.CFrame = CFrame.lookAt(root.Position, lookAt)
                    end)
                end
            end
            return true
        end

        if os.clock() >= RYU_STATE.HUNT.NextMoveAt then
            RYU_STATE.HUNT.NextMoveAt = os.clock() + RYU_STATE.CONFIG.HUNT_APPROACH_INTERVAL
            local awayVector = root.Position - targetRoot.Position
            if awayVector.Magnitude < 0.1 then
                awayVector = -targetRoot.CFrame.LookVector
            end
            local destination = targetRoot.Position + awayVector.Unit * preferredDistance
            pcall(function()
                humanoid:MoveTo(destination)
            end)
        end

        return false
    end

    local function trySmartPull(entry)
        -- Ranged hunting must never drag a hostile mob into melee distance.
        if RYU_STATE.HUNT.Enabled or RYU_STATE.HUNT.QuestOwned then return end
        if not RYU_STATE.huntSmartPullEnabled or os.clock() < RYU_STATE.HUNT.NextPullAt then return end
        RYU_STATE.HUNT.NextPullAt = os.clock() + RYU_STATE.CONFIG.HUNT_PULL_INTERVAL
        local character = RYU_STATE.player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root or not entry or not entry.Model or not entry.Model.Parent then return end
        if (entry.Root.Position - root.Position).Magnitude > 250 then return end
        local forward = root.CFrame.LookVector
        local destination = root.Position + forward * 10
        local targetCFrame = CFrame.lookAt(destination, root.Position)
        pcall(function()
            entry.Model:PivotTo(targetCFrame)
        end)
    end

    local function isNpcTooTough(entry, currentFS, currentPP)
        local blockedAt = RYU_STATE.HUNT.TooTough[entry.NameKey]
        if type(blockedAt) == "number" then
            return currentFS < blockedAt * RYU_STATE.CONFIG.HUNT_RECOVERY_MULTIPLIER
        end
        if type(blockedAt) ~= "table" then return false end

        local fsReady = not blockedAt.FS or currentFS >= blockedAt.FS * RYU_STATE.CONFIG.HUNT_RECOVERY_MULTIPLIER
        local ppReady = not blockedAt.PP or currentPP >= blockedAt.PP * RYU_STATE.CONFIG.HUNT_RECOVERY_MULTIPLIER
        -- Re-test as soon as either attack stat has grown by the recovery factor.
        return not (fsReady or ppReady)
    end

    local function beginDamageTest(entry)
        local character = RYU_STATE.player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not character or not humanoid or humanoid.Health <= 0 then return false end
        if not moveNearTarget(entry) then
            RYU_STATE.HUNT.Target = entry
            RYU_STATE.HUNT.Test = nil
            RYU_STATE.HUNT.TargetValidated = false
            updateHuntStatus("APROXIMANDO-SE DO NPC • TESTE DE DANO AGUARDANDO", entry.Model.Name)
            return false
        end
        RYU_STATE.HUNT.Target = entry
        RYU_STATE.HUNT.TargetValidated = false
        RYU_STATE.HUNT.Test = {
            StartedAt = nil,
            InitialHealth = entry.Humanoid.Health,
            Stage = "AGUARDANDO PRIMEIRO ATAQUE",
        }
        updateHuntStatus("MIRA PRONTA • TESTE R AGUARDANDO ATAQUE", entry.Model.Name)
        return true
    end

    local function chooseStrongestTarget(currentFS, currentPP)
        currentFS = currentFS or readPlayerStatValue("FS") or 0
        currentPP = currentPP or readPlayerStatValue("PSY") or 0
        local fallback = RYU_STATE.HUNT.FallbackTier
        local rechallengeTier = RYU_STATE.HUNT.RechallengeTier
        local rechallengeFS = RYU_STATE.HUNT.RechallengeFS
        local rechallengePP = RYU_STATE.HUNT.RechallengePP

        -- Since B is the primary attack, either FS or PP growth can unlock a re-test.
        if fallback and rechallengeTier and (rechallengeFS or rechallengePP) then
            local readyToRechallenge = (rechallengeFS and currentFS >= rechallengeFS)
                or (rechallengePP and currentPP >= rechallengePP)
            if not readyToRechallenge then
                local candidates = getAliveEntriesForTier(fallback)
                for _, entry in ipairs(candidates) do
                    if not isNpcTooTough(entry, currentFS, currentPP) then
                        return entry, fallback
                    end
                end
                return nil, fallback
            end

            -- Once +50% is reached, test only the tier that caused the death.
            local candidates = getAliveEntriesForTier(rechallengeTier)
            for _, entry in ipairs(candidates) do
                if not isNpcTooTough(entry, currentFS, currentPP) then
                    RYU_STATE.HUNT.FallbackTier = nil
                    RYU_STATE.HUNT.RechallengeTier = nil
                    RYU_STATE.HUNT.RechallengeFS = nil
                    RYU_STATE.HUNT.RechallengePP = nil
                    return entry, rechallengeTier
                end
            end

            -- Keep the exact re-challenge pending until an NPC from that tier
            -- is present; never jump to an unrelated higher tier.
            return nil, rechallengeTier
        end

        local topTier = math.clamp(RYU_STATE.HUNT.MaxTestTier or 4, 1, #huntTiers)
        for tierIndex = topTier, 1, -1 do
            -- Index 9 is the combined Rogue + Slayer quest group, not a separate gang.
            if tierIndex ~= 9 then
                local candidates = getAliveEntriesForTier(tierIndex)
                for _, entry in ipairs(candidates) do
                    if not isNpcTooTough(entry, currentFS, currentPP) then
                        return entry, tierIndex
                    end
                end
            end
        end
        return nil, nil
    end

    RYU_STATE.HUNT.FindTierFromText = function(text)
        local compact = compactName(text)
        if compact:find("rogue", 1, true) and compact:find("slayer", 1, true) then
            return 9 -- Only an objective naming both gangs is the combined tier.
        end
        local best, bestAliasLength = nil, 0
        for index, tier in ipairs(huntTiers) do
            if index ~= 9 then
                for _, alias in ipairs(tier.Aliases) do
                    if #alias > bestAliasLength and compact:find(alias, 1, true) then
                        best = index
                        bestAliasLength = #alias
                    end
                end
            end
        end
        return best
    end

    RYU_STATE.HUNT.SetQuestTargetFromText = function(text)
        local tier = RYU_STATE.HUNT.FindTierFromText(text)
        if not tier then return false end
        RYU_STATE.HUNT.QuestOwned = true
        RYU_STATE.HUNT.QuestTier = tier
        return true
    end

    RYU_STATE.HUNT.OnPlayerDeath = function()
        local currentTier = RYU_STATE.HUNT.Tier
        if RYU_STATE.HUNT.RStationaryTier5 then
            RYU_STATE.HUNT.RFixedPosition = nil
            RYU_STATE.HUNT.RFixedInitialized = false
        end
        if RYU_STATE.HUNT.Target then
            RYU_STATE.HUNT.Target.AutoHuntTracking = false
        end
        RYU_STATE.HUNT.Target = nil
        RYU_STATE.HUNT.Test = nil
        RYU_STATE.HUNT.TargetValidated = false
            RYU_STATE.HUNT.NextFSAttackAt = 0
        RYU_STATE.HUNT.NextScanAt = os.clock() + 1.0

        if RYU_STATE.HUNT.Enabled then
            local selectedTier, profile = getSelectedHuntProfile()
            updateHuntStatus("RESPAWN • VOLTE MANUALMENTE PARA A AREA", profile and profile.Name or "TIER " .. tostring(selectedTier))
            return
        end

        if RYU_STATE.HUNT.QuestOwned then
            -- A Main Quest kill objective must keep its exact requested NPC tier.
            -- Player death does not mean the quest target should be downgraded.
            updateHuntStatus("MORREU • RETOMANDO O MESMO OBJETIVO DA QUEST", huntTiers[RYU_STATE.HUNT.QuestTier or currentTier or 1].Name)
            return
        end

        if RYU_STATE.HUNT.Enabled and currentTier and currentTier > 1 then
            local currentFS = readPlayerStatValue("FS") or 0
            local currentPP = readPlayerStatValue("PSY") or 0
            RYU_STATE.HUNT.FallbackTier = currentTier - 1
            RYU_STATE.HUNT.RechallengeTier = currentTier
            RYU_STATE.HUNT.RechallengeFS = math.max(1, currentFS) * RYU_STATE.CONFIG.HUNT_RECOVERY_MULTIPLIER
            RYU_STATE.HUNT.RechallengePP = math.max(1, currentPP) * RYU_STATE.CONFIG.HUNT_RECOVERY_MULTIPLIER
            updateHuntStatus(
                "MORTE NO TIER " .. tostring(currentTier) .. " • RETESTE COM FS OU PP +50%",
                huntTiers[currentTier - 1].Name
            )
        end
    end

    local function advanceTierAfterKill(entry)
        if not entry or entry.KillRecorded then return end
        entry.KillRecorded = true
        if RYU_STATE.HUNT.QuestOwned then return end

        local topTier = RYU_STATE.HUNT.MaxTestTier or 4
        if entry.Tier == topTier then
            local nextTier = topTier + 1
            if nextTier == 9 then nextTier = 10 end -- skip the combined Rogue + Slayer grouping
            RYU_STATE.HUNT.MaxTestTier = math.min(nextTier, #huntTiers)
        end
    end

    local function registerHuntKill(entry)
        if not RYU_STATE.HUNT.Enabled then
            advanceTierAfterKill(entry)
        end
        if entry then
            entry.AutoHuntTracking = false
            if RYU_STATE.HUNT.Enabled then
                entry.AutoHuntSkippedAt = os.clock()
            end
        end
        RYU_STATE.HUNT.Target = nil
        RYU_STATE.HUNT.SilentAimTarget = nil
        RYU_STATE.HUNT.SilentAimInputWindowUntil = 0
        RYU_STATE.HUNT.Test = nil
        RYU_STATE.HUNT.TargetValidated = false
            RYU_STATE.HUNT.NextFSAttackAt = 0
        RYU_STATE.HUNT.WaitUntil = os.clock() + (RYU_STATE.HUNT.Enabled and 0.08 or math.min(1.5, RYU_STATE.CONFIG.HUNT_RESPAWN_WAIT))
        RYU_STATE.HUNT.NextScanAt = os.clock() + (RYU_STATE.HUNT.Enabled and 0.05 or RYU_STATE.CONFIG.HUNT_SCAN_INTERVAL)
        RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
        local selectedTier = RYU_STATE.HUNT.SelectedTier or 4
        updateHuntStatus(
            RYU_STATE.HUNT.Enabled and ("NPC DERROTADO • PROXIMO TIER " .. tostring(selectedTier)) or "NPC DERROTADO • PROCURANDO PROXIMO ALVO",
            entry and entry.Model and entry.Model.Name or "NENHUM"
        )
    end

    local function getNaturalAimRay()
        local camera = workspace.CurrentCamera
        if not camera then return nil, nil end
        local mousePosition
        local mouseOk = pcall(function()
            mousePosition = RYU_STATE.UserInputService:GetMouseLocation()
        end)
        if mouseOk and mousePosition then
            local rayOk, aimRay = pcall(function()
                return camera:ScreenPointToRay(mousePosition.X, mousePosition.Y)
            end)
            if rayOk and aimRay then
                return aimRay.Origin, aimRay.Direction.Unit
            end
        end
        return camera.CFrame.Position, camera.CFrame.LookVector
    end

    local function applyAutoHuntAnchor(character, humanoid, root)
        local selectedTier = math.clamp(math.floor(tonumber(RYU_STATE.HUNT.SelectedTier) or 5), 4, 10)
        local anchors = RYU_STATE.HUNT.TierAutoAnchors
        local anchor = (anchors and anchors[selectedTier]) or RYU_STATE.HUNT.AutoAnchorCFrame
        if not anchor or not character or not humanoid or not root then return false end

        local positionDelta = (root.Position - anchor.Position).Magnitude
        local facingDot = root.CFrame.LookVector:Dot(anchor.LookVector)
        if positionDelta > 1.25 or facingDot < 0.995 then
            character:PivotTo(anchor)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end

        if RYU_STATE.HUNT.OriginalAutoRotate == nil then
            RYU_STATE.HUNT.OriginalAutoRotate = humanoid.AutoRotate
        end
        humanoid.AutoRotate = false
        humanoid:Move(Vector3.zero, true)

        -- Preserve the current camera angle and zoom; only move the character to its anchor.
        return true
    end
    RYU_STATE.HUNT.ApplyFixedAnchor = applyAutoHuntAnchor

    -- Bring NPC adapted from the supplied AKI/Demonic Sect source.
    -- Reuses RYU's tier-aware NPC cache; no remotes, camera edits, cursor hooks or player movement.
    local function bringNearbyHuntNpcs(root, profile)
        local hunt = RYU_STATE.HUNT
        if not hunt.BringNpcEnabled or not root or not root.Parent or not RYU_STATE.HUNT.CacheBuilt then
            hunt.LastBringCount = 0
            return 0
        end

        local now = os.clock()
        if now < (hunt.NextBringAt or 0) then
            return tonumber(hunt.LastBringCount) or 0
        end
        hunt.NextBringAt = now + 0.16

        local preferredTier = profile and profile.InternalIndex or nil
        local combinedRogueSlayer = preferredTier == 9
        local candidates = {}
        for index = 1, #hunt.Cache do
            local entry = hunt.Cache[index]
            local model = entry.Model
            local humanoid = entry.Humanoid
            local npcRoot = entry.Root
            if model and model.Parent and humanoid and humanoid.Parent and humanoid.Health > 0
                and npcRoot and npcRoot.Parent then
                local distance = (npcRoot.Position - root.Position).Magnitude
                local isPreferred = combinedRogueSlayer
                    and (entry.Tier == 7 or entry.Tier == 8)
                    or (preferredTier ~= nil and entry.Tier == preferredTier)
                local priority = combinedRogueSlayer
                    and (entry.Tier == 8 and 0 or entry.Tier == 7 and 1 or 2)
                    or 0
                if distance <= 800 and (not hunt.BringOnlySelected or isPreferred) then
                    table.insert(candidates, {
                        Entry = entry,
                        Distance = distance,
                        IsPreferred = isPreferred,
                        Priority = priority,
                    })
                end
            end
        end

        table.sort(candidates, function(a, b)
            if combinedRogueSlayer and a.Priority ~= b.Priority then
                return a.Priority < b.Priority
            end
            if a.IsPreferred ~= b.IsPreferred then
                return a.IsPreferred
            end
            return a.Distance < b.Distance
        end)

        local maxPull = math.min(#candidates, 8)
        if maxPull == 0 then
            hunt.LastBringCount = 0
            return 0
        end

        local forward = root.CFrame.LookVector
        local flatForward = Vector3.new(forward.X, 0, forward.Z)
        if flatForward.Magnitude < 0.05 then
            flatForward = Vector3.new(0, 0, -1)
        else
            flatForward = flatForward.Unit
        end

        local rightVector = Vector3.new(-flatForward.Z, 0, flatForward.X)
        local bringCenter = root.Position + flatForward * 8
        local broughtCount = 0

        for index = 1, maxPull do
            local entry = candidates[index].Entry
            local model = entry.Model
            local humanoid = entry.Humanoid
            local npcRoot = entry.Root
            if model and model.Parent and humanoid and humanoid.Parent and humanoid.Health > 0
                and npcRoot and npcRoot.Parent then
                local spread
                if combinedRogueSlayer then
                    -- Slayers occupy the center lanes first; Rogue NPCs are placed around them.
                    local priorityOffsets = {0, -2.5, 2.5, -5, 5, -7.5, 7.5, -10}
                    spread = priorityOffsets[index] or (-(index - 1) * 2.5)
                else
                    spread = ((index - 1) - ((maxPull - 1) * 0.5)) * 2.5
                end
                local destination = bringCenter + rightVector * spread
                local destinationCFrame = CFrame.lookAt(
                    destination,
                    Vector3.new(root.Position.X, destination.Y, root.Position.Z)
                )

                local moved = pcall(function()
                    npcRoot.AssemblyLinearVelocity = Vector3.zero
                    npcRoot.AssemblyAngularVelocity = Vector3.zero
                    model:PivotTo(destinationCFrame)
                end)
                if moved then
                    broughtCount += 1
                end
            end
        end

        hunt.LastBringCount = broughtCount
        return broughtCount
    end

    -- Independent 0.16s Bring cadence. The main Auto Hunt loop intentionally
    -- stays at 0.40s so this feature does not increase R/input polling or UI work.
    task.spawn(function()
        while not RYU_STATE.cleaned do
            local bringActive = RYU_STATE.HUNT.Enabled == true
                and RYU_STATE.HUNT.BringNpcEnabled == true
                and not RYU_STATE.pendingReturn
                and not RYU_STATE.chainRunBusy

            if bringActive then
                local character = RYU_STATE.player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if character and humanoid and root and humanoid.Health > 0 then
                    local selectedTier = getConfiguredAutoHuntTier()
                    local profile = RYU_STATE.HUNT_TIER_OPTIONS[selectedTier]
                    local ok, result = pcall(bringNearbyHuntNpcs, root, profile)
                    if not ok then
                        RYU_STATE.HUNT.LastBringCount = 0
                        warn("[RYU HUNT] Bring NPC error:", result)
                    end
                else
                    RYU_STATE.HUNT.LastBringCount = 0
                end
                task.wait(0.16)
            else
                RYU_STATE.HUNT.LastBringCount = 0
                task.wait(0.35)
            end
        end
    end)

    local function runStationaryAutoHunt(root, selectedTier, profile)
        -- Auto Hunt is a targetless stationary R loop. No NPC-specific Silent Aim,
        -- no per-target movement, and no camera adjustment.
        RYU_STATE.HUNT.SilentAimEnabled = false
        RYU_STATE.HUNT.SilentAimTarget = nil
        RYU_STATE.HUNT.SilentAimInputWindowUntil = 0
        RYU_STATE.HUNT.Target = nil
        RYU_STATE.HUNT.Test = nil
        RYU_STATE.HUNT.TargetValidated = false
        RYU_STATE.HUNT.Tier = selectedTier

        if not RYU_STATE.HUNT.CacheBuilt and not RYU_STATE.HUNT.CacheBuilding then
            task.spawn(rebuildNpcCacheOnce)
        end

        local now = os.clock()
        local broughtCount = tonumber(RYU_STATE.HUNT.LastBringCount) or 0
        local candidates = profile and getAliveEntriesForTier(profile.InternalIndex, true) or {}
        if #candidates == 0 then
            if RYU_STATE.HUNT.CacheBuilding then
                updateHuntStatus("INDEXANDO NPCS • PROCURANDO " .. tostring(profile and profile.Name or "TIER"), profile and profile.Name or "TIER")
            elseif now >= (RYU_STATE.HUNT.NextCacheRescanAt or 0) then
                RYU_STATE.HUNT.NextCacheRescanAt = now + 1.5
                scheduleNpcCacheRescan()
                updateHuntStatus("ATUALIZANDO NPCS • PROCURANDO " .. tostring(profile and profile.Name or "TIER"), profile and profile.Name or "TIER")
            else
                updateHuntStatus(
                    "SEM " .. tostring(profile and profile.Name or "NPC") .. " CARREGADO • NOVA BUSCA EM BREVE",
                    profile and profile.Name or "TIER " .. tostring(selectedTier)
                )
            end
            return
        end

        local sum = Vector3.zero
        local validCount = 0
        local groupRadius = 0
        local attackEntry = nil
        local attackDistance = math.huge
        for _, entry in ipairs(candidates) do
            if entry.Root and entry.Root.Parent and entry.Humanoid and entry.Humanoid.Health > 0 then
                sum += entry.Root.Position
                validCount += 1
                if not entry.AutoHuntTracking then
                    entry.AutoHuntTracking = true
                    entry.AutoHuntHitCount = 0
                    entry.AutoHuntLastHealth = entry.Humanoid.Health
                    entry.AutoHuntLastHitAt = nil
                    entry.AutoHuntStartedAt = now
                end
                local distance = (root.Position - entry.Root.Position).Magnitude
                if distance < attackDistance then
                    attackDistance = distance
                    attackEntry = entry
                end
            end
        end
        if validCount == 0 then
            updateHuntStatus("AGUARDANDO NPCS VIVOS", profile and profile.Name or "TIER")
            return
        end

        local groupCenter = sum / validCount
        for _, entry in ipairs(candidates) do
            if entry.Root and entry.Root.Parent then
                local offset = entry.Root.Position - groupCenter
                local horizontalOffset = Vector3.new(offset.X, 0, offset.Z).Magnitude
                groupRadius = math.max(groupRadius, horizontalOffset)
            end
        end

        local distanceToGroup = (root.Position - groupCenter).Magnitude
        if distanceToGroup > 250 then
            updateHuntStatus(
                string.format("%s A %.0f STUDS • FORA DA AREA DO PONTO FIXO", profile.Name, distanceToGroup),
                string.format("%s • %d NPCS", profile.Name, validCount)
            )
            return
        end

        -- The saved spots already cover the NPC group. Keep camera and mouse untouched.
        local fixedDrift = RYU_STATE.HUNT.RFixedPosition
            and (root.Position - RYU_STATE.HUNT.RFixedPosition.Position).Magnitude or 0
        local inAimCone = validCount
        local aimStatus = "AREA FIXA • CAMERA INALTERADA"
        local positionStatus = fixedDrift > 10
            and string.format(" • AJUSTANDO PONTO %.0f STUDS", fixedDrift)
            or " • COORDENADA AUTOMATICA"

        local confirmedHits = 0
        for _, entry in ipairs(candidates) do
            confirmedHits += tonumber(entry.AutoHuntHitCount) or 0
        end

        local fixedRAutoFire = profile and profile.FixedRAutoFire == true
        if fixedRAutoFire and now >= (RYU_STATE.HUNT.NextRPressAt or 0) then
            local sent = pressHuntKey(0x52, false)
            local interval = math.max(1.35, (tonumber(RYU_STATE.CONFIG.HUNT_ATTACK_INTERVAL) or 0.80) * 1.8)
            RYU_STATE.HUNT.NextRPressAt = os.clock() + (sent and interval or 0.75)
            if sent then
                updateHuntStatus(
                    string.format("R ENVIADO • AREA FIXA • CAMERA LIVRE • %d NPCS%s",
                        validCount, positionStatus),
                    string.format("%s • %d NPCS • %d PUXADOS • %d HITS", profile.Name, validCount, broughtCount, confirmedHits)
                )
            else
                updateHuntStatus("FALHA AO ENVIAR R • VER CONSOLE", profile.Name)
            end
            return
        end

        updateHuntStatus(
            string.format("R FIXO • CAMERA LIVRE • AGUARDANDO COOLDOWN%s", positionStatus),
            string.format("%s • CENTRO %.0f STUDS • %d NPCS • %d HITS", profile.Name, distanceToGroup, validCount, confirmedHits)
        )
    end

    local function huntCycle()
        local autoHuntActive = RYU_STATE.HUNT.Enabled == true
        local questHuntActive = not autoHuntActive and RYU_STATE.HUNT.QuestOwned == true
        if RYU_STATE.cleaned or (not autoHuntActive and not questHuntActive) then return end

        -- Teleport to the selected tier's fixed point before starting the full NPC index.
        -- Cache construction must never delay the character's return to that spot.
        setHuntMouseLock(false)
        if autoHuntActive and not RYU_STATE.pendingReturn and not RYU_STATE.chainRunBusy then
            local earlyCharacter = RYU_STATE.player.Character
            local earlyHumanoid = earlyCharacter and earlyCharacter:FindFirstChildOfClass("Humanoid")
            local earlyRoot = earlyCharacter and earlyCharacter:FindFirstChild("HumanoidRootPart")
            if earlyCharacter and earlyHumanoid and earlyRoot and earlyHumanoid.Health > 0 then
                local selectedTier = getConfiguredAutoHuntTier()
                local anchor = getConfiguredAutoHuntAnchor(selectedTier)
                RYU_STATE.HUNT.RStationaryTier5 = true
                RYU_STATE.HUNT.SelectedTier = selectedTier
                RYU_STATE.CONFIG.HUNT_SELECTED_TIER = selectedTier
                RYU_STATE.HUNT.RFixedPosition = anchor
                RYU_STATE.HUNT.RFixedInitialized = true
                applyAutoHuntAnchor(earlyCharacter, earlyHumanoid, earlyRoot)
            end
        end

        if not RYU_STATE.HUNT.CacheBuilt and not RYU_STATE.HUNT.CacheBuilding then
            task.spawn(rebuildNpcCacheOnce)
        end

        if RYU_STATE.pendingReturn or RYU_STATE.chainRunBusy 
            or RYU_STATE.questInteractionBusy or RYU_STATE.autoClaimBusy or RYU_STATE.questActionBusy then
            RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
            return
        end

        if os.clock() < RYU_STATE.HUNT.WaitUntil then
            RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
            RYU_STATE.AUTOMATION_MANAGER.HuntWaiting = true
            updateHuntStatus("AGUARDANDO NPC", RYU_STATE.HUNT.CurrentTargetLabel)
            return
        end
        RYU_STATE.AUTOMATION_MANAGER.HuntWaiting = false

        if RYU_STATE.AUTOMATION_MANAGER.IsBlocked("HUNT") then return end
        local character = RYU_STATE.player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not character or not humanoid or not root or humanoid.Health <= 0 then return end

        if autoHuntActive then
            -- Teleport to the configured anchor that matches the selected monster tier.
            local selectedTier = getConfiguredAutoHuntTier()
            local anchor = getConfiguredAutoHuntAnchor(selectedTier)
            RYU_STATE.HUNT.RStationaryTier5 = true
            RYU_STATE.HUNT.SelectedTier = selectedTier
            RYU_STATE.CONFIG.HUNT_SELECTED_TIER = selectedTier
            RYU_STATE.HUNT.RFixedPosition = anchor
            RYU_STATE.HUNT.RFixedInitialized = true
            applyAutoHuntAnchor(character, humanoid, root)

            local profile = RYU_STATE.HUNT_TIER_OPTIONS[selectedTier]
            runStationaryAutoHunt(root, selectedTier, profile)
            RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
            return
        end

        RYU_STATE.HUNT.SilentAimEnabled = true
                RYU_STATE.AUTOMATION_MANAGER.HuntBusy = true
        local target = RYU_STATE.HUNT.Target
        local targetValid = target and target.Model and target.Model.Parent
            and target.Humanoid and target.Humanoid.Parent and target.Humanoid.Health > 0
            and target.Root and target.Root.Parent

        if not targetValid then
            if target then target.AutoHuntTracking = false end
            RYU_STATE.HUNT.Target = nil
            RYU_STATE.HUNT.Test = nil
            RYU_STATE.HUNT.TargetValidated = false
            if os.clock() < RYU_STATE.HUNT.NextScanAt then
                RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
                return
            end

            local selected, tierIndex = nil, nil
            if RYU_STATE.HUNT.QuestOwned and RYU_STATE.HUNT.QuestTier then
                local candidates = getAliveEntriesForTier(RYU_STATE.HUNT.QuestTier)
                for _, entry in ipairs(candidates) do
                    if not isNpcTooTough(entry, readPlayerStatValue("FS") or 0, readPlayerStatValue("PSY") or 0) then
                        selected = entry
                        break
                    end
                end
                tierIndex = RYU_STATE.HUNT.QuestTier
            end

            if not selected then
                RYU_STATE.HUNT.NextScanAt = os.clock() + RYU_STATE.CONFIG.HUNT_SCAN_INTERVAL
                RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
                updateHuntStatus("NPC DA QUEST NAO ENCONTRADO • AGUARDANDO", "NENHUM")
                return
            end

            RYU_STATE.HUNT.Tier = tierIndex
            RYU_STATE.HUNT.Target = selected
            RYU_STATE.HUNT.TargetValidated = not RYU_STATE.HUNT.DamageTest
            RYU_STATE.HUNT.NextFSAttackAt = os.clock() + 1.6
            RYU_STATE.HUNT.NextMoveAt = 0
            target = selected
            targetValid = true
        end

        if not targetValid then
            RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
            return
        end

        -- Legacy Auto Quest-owned combat path; Auto Hunt itself always uses R only.
        if humanoid.MaxHealth > 0 and humanoid.Health / humanoid.MaxHealth < RYU_STATE.CONFIG.HUNT_LOW_HP_PERCENT then
            RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
            updateHuntStatus("HP BAIXO • PAUSANDO ATAQUE", target.Model.Name)
            return
        end

        local inRange = moveNearTarget(target)
        if not inRange then
            RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
            updateHuntStatus("CAMINHANDO ATE O NPC", target.Model.Name)
            return
        end

        if RYU_STATE.HUNT.DamageTest and not RYU_STATE.HUNT.TargetValidated and not RYU_STATE.HUNT.Test then
            if not beginDamageTest(target) then
                RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
                return
            end
        elseif not RYU_STATE.HUNT.DamageTest then
            RYU_STATE.HUNT.TargetValidated = true
        end

        local healthBeforeAttack = target.Humanoid.Health
        local aimReady, attackSent, attackStatus = attackTarget(target)
        if not aimReady then
            RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
            updateHuntStatus(attackStatus or "AGUARDANDO MIRA NO NPC", target.Model.Name)
            return
        end

        local test = RYU_STATE.HUNT.Test
        if test and RYU_STATE.HUNT.DamageTest and not test.StartedAt and attackSent then
            test.StartedAt = os.clock()
            test.InitialHealth = math.max(1, healthBeforeAttack)
            test.Stage = "TESTE R"
        end

        if target.Humanoid.Health <= 0 then
            registerHuntKill(target)
            return
        end

        test = RYU_STATE.HUNT.Test
        if test and RYU_STATE.HUNT.DamageTest then
            if not test.StartedAt then
                RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
                updateHuntStatus(attackStatus or "MIRA PRONTA • AGUARDANDO ENVIO DE R", target.Model.Name)
                return
            end

            local elapsed = os.clock() - test.StartedAt
            local initial = math.max(1, test.InitialHealth)
            local damagePercent = math.clamp((initial - target.Humanoid.Health) / initial, 0, 1)
            if elapsed >= RYU_STATE.CONFIG.HUNT_DAMAGE_TEST_FAST
                and damagePercent >= RYU_STATE.CONFIG.HUNT_DAMAGE_THRESHOLD_FAST then
                RYU_STATE.HUNT.Test = nil
                RYU_STATE.HUNT.TargetValidated = true
                updateHuntStatus("R APROVADO • ATAQUE CONTINUO", target.Model.Name)
            elseif elapsed >= RYU_STATE.CONFIG.HUNT_DAMAGE_TEST_FULL then
                if damagePercent >= RYU_STATE.CONFIG.HUNT_DAMAGE_THRESHOLD_FULL then
                    RYU_STATE.HUNT.Test = nil
                    RYU_STATE.HUNT.TargetValidated = true
                    updateHuntStatus("R APROVADO • ATAQUE CONTINUO", target.Model.Name)
                else
                    RYU_STATE.HUNT.TooTough[target.NameKey] = {
                        FS = readPlayerStatValue("FS") or 0,
                        PP = readPlayerStatValue("PSY") or 0,
                    }
                    RYU_STATE.HUNT.Target = nil
                    RYU_STATE.HUNT.Test = nil
                    RYU_STATE.HUNT.TargetValidated = false
                    RYU_STATE.HUNT.NextScanAt = os.clock() + RYU_STATE.CONFIG.HUNT_SCAN_INTERVAL
                    RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
                    updateHuntStatus("QUEST HUNT SEM DANO CONFIRMADO • AGUARDANDO", target.Model.Name)
                    return
                end
            else
                updateHuntStatus(string.format("TESTE R: %.0f%%", damagePercent * 100), target.Model.Name)
            end
        else
            updateHuntStatus((attackStatus or "R") .. " • HP NPC " .. formatStatNumber(target.Humanoid.Health), target.Model.Name)
        end

        RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
    end

    task.spawn(function()
        while not RYU_STATE.cleaned do
            local huntActive = RYU_STATE.HUNT.Enabled or RYU_STATE.HUNT.QuestOwned
            if huntActive then
                local ok, err = pcall(huntCycle)
                if not ok then
                    RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
                    warn("[RYU HUNT] Cycle error:", err)
                    updateHuntStatus("ERRO • VER CONSOLE", RYU_STATE.HUNT.CurrentTargetLabel)
                end
                task.wait(0.40)
            else
                -- No 10 Hz wakeups when the hunt system is disabled.
                task.wait(1.0)
            end
        end
    end)
end

local function autoQuestCycle()
    if RYU_STATE.cleaned or not RYU_STATE.autoQuestEnabled or RYU_STATE.questActionBusy
        or RYU_STATE.AUTOMATION_MANAGER.IsBlocked("QUEST") then return end

    local objectives = findMainQuestObjectives()
    if #objectives == 0 then
        RYU_STATE.QUEST_WEIGHT.releaseMotion()
        if RYU_STATE.MAIN_QUEST.ActiveTier == nil then
            questSetStatus("CATALOGO MAIN QUEST CONCLUIDO OU SEM DADOS DE STAT", RYU_STATE.COLORS.Amber)
        else
            questSetStatus("NENHUM OBJETIVO PENDENTE NA TIER ATUAL", RYU_STATE.COLORS.Green)
        end
        return
    end

    local incomplete = {}
    for _, objective in ipairs(objectives) do
        if not isQuestObjectiveComplete(objective) then
            table.insert(incomplete, objective)
        end
    end

    if #incomplete == 0 then
        RYU_STATE.QUEST_WEIGHT.releaseMotion()
        local signatureParts = {}
        for _, objective in ipairs(objectives) do
            table.insert(signatureParts, table.concat({
                tostring(objective.Stat),
                tostring(objective.Goal),
                tostring(objective.Progress or ""),
                tostring(objective.ProgressGoal or ""),
                tostring(objective.Text or ""),
            }, ":"))
        end
        table.sort(signatureParts)
        local signature = table.concat(signatureParts, "|")

        if signature ~= RYU_STATE.lastSathObjectiveSignature then
            local started = interactWithSath()
            if started then
                questSetStatus("OBJETIVOS CONCLUIDOS • FALANDO COM SATH", RYU_STATE.COLORS.Green)
            end
        else
            questSetStatus("WAITING FOR SATH TO UPDATE QUEST", RYU_STATE.COLORS.Amber)
        end
        return
    end

    local killObjective = nil
    for _, candidate in ipairs(incomplete) do
        if candidate.Stat == "KILL" then
            killObjective = candidate
            break
        end
    end
    if killObjective then
        local mapped = RYU_STATE.HUNT.SetQuestTargetFromText(killObjective.Text .. " " .. killObjective.Context)
        if mapped then
            questSetStatus("QUEST DE COMBATE • NPC HUNT: " .. tostring(killObjective.Text), RYU_STATE.COLORS.Green)
            return
        else
            RYU_STATE.HUNT.QuestOwned = false
            questSetStatus("QUEST DE COMBATE NAO MAPEADA • MANUAL", RYU_STATE.COLORS.Amber)
            return
        end
    else
        RYU_STATE.HUNT.QuestOwned = false
        RYU_STATE.HUNT.QuestTier = nil
    end

    local btObjective = nil
    local psyObjective = nil
    for _, candidate in ipairs(incomplete) do
        if candidate.Stat == "BT" then
            btObjective = candidate
        elseif candidate.Stat == "PSY" then
            psyObjective = candidate
        end
    end

    local canCombine = RYU_STATE.SMART_TRAINING.QuestCombineBtPsyEnabled and btObjective and psyObjective
        and (RYU_STATE.SMART_TRAINING.QuestPriorityMode == "AUTO" or RYU_STATE.SMART_TRAINING.QuestPriorityMode == "BT" or RYU_STATE.SMART_TRAINING.QuestPriorityMode == "PSY")

    if canCombine then
        RYU_STATE.QUEST_WEIGHT.performCombinedBTPSYStep(btObjective, psyObjective)
        return
    end

    local objective = RYU_STATE.QUEST_WEIGHT.chooseQuestObjective(incomplete)
    if not objective then return end
    if objective.Stat ~= "MS" then
        RYU_STATE.QUEST_WEIGHT.releaseMotion()
    end
    if objective.Stat == "KILL" then
        questSetStatus("COMBAT OBJECTIVE: " .. (objective.Text or "NPC KILLS") .. " • MANUAL", RYU_STATE.COLORS.Amber)
        return
    end

    if not RYU_STATE.QUEST_STAT_PRIORITY[objective.Stat] then
        questSetStatus("UNSUPPORTED OBJECTIVE", RYU_STATE.COLORS.Amber)
        return
    end

    local currentValue = readPlayerStatValue(objective.Stat)
    if currentValue == nil and objective.Stat ~= "KILL" then
        questSetStatus(objective.Stat .. " NAO DETECTADO • TREINO PAUSADO", RYU_STATE.COLORS.Amber)
        return
    end
    if objective.Progress ~= nil and objective.ProgressGoal ~= nil then
        questSetStatus(
            objective.Stat .. " PROGRESS " .. formatStatNumber(objective.Progress)
                .. "/" .. formatStatNumber(objective.ProgressGoal)
                .. " • FALTA " .. formatStatNumber(math.max(0, objective.ProgressGoal - objective.Progress)),
            RYU_STATE.COLORS.Green
        )
    else
        questSetStatus(
            objective.Stat .. " ATUAL " .. formatStatNumber(currentValue)
                .. " / META " .. formatStatNumber(objective.Goal)
                .. " • FALTA " .. formatStatNumber(math.max(0, objective.Goal - currentValue)),
            RYU_STATE.COLORS.Green
        )
    end

    performQuestTrainingStep(objective)
end

-- Quest monitor is event-independent and throttled; no per-frame scans.
task.spawn(function()
    while not RYU_STATE.cleaned do
        if RYU_STATE.autoQuestEnabled then
            local ok, err = pcall(autoQuestCycle)
            if not ok then
                warn("[RYU] Auto Quest cycle error:", err)
                questSetStatus("ERROR - CHECK REAL CONSOLE", RYU_STATE.COLORS.Accent)
            end
        end
        task.wait(RYU_STATE.CONFIG.QUEST_SCAN_INTERVAL)
    end
end)

--// =====================================================================
--// AUTO CLAIM DAILY + WEEKLY
--// Only clicks visible Claim buttons whose progress is demonstrably complete.
--// =====================================================================

task.spawn(function()
    while not RYU_STATE.cleaned do
        if RYU_STATE.autoClaimQuestsEnabled then
            local ok, err = pcall(autoClaimCycle)
            if not ok then
                warn("[RYU] Auto Claim cycle error:", err)
                questSetStatus("AUTO CLAIM ERROR", RYU_STATE.COLORS.Accent)
            end
        end
        task.wait(RYU_STATE.CONFIG.AUTO_CLAIM_SCAN_INTERVAL)
    end
end)

--// =====================================================================
--// POSITION RECORDER + TOOL TRACKER
--// =====================================================================

task.spawn(function()
    while not RYU_STATE.cleaned do
        if RYU_STATE.enabled and not RYU_STATE.pendingReturn then
            local character = RYU_STATE.player.Character

            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local root = character:FindFirstChild("HumanoidRootPart")

                if humanoid and root and humanoid.Health > 0 then
                    RYU_STATE.lastAliveCFrame = root.CFrame

                    local toolName = getEquippedToolName(character)
                    if toolName then
                        RYU_STATE.lastEquippedToolName = toolName
                    end
                end
            end
        end

        task.wait(RYU_STATE.CONFIG.POSITION_INTERVAL)
    end
end)

--// =====================================================================
--// RESPAWN RETURN
--// =====================================================================

local function processReturn(record, deadCharacter)
    task.spawn(function()
        local returnOk, returnError = pcall(function()
        local previousCharacter = deadCharacter
        local function returnIsActive()
            return not RYU_STATE.cleaned
                and RYU_STATE.pendingReturn == record
                and (RYU_STATE.enabled
                    or (record.ReturnToBestBTArea == true and RYU_STATE.autoAreaBTEnabled == true)
                    or (record.ReturnToBestPSYArea == true
                        and RYU_STATE.autoAreaPsyEnabled == true
                        and RYU_STATE.autoAreaPsyOwnsRespawn == true))
        end

        while returnIsActive() do
            local character = RYU_STATE.player.Character

            if character and character ~= previousCharacter then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                    or character:WaitForChild("Humanoid", 15)
                local root = character:FindFirstChild("HumanoidRootPart")
                    or character:WaitForChild("HumanoidRootPart", 15)

                if not returnIsActive() then
                    return
                end

                if character ~= RYU_STATE.player.Character then
                    previousCharacter = character
                elseif not humanoid or not root then
                    -- Keep retrying this same Character if Roblox finishes assembling it late.
                    task.wait(0.25)
                elseif humanoid.Health > 0 then
                    -- Auto Area BT waits three seconds after the new Character and root are ready,
                    -- returns to the best unlocked area first, then selects the Chain there.
                    local areaReturnAt = os.clock() + 3
                    local usesDedicatedAreaReturn = record.ReturnToBestBTArea == true
                        or record.ReturnToBestPSYArea == true
                    local deadline = usesDedicatedAreaReturn
                        and areaReturnAt
                        or (os.clock() + RYU_STATE.CONFIG.RESPAWN_DELAY)

                    while returnIsActive()
                        and RYU_STATE.player.Character == character
                        and humanoid.Health > 0
                        and os.clock() < deadline do

                        local remaining = math.ceil(deadline - os.clock())
                        if record.ReturnToBestBTArea then
                            setStatus("AUTO AREA BT • RETORNO EM " .. remaining .. "s", RYU_STATE.COLORS.Accent)
                        elseif record.ReturnToBestPSYArea then
                            setStatus("AUTO AREA PSY • RETORNO EM " .. remaining .. "s", RYU_STATE.COLORS.Accent)
                        else
                            setStatus("RETURNING IN " .. remaining .. " SECONDS", RYU_STATE.COLORS.Accent)
                        end
                        task.wait(0.10)
                    end

                    if not returnIsActive() then
                        return
                    end

                    if RYU_STATE.player.Character ~= character or humanoid.Health <= 0 then
                        previousCharacter = character
                    else
                        humanoid = character:FindFirstChildOfClass("Humanoid")
                        root = character:FindFirstChild("HumanoidRootPart")

                        if not humanoid or not root or humanoid.Health <= 0 then
                            return
                        end

                        local returnCFrame = record.CFrame
                        local returnBTIndex = nil
                        local returnBTMode = nil
                        local returnBTChainLevel = nil
                        local returnBTAreaName = nil
                        local returnBTTargetArea = nil
                        local returnPSYIndex = nil
                        local returnPSYAreaName = nil
                        local returnPSYValue = nil

                        if record.ReturnToBestBTArea then
                            -- Wait for the persisted BT stat to be readable after the new Character loads.
                            local currentBT = tonumber(readPlayerStatValue("BT"))
                            local statDeadline = os.clock() + 5
                            while currentBT == nil and returnIsActive()
                                and RYU_STATE.player.Character == character
                                and humanoid.Health > 0 and os.clock() < statDeadline do
                                task.wait(0.25)
                                currentBT = tonumber(readPlayerStatValue("BT"))
                            end

                            if currentBT == nil then
                                RYU_STATE.pendingReturn = nil
                                RYU_STATE.lastNavigatedBTIndex = 0
                                RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = nil
                                RYU_STATE.lastBTPositionCorrectionAt = 0
                                setStatus("AUTO AREA BT • AGUARDANDO LEITURA DO BT", RYU_STATE.COLORS.Amber)
                                warn("[RYU] BT respawn return paused: BT stat was not readable after respawn.")
                                return
                            end

                            currentBT = tonumber(readPlayerStatValue("BT")) or currentBT
                            local areaList, areaMode, activeChainLevel =
                                RYU_STATE.SMART_TRAINING.GetActiveBodyAreaList(currentBT)
                            local bestIndex = getBestUnlockedAreaIndex(currentBT, areaList, "BT")
                            if bestIndex <= 0 then bestIndex = 1 end

                            local bestArea = areaList and areaList[bestIndex]
                            if not bestArea then
                                RYU_STATE.pendingReturn = nil
                                RYU_STATE.lastNavigatedBTIndex = 0
                                RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = nil
                                RYU_STATE.lastBTPositionCorrectionAt = 0
                                setStatus("AUTO AREA BT • NENHUMA AREA IDENTIFICADA", RYU_STATE.COLORS.Amber)
                                warn("[RYU] BT respawn return could not select an area from the active Chain.")
                                return
                            end

                            -- Dynamic areas (notably Chain II Red Acid Pool ~55 Qi) may be
                            -- temporarily absent from Workspace after StreamingEnabled respawns.
                            local bestDestination = nil
                            local resolveDeadline = os.clock() + 7
                            repeat
                                if not returnIsActive()
                                    or RYU_STATE.player.Character ~= character
                                    or humanoid.Health <= 0 then
                                    return
                                end

                                RYU_STATE.areaAnchorRetryAt[bestArea.Name] = nil
                                local destinationOk, destinationResult = pcall(getAreaDestination, bestArea)
                                if destinationOk then
                                    bestDestination = destinationResult
                                else
                                    warn("[RYU] BT area destination lookup failed; retrying:", bestArea.Name, destinationResult)
                                end

                                if not bestDestination then
                                    task.wait(0.75)
                                end
                            until bestDestination or os.clock() >= resolveDeadline

                            -- If the same best area was already confirmed before death, reuse its
                            -- saved world CFrame when StreamingEnabled has unloaded the anchor.
                            local expectedMode = areaMode == "CHAIN"
                                and ("CHAIN_" .. tostring(activeChainLevel or 0)) or "NORMAL"
                            local savedAreaCFrameIsValid = record.LastBTAreaIndex == bestIndex
                                and record.LastBTAreaMode == expectedMode
                                and typeof(record.LastBTAreaCFrame) == "CFrame"

                            -- Prefer the exact death position when the player died inside
                            -- the same best BT area. Otherwise return to the area's anchor.
                            if bestDestination and savedAreaCFrameIsValid then
                                local deathSpotDistance =
                                    (record.LastBTAreaCFrame.Position - bestDestination.Position).Magnitude
                                if deathSpotDistance <= RYU_STATE.CONFIG.BT_RESPAWN_REUSE_RADIUS then
                                    bestDestination = record.LastBTAreaCFrame
                                    print("[RYU] Reusing exact death position inside BT area:", bestArea.Name)
                                end
                            elseif not bestDestination and savedAreaCFrameIsValid then
                                bestDestination = record.LastBTAreaCFrame
                                print("[RYU] Reusing last confirmed BT area CFrame:", bestArea.Name)
                            end

                            if not bestDestination then
                                RYU_STATE.pendingReturn = nil
                                RYU_STATE.lastNavigatedBTIndex = 0
                                RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = nil
                                RYU_STATE.areaAnchorRetryAt[bestArea.Name] = nil
                                RYU_STATE.lastBTPositionCorrectionAt = 0
                                setStatus("AUTO AREA BT • AREA AINDA CARREGANDO • TENTANDO NOVAMENTE", RYU_STATE.COLORS.Amber)
                                warn("[RYU] BT respawn destination unavailable after retries:", bestArea.Name)
                                return
                            end

                            returnCFrame = bestDestination
                            returnBTIndex = bestIndex
                            returnBTMode = areaMode
                            returnBTChainLevel = activeChainLevel or (bestArea.ChainLevel)
                            returnBTAreaName = bestArea.Name
                            returnBTTargetArea = bestArea

                            local threshold = getAreaEntryRequirement("BT", bestArea)
                            print(string.format(
                                "[RYU BT RETURN] BT=%s | CHAIN=%s | AREA=%s | GATE=%s",
                                formatStatNumber(currentBT),
                                tostring(returnBTChainLevel or "NORMAL"),
                                tostring(bestArea.Name),
                                formatBTRequirementValue(threshold, bestArea.Requirement, bestArea.EntryDecimals)
                            ))
                            -- Preserve the three-second minimum after respawn before entering the area.
                            -- If streaming/destination lookup takes longer, the return may take longer too.
                            while returnIsActive()
                                and RYU_STATE.player.Character == character
                                and humanoid.Health > 0
                                and os.clock() < areaReturnAt do
                                setStatus(
                                    "AUTO AREA BT • RETORNO EM "
                                        .. math.ceil(math.max(0, areaReturnAt - os.clock())) .. "s",
                                    RYU_STATE.COLORS.Accent
                                )
                                task.wait(0.10)
                            end

                            if not returnIsActive() then
                                return
                            end
                            if RYU_STATE.player.Character ~= character or humanoid.Health <= 0 then
                                previousCharacter = character
                                return
                            end
                        end

                        if record.ReturnToBestPSYArea then
                            local currentPSY = tonumber(readPlayerStatValue("PSY"))
                            local statDeadline = os.clock() + 5
                            while currentPSY == nil and returnIsActive()
                                and RYU_STATE.player.Character == character
                                and humanoid.Health > 0 and os.clock() < statDeadline do
                                task.wait(0.25)
                                currentPSY = tonumber(readPlayerStatValue("PSY"))
                            end

                            if currentPSY == nil then
                                RYU_STATE.pendingReturn = nil
                                RYU_STATE.lastNavigatedPsyIndex = 0
                                RYU_STATE.lastPsyPositionCorrectionAt = 0
                                setStatus("AUTO AREA PSY • AGUARDANDO LEITURA DO PSY", RYU_STATE.COLORS.Amber)
                                warn("[RYU] PSY respawn return paused: PSY stat was not readable.")
                                return
                            end

                            currentPSY = tonumber(readPlayerStatValue("PSY")) or currentPSY
                            local bestIndex = getBestUnlockedAreaIndex(currentPSY, RYU_STATE.PSY_AREAS, "PSY")
                            if bestIndex <= 0 then
                                RYU_STATE.pendingReturn = nil
                                RYU_STATE.lastNavigatedPsyIndex = 0
                                RYU_STATE.lastPsyPositionCorrectionAt = 0
                                setStatus("AUTO AREA PSY • NENHUMA AREA LIBERADA", RYU_STATE.COLORS.Amber)
                                return
                            end

                            local bestArea = RYU_STATE.PSY_AREAS[bestIndex]
                            local bestDestination = getAreaDestination(bestArea)
                            if not bestDestination then
                                RYU_STATE.pendingReturn = nil
                                RYU_STATE.lastNavigatedPsyIndex = 0
                                RYU_STATE.lastPsyPositionCorrectionAt = 0
                                setStatus("AUTO AREA PSY • DESTINO NAO LOCALIZADO", RYU_STATE.COLORS.Amber)
                                warn("[RYU] PSY respawn destination unavailable:", bestArea.Name)
                                return
                            end

                            returnCFrame = bestDestination
                            returnPSYIndex = bestIndex
                            returnPSYAreaName = bestArea.Name
                            returnPSYValue = currentPSY

                            print(string.format(
                                "[RYU PSY RETURN] PSY=%s | AREA=%s | REQUIREMENT=%s",
                                formatStatNumber(currentPSY),
                                tostring(bestArea.Name),
                                formatStatNumber(getAreaEntryRequirement("PSY", bestArea))
                            ))

                            while returnIsActive()
                                and RYU_STATE.player.Character == character
                                and humanoid.Health > 0
                                and os.clock() < areaReturnAt do
                                setStatus(
                                    "AUTO AREA PSY • RETORNO EM "
                                        .. math.ceil(math.max(0, areaReturnAt - os.clock())) .. "s",
                                    RYU_STATE.COLORS.Accent
                                )
                                task.wait(0.10)
                            end

                            if not returnIsActive() then return end
                            if RYU_STATE.player.Character ~= character or humanoid.Health <= 0 then
                                previousCharacter = character
                                return
                            end
                        end

                        if not returnCFrame then
                            RYU_STATE.pendingReturn = nil
                            setStatus("RESPAWN RETURN • POSICAO INDISPONIVEL", RYU_STATE.COLORS.Amber)
                            return
                        end

                        local success, teleportError = pcall(function()
                            character:PivotTo(returnCFrame)
                            root.AssemblyLinearVelocity = Vector3.zero
                            root.AssemblyAngularVelocity = Vector3.zero
                        end)

                        if not success then
                            RYU_STATE.pendingReturn = nil
                            setStatus("POSITION RESTORE FAILED", RYU_STATE.COLORS.Accent)
                            warn("[RYU] Respawn PivotTo failed:", teleportError)
                            return
                        end

                        RYU_STATE.lastAliveCFrame = returnCFrame
                        if returnBTIndex then
                            RYU_STATE.lastNavigatedBTIndex = returnBTIndex
                            RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = returnBTMode == "CHAIN"
                                and ("CHAIN_" .. tostring(returnBTChainLevel or 0))
                                or "NORMAL"
                            RYU_STATE.lastBTPositionCorrectionAt = os.clock()
                            print("[RYU] Auto Area BT respawn ->", tostring(returnBTAreaName or "BT AREA"))
                        elseif returnPSYIndex then
                            RYU_STATE.lastNavigatedPsyIndex = returnPSYIndex
                            RYU_STATE.lastPsyPositionCorrectionAt = 0
                            print("[RYU] Auto Area PSY respawn ->", tostring(returnPSYAreaName or "PSY AREA"))
                        else
                            print("[RYU] Position restored.")
                        end

                        ensureCharacterStanding(humanoid, 2.0)
                        RYU_STATE.chainRunBusy = false

                        if RYU_STATE.autoEquipChainEnabled and returnBTIndex then
                            RYU_STATE.chainSelectionReady = false
                            RYU_STATE.autoChainReadyCharacter = nil
                            RYU_STATE.autoChainReadyLevel = nil
                            setStatus(
                                "AUTO AREA BT • " .. tostring(returnBTAreaName or "AREA BT") .. " • SELECIONANDO CHAIN",
                                RYU_STATE.COLORS.Amber
                            )
                        elseif RYU_STATE.autoEquipChainEnabled then
                            RYU_STATE.chainSelectionReady = true
                            RYU_STATE.autoChainReadyCharacter = character
                            RYU_STATE.autoChainReadyLevel = nil
                            if RYU_STATE.autoEquipEnabled and record.ToolName then
                                local restored = equipSavedTool(character, record.ToolName)
                                if restored then
                                    setStatus("POSICAO + " .. record.ToolName .. " • BT NORMAL", RYU_STATE.COLORS.Green)
                                end
                            end
                        elseif returnPSYIndex then
                            local toolReady = false
                            local toolReason = "Meditate ainda nao apareceu na Backpack"
                            local toolDeadline = os.clock() + 5
                            repeat
                                if not returnIsActive()
                                    or RYU_STATE.player.Character ~= character
                                    or humanoid.Health <= 0 then
                                    return
                                end
                                toolReady, toolReason = equipPsyMeditateTool(character)
                                if not toolReady then task.wait(0.25) end
                            until toolReady or os.clock() >= toolDeadline

                            if toolReady then
                                setStatus(
                                    "AUTO AREA PSY • " .. tostring(returnPSYAreaName) .. " • MEDITATE EQUIPADA",
                                    RYU_STATE.COLORS.Green
                                )
                            else
                                setStatus(
                                    "AUTO AREA PSY • MEDITATE PENDENTE: " .. tostring(toolReason),
                                    RYU_STATE.COLORS.Amber
                                )
                                warn("[RYU] PSY respawn returned to area, but Meditate is not equipped:", toolReason)
                            end
                        elseif RYU_STATE.autoEquipEnabled and record.ToolName then
                            setStatus("POSITION RESTORED • EQUIPPING", RYU_STATE.COLORS.Green)
                            local restored = equipSavedTool(character, record.ToolName)
                            if restored then
                                setStatus("POSITION + TOOL RESTORED", RYU_STATE.COLORS.Green)
                                print("[RYU] Equipped:", record.ToolName)
                            else
                                setStatus("POSITION RESTORED • TOOL NOT FOUND", RYU_STATE.COLORS.Accent)
                                print("[RYU] Tool unavailable:", record.ToolName)
                            end
                        else
                            setStatus(returnBTIndex and "AUTO AREA BT • RETORNO CONCLUIDO" or "POSITION RESTORED", RYU_STATE.COLORS.Green)
                        end

                        -- The new Character is now positioned and stable. Only now may the Chain
                        -- monitor continue; this prevents selection from racing the respawn routine.
                        RYU_STATE.pendingReturn = nil

                        -- Roblox can apply a late spawn correction after the first local PivotTo.
                        -- Re-check the selected BT area once the new Character has settled.
                        if returnBTIndex and returnBTTargetArea then
                            local expectedArea = returnBTTargetArea
                            task.delay(1.25, function()
                                if RYU_STATE.cleaned or not RYU_STATE.autoAreaBTEnabled
                                    or RYU_STATE.player.Character ~= character
                                    or humanoid.Health <= 0 or RYU_STATE.pendingReturn ~= nil then
                                    return
                                end

                                local liveBT = tonumber(readPlayerStatValue("BT")) or currentBT
                                local liveList, liveMode, liveChainLevel =
                                    RYU_STATE.SMART_TRAINING.GetActiveBodyAreaList(liveBT)
                                local liveBestIndex = getBestUnlockedAreaIndex(liveBT, liveList, "BT")
                                if liveBestIndex <= 0 then liveBestIndex = 1 end
                                if not liveList or liveList[liveBestIndex] ~= expectedArea then return end

                                local liveRoot = character:FindFirstChild("HumanoidRootPart")
                                local destination = getAreaDestination(expectedArea)
                                if liveRoot and destination
                                    and (liveRoot.Position - destination.Position).Magnitude > 30 then
                                    pcall(function()
                                        character:PivotTo(destination)
                                        liveRoot.AssemblyLinearVelocity = Vector3.zero
                                        liveRoot.AssemblyAngularVelocity = Vector3.zero
                                    end)
                                    RYU_STATE.lastAliveCFrame = destination
                                    RYU_STATE.lastNavigatedBTIndex = liveBestIndex
                                    RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = liveMode == "CHAIN"
                                        and ("CHAIN_" .. tostring(liveChainLevel or 0)) or "NORMAL"
                                    RYU_STATE.lastBTPositionCorrectionAt = os.clock()
                                    print("[RYU] BT respawn stabilization ->", expectedArea.Name)
                                end
                            end)
                        end

                        return
                    end
                else
                    previousCharacter = character
                end
            end

            task.wait(0.15)
        end
        end)

        if not returnOk then
            warn("[RYU] Respawn return cycle failed:", returnError)
            if RYU_STATE.pendingReturn == record then
                RYU_STATE.pendingReturn = nil
            end
            if record.ReturnToBestBTArea and RYU_STATE.autoAreaBTEnabled then
                RYU_STATE.chainRunBusy = false
                RYU_STATE.lastNavigatedBTIndex = 0
                RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = nil
                RYU_STATE.lastBTPositionCorrectionAt = 0
                setStatus("AUTO AREA BT • RETRYING AFTER RETURN ERROR", RYU_STATE.COLORS.Amber)
            elseif record.ReturnToBestPSYArea and RYU_STATE.autoAreaPsyEnabled then
                RYU_STATE.lastNavigatedPsyIndex = 0
                RYU_STATE.lastPsyPositionCorrectionAt = 0
                setStatus("AUTO AREA PSY • RETRYING AFTER RETURN ERROR", RYU_STATE.COLORS.Amber)
            end
        end
    end)
end

--// =====================================================================
--// CHARACTER HANDLER
--// =====================================================================

RYU_STATE.characterGeneration = 0

local function bindCharacter(character)
    RYU_STATE.characterGeneration += 1
    local generation = RYU_STATE.characterGeneration

    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 15)
        local root = character:WaitForChild("HumanoidRootPart", 15)

        if RYU_STATE.cleaned or generation ~= RYU_STATE.characterGeneration then return end
        if not humanoid or not root then return end

        disconnectCharacterConnections()

        RYU_STATE.QUEST_WEIGHT.lastName = nil

        if not RYU_STATE.pendingReturn and humanoid.Health > 0 then
            RYU_STATE.lastAliveCFrame = root.CFrame
        end

        local initialTool = getEquippedToolName(character)
        if initialTool then
            RYU_STATE.lastEquippedToolName = initialTool
        end

        scheduleAutoInvisible(character, humanoid)

        RYU_STATE.autoChainReadyCharacter = nil
        RYU_STATE.autoChainReadyLevel = nil
        RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = nil
        local currentBT = readPlayerStatValue("BT") or 0
        if RYU_STATE.autoEquipChainEnabled
            and RYU_STATE.SMART_TRAINING.IsSelectedChainUnlocked(currentBT) then
            RYU_STATE.chainSelectionReady = false
        else
            RYU_STATE.chainSelectionReady = true
        end
        scheduleAutoInvisible(character, humanoid)

        table.insert(RYU_STATE.characterConnections, character.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then
                RYU_STATE.lastEquippedToolName = child.Name
            end
        end))

        table.insert(RYU_STATE.characterConnections, character.ChildRemoved:Connect(function(child)
            if not child:IsA("Tool") then return end

            task.defer(function()
                if RYU_STATE.cleaned or RYU_STATE.player.Character ~= character then return end
                if humanoid.Health > 0 then
                    RYU_STATE.lastEquippedToolName = getEquippedToolName(character)
                end
            end)
        end))

        RYU_STATE.deathConnection = humanoid.Died:Connect(function()
            RYU_STATE.QUEST_WEIGHT.releaseMotion()
            local returnToBTArea = RYU_STATE.autoAreaBTEnabled == true
            local returnToPSYArea = RYU_STATE.autoAreaPsyEnabled == true
                and RYU_STATE.autoAreaPsyOwnsRespawn == true
            if RYU_STATE.cleaned or (not RYU_STATE.enabled and not returnToBTArea and not returnToPSYArea) then return end

            local deathCFrame = nil
            if root and root.Parent then
                local ok, currentCFrame = pcall(function()
                    return root.CFrame
                end)
                if ok then deathCFrame = currentCFrame end
            end

            local savedCFrame = nil
            if not returnToBTArea and not returnToPSYArea then
                savedCFrame = deathCFrame or RYU_STATE.lastAliveCFrame
                if not savedCFrame then return end
            end

            local sameConfirmedAreaAtDeath = false
            if returnToBTArea and deathCFrame and typeof(RYU_STATE.lastAliveCFrame) == "CFrame" then
                sameConfirmedAreaAtDeath =
                    (deathCFrame.Position - RYU_STATE.lastAliveCFrame.Position).Magnitude
                    <= RYU_STATE.CONFIG.BT_RESPAWN_REUSE_RADIUS
            end

            local currentTool = getEquippedToolName(character)
            if currentTool then
                RYU_STATE.lastEquippedToolName = currentTool
            end

            local savedToolName = RYU_STATE.autoEquipEnabled and RYU_STATE.lastEquippedToolName or nil
            local record = {
                CFrame = savedCFrame,
                ToolName = savedToolName,
                ReturnToBestBTArea = returnToBTArea,
                ReturnToBestPSYArea = returnToPSYArea,
                DeathAt = os.clock(),
                LastBTAreaIndex = RYU_STATE.lastNavigatedBTIndex,
                LastBTAreaMode = RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode,
                LastBTAreaCFrame = returnToBTArea
                    and (sameConfirmedAreaAtDeath and deathCFrame or RYU_STATE.lastAliveCFrame)
                    or nil,
                DeathCFrame = returnToBTArea and deathCFrame or nil,
            }

            RYU_STATE.pendingReturn = record
            if RYU_STATE.HUNT and RYU_STATE.HUNT.OnPlayerDeath then
                RYU_STATE.HUNT.OnPlayerDeath()
            end
            if RYU_STATE.autoEquipChainEnabled then
                RYU_STATE.chainSelectionReady = false
            end
            if returnToBTArea then
                setStatus("DEATH DETECTED • AUTO AREA BT VAI RETORNAR", RYU_STATE.COLORS.Accent)
                print("[RYU] Death detected; recalculating the best unlocked BT/Chain area after respawn.")
            elseif returnToPSYArea then
                setStatus("DEATH DETECTED • AUTO AREA PSY VAI RETORNAR", RYU_STATE.COLORS.Accent)
                print("[RYU] Death detected; recalculating the best unlocked PSY area after respawn.")
            else
                setStatus("DEATH DETECTED • POSITION SAVED", RYU_STATE.COLORS.Accent)
                print("[RYU] Saved position.")
            end
            if savedToolName then
                print("[RYU] Saved tool:", savedToolName)
            end

            processReturn(record, character)
        end)
    end)
end

keepConnection(RYU_STATE.player.CharacterAdded:Connect(bindCharacter))
if RYU_STATE.player.Character then
    bindCharacter(RYU_STATE.player.Character)
end

--// =====================================================================
--// TOGGLE HANDLERS + PERSISTENCE
--// =====================================================================

local function blockCompetingToggleDuringHunt()
    if not RYU_STATE.autoHuntEnabled then return false end
    setStatus("AUTO HUNT EXCLUSIVO • DESATIVE PARA USAR OUTRA AUTOMACAO", RYU_STATE.COLORS.Amber)
    updateAllToggles()
    return true
end

keepConnection(RYU_STATE.autoReconnectButton.MouseButton1Click:Connect(function()
    if ignoreClickAfterWindowDrag() then return end
    local previous = RYU_STATE.autoReconnectEnabled
    RYU_STATE.autoReconnectEnabled = not previous
    if not saveSettings() then
        RYU_STATE.autoReconnectEnabled = previous
        updateAllToggles()
        setStatus("AUTO RECONNECT: FALHA AO SALVAR CONFIGURACAO", RYU_STATE.COLORS.Amber)
        return
    end
    updateAllToggles()
    setStatus(
        RYU_STATE.autoReconnectEnabled and "AUTO RECONNECT ATIVADO" or "AUTO RECONNECT DESATIVADO",
        RYU_STATE.autoReconnectEnabled and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Sub
    )
end))

keepConnection(RYU_STATE.autoExecuteButton.MouseButton1Click:Connect(function()
    if ignoreClickAfterWindowDrag() then return end
    local nextEnabled = not RYU_STATE.autoExecuteEnabled
    if nextEnabled and (not RYU_STATE.settingsSaveAvailable
        or type(RYU_STATE.queueOnTeleport) ~= "function") then
        setStatus("AUTO EXECUTE INDISPONIVEL • REAL QUEUE/JSON AUSENTE", RYU_STATE.COLORS.Amber)
        updateAllToggles()
        return
    end

    local previous = RYU_STATE.autoExecuteEnabled
    RYU_STATE.autoExecuteEnabled = nextEnabled
    if not saveSettings() then
        RYU_STATE.autoExecuteEnabled = previous
        updateAllToggles()
        setStatus("AUTO EXECUTE: FALHA AO SALVAR CONFIGURACAO", RYU_STATE.COLORS.Amber)
        return
    end
    if RYU_STATE.autoExecuteEnabled then
        local armed = armAutoExecuteQueue()
        setStatus(
            armed and "AUTO EXECUTE ARMADO PARA O PROXIMO TELEPORTE"
                or "AUTO EXECUTE: NAO FOI POSSIVEL ARMAR A FILA",
            armed and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Amber
        )
    else
        setStatus("AUTO EXECUTE DESATIVADO • FILA ANTIGA SERA IGNORADA", RYU_STATE.COLORS.Sub)
    end
    updateAllToggles()
end))

-- Aciona somente o botao nativo de retry em uma tela de conexao; nunca
-- tenta dispensar telas de banimento, kick ou prompts sem um botao de retry.
task.spawn(function()
    local nextScanAt, lastClickAt = 0, 0
    while not RYU_STATE.cleaned do
        if RYU_STATE.autoReconnectEnabled and os.clock() >= nextScanAt then
            nextScanAt = os.clock() + 1.0
            local button, promptText = findReconnectActionButton()
            if button and os.clock() - lastClickAt >= 8.0 then
                local clicked, method = activateReconnectButton(button)
                lastClickAt = os.clock()
                if clicked then
                    print("[RYU AUTO RECONNECT] Botao oficial acionado:", method, promptText)
                else
                    warn("[RYU AUTO RECONNECT] Falha ao acionar botao:", method)
                end
            end
        end
        task.wait(0.35)
    end
end)

keepConnection(RYU_STATE.respawnButton.MouseButton1Click:Connect(function()
    if blockCompetingToggleDuringHunt() then return end
    if ignoreClickAfterWindowDrag() then return end
    if RYU_STATE.autoAreaBTEnabled then
        RYU_STATE.enabled = false
        RYU_STATE.CONFIG.AUTO_RESPAWN = false
        updateAllToggles()
        saveSettings()
        setStatus("AUTO AREA BT JA INCLUI RETORNO AUTOMATICO APOS MORTE", RYU_STATE.COLORS.Green)
        return
    elseif RYU_STATE.autoAreaPsyEnabled and RYU_STATE.autoAreaPsyOwnsRespawn then
        RYU_STATE.enabled = false
        RYU_STATE.CONFIG.AUTO_RESPAWN = false
        updateAllToggles()
        saveSettings()
        setStatus("AUTO AREA PSY JA INCLUI RETORNO AUTOMATICO APOS MORTE", RYU_STATE.COLORS.Green)
        return
    end
    RYU_STATE.enabled = not RYU_STATE.enabled

    if not RYU_STATE.enabled then
        RYU_STATE.pendingReturn = nil
    else
        local character = RYU_STATE.player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if humanoid and root and humanoid.Health > 0 then
            RYU_STATE.lastAliveCFrame = root.CFrame
            local currentTool = getEquippedToolName(character)
            if currentTool then RYU_STATE.lastEquippedToolName = currentTool end
        end
    end

    updateAllToggles()
    saveSettings()
end))

keepConnection(RYU_STATE.equipButton.MouseButton1Click:Connect(function()
    if blockCompetingToggleDuringHunt() then return end
        if ignoreClickAfterWindowDrag() then return end
    RYU_STATE.autoEquipEnabled = not RYU_STATE.autoEquipEnabled

    if RYU_STATE.autoEquipEnabled then
        local currentTool = getEquippedToolName(RYU_STATE.player.Character)
        if currentTool then RYU_STATE.lastEquippedToolName = currentTool end
    end

    updateAllToggles()
    saveSettings()
end))

keepConnection(RYU_STATE.invisibleButton.MouseButton1Click:Connect(function()
    if blockCompetingToggleDuringHunt() then return end
        if ignoreClickAfterWindowDrag() then return end
    RYU_STATE.autoInvisibleEnabled = not RYU_STATE.autoInvisibleEnabled

    if not RYU_STATE.autoInvisibleEnabled then
        RYU_STATE.invisibleScheduleSerial += 1
    else
        local character = RYU_STATE.player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if character and humanoid and humanoid.Health > 0 then
            scheduleAutoInvisible(character, humanoid)
        end
    end

    updateAllToggles()
    saveSettings()
end))

keepConnection(RYU_STATE.autoAreaBTButton.MouseButton1Click:Connect(function()
    if blockCompetingToggleDuringHunt() then return end
    if ignoreClickAfterWindowDrag() then return end

    setAutoAreaBTEnabled(not RYU_STATE.autoAreaBTEnabled)
    if RYU_STATE.autoAreaBTEnabled then
        -- Auto Area BT now owns Chain selection, area progression and respawn return.
        RYU_STATE.enabled = false
        RYU_STATE.CONFIG.AUTO_RESPAWN = false
        RYU_STATE.autoAreaFSEnabled = false
        RYU_STATE.autoAreaPsyEnabled = false
        RYU_STATE.autoAreaPsyOwnsRespawn = false
        if RYU_STATE.pendingReturn then
            RYU_STATE.pendingReturn.ReturnToBestBTArea = true
            RYU_STATE.pendingReturn.CFrame = nil
            RYU_STATE.pendingReturn.DeathAt = RYU_STATE.pendingReturn.DeathAt or os.clock()
        end
        RYU_STATE.lastNavigatedBTIndex = 0
        RYU_STATE.AUTOMATION_MANAGER.LastBTAreaMode = nil
        RYU_STATE.lastBTPositionCorrectionAt = 0
        RYU_STATE.chainSelectionReady = false
        RYU_STATE.autoChainReadyCharacter = nil
        RYU_STATE.autoChainReadyLevel = nil
        autoChainNextMenuRetryAt = 0
        autoChainLastCharacter = nil
        setStatus("AUTO AREA BT • LENDO BT E INICIANDO SELECAO...", RYU_STATE.COLORS.Green)

        -- Run the first BT read/navigation directly from the click handler.
        -- This makes the first teleport immediate and exposes any startup error.
        if not RYU_STATE.pendingReturn then
            local readOk, liveBT = pcall(readPlayerStatValue, "BT")
            if not readOk then
                setAutoAreaBTStage(
                    "ACTIVATION_BT_READ_ERROR",
                    "AUTO AREA BT • ERRO AO LER BT: " .. tostring(liveBT),
                    RYU_STATE.COLORS.Amber
                )
                warn("[RYU BT] Initial BT read failed:", liveBT)
            elseif type(liveBT) ~= "number" then
                setAutoAreaBTStage(
                    "ACTIVATION_BT_UNREADABLE",
                    "AUTO AREA BT • NAO CONSEGUI LER BODY TOUGHNESS",
                    RYU_STATE.COLORS.Amber
                )
            else
                setAutoAreaBTStage(
                    "STARTED_" .. tostring(math.floor(liveBT)),
                    "AUTO AREA BT • BT " .. formatStatNumber(liveBT) .. " • CALCULANDO MELHOR AREA",
                    RYU_STATE.COLORS.Green
                )
                local evaluateOk, evaluateError = pcall(evaluateAutoAreaBT, liveBT)
                if not evaluateOk then
                    setAutoAreaBTStage(
                        "ACTIVATION_EVALUATE_ERROR",
                        "AUTO AREA BT • ERRO: " .. tostring(evaluateError),
                        RYU_STATE.COLORS.Amber
                    )
                    warn("[RYU BT] Initial area evaluation failed:", evaluateError)
                end
            end
        else
            setAutoAreaBTStage(
                "WAIT_PENDING_RETURN",
                "AUTO AREA BT • AGUARDANDO RETORNO POS-MORTE",
                RYU_STATE.COLORS.Amber
            )
        end
    else
        if RYU_STATE.pendingReturn and RYU_STATE.pendingReturn.ReturnToBestBTArea then
            RYU_STATE.pendingReturn = nil
        end
        RYU_STATE.chainSelectionReady = true
        RYU_STATE.autoChainReadyCharacter = nil
        RYU_STATE.autoChainReadyLevel = nil
        setStatus("AUTO AREA BT DESATIVADO • CHAIN AUTOMATICA OFF", RYU_STATE.COLORS.Sub)
    end

    updateAllToggles()
    saveSettings()
    print("[RYU] Auto Area BT + Auto Chain:", RYU_STATE.autoAreaBTEnabled and "ON" or "OFF")
end))

keepConnection(RYU_STATE.autoAreaPsyButton.MouseButton1Click:Connect(function()
    if blockCompetingToggleDuringHunt() then return end
    if ignoreClickAfterWindowDrag() then return end

    RYU_STATE.autoAreaPsyEnabled = not RYU_STATE.autoAreaPsyEnabled
    if RYU_STATE.autoAreaPsyEnabled then
        setAutoAreaBTEnabled(false)
        RYU_STATE.autoAreaPsyOwnsRespawn = true
        RYU_STATE.enabled = false
        RYU_STATE.CONFIG.AUTO_RESPAWN = false
        RYU_STATE.autoAreaFSEnabled = false
        RYU_STATE.pendingReturn = nil
        RYU_STATE.lastNavigatedPsyIndex = 0
        RYU_STATE.lastPsyPositionCorrectionAt = 0

        setStatus("AUTO AREA PSY • LENDO PSY E EQUIPANDO MEDITATE", RYU_STATE.COLORS.Green)
        local character = RYU_STATE.player.Character
        local toolReady, toolReason = equipPsyMeditateTool(character)
        if not toolReady then
            setAutoAreaPsyStatus("AUTO AREA PSY • MEDITATE PENDENTE: " .. tostring(toolReason), RYU_STATE.COLORS.Amber)
        end

        local readOk, livePSY = pcall(readPlayerStatValue, "PSY")
        if not readOk then
            setAutoAreaPsyStatus("AUTO AREA PSY • ERRO AO LER PSY: " .. tostring(livePSY), RYU_STATE.COLORS.Amber)
            warn("[RYU PSY] Initial PSY read failed:", livePSY)
        elseif type(livePSY) ~= "number" then
            setAutoAreaPsyStatus("AUTO AREA PSY • NAO CONSEGUI LER PSY", RYU_STATE.COLORS.Amber)
        else
            local evaluateOk, evaluateError = pcall(evaluateAutoAreaPsy, livePSY)
            if not evaluateOk then
                setAutoAreaPsyStatus("AUTO AREA PSY • ERRO: " .. tostring(evaluateError), RYU_STATE.COLORS.Amber)
                warn("[RYU PSY] Initial area evaluation failed:", evaluateError)
            end
        end
    else
        RYU_STATE.autoAreaPsyOwnsRespawn = false
        if RYU_STATE.pendingReturn and RYU_STATE.pendingReturn.ReturnToBestPSYArea then
            RYU_STATE.pendingReturn = nil
        end
        setStatus("AUTO AREA PSY DESATIVADO", RYU_STATE.COLORS.Sub)
    end

    updateAllToggles()
    saveSettings()
    print("[RYU] Auto Area PSY:", RYU_STATE.autoAreaPsyEnabled and "ON" or "OFF")
end))

keepConnection(RYU_STATE.autoAreaFSButton.MouseButton1Click:Connect(function()
    if blockCompetingToggleDuringHunt() then return end
        if ignoreClickAfterWindowDrag() then return end
    RYU_STATE.autoAreaFSEnabled = not RYU_STATE.autoAreaFSEnabled
    if RYU_STATE.autoAreaFSEnabled then
        setAutoAreaBTEnabled(false)
        if RYU_STATE.pendingReturn and RYU_STATE.pendingReturn.ReturnToBestBTArea then
            RYU_STATE.pendingReturn = nil
        end
        RYU_STATE.autoAreaPsyEnabled = false
        RYU_STATE.autoAreaPsyOwnsRespawn = false
        if RYU_STATE.pendingReturn and RYU_STATE.pendingReturn.ReturnToBestPSYArea then
            RYU_STATE.pendingReturn = nil
        end
        RYU_STATE.lastNavigatedFSIndex = 0
        setStatus("AREA FS: CALCULANDO MELHOR AREA DISPONIVEL", RYU_STATE.COLORS.Green)
    end
    updateAllToggles()
    saveSettings()
    print("[RYU] Auto Area FS:", RYU_STATE.autoAreaFSEnabled and "ON" or "OFF")
end))

keepConnection(RYU_STATE.deathGrindButton.MouseButton1Click:Connect(function()
    if blockCompetingToggleDuringHunt() then return end
        if ignoreClickAfterWindowDrag() then return end
    RYU_STATE.SMART_TRAINING.DeathGrindEnabled = not RYU_STATE.SMART_TRAINING.DeathGrindEnabled
    RYU_STATE.lastNavigatedBTIndex = 0
    setStatus(
        RYU_STATE.SMART_TRAINING.DeathGrindEnabled and "DEATH GRIND: AUTO AREA BT EXIGE +1 DIGITO" or "BT SEGURO: AUTO AREA BT EXIGE +1 DIGITO",
        RYU_STATE.SMART_TRAINING.DeathGrindEnabled and RYU_STATE.COLORS.Green or RYU_STATE.COLORS.Amber
    )
    updateAllToggles()
    saveSettings()
    print("[RYU] Death Grind:", RYU_STATE.SMART_TRAINING.DeathGrindEnabled and "ON (BT area gates remain enforced)" or "OFF (BT area gates remain enforced)")
end))

RYU_STATE.QUEST_PRIORITY_CYCLE = {"AUTO", "BT", "FS", "PSY", "MS", "JF"}
keepConnection(RYU_STATE.questPriorityButton.MouseButton1Click:Connect(function()
        if ignoreClickAfterWindowDrag() then return end
    local currentIndex = 1
    for index, mode in ipairs(RYU_STATE.QUEST_PRIORITY_CYCLE) do
        if mode == RYU_STATE.SMART_TRAINING.QuestPriorityMode then
            currentIndex = index
            break
        end
    end
    RYU_STATE.SMART_TRAINING.QuestPriorityMode = RYU_STATE.QUEST_PRIORITY_CYCLE[(currentIndex % #RYU_STATE.QUEST_PRIORITY_CYCLE) + 1]
    updateAllToggles()
    saveSettings()
    print("[RYU] Quest priority:", RYU_STATE.SMART_TRAINING.QuestPriorityMode)
end))

keepConnection(RYU_STATE.autoQuestButton.MouseButton1Click:Connect(function()
    if blockCompetingToggleDuringHunt() then return end
        if ignoreClickAfterWindowDrag() then return end
    RYU_STATE.autoQuestEnabled = not RYU_STATE.autoQuestEnabled

    if not RYU_STATE.autoQuestEnabled and RYU_STATE.QUEST_WEIGHT.releaseMotion then
        RYU_STATE.QUEST_WEIGHT.releaseMotion()
    end

    if RYU_STATE.autoQuestEnabled then
        RYU_STATE.questSavedAreaBT = RYU_STATE.autoAreaBTEnabled
        RYU_STATE.questSavedAreaFS = RYU_STATE.autoAreaFSEnabled
        RYU_STATE.questSavedAreaPsy = RYU_STATE.autoAreaPsyEnabled
        RYU_STATE.questSavedAreaPsyOwnsRespawn = RYU_STATE.autoAreaPsyOwnsRespawn
        questSetStatus("CALCULANDO MAIN QUEST PELOS ATRIBUTOS", RYU_STATE.COLORS.Green)
    else
        setAutoAreaBTEnabled(RYU_STATE.questSavedAreaBT)
        RYU_STATE.autoAreaFSEnabled = RYU_STATE.questSavedAreaFS
        RYU_STATE.autoAreaPsyEnabled = RYU_STATE.questSavedAreaPsy
        RYU_STATE.autoAreaPsyOwnsRespawn = RYU_STATE.questSavedAreaPsyOwnsRespawn == true
        if RYU_STATE.autoAreaPsyOwnsRespawn then
            RYU_STATE.enabled = false
            RYU_STATE.CONFIG.AUTO_RESPAWN = false
        end
        RYU_STATE.questTrainingAnchorName = nil
        questSetStatus("DISABLED", RYU_STATE.COLORS.Sub)
    end

    updateAllToggles()
    saveSettings()
    print("[RYU] Auto Quest:", RYU_STATE.autoQuestEnabled and "ON" or "OFF")
end))

keepConnection(RYU_STATE.autoClaimQuestsButton.MouseButton1Click:Connect(function()
    if blockCompetingToggleDuringHunt() then return end
        if ignoreClickAfterWindowDrag() then return end
    RYU_STATE.autoClaimQuestsEnabled = not RYU_STATE.autoClaimQuestsEnabled

    if RYU_STATE.autoClaimQuestsEnabled then
        questSetStatus("SCANNING DAILY + WEEKLY", RYU_STATE.COLORS.Green)
    end

    updateAllToggles()
    saveSettings()
    print("[RYU] Auto Claim Quests:", RYU_STATE.autoClaimQuestsEnabled and "ON" or "OFF")
end))

keepConnection(RYU_STATE.autoDumbbellButton.MouseButton1Click:Connect(function()
    if ignoreClickAfterWindowDrag() then return end
    RYU_STATE.autoDumbbellEnabled = not RYU_STATE.autoDumbbellEnabled
    if RYU_STATE.autoDumbbellEnabled then
        RYU_STATE.autoAreaFSEnabled = false
        setStatus("AUTO DUMBBELL: PROCURANDO O MAIOR PESO SEGURO", RYU_STATE.COLORS.Green)
    end
    updateAllToggles()
    saveSettings()
end))

keepConnection(RYU_STATE.antiAfkButton.MouseButton1Click:Connect(function()
    if RYU_STATE.autoHuntEnabled then
        if not RYU_STATE.antiAfkEnabled then
            RYU_STATE.antiAfkEnabled = true
            startAntiAfk()
        end
        setStatus("ANTI-AFK MANTIDO ATIVO DURANTE O AUTO HUNT", RYU_STATE.COLORS.Green)
        updateAllToggles()
        return
    end
        if ignoreClickAfterWindowDrag() then return end
    RYU_STATE.antiAfkEnabled = not RYU_STATE.antiAfkEnabled

    if RYU_STATE.antiAfkEnabled then
        startAntiAfk()
    else
        stopAntiAfk()
    end

    updateAllToggles()
    saveSettings()
end))

local function disableCompetingAutomationForHunt()
    -- Auto Hunt only owns the R key loop; keep Anti-AFK and visual performance controls.
    RYU_STATE.enabled = false
    RYU_STATE.pendingReturn = nil

    RYU_STATE.autoEquipEnabled = false
    RYU_STATE.autoEquipChainEnabled = false
    RYU_STATE.chainSelectionReady = true
    RYU_STATE.autoChainReadyCharacter = nil
    RYU_STATE.autoChainReadyLevel = nil

    setAutoAreaBTEnabled(false)
    RYU_STATE.autoAreaFSEnabled = false
    RYU_STATE.autoAreaPsyEnabled = false
    RYU_STATE.autoAreaPsyOwnsRespawn = false
    RYU_STATE.autoQuestEnabled = false
    RYU_STATE.autoClaimQuestsEnabled = false

    RYU_STATE.autoInvisibleEnabled = false
    RYU_STATE.invisibleScheduleSerial += 1
    RYU_STATE.SMART_TRAINING.DeathGrindEnabled = false

    RYU_STATE.huntSmartPullEnabled = false
    RYU_STATE.HUNT.SmartPull = false
    RYU_STATE.huntDamageTestEnabled = false
    RYU_STATE.HUNT.DamageTest = false
    RYU_STATE.HUNT.QuestOwned = false
    RYU_STATE.HUNT.QuestTier = nil
    RYU_STATE.HUNT.Target = nil
    RYU_STATE.HUNT.Test = nil
    RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false

    if RYU_STATE.QUEST_WEIGHT.releaseMotion then
        pcall(RYU_STATE.QUEST_WEIGHT.releaseMotion)
    end
    if RYU_STATE.questStatusLabel and RYU_STATE.questStatusLabel.Parent then
        RYU_STATE.questStatusLabel.Text = "DISABLED • AUTO HUNT EXCLUSIVO"
    end

    -- Keep the background watchdog enabled for overnight farming.
    if not RYU_STATE.antiAfkEnabled then
        RYU_STATE.antiAfkEnabled = true
        startAntiAfk()
    end
end

keepConnection(RYU_STATE.autoHuntButton.MouseButton1Click:Connect(function()
        if ignoreClickAfterWindowDrag() then return end
    local nextEnabled = not (RYU_STATE.HUNT and RYU_STATE.HUNT.Enabled == true)
    if nextEnabled then
        disableCompetingAutomationForHunt()
        RYU_STATE.autoDumbbellEnabled = true

        local character = RYU_STATE.player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local selectedTier = getConfiguredAutoHuntTier()
        local anchor = getConfiguredAutoHuntAnchor(selectedTier)

        RYU_STATE.HUNT.RStationaryTier5 = true
        RYU_STATE.HUNT.SelectedTier = selectedTier
        RYU_STATE.CONFIG.HUNT_SELECTED_TIER = selectedTier
        RYU_STATE.HUNT.RFixedPosition = anchor
        RYU_STATE.HUNT.RFixedInitialized = true
        RYU_STATE.HUNT.NextBringAt = 0
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if character and humanoid and root and RYU_STATE.HUNT.ApplyFixedAnchor then
            RYU_STATE.HUNT.ApplyFixedAnchor(character, humanoid, root)
        end
    else
        RYU_STATE.HUNT.RStationaryTier5 = false
        RYU_STATE.HUNT.RFixedPosition = nil
        RYU_STATE.HUNT.RFixedInitialized = false
        local character = RYU_STATE.player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid and RYU_STATE.HUNT.OriginalAutoRotate ~= nil then
            humanoid.AutoRotate = RYU_STATE.HUNT.OriginalAutoRotate
        end
        RYU_STATE.HUNT.OriginalAutoRotate = nil
    end
    RYU_STATE.autoHuntEnabled = nextEnabled
    RYU_STATE.HUNT.Enabled = RYU_STATE.autoHuntEnabled
    if RYU_STATE.HUNT.SetMouseLock then
        RYU_STATE.HUNT.SetMouseLock(false)
    end
    if RYU_STATE.HUNT.Target then
        RYU_STATE.HUNT.Target.AutoHuntTracking = false
        RYU_STATE.HUNT.Target.AutoHuntSkippedAt = nil
    end
    RYU_STATE.HUNT.Target = nil
    RYU_STATE.HUNT.SilentAimTarget = nil
    RYU_STATE.HUNT.SilentAimInputWindowUntil = 0
    RYU_STATE.HUNT.Test = nil
    RYU_STATE.HUNT.TooTough = {}
    RYU_STATE.HUNT.FallbackTier = nil
    RYU_STATE.HUNT.RechallengeFS = nil
    RYU_STATE.HUNT.RechallengePP = nil
    RYU_STATE.HUNT.WaitUntil = 0
    RYU_STATE.HUNT.NextFSAttackAt = 0
    RYU_STATE.HUNT.SafeDistance = RYU_STATE.CONFIG.HUNT_APPROACH_DISTANCE
    RYU_STATE.HUNT.LastPlayerHealth = nil
    RYU_STATE.HUNT.NextRPressAt = 0
    RYU_STATE.HUNT.NextAreaTeleportAt = 0
    RYU_STATE.HUNT.NextCacheRescanAt = 0
    RYU_STATE.huntSmartPullEnabled = false
    RYU_STATE.HUNT.SmartPull = false
    RYU_STATE.huntDamageTestEnabled = false
    RYU_STATE.HUNT.DamageTest = false
    RYU_STATE.AUTOMATION_MANAGER.HuntBusy = false
    if RYU_STATE.autoHuntEnabled then
        RYU_STATE.HUNT.NextScanAt = 0
        local selectedTier = RYU_STATE.HUNT.SelectedTier or 5
        local profile = RYU_STATE.HUNT_TIER_OPTIONS[selectedTier]
        if RYU_STATE.HUNT.RStationaryTier5 then
            selectedTier = getConfiguredAutoHuntTier()
            RYU_STATE.HUNT.SelectedTier = selectedTier
            RYU_STATE.CONFIG.HUNT_SELECTED_TIER = selectedTier
            profile = RYU_STATE.HUNT_TIER_OPTIONS[selectedTier]
        end
        RYU_STATE.HUNT.SilentAimEnabled = false
        RYU_STATE.HUNT.UpdateStatus(
            "TELEPORTE FIXO • TIER " .. tostring(selectedTier),
            profile and profile.Name or "TIER " .. tostring(selectedTier)
        )
    else
        RYU_STATE.HUNT.QuestOwned = false
        RYU_STATE.HUNT.QuestTier = nil
        RYU_STATE.HUNT.UpdateStatus("DESATIVADO", "NENHUM")
    end
    updateAllToggles()
    saveSettings()
end))

keepConnection(RYU_STATE.pullNpcButton.MouseButton1Click:Connect(function()
    if ignoreClickAfterWindowDrag() then return end
    local currentTier = math.clamp(math.floor(tonumber(RYU_STATE.HUNT.SelectedTier) or 5), 4, 10)
    local nextTier = currentTier >= 10 and 4 or currentTier + 1
    RYU_STATE.HUNT.RStationaryTier5 = false
    RYU_STATE.HUNT.RFixedPosition = nil
    RYU_STATE.HUNT.RFixedInitialized = false
    RYU_STATE.HUNT.SelectedTier = nextTier
    RYU_STATE.CONFIG.HUNT_SELECTED_TIER = nextTier
    RYU_STATE.HUNT.NextBringAt = 0
    if RYU_STATE.HUNT.Target then
        RYU_STATE.HUNT.Target.AutoHuntTracking = false
    end
    RYU_STATE.HUNT.Target = nil
    RYU_STATE.HUNT.SilentAimTarget = nil
    RYU_STATE.HUNT.SilentAimInputWindowUntil = 0
    RYU_STATE.HUNT.NextScanAt = 0
    RYU_STATE.HUNT.NextRPressAt = 0
    RYU_STATE.HUNT.NextAreaTeleportAt = 0
    RYU_STATE.HUNT.TierAreaAnchorCheckedAt[nextTier] = 0
    RYU_STATE.HUNT.WaitUntil = 0
    RYU_STATE.HUNT.TooTough = {}
    local profile = RYU_STATE.HUNT_TIER_OPTIONS[nextTier]
    RYU_STATE.HUNT.UpdateStatus("TIER SELECIONADO • R NA MIRA NATURAL", profile and profile.Name or tostring(nextTier))
    updateAllToggles()
    saveSettings()
end))

keepConnection(RYU_STATE.rFixedFarmButton.MouseButton1Click:Connect(function()
    if ignoreClickAfterWindowDrag() then return end

    -- Auto R is part of the stationary Auto Hunt mode, not an independent attack.
    -- While Hunt is running this button is an ON indicator; Auto Hunt turns both off.
    if RYU_STATE.HUNT.Enabled == true then
        local selectedTier = getConfiguredAutoHuntTier()
        RYU_STATE.HUNT.RStationaryTier5 = true
        RYU_STATE.HUNT.SelectedTier = selectedTier
        RYU_STATE.HUNT.RFixedPosition = getConfiguredAutoHuntAnchor(selectedTier)
        RYU_STATE.HUNT.RFixedInitialized = true
        updateAllToggles()
        RYU_STATE.HUNT.UpdateStatus(
            "AUTO R ATIVO • CONTROLADO PELO AUTO HUNT",
            RYU_STATE.HUNT_TIER_OPTIONS[selectedTier].Name .. " • TIER " .. tostring(selectedTier)
        )
        return
    end

    local nextEnabled = not RYU_STATE.HUNT.RStationaryTier5
    if nextEnabled then
        if not RYU_STATE.autoHuntEnabled then
            disableCompetingAutomationForHunt()
            RYU_STATE.autoHuntEnabled = true
            RYU_STATE.HUNT.Enabled = true
        end

        local selectedTier = getConfiguredAutoHuntTier()
        local anchor = getConfiguredAutoHuntAnchor(selectedTier)
        RYU_STATE.HUNT.RStationaryTier5 = true
        RYU_STATE.HUNT.SelectedTier = selectedTier
        RYU_STATE.CONFIG.HUNT_SELECTED_TIER = selectedTier
        RYU_STATE.HUNT.RFixedPosition = anchor
        RYU_STATE.HUNT.RFixedInitialized = true
        RYU_STATE.HUNT.NextBringAt = 0
        RYU_STATE.HUNT.Target = nil
        RYU_STATE.HUNT.SilentAimTarget = nil
        RYU_STATE.HUNT.SilentAimInputWindowUntil = 0
        RYU_STATE.HUNT.NextScanAt = 0
        RYU_STATE.HUNT.NextRPressAt = 0
        RYU_STATE.HUNT.NextAreaTeleportAt = 0
        RYU_STATE.HUNT.TierAreaAnchorCheckedAt[selectedTier] = 0
        RYU_STATE.HUNT.TooTough = {}
        RYU_STATE.autoDumbbellEnabled = true
        RYU_STATE.autoAreaFSEnabled = false
        RYU_STATE.HUNT.SilentAimEnabled = false
        local character = RYU_STATE.player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if character and humanoid and root then
            applyAutoHuntAnchor(character, humanoid, root)
        end
        RYU_STATE.HUNT.UpdateStatus(
            "TELEPORTE AUTOMATICO • R FIXO • CAMERA LIVRE",
            RYU_STATE.HUNT_TIER_OPTIONS[selectedTier].Name .. " • TIER " .. tostring(selectedTier)
        )
    else
        RYU_STATE.HUNT.RStationaryTier5 = false
        RYU_STATE.HUNT.RFixedPosition = nil
        RYU_STATE.HUNT.RFixedInitialized = false
        RYU_STATE.HUNT.Target = nil
        RYU_STATE.HUNT.SilentAimTarget = nil
        RYU_STATE.HUNT.NextScanAt = 0
        RYU_STATE.HUNT.NextRPressAt = 0
        RYU_STATE.HUNT.UpdateStatus("PONTO FIXO DESATIVADO • AUTO HUNT CONTINUA SEM TELEPORTE", "TIER " .. tostring(RYU_STATE.HUNT.SelectedTier))
    end

    updateAllToggles()
    saveSettings()
end))

keepConnection(RYU_STATE.bringNpcButton.MouseButton1Click:Connect(function()
    if ignoreClickAfterWindowDrag() then return end
    RYU_STATE.HUNT.BringNpcEnabled = not RYU_STATE.HUNT.BringNpcEnabled
    RYU_STATE.HUNT.NextBringAt = 0
    RYU_STATE.HUNT.LastBringCount = 0
    updateAllToggles()
    saveSettings()
    local selectedTier = RYU_STATE.HUNT.SelectedTier or 5
    local profile = RYU_STATE.HUNT_TIER_OPTIONS[selectedTier]
    RYU_STATE.HUNT.UpdateStatus(
        RYU_STATE.HUNT.BringNpcEnabled and "BRING NPC ATIVADO • AGUARDANDO AUTO HUNT" or "BRING NPC DESATIVADO",
        profile and profile.Name or "TIER " .. tostring(selectedTier)
    )
end))

keepConnection(RYU_STATE.bringOnlySelectedButton.MouseButton1Click:Connect(function()
    if ignoreClickAfterWindowDrag() then return end
    RYU_STATE.HUNT.BringOnlySelected = not RYU_STATE.HUNT.BringOnlySelected
    RYU_STATE.HUNT.NextBringAt = 0
    updateAllToggles()
    saveSettings()
end))

keepConnection(RYU_STATE.debloatButton.MouseButton1Click:Connect(function()
    if ignoreClickAfterWindowDrag() then return end
    setDebloatEnabled(not RYU_STATE.debloatEnabled, true)
end))

keepConnection(RYU_STATE.performanceModeButton.MouseButton1Click:Connect(function()
    if ignoreClickAfterWindowDrag() then return end
    setPerformanceMode(not RYU_STATE.blackoutDebloatEnabled, true)
end))

--// =====================================================================
--// DEBLOAT CONFIG PERSISTENCE
--// =====================================================================

-- The aggressive visual mode is controlled by the DEBLOAT MAXIMO + TELA PRETA HUD button.
-- Its state is saved in the same persistent JSON settings file.

--// =====================================================================
--// =====================================================================
--// WINDOW DRAG - WORST GHOST-DRAG MODEL
--// Match the supplied WORST behavior: press arms, ghost moves after 6px,
--// the real card eases into place on release. RYU's Header is a separate
--// Active GuiObject, so its InputBegan must be wired as well as the Window.
RYU_STATE.draggingArmed = false
RYU_STATE.draggingActive = false
RYU_STATE.dragStart = nil
RYU_STATE.dragStartPosition = nil
RYU_STATE.dragTarget = nil
RYU_STATE.dragStartedAt = nil
RYU_STATE.dragGestureConsumed = false

-- The old transparent overlay is disabled so it cannot steal the pointer.
if RYU_STATE.headerDragHandle then
    RYU_STATE.headerDragHandle.Active = false
    RYU_STATE.headerDragHandle.Visible = false
end

local function isWindowControlAt(position)
    local p1 = Vector2.new(position.X, position.Y)
    local inset = Vector2.zero
    local insetOk, guiInset = pcall(function()
        return RYU_STATE.GuiService:GetGuiInset()
    end)
    if insetOk and guiInset then inset = guiInset end
    local p2 = p1 + inset

    for _, object in ipairs(RYU_STATE.window:GetDescendants()) do
        if (object:IsA("GuiButton") or object:IsA("TextBox")) and isGuiVisible(object) then
            local absolutePosition = object.AbsolutePosition
            local absoluteSize = object.AbsoluteSize
            for _, point in ipairs({p1, p2}) do
                if point.X >= absolutePosition.X
                    and point.X <= absolutePosition.X + absoluteSize.X
                    and point.Y >= absolutePosition.Y
                    and point.Y <= absolutePosition.Y + absoluteSize.Y then
                    return true
                end
            end
        end
    end
    return false
end

local function beginWindowDrag(input)
    if RYU_STATE.draggingArmed then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    if RYU_STATE.cleaned or not RYU_STATE.window.Visible then return end
    -- Controls keep their normal click behavior; only empty HUD surface can drag.
    if isWindowControlAt(input.Position) then return end

    RYU_STATE.draggingArmed = true
    RYU_STATE.draggingActive = false
    RYU_STATE.dragGestureConsumed = false
    RYU_STATE.dragStartedAt = os.clock()
    RYU_STATE.dragStart = input.Position
    RYU_STATE.dragStartPosition = RYU_STATE.window.Position
    RYU_STATE.dragTarget = RYU_STATE.dragStartPosition

    -- Exact WORST behavior: ghost begins at the card's original UDim2 position.
    RYU_STATE.dragGhost.Size = RYU_STATE.window.Size
    RYU_STATE.dragGhost.Position = RYU_STATE.dragStartPosition
    RYU_STATE.dragGhostScale.Scale = RYU_STATE.windowScale.Scale
    RYU_STATE.dragGhost.BackgroundTransparency = 1
    RYU_STATE.dragGhostStroke.Transparency = 1
    RYU_STATE.dragGhost.Visible = false
end

-- WORST listens on its card. RYU also needs Header because Header.Active=true
-- makes it the input receiver when the user grabs the title bar.
keepConnection(RYU_STATE.window.InputBegan:Connect(beginWindowDrag))
keepConnection(RYU_STATE.header.InputBegan:Connect(beginWindowDrag))

keepConnection(RYU_STATE.UserInputService.InputChanged:Connect(function(input)
    if not RYU_STATE.draggingArmed then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end

    local delta = input.Position - RYU_STATE.dragStart
    if not RYU_STATE.draggingActive and delta.Magnitude < 6 then return end

    RYU_STATE.draggingActive = true
    RYU_STATE.dragGestureConsumed = true
    local startPosition = RYU_STATE.dragStartPosition
    local target = UDim2.new(
        startPosition.X.Scale,
        startPosition.X.Offset + delta.X,
        startPosition.Y.Scale,
        startPosition.Y.Offset + delta.Y
    )
    RYU_STATE.dragTarget = target
    RYU_STATE.dragGhost.Position = target

    if not RYU_STATE.dragGhost.Visible then
        RYU_STATE.dragGhost.Visible = true
        RYU_STATE.uiTween(RYU_STATE.dragGhost, {BackgroundTransparency = 0.94}, 0.15)
        RYU_STATE.uiTween(RYU_STATE.dragGhostStroke, {Transparency = 0.10}, 0.15)
        RYU_STATE.uiTween(RYU_STATE.window, {BackgroundColor3 = Color3.fromRGB(14, 14, 14)}, 0.15)
    end
end))

keepConnection(RYU_STATE.UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    if not RYU_STATE.draggingArmed then return end

    local moved = RYU_STATE.draggingActive
    local target = RYU_STATE.dragTarget
    RYU_STATE.draggingArmed = false
    RYU_STATE.draggingActive = false
    RYU_STATE.dragStartedAt = nil
    RYU_STATE.dragStart = nil
    RYU_STATE.dragStartPosition = nil
    RYU_STATE.dragTarget = nil

    if moved and target then
        RYU_STATE.uiTween(
            RYU_STATE.window,
            {
                Position = target,
                BackgroundColor3 = RYU_STATE.COLORS.Background,
            },
            0.35,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out
        )
        RYU_STATE.uiTween(RYU_STATE.dragGhost, {BackgroundTransparency = 1}, 0.30)
        RYU_STATE.uiTween(RYU_STATE.dragGhostStroke, {Transparency = 1}, 0.30)
        task.delay(0.32, function()
            if RYU_STATE.cleaned or not RYU_STATE.dragGhost then return end
            if not RYU_STATE.draggingActive then
                RYU_STATE.dragGhost.Visible = false
                RYU_STATE.dragGhost.BackgroundTransparency = 1
                RYU_STATE.dragGhostStroke.Transparency = 1
            end
        end)
        task.delay(0.14, function()
            RYU_STATE.dragGestureConsumed = false
        end)
    else
        RYU_STATE.dragGhost.Visible = false
        RYU_STATE.dragGhost.BackgroundTransparency = 1
        RYU_STATE.dragGhostStroke.Transparency = 1
        RYU_STATE.window.BackgroundColor3 = RYU_STATE.COLORS.Background
    end
end))

-- Recover cleanly if the Roblox window loses focus before InputEnded arrives.
keepConnection(RYU_STATE.UserInputService.WindowFocusReleased:Connect(function()
    if not RYU_STATE.draggingArmed then return end
    RYU_STATE.draggingArmed = false
    RYU_STATE.draggingActive = false
    RYU_STATE.dragStartedAt = nil
    RYU_STATE.dragStart = nil
    RYU_STATE.dragStartPosition = nil
    RYU_STATE.dragTarget = nil
    RYU_STATE.dragGestureConsumed = false
    RYU_STATE.dragGhost.Visible = false
    RYU_STATE.dragGhost.BackgroundTransparency = 1
    RYU_STATE.dragGhostStroke.Transparency = 1
    RYU_STATE.window.BackgroundColor3 = RYU_STATE.COLORS.Background
end))

--// CENTRAL MANAGER STATUS REFRESH
--// Low-frequency UI update only; no per-frame work.
--// =====================================================================

task.spawn(function()
    while not RYU_STATE.cleaned do
        refreshFooter()
        task.wait(1.0)
    end
end)

--// =====================================================================
--// LIVE DASHBOARD STATUS
--// Reads stats every 3 seconds; deliberately not tied to RenderStepped.
--// =====================================================================

RYU_STATE.dashboardStatKeys = {"BT", "FS", "PSY", "MS", "JF"}
RYU_STATE.dashboardStatNames = {
    BT = "BODY TOUGHNESS",
    FS = "FIST STRENGTH",
    PSY = "PSYCHIC POWER",
    MS = "MOVEMENT SPEED",
    JF = "JUMP FORCE",
}
RYU_STATE.dashboardRateSamples = RYU_STATE.dashboardRateSamples or {}

-- Overview-only formatting: one additional fixed decimal place (e.g. 16.70 Qi).
local function formatOverviewStatNumber(value)
    value = tonumber(value)
    if not value then return "--" end

    local suffixes = {
        {1e39, "Dd"}, {1e36, "Ud"}, {1e33, "Dc"},
        {1e30, "No"}, {1e27, "Oc"}, {1e24, "Sp"},
        {1e21, "Sx"}, {1e18, "Qi"}, {1e15, "Qa"},
        {1e12, "T"}, {1e9, "B"}, {1e6, "M"}, {1e3, "K"},
    }

    local absolute = math.abs(value)
    for _, entry in ipairs(suffixes) do
        if absolute >= entry[1] then
            return string.format("%.2f %s", value / entry[1], entry[2])
        end
    end
    return string.format("%.2f", value)
end

local overviewDumbbellRequirements = {
    {Name = "I", Requirement = 250e12},
    {Name = "II", Requirement = 30e15},
    {Name = "III", Requirement = 3e18},
    {Name = "IV", Requirement = 300e18},
    {Name = "V", Requirement = 35e21},
    {Name = "VI", Requirement = 3.5e24},
    {Name = "VII", Requirement = 400e24},
}

local overviewCounterAliases = {
    SHARDS = {
        shard = true, shards = true, shardcount = true, shardscount = true,
        currentshards = true, shardamount = true, shardsamount = true,
        totalshards = true, shardbalance = true, shardsbalance = true,
        shardcurrency = true, currencyshards = true, shardstotal = true,
    },
}

local function normalizeOverviewCounterName(value)
    return tostring(value or ""):lower():gsub("[^%w]", "")
end

local overviewCounterRejectTokens = {
    "multiplier", "mult", "chance", "drop", "reward", "earned",
    "received", "gained", "gain", "bonus", "notification", "popup",
    "dismantle", "packcost", "price", "required", "requirement",
    "playerkills", "herokills", "villainkills", "innocentkills", "pvp",
    "reputation",
}

local function overviewCounterIsDecoy(identity, textValue)
    local normalized = normalizeOverviewCounterName(identity)
    local lowerText = tostring(textValue or ""):lower()
    for _, token in ipairs(overviewCounterRejectTokens) do
        if normalized:find(token, 1, true) or lowerText:find(token, 1, true) then
            return true
        end
    end
    if lowerText:find("x2", 1, true) or lowerText:find("2x", 1, true) then
        return true
    end
    return false
end

local function getOverviewCounterScore(identity, metricKey, textValue, sourceKind)
    if overviewCounterIsDecoy(identity, textValue) then return 0 end
    local aliases = overviewCounterAliases[metricKey]
    if not aliases then return 0 end

    local normalized = normalizeOverviewCounterName(identity)
    if metricKey == "MOBS_KILLED" and normalized == "kills" then return 0 end
    local score = 0
    if aliases[normalized] then
        score = 180
    else
        for alias in pairs(aliases) do
            if #alias >= 5 and normalized:find(alias, 1, true) then
                score = math.max(score, 105 + #alias)
            end
        end
    end

    local lowerText = tostring(textValue or ""):lower()
    if metricKey == "SHARDS" and lowerText:find("shard", 1, true) then
        score = math.max(score, 95)
    elseif metricKey == "MOBS_KILLED" then
        local hasMob = lowerText:find("mob", 1, true)
            or lowerText:find("npc", 1, true)
            or lowerText:find("enemy", 1, true)
            or lowerText:find("gang", 1, true)
        local hasKill = lowerText:find("kill", 1, true)
            or lowerText:find("defeat", 1, true)
            or lowerText:find("slain", 1, true)
        if hasMob and hasKill then score = math.max(score, 95) end
    end

    if normalized:find("leaderstats", 1, true)
        or normalized:find("playerdata", 1, true)
        or normalized:find("currency", 1, true)
        or normalized:find("balance", 1, true)
        or normalized:find("counter", 1, true) then
        score += 18
    end

    if sourceKind == "VALUE" then
        score += 28
    elseif sourceKind == "ATTRIBUTE" then
        score += 22
    elseif sourceKind == "GUI" then
        score += 8
    end
    return score
end

local function readOverviewCounterValue(metricKey)
    local player = RYU_STATE.player
    if not player then return nil end

    local bestValue, bestScore = nil, 0
    local function consider(identity, value, sourceKind, textValue)
        if value == nil then return end
        local numericValue = tonumber(value)
        if numericValue == nil then numericValue = parseStatNumber(value) end
        if numericValue == nil then return end
        local score = getOverviewCounterScore(identity, metricKey, textValue, sourceKind)
        if score > bestScore or (score == bestScore and bestValue ~= nil and numericValue > bestValue) then
            bestValue = numericValue
            bestScore = score
        end
    end

    -- Scan all player-owned value objects, but rank exact balance/counter names
    -- above reward, multiplier, drop and notification values.
    local playerDescendants = RYU_STATE.getCachedDescendants(player, 0.6) or {}
    for _, object in ipairs(playerDescendants) do
        if object:IsA("IntValue") or object:IsA("NumberValue") or object:IsA("StringValue") then
            local fullName = object.Name
            pcall(function() fullName = object:GetFullName() end)
            consider(fullName .. " " .. object.Name, readValueObject(object), "VALUE")
        end
    end

    for attributeName, attributeValue in pairs(player:GetAttributes()) do
        consider(attributeName, attributeValue, "ATTRIBUTE")
    end

    -- UI fallback catches game-owned currency labels such as the Exclusive Shop
    -- balance even when the backing value is not replicated under LocalPlayer.
    local playerGui = player:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        local descendants = RYU_STATE.getCachedDescendants(playerGui, 0.5) or {}
        for _, object in ipairs(descendants) do
            if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                if not (RYU_STATE.gui and object:IsDescendantOf(RYU_STATE.gui))
                    and not (RYU_STATE.blackoutGui and object:IsDescendantOf(RYU_STATE.blackoutGui)) then
                    local fullName = object.Name
                    pcall(function() fullName = object:GetFullName() end)
                    local labelText = tostring(object.Text or "")
                    local identity = fullName .. " " .. object.Name
                    local numberToken = labelText:match("([%d][%d%.,]*%s*[A-Za-z]*)")
                    local value = numberToken and parseStatNumber(numberToken) or nil
                    consider(identity, value, "GUI", labelText)
                end
            end
        end
    end

    if bestScore <= 0 then return nil end
    return bestValue
end

-- Mobs Killed is a fresh Overview session counter, not the game's lifetime total.
-- It starts at zero each time the Overview is activated and stops while disabled.
RYU_STATE.overviewSessionMobKills = 0
RYU_STATE.overviewMobCounterActive = false
RYU_STATE.environment.RYU_OverviewSessionMobKills = 0

local function renderOverviewMobKills()
    local valueLabel = RYU_STATE.statValueLabels and RYU_STATE.statValueLabels.MOBS_KILLED
    if not valueLabel or not valueLabel.Parent then return end

    valueLabel.Text = tostring(math.max(0, math.floor(tonumber(RYU_STATE.overviewSessionMobKills) or 0)))
    if RYU_STATE.dashboardMobsMetaLabel then
        RYU_STATE.dashboardMobsMetaLabel.Text = RYU_STATE.overviewMobCounterActive
            and "COUNTING SINCE OVERVIEW ACTIVATED"
            or "ACTIVATE OVERVIEW TO TRACK"
    end
end

local function isOverviewLocalKill(entry, humanoid)
    local player = RYU_STATE.player
    local model = entry and entry.Model
    local containers = {humanoid, model}

    for _, container in ipairs(containers) do
        if container then
            for _, tagName in ipairs({"creator", "Creator", "Killer", "LastAttacker", "lastHitBy"}) do
                local tag = container:FindFirstChild(tagName, true)
                if tag and tag:IsA("ObjectValue") and tag.Value == player then
                    return true
                elseif tag and tag:IsA("StringValue")
                    and (tag.Value == player.Name or tag.Value == tostring(player.UserId)) then
                    return true
                end
            end
            for _, attributeName in ipairs({"CreatorUserId", "creatorUserId", "LastHitByUserId", "lastHitByUserId"}) do
                local userId = tonumber(container:GetAttribute(attributeName))
                if userId == player.UserId then return true end
            end
        end
    end

    return entry
        and entry.AutoHuntTracking == true
        and (tonumber(entry.AutoHuntHitCount) or 0) > 0
end

local function bindOverviewNpcEntry(entry)
    if not RYU_STATE.overviewMobCounterActive or type(entry) ~= "table" then return end

    local humanoid = entry.Humanoid
    if not humanoid or not humanoid.Parent or humanoid.Health <= 0 then return end
    if entry.OverviewDeathBound and entry.OverviewDeathHumanoid == humanoid then return end

    if entry.OverviewDeathConnection then
        pcall(function() entry.OverviewDeathConnection:Disconnect() end)
        entry.OverviewDeathConnection = nil
    end

    local ok, connection = pcall(function()
        return humanoid.Died:Connect(function()
            if RYU_STATE.cleaned or not RYU_STATE.overviewMobCounterActive
                or entry.OverviewKillCounted then
                return
            end
            if not isOverviewLocalKill(entry, humanoid) then return end

            entry.OverviewKillCounted = true
            RYU_STATE.overviewSessionMobKills = (tonumber(RYU_STATE.overviewSessionMobKills) or 0) + 1
            RYU_STATE.environment.RYU_OverviewSessionMobKills = RYU_STATE.overviewSessionMobKills
            renderOverviewMobKills()
        end)
    end)

    if ok and connection then
        entry.OverviewDeathBound = true
        entry.OverviewDeathHumanoid = humanoid
        entry.OverviewDeathConnection = connection
        keepConnection(connection)
    end
end

RYU_STATE.bindOverviewNpcEntry = bindOverviewNpcEntry

local function bindOverviewNpcDeathCounters()
    local hunt = RYU_STATE.HUNT
    if not hunt or type(hunt.Cache) ~= "table" then return end

    for _, entry in ipairs(hunt.Cache) do
        bindOverviewNpcEntry(entry)
    end
end

RYU_STATE.setOverviewMobCounterActive = function(active)
    active = active == true
    RYU_STATE.overviewMobCounterActive = active

    if active then
        RYU_STATE.overviewSessionMobKills = 0
        RYU_STATE.environment.RYU_OverviewSessionMobKills = 0

        local hunt = RYU_STATE.HUNT
        if hunt and type(hunt.Cache) == "table" then
            for _, entry in ipairs(hunt.Cache) do
                entry.OverviewKillCounted = false
                bindOverviewNpcEntry(entry)
            end
        end
    end

    renderOverviewMobKills()
end

-- A saved Black Screen/Overview setting is already active before this block
-- is declared, so initialize its fresh counter here once during startup.
if RYU_STATE.blackoutDebloatEnabled then
    RYU_STATE.setOverviewMobCounterActive(true)
end

-- Bind new cache entries immediately while Overview is active; this small
-- fallback also catches entries that were updated without a new workspace event.
task.spawn(function()
    while not RYU_STATE.cleaned do
        if RYU_STATE.overviewMobCounterActive
            and RYU_STATE.blackoutDebloatEnabled
            and RYU_STATE.homePage and RYU_STATE.homePage.Visible then
            bindOverviewNpcDeathCounters()
        end
        task.wait(0.35)
    end
end)

RYU_STATE.overviewShardCheckInterval = 300
RYU_STATE.overviewShardNextCheckAt = 0
RYU_STATE.overviewShardValue = nil
RYU_STATE.overviewShardLastReadAt = nil

local function updateOverviewShardCountdown(now)
    local label = RYU_STATE.dashboardShardCheckLabel
    if not label or not label.Parent then return end
    local remaining = math.max(0, math.ceil((RYU_STATE.overviewShardNextCheckAt or now) - now))
    label.Text = string.format("NEXT CHECK: %d:%02d", math.floor(remaining / 60), remaining % 60)
end

local function getOverviewDoingNow()
    local hunt = RYU_STATE.HUNT
    if RYU_STATE.pendingReturn then
        return "RESPAWN • VOLTANDO PARA A POSICAO SALVA"
    elseif RYU_STATE.chainRunBusy then
        return "AUTO AREA BT • CHAIN " .. tostring(RYU_STATE.CHAIN_ROMANS[RYU_STATE.selectedChainLevel] or "I") .. " • SELECIONANDO"
    elseif RYU_STATE.questInteractionBusy then
        return "SATH • INTERAGINDO COM O NPC DA QUEST"
    elseif hunt and hunt.Enabled == true then
        local selectedTier = math.clamp(math.floor(tonumber(hunt.SelectedTier) or 5), 4, 10)
        local profile = RYU_STATE.HUNT_TIER_OPTIONS and RYU_STATE.HUNT_TIER_OPTIONS[selectedTier]
        local status = tostring(hunt.Status or "INICIANDO")
        if status == "" or status == "IDLE" then status = "PROCURANDO NPC / AGUARDANDO R" end
        local parts = {
            "AUTO HUNT • " .. tostring(profile and profile.Name or ("TIER " .. selectedTier)),
            status,
        }
        if hunt.BringNpcEnabled then
            table.insert(parts, "BRING NPC • " .. tostring(tonumber(hunt.LastBringCount) or 0) .. " PUXADOS")
        end
        if RYU_STATE.autoDumbbellEnabled then
            table.insert(parts, "DUMBBELL ON")
        end
        return table.concat(parts, " • ")
    elseif RYU_STATE.autoAreaFSEnabled then
        return "AUTO AREA FS • TREINANDO FIST STRENGTH"
            .. (RYU_STATE.autoDumbbellEnabled and " • DUMBBELL: " .. tostring(RYU_STATE.dumbbellStatusText or "ATIVO") or "")
    elseif RYU_STATE.autoAreaPsyEnabled then
        return "AUTO AREA PSY • MEDITATE / PSYCHIC TRAINING"
    elseif RYU_STATE.autoAreaBTEnabled then
        return "AUTO AREA BT • BODY TOUGHNESS TRAINING"
    elseif RYU_STATE.questActionBusy then
        return "AUTO QUEST • " .. tostring(RYU_STATE.questStatusLabel and RYU_STATE.questStatusLabel.Text or "EXECUTANDO OBJETIVO")
    elseif RYU_STATE.autoQuestEnabled then
        return tostring(RYU_STATE.questStatusLabel and RYU_STATE.questStatusLabel.Text or "AUTO QUEST • MONITORANDO OBJETIVOS")
    elseif RYU_STATE.autoClaimBusy then
        return "AUTO CLAIM • COLETANDO RECOMPENSA"
    elseif RYU_STATE.autoClaimQuestsEnabled then
        return "AUTO CLAIM • MONITORANDO DAILY / WEEKLY"
    elseif RYU_STATE.autoDumbbellEnabled then
        return "AUTO DUMBBELL • " .. tostring(RYU_STATE.dumbbellStatusText or "LENDO FS / PESO")
    elseif RYU_STATE.autoInvisibleEnabled then
        return "AUTO INVISIBLE • AGUARDANDO JANELA DE ATIVACAO"
    elseif RYU_STATE.antiAfkEnabled or RYU_STATE.enabled or RYU_STATE.autoReconnectEnabled then
        local tasks = {}
        if RYU_STATE.antiAfkEnabled then table.insert(tasks, "ANTI-AFK") end
        if RYU_STATE.enabled then table.insert(tasks, "AUTO RESPAWN") end
        if RYU_STATE.autoReconnectEnabled then table.insert(tasks, "AUTO RECONNECT") end
        return "BACKGROUND • " .. table.concat(tasks, " + ")
    end
    return "IDLE • NOTHING QUEUED"
end

local function recordDashboardRate(key, value, now)
    value = tonumber(value)
    if not value then return nil end

    local sample = RYU_STATE.dashboardRateSamples[key]
    if not sample then
        RYU_STATE.dashboardRateSamples[key] = {Value = value, At = now, Rate = nil}
        return nil
    end

    local elapsed = now - sample.At
    if elapsed >= 2 then
        if value < sample.Value then
            sample.Rate = nil
        elseif value > sample.Value then
            local observedRate = (value - sample.Value) / elapsed
            sample.Rate = sample.Rate and (sample.Rate * 0.65 + observedRate * 0.35) or observedRate
        end
        sample.Value = value
        sample.At = now
    end

    return sample.Rate
end

local function formatOverviewEta(seconds)
    seconds = math.max(0, math.ceil(seconds or 0))
    if seconds >= 86400 then
        local days = math.floor(seconds / 86400)
        local hours = math.floor((seconds % 86400) / 3600)
        return string.format("%dd %dh", days, hours)
    elseif seconds >= 3600 then
        local hours = math.floor(seconds / 3600)
        local minutes = math.floor((seconds % 3600) / 60)
        return string.format("%dh %dm", hours, minutes)
    elseif seconds >= 60 then
        local minutes = math.floor(seconds / 60)
        local remainder = seconds % 60
        return string.format("%dm %ds", minutes, remainder)
    end
    return "<1m"
end

local function getOverviewQuestTier()
    local mainQuest = RYU_STATE.MAIN_QUEST
    if not mainQuest then return nil end

    local visibleTier = nil
    if type(mainQuest.ReadTierHint) == "function" then
        local ok, value = pcall(mainQuest.ReadTierHint)
        if ok then visibleTier = tonumber(value) end
    end
    local tier = visibleTier or tonumber(mainQuest.ActiveTier)
    if not tier and (tonumber(mainQuest.LastClaimedTier) or 0) > 0 then
        tier = (tonumber(mainQuest.LastClaimedTier) or 0) + 1
    end
    if not tier then return nil end
    return math.clamp(math.floor(tier), 1, 31)
end

local function estimateOverviewQuestEta(now)
    local mainQuest = RYU_STATE.MAIN_QUEST
    local tierNumber = getOverviewQuestTier()
    if not mainQuest or not tierNumber then return "AGUARDANDO DADOS" end
    if tierNumber > 30 then return "COMPLETE" end

    local tierData = RYU_STATE.MAIN_QUEST_CATALOG and RYU_STATE.MAIN_QUEST_CATALOG[tierNumber]
    if not tierData then return "AGUARDANDO DADOS" end

    local longestSeconds = 0
    local hasRemaining = false
    local hasUnknownRate = false

    for _, taskData in ipairs(tierData.Tasks) do
        local currentValue, goalValue, rateKey
        if taskData.Stat == "KILL" then
            if type(mainQuest.ReadKillProgress) == "function" then
                local ok, progress, goal = pcall(mainQuest.ReadKillProgress, taskData.Target, taskData.Goal)
                if ok then
                    currentValue = tonumber(progress)
                    goalValue = tonumber(goal) or tonumber(taskData.Goal)
                end
            end
            rateKey = "KILL_" .. normalizeOverviewCounterName(taskData.Target)
            if currentValue ~= nil then
                recordDashboardRate(rateKey, currentValue, now)
            end
        else
            currentValue = tonumber(readPlayerStatValue(taskData.Stat)) or 0
            goalValue = tonumber(taskData.Goal)
            rateKey = taskData.Stat
        end

        if goalValue and currentValue ~= nil and currentValue < goalValue then
            hasRemaining = true
            local remaining = goalValue - currentValue
            local sample = RYU_STATE.dashboardRateSamples[rateKey]
            local rate = sample and sample.Rate
            if rate and rate > 0 then
                longestSeconds = math.max(longestSeconds, remaining / rate)
            else
                hasUnknownRate = true
            end
        elseif currentValue == nil then
            hasRemaining = true
            hasUnknownRate = true
        end
    end

    if not hasRemaining then return "READY TO CLAIM" end
    if hasUnknownRate then return "CALCULANDO" end
    return formatOverviewEta(longestSeconds)
end

RYU_STATE.refreshDashboard = function()
    if RYU_STATE.cleaned
        or not RYU_STATE.blackoutDebloatEnabled
        or not RYU_STATE.homePage
        or not RYU_STATE.homePage.Visible then
        return
    end

    local now = os.clock()
    local dashboardValues = {}
    for _, statKey in ipairs(RYU_STATE.dashboardStatKeys) do
        local value = readPlayerStatValue(statKey)
        dashboardValues[statKey] = value
        recordDashboardRate(statKey, value, now)
        local target = RYU_STATE.statValueLabels[statKey]
        if target and target.Parent then
            target.Text = formatOverviewStatNumber(value)
        end
    end

    -- Shards: read once every five minutes and keep the last confirmed balance between checks.
    if now >= (RYU_STATE.overviewShardNextCheckAt or 0) then
        local shardValue = readOverviewCounterValue("SHARDS")
        if shardValue ~= nil then
            RYU_STATE.overviewShardValue = shardValue
        end
        RYU_STATE.overviewShardLastReadAt = now
        RYU_STATE.overviewShardNextCheckAt = now + RYU_STATE.overviewShardCheckInterval
    end
    if RYU_STATE.statValueLabels.SHARDS then
        RYU_STATE.statValueLabels.SHARDS.Text = RYU_STATE.overviewShardValue ~= nil
            and formatStatNumber(RYU_STATE.overviewShardValue) or "UNAVAILABLE"
    end
    updateOverviewShardCountdown(now)

    -- Only count deaths observed after Overview activation; never import a game lifetime total.
    bindOverviewNpcDeathCounters()
    renderOverviewMobKills()

    local btValue = dashboardValues.BT or 0
    local fsValue = dashboardValues.FS
    local psyValue = dashboardValues.PSY or 0

    local btAreas, btAreaMode, btChainLevel = RYU_STATE.SMART_TRAINING.GetActiveBodyAreaList(btValue)
    local btIndex = getBestUnlockedAreaIndex(btValue, btAreas, "BT")
    local btCurrent = btIndex > 0 and btAreas[btIndex] or nil
    local btNext = btAreas[btIndex + 1]
    local btCurrentGate = btCurrent and getAreaEntryRequirement("BT", btCurrent) or 0
    local btNextGate, btNextLabel, btNextEquipLabel

    if btNext then
        btNextGate = getAreaEntryRequirement("BT", btNext)
        btNextLabel = btNext.Name
    else
        local nextChainLevel = btChainLevel and (btChainLevel < 4 and btChainLevel + 1 or nil)
            or (btAreaMode == "NORMAL" and 1 or nil)
        local nextChainAreas = nextChainLevel and RYU_STATE.CHAIN_BODY_AREAS[nextChainLevel]
        local nextChainArea = nextChainAreas and nextChainAreas[1]
        if nextChainArea then
            btNextGate = getAreaEntryRequirement("BT", nextChainArea)
            btNextLabel = "CHAIN " .. (RYU_STATE.CHAIN_ROMANS[nextChainLevel] or tostring(nextChainLevel))
                .. " • " .. nextChainArea.Name
            local equipGate = RYU_STATE.SMART_TRAINING.ChainCanEquipRequirements[nextChainLevel]
            if equipGate then btNextEquipLabel = " • EQUIPAR " .. formatStatNumber(equipGate) end
        end
    end

    local btModeLabel = btChainLevel
        and ("CHAIN " .. (RYU_STATE.CHAIN_ROMANS[btChainLevel] or tostring(btChainLevel)))
        or "BT NORMAL"
    if btNextGate then
        local span = math.max(1, btNextGate - btCurrentGate)
        local ratio = math.clamp((btValue - btCurrentGate) / span, 0, 1)
        RYU_STATE.BTProgressFill.Size = UDim2.new(ratio, 0, 1, 0)
        RYU_STATE.areaBTStatusLabel.Text = "ATUAL: " .. btModeLabel .. " • "
            .. tostring(btCurrent and btCurrent.Name or "AGUARDANDO PRIMEIRA AREA")
            .. " • BT " .. formatOverviewStatNumber(btValue)
            .. " • PROX: " .. tostring(btNextLabel)
            .. " @ " .. formatOverviewStatNumber(btNextGate)
            .. tostring(btNextEquipLabel or "")
            .. " • FALTAM " .. formatOverviewStatNumber(math.max(0, btNextGate - btValue))
    else
        RYU_STATE.BTProgressFill.Size = UDim2.new(1, 0, 1, 0)
        RYU_STATE.areaBTStatusLabel.Text = "ATUAL: " .. btModeLabel .. " • "
            .. tostring(btCurrent and btCurrent.Name or "AREA NAO LIBERADA")
            .. " • BT " .. formatOverviewStatNumber(btValue) .. " • ULTIMA AREA"
    end

    local psyIndex = getBestUnlockedAreaIndex(psyValue, RYU_STATE.PSY_AREAS, "PSY")
    local psyCurrent = RYU_STATE.PSY_AREAS[psyIndex]
    local psyNext = RYU_STATE.PSY_AREAS[psyIndex + 1]
    if psyNext then
        local psyNextRequirement = getAreaEntryRequirement("PSY", psyNext)
        local ratio = psyNextRequirement > 0 and math.clamp(psyValue / psyNextRequirement, 0, 1) or 0
        RYU_STATE.PSYProgressFill.Size = UDim2.new(ratio, 0, 1, 0)
        RYU_STATE.areaPsyStatusLabel.Text = "ATUAL: " .. tostring(psyCurrent and psyCurrent.Name or "PSY")
            .. " • " .. formatOverviewStatNumber(psyValue)
            .. " • PROX: " .. tostring(psyNext.Name)
            .. " (" .. formatOverviewStatNumber(psyNextRequirement) .. ")"
    else
        RYU_STATE.PSYProgressFill.Size = UDim2.new(1, 0, 1, 0)
        RYU_STATE.areaPsyStatusLabel.Text = "PSY " .. formatOverviewStatNumber(psyValue) .. " • ULTIMA AREA DESBLOQUEADA"
    end

    -- Dumbbell progression: show the next eligible Weight I-VII and the exact FS gap.
    if RYU_STATE.dashboardFSStatusLabel and RYU_STATE.FSProgressFill then
        if fsValue == nil then
            RYU_STATE.dashboardFSStatusLabel.Text = "FS: DADO INDISPONIVEL • NAO FOI POSSIVEL LER FIST STRENGTH"
            RYU_STATE.FSProgressFill.Size = UDim2.new(0, 0, 1, 0)
        else
            local currentRank = 0
            for rank, item in ipairs(overviewDumbbellRequirements) do
                if fsValue >= item.Requirement then
                    currentRank = rank
                else
                    break
                end
            end

            local nextItem = overviewDumbbellRequirements[currentRank + 1]
            if nextItem then
                local remaining = math.max(0, nextItem.Requirement - fsValue)
                local ratio = math.clamp(fsValue / nextItem.Requirement, 0, 1)
                RYU_STATE.FSProgressFill.Size = UDim2.new(ratio, 0, 1, 0)
                local currentText = currentRank > 0
                    and ("WEIGHT " .. overviewDumbbellRequirements[currentRank].Name .. " LIBERADO")
                    or "NENHUM WEIGHT LIBERADO"
                RYU_STATE.dashboardFSStatusLabel.Text = currentText
                    .. " • PROXIMO: WEIGHT " .. nextItem.Name
                    .. " (" .. formatOverviewStatNumber(nextItem.Requirement) .. ")"
                    .. " • FALTAM " .. formatOverviewStatNumber(remaining)
                    .. " • AUTO DUMBBELL " .. (RYU_STATE.autoDumbbellEnabled and "ON" or "OFF")
            else
                RYU_STATE.FSProgressFill.Size = UDim2.new(1, 0, 1, 0)
                RYU_STATE.dashboardFSStatusLabel.Text = "WEIGHT VII LIBERADO • ULTIMO PESO"
                    .. " • FS " .. formatOverviewStatNumber(fsValue)
                    .. " • AUTO DUMBBELL " .. (RYU_STATE.autoDumbbellEnabled and "ON" or "OFF")
            end
        end
    end

    if RYU_STATE.dashboardTaskLabel and RYU_STATE.dashboardTaskLabel.Parent then
        RYU_STATE.dashboardTaskLabel.Text = getOverviewDoingNow()
    end

    local activeChainForHud = btChainLevel or RYU_STATE.selectedChainLevel
    local roman = (RYU_STATE.CHAIN_ROMANS or {"I", "II", "III", "IV"})[activeChainForHud] or "I"
    if RYU_STATE.dashboardChainLabel and RYU_STATE.dashboardChainLabel.Parent then
        local chainState
        if not RYU_STATE.autoAreaBTEnabled then
            chainState = "AUTO AREA BT OFF"
        elseif btChainLevel then
            chainState = RYU_STATE.autoChainReadyCharacter == RYU_STATE.player.Character
                and RYU_STATE.autoChainReadyLevel == btChainLevel and "EQUIPPED" or "SELECTING"
        else
            chainState = "BT NORMAL • CHAIN I QUANDO LIBERAR"
        end
        RYU_STATE.dashboardChainLabel.Text = "AUTO AREA BT • " .. roman .. " • " .. chainState
    end

    local questTier = getOverviewQuestTier()
    if RYU_STATE.dashboardQuestLabel and RYU_STATE.dashboardQuestLabel.Parent then
        local questTitle = RYU_STATE.activeQuestSummary
            or (questTier and ("MAIN QUEST • TIER " .. tostring(questTier)) or "MAIN QUEST • WAITING")
        local claimState = RYU_STATE.autoClaimQuestsEnabled and "CLAIMS ON" or "CLAIMS OFF"
        RYU_STATE.dashboardQuestLabel.Text = tostring(questTitle) .. " • " .. claimState
    end
    if RYU_STATE.dashboardActiveObjectiveLabel and RYU_STATE.dashboardActiveObjectiveLabel.Parent then
        local progressSummary = RYU_STATE.activeQuestProgressSummary
        local completionSummary = RYU_STATE.activeQuestCompletionSummary
        local detail = progressSummary and progressSummary ~= "" and progressSummary
            or completionSummary or "AGUARDANDO LEITURA DOS OBJETIVOS"
        if #detail > 170 then detail = detail:sub(1, 167) .. "..." end
        RYU_STATE.dashboardActiveObjectiveLabel.Text = tostring(detail)
    end
    if RYU_STATE.dashboardQuestEtaLabel and RYU_STATE.dashboardQuestEtaLabel.Parent then
        RYU_STATE.dashboardQuestEtaLabel.Text = "TIME TO FINISH • " .. estimateOverviewQuestEta(now)
    end
end
task.spawn(function()
    while not RYU_STATE.cleaned do
        if RYU_STATE.blackoutDebloatEnabled and RYU_STATE.homePage and RYU_STATE.homePage.Visible then
            updateOverviewShardCountdown(os.clock())
        end
        task.wait(1.0)
    end
end)

task.spawn(function()
    while not RYU_STATE.cleaned do
        local ok, err = pcall(RYU_STATE.refreshDashboard)
        if not ok then
            warn("[RYU] Dashboard refresh error:", err)
        end
        task.wait(RYU_STATE.CONFIG.DASHBOARD_REFRESH_INTERVAL)
    end
end)

--// =====================================================================
--// INITIALIZATION
--// =====================================================================

if RYU_STATE.autoHuntEnabled then
    disableCompetingAutomationForHunt()
    RYU_STATE.HUNT.Enabled = true
    RYU_STATE.huntDamageTestEnabled = false
    RYU_STATE.HUNT.DamageTest = false
    RYU_STATE.HUNT.NextScanAt = 0
    saveSettings()
end

updateAllToggles()

if RYU_STATE.savedSettings then
    print("[RYU] Configuracoes anteriores restauradas.")
else
    print("[RYU] Nenhuma configuracao salva; usando valores iniciais.")
end

print("================================")
print("[RYU] PERFORMANCE HUB v21.30 CARREGADO")
print("[RYU] Auto Quest:", RYU_STATE.autoQuestEnabled)
print("[RYU] Auto Claim Quests:", RYU_STATE.autoClaimQuestsEnabled)
print("[RYU] Auto Hunt (R only):", RYU_STATE.autoHuntEnabled)
print("[RYU] Auto Hunt HUD: runtime HUNT.Enabled + selected profile; Auto R reflects FixedRAutoFire.")
print("[RYU] Auto Dumbbell v21.21 (slot 6 stays equipped; FS check every 300s):", RYU_STATE.autoDumbbellEnabled)
print("[RYU] Dumbbell selector: Fist Training2/Fist Training EquipTool -> GUI scan/click -> verified slot-6 fallback")
print("[RYU] R Stationary tiers 5-7:", RYU_STATE.HUNT.RStationaryTier5, "| selected:", RYU_STATE.HUNT.SelectedTier)
print("[RYU] Bring NPC:", RYU_STATE.HUNT.BringNpcEnabled, "| only selected:", RYU_STATE.HUNT.BringOnlySelected, "| range: 800 | max: 8 | interval: 0.16s")
print("[RYU] Auto Respawn:", RYU_STATE.enabled)
print("[RYU] Auto Reconnect:", RYU_STATE.autoReconnectEnabled)
print("[RYU] Auto Execute:", RYU_STATE.autoExecuteEnabled, "| Real queue_on_teleport:", type(RYU_STATE.queueOnTeleport) == "function")
print("[RYU] Auto Equip:", RYU_STATE.autoEquipEnabled)
print("[RYU] Auto Area BT owns Auto Chain:", RYU_STATE.autoAreaBTEnabled)
print("[RYU] Auto Area BT:", RYU_STATE.autoAreaBTEnabled)
print("[RYU] Auto Area FS:", RYU_STATE.autoAreaFSEnabled)
print("[RYU] Auto Area PSY:", RYU_STATE.autoAreaPsyEnabled)
print("[RYU] Auto Invisible:", RYU_STATE.autoInvisibleEnabled)
print("[RYU] Anti-AFK v21.30:", RYU_STATE.antiAfkEnabled, "| targeted virtual mouse | watchdog:", RYU_STATE.CONFIG.ANTI_AFK_INTERVAL, "s | background routes enabled")
print("[RYU] Debloat:", RYU_STATE.debloatEnabled)
print("[RYU] Black screen + max debloat:", RYU_STATE.blackoutDebloatEnabled)
print("[RYU] 3D rendering disabled by RYU:", RYU_STATE.renderDisabledByRyu)
print("[RYU] Settings persistence:", RYU_STATE.persistenceStatus)
print("[RYU] Respawn delay: 5 seconds after spawn")
print("[RYU] Position interval: " .. tostring(RYU_STATE.CONFIG.POSITION_INTERVAL) .. " seconds")
print("[RYU] Debloat batch: " .. tostring(RYU_STATE.CONFIG.DEBLOAT_BATCH_SIZE) .. " objects / " .. tostring(RYU_STATE.CONFIG.DEBLOAT_BATCH_PAUSE) .. "s pause")
print("[RYU] UI animation: " .. tostring(1 / RYU_STATE.CONFIG.UI_ANIMATION_INTERVAL) .. " updates/s; 5 ash particles")
print("[RYU] FPS profile: stat memo + GUI tree snapshots + smaller Debloat batches + FS hold cooldown")
print("[RYU] Overview: embedded inside Black Screen; main panel auto-minimizes when enabled")
print("[RYU] Auto Invisible delay: " .. tostring(RYU_STATE.CONFIG.AUTO_INVISIBLE_DELAY) .. " seconds")
print("[RYU] Sequencia Chain: morte -> espera 5s -> retorno a area -> BTWeight -> Chain -> verificacao")
print("[RYU] Chain automatica atual:", ({"I", "II", "III", "IV"})[RYU_STATE.selectedChainLevel])
print("[RYU] Auto Area BT: detecta BT + equipa Chain via BTWeight/HUD + seleciona a melhor area sem tecla")
print("[RYU] Chain: sem tecla 5 e sem Tool:Activate; seleciona via sinal da GUI quando disponivel")
print("[RYU] Auto Quest interval:", RYU_STATE.CONFIG.QUEST_SCAN_INTERVAL)
print("[RYU] Auto Claim interval:", RYU_STATE.CONFIG.AUTO_CLAIM_SCAN_INTERVAL)
print("[RYU] Quest objectives: official 30-tier Main Quest catalog + live player stats; GUI read is limited to current tier hint and kill-progress rows.")
print("[RYU] Quest completion: numeric progress or objective-row completion marker; no ancestor-wide completion inference.")
print("[RYU] NPC Hunt v21.30: fixed Auto Hunt sends verified R first, then ContextAction fallback; Quest Hunt keeps its existing route.")
print("[RYU] Chain areas: exact game requirement; Death Grind is never applied to Chain zones.")
print("[RYU] MS/JF Auto Quest: best eligible weight; W held for movement, five Space taps per JF cycle.")
print("[RYU] Weight menu delay:", RYU_STATE.CONFIG.WEIGHT_MENU_OPEN_DELAY, "timeout:", RYU_STATE.CONFIG.WEIGHT_MENU_TIMEOUT)
print("[RYU] MS/JF anchors: dynamically detected treadmill/trampoline; no guessed coordinates")
print("[RYU] Quest scan interval:", RYU_STATE.CONFIG.QUEST_SCAN_INTERVAL, "seconds")
print("[RYU] Daily/Weekly claim scan interval:", RYU_STATE.CONFIG.AUTO_CLAIM_SCAN_INTERVAL, "seconds")
print("[RYU] Death Grind:", RYU_STATE.SMART_TRAINING.DeathGrindEnabled and "ON (BT area entry gates are enforced)" or "OFF (BT area entry gates are enforced)")
print("[RYU] Quest priority:", RYU_STATE.SMART_TRAINING.QuestPriorityMode)
print("[RYU] Simultaneous BT + PSY:", RYU_STATE.SMART_TRAINING.QuestCombineBtPsyEnabled)
print("[RYU] Central manager: RESPAWN > CHAIN > SATH/QUEST/CLAIM > AREA")
print("[RYU] Body area mode: NORMAL until selected Chain unlock; then selected Chain table")
print("================================")
