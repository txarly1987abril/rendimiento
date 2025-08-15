
RendimientoPerfiles = RendimientoPerfiles or {}
if RendimientoConfig == nil then RendimientoConfig = {} end

-- Addon: Rendimiento
local f = CreateFrame("Frame", "RendimientoFrame", UIParent)
f:SetSize(140, 150)
f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 20, -20)
f:SetBackdrop({bgFile = "Interface/Tooltips/UI-Tooltip-Background", edgeFile = "Interface/Tooltips/UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 12, insets = { left = 2, right = 2, top = 2, bottom = 2 }})
f:SetBackdropColor(0,0,0,0.7)
f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", f.StartMoving)
f:SetScript("OnDragStop", f.StopMovingOrSizing)
f:SetClampedToScreen(true)


local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
title:SetPoint("TOP", f, "TOP", 0, -6)
title:SetText("Rendimiento")

local fpsText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
fpsText:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -24)
fpsText:SetText("FPS: ...")

local msText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
msText:SetPoint("TOPLEFT", fpsText, "BOTTOMLEFT", 0, -2)
msText:SetText("Latencia: ...")



local memText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
memText:SetPoint("TOPLEFT", msText, "BOTTOMLEFT", 0, -2)
memText:SetText("Memoria: ...")

-- Lista de addons y su memoria
local addonLines = {}
local MAX_ADDONS = 8
for i=1, MAX_ADDONS do -- hasta 12 addons visibles
	local line = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	if i == 1 then
		line:SetPoint("TOPLEFT", memText, "BOTTOMLEFT", 0, -2)
	else
		line:SetPoint("TOPLEFT", addonLines[i-1], "BOTTOMLEFT", 0, 0)
	end
	line:SetText("")
	addonLines[i] = line
end

local minBtn = CreateFrame("Button", nil, f)
minBtn:SetSize(18, 18)
minBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -2, -2)
minBtn:SetFrameStrata("DIALOG")
minBtn:Show()
-- Icono de minimizar/restaurar
minBtn.icon = minBtn:CreateTexture(nil, "ARTWORK")
minBtn.icon:SetAllPoints()
minBtn.icon:SetTexture("Interface/Buttons/UI-Panel-MinimizeButton-Up")
minBtn.state = "min"
-- Crear un FontString especial para el modo minimizado
local miniInfoText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
miniInfoText:SetPoint("CENTER", f, "CENTER", 0, 0)
miniInfoText:SetText("")
miniInfoText:Hide()
-- Función para cambiar el estado minimizado y guardar config

local function SetMinimizedState(minimized)
    if minimized then
        -- Minimizar
        for _, line in ipairs(addonLines) do if line and line.Hide then line:Hide() end end
        if memText and memText.Hide then memText:Hide() end
        if title and title.Hide then title:Hide() end
        if fpsText and fpsText.Hide then fpsText:Hide() end
        if msText and msText.Hide then msText:Hide() end
        miniInfoText:Show()
        minBtn.icon:SetTexture("Interface/Buttons/UI-Panel-ExpandButton-Up")
        f:SetHeight(32)
        f:SetWidth(180)
        minBtn:ClearAllPoints()
        minBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -2, -2)
        f.minimized = true
    else
        -- Restaurar
        for _, line in ipairs(addonLines) do if line and line.Show then line:Show() end end
        if memText and memText.Show then memText:Show() end
        if fpsText and fpsText.Show then fpsText:Show() end
        if msText and msText.Show then msText:Show() end
        if title and title.Show then title:Show() end
        miniInfoText:Hide()
        fpsText:ClearAllPoints()
        msText:ClearAllPoints()
        fpsText:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -24)
        msText:SetPoint("TOPLEFT", fpsText, "BOTTOMLEFT", 0, -2)
        minBtn.icon:SetTexture("Interface/Buttons/UI-Panel-MinimizeButton-Up")
        f:SetHeight(160)
        f:SetWidth(140)
        minBtn:ClearAllPoints()
        minBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -2, -2)
        f.minimized = false
    end
    RendimientoConfig.minimized = minimized and true or false
end


minBtn:SetScript("OnClick", function()
    SetMinimizedState(not f.minimized)
end)

-- Restaurar el estado minimizado al cargar el addon (usando evento PLAYER_LOGIN para asegurar SavedVariables)
local frameInit = CreateFrame("Frame")
frameInit:RegisterEvent("PLAYER_LOGIN")
frameInit:SetScript("OnEvent", function()
    if RendimientoConfig and RendimientoConfig.minimized then
        SetMinimizedState(true)
    else
        SetMinimizedState(false)
    end
    f:Show()
end)

local function GetAddonGroup(name)
	-- Agrupa por el prefijo antes de espacio, guion bajo o guion
	local group = string.match(name, "^([%w%d]+)[ _-]?")
	return group or name
end

local function FormatMem(mem)
	if mem > 1024 then
		return string.format("%.2f MB", mem/1024)
	else
		return string.format("%.1f KB", mem)
	end
end

local function TruncateName(name, maxLen)
	if string.len(name) > maxLen then
		return string.sub(name, 1, maxLen-3).."..."
	else
		return name
	end
end

function UpdateInfo()
    -- FPS
    local fps = floor(GetFramerate())
    -- Latencia
    local down, up, home, world = GetNetStats()
    if type(home) ~= "number" then home = 0 end
    if type(world) ~= "number" then world = 0 end
    if type(down) ~= "number" then down = 0 end
    if type(up) ~= "number" then up = 0 end
    if f.minimized then
        if memText and memText.Hide then memText:Hide() end
        for _, line in ipairs(addonLines) do if line and line.Hide then line:Hide() end end
        if fpsText and fpsText.Hide then fpsText:Hide() end
        if msText and msText.Hide then msText:Hide() end
        if title and title.Hide then title:Hide() end
        miniInfoText:Show()
        miniInfoText:SetText(string.format("FPS: %d   Latencia: %d ms", fps, home))
        return
    else
        miniInfoText:Hide()
    end
    fpsText:SetText("FPS: "..fps)
    msText:SetText(string.format("Latencia: %d ms", home))
    -- Si está minimizado, ocultar memText y addonLines y salir
    if f.minimized then
        if memText and memText.Hide then memText:Hide() end
        for _, line in ipairs(addonLines) do if line and line.Hide then line:Hide() end end
        return
    end
    -- Memoria
    UpdateAddOnMemoryUsage()
    local total = 0
    local groupMem = {}
    for i=1, GetNumAddOns() do
        local mem = GetAddOnMemoryUsage(i)
        total = total + mem
        local name, title, enabled = GetAddOnInfo(i)
        if enabled and mem > 0 then
            local group = GetAddonGroup(title or name)
            if not groupMem[group] then groupMem[group] = 0 end
            groupMem[group] = groupMem[group] + mem
        end
    end
    -- Convertir a lista ordenada
    local memList = {}
    for group, mem in pairs(groupMem) do
        table.insert(memList, {name=group, mem=mem})
    end
    table.sort(memList, function(a,b) return a.mem > b.mem end)
    memText:SetText("Memoria: "..FormatMem(total))
    local maxNameLen = 18
    for i=1, #addonLines do
        if memList[i] then
            local safeName = TruncateName(memList[i].name, maxNameLen)
            addonLines[i]:SetText(string.format("%d. %s: %s", i, safeName, FormatMem(memList[i].mem)))
            addonLines[i]:Show()
        else
            addonLines[i]:Hide()
        end
    end
    if #memList > MAX_ADDONS then
        addonLines[MAX_ADDONS]:SetText(string.format("...y %d más grupos", #memList-MAX_ADDONS))
        addonLines[MAX_ADDONS]:Show()
    end
end

-- Asegúrate de que cvarsGraficos sea global y esté definida antes de cualquier uso
g_cvarsGraficos = {
    -- Gráficos
    "farclip",
    "groundEffectDensity",
    "groundEffectDist",
    "environmentDetail",
    "spellEffectLevel",
    "shadowQuality",
    "maxfps",
    "mapShadows",
    "vertexShaders",
    "pixelShaders",
    "M2UseShaders",
    "showfootprints",
    "showfootprintparticles",
    "FootstepSounds",
    "ffxGlow",
    "M2Faster",
    "shadowinstancing",
    "shadowlod",
    "objectFade",
    "timingMethod",
    "ffxSpecial",
    "gxMultisampleQuality",
    "gxFixLag",
    "textureFilteringMode",
    "particleDensity",
    "weatherDensity",
    "ffxDeath",
    "gxResolution",
    "gxTripleBuffer",
    "gxMultisample",
    "gxVSync",
    "baseMip",
    "sunShafts",
    "shadowTextureSize",
    "gxTextureFilteringMode",
    "gxDepthBits",
    "gxFarclip",
    "gxWindow",
    "gxMaximize",
    "gxWindowedMode",
    "gxRefreshRate",
    -- Sonido
    "Sound_OutputQuality",
    "Sound_EnableErrorSpeech",
    "Sound_EnableMusic",
    "Sound_MasterVolume",
    "Sound_SFXVolume",
    "Sound_EnableEmoteSounds",
    "Sound_EnablePetSounds",
    "Sound_EnableSoftwareHRTF",
    "Sound_EnableDSPEffects",
    "Sound_EnableSound",
    "Sound_OutputDriverName",
    "Sound_MusicVolume",
    "Sound_AmbienceVolume"
}

guardarPerfil = function(nombre)
    RendimientoPerfiles = RendimientoPerfiles or {}
    RendimientoPerfiles[nombre] = {}
    for _, cvar in ipairs(g_cvarsGraficos) do
        local valor = GetCVar(cvar)
        if valor ~= nil then
            RendimientoPerfiles[nombre][cvar] = valor
        end
    end
    DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Perfil '"..nombre.."' guardado (todos los parámetros posibles).")
    -- Depuración: mostrar contenido
    local count = 0
    for k, v in pairs(RendimientoPerfiles) do count = count + 1 end
    DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Perfiles guardados: "..count)
end

cargarPerfil = function(nombre)
    RendimientoPerfiles = RendimientoPerfiles or {}
    local perfil = RendimientoPerfiles[nombre]
    if not perfil then
        DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Perfil '"..nombre.."' no existe.")
        -- Depuración: mostrar claves existentes
        local keys = ""
        for k, v in pairs(RendimientoPerfiles) do keys = keys..k.." " end
        DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Perfiles disponibles: "..keys)
        return
    end
    for cvar, valor in pairs(perfil) do
        if valor ~= nil and GetCVar(cvar) ~= nil then
            SetCVar(cvar, valor)
        end
    end
    DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Perfil '"..nombre.."' cargado (todos los parámetros posibles).")
end

listarPerfiles = function()
    local count = 0
    for nombre, _ in pairs(RendimientoPerfiles) do
        DEFAULT_CHAT_FRAME:AddMessage("- "..nombre)
        count = count + 1
    end
    if count == 0 then
        DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] No hay perfiles guardados.")
    end
end

borrarPerfil = function(nombre)
    if RendimientoPerfiles[nombre] then
        RendimientoPerfiles[nombre] = nil
        DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Perfil '"..nombre.."' borrado.")
    else
        DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Perfil '"..nombre.."' no existe.")
    end
end

f:SetScript("OnUpdate", function(self, elapsed)
	self.t = (self.t or 0) + elapsed
	if self.t > 1 then
		UpdateInfo()
		self.t = 0
	end
end)
-- Asegurar que el comando /rendimiento maxfps muestre el valor actual si no se le pasa argumento, y lo cambie si se le pasa un número.
SLASH_RENDIMIENTO1 = "/rendimiento"
SlashCmdList["RENDIMIENTO"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "addons" then
        UpdateAddOnMemoryUsage()
        local groupMem = {}
        for i=1, GetNumAddOns() do
            local mem = GetAddOnMemoryUsage(i)
            local name, title, enabled = GetAddOnInfo(i)
            if enabled and mem > 0 then
                local group = GetAddonGroup(title or name)
                if not groupMem[group] then groupMem[group] = 0 end
                groupMem[group] = groupMem[group] + mem
            end
        end
        local memList = {}
        for group, mem in pairs(groupMem) do
            table.insert(memList, {name=group, mem=mem})
        end
        table.sort(memList, function(a,b) return a.mem > b.mem end)
        DEFAULT_CHAT_FRAME:AddMessage("Consumo de memoria por grupo de addons:")
        for i, addon in ipairs(memList) do
            DEFAULT_CHAT_FRAME:AddMessage(string.format("%d. %s: %.2f KB", i, addon.name, addon.mem))
        end
    elseif msg == "limpiar" then
        collectgarbage("collect")
        DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Memoria Lua liberada.")
    elseif msg == "graficosbajos" then
        if not g_cvarsGraficos or type(g_cvarsGraficos) ~= "table" then
            DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Error interno: cvarsGraficos no está definida.")
            return
        end
        local bajos = {
            farclip = 177,
            groundEffectDensity = 16,
            groundEffectDist = 0,
            environmentDetail = 50,
            spellEffectLevel = 0,
            shadowQuality = 0,
            maxfps = 60,
            mapShadows = 0,
            vertexShaders = 0,
            pixelShaders = 0,
            M2UseShaders = 0,
            showfootprints = 0,
            showfootprintparticles = 0,
            FootstepSounds = 0,
            ffxGlow = 0,
            M2Faster = 3,
            shadowinstancing = 0,
            shadowlod = 0,
            objectFade = 0,
            timingMethod = 2,
            ffxSpecial = 0,
            gxMultisampleQuality = 0,
            gxFixLag = 0,
            textureFilteringMode = 0,
            particleDensity = 0,
            weatherDensity = 0,
            ffxDeath = 0,
            gxResolution = "1024x768",
            gxTripleBuffer = 0,
            gxMultisample = 1,
            gxVSync = 0,
            baseMip = 1,
            sunShafts = 0,
            shadowTextureSize = 512,
            gxTextureFilteringMode = 0,
            gxDepthBits = 16,
            gxFarclip = 177,
            gxWindow = 1,
            gxMaximize = 0,
            gxWindowedMode = 1,
            gxRefreshRate = 60,
            Sound_OutputQuality = 0,
            Sound_EnableErrorSpeech = 0,
            Sound_EnableMusic = 0,
            Sound_MasterVolume = 0.2,
            Sound_SFXVolume = 0.2,
            Sound_EnableEmoteSounds = 0,
            Sound_EnablePetSounds = 0,
            Sound_EnableSoftwareHRTF = 0,
            Sound_EnableDSPEffects = 0,
            Sound_EnableSound = 1,
            Sound_OutputDriverName = "",
            Sound_MusicVolume = 0,
            Sound_AmbienceVolume = 0,
            gxFixLag = 0,
        }
        for _, cvar in ipairs(g_cvarsGraficos) do
            local valor = bajos[cvar]
            if valor ~= nil and GetCVar(cvar) ~= nil then
                SetCVar(cvar, valor)
            end
        end
        DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Gráficos ajustados a bajo (todos los parámetros posibles).")
    elseif msg == "graficosaltos" then
        if not g_cvarsGraficos or type(g_cvarsGraficos) ~= "table" then
            DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Error interno: cvarsGraficos no está definida.")
            return
        end
        local altos = {
            farclip = 1277,
            groundEffectDensity = 64,
            groundEffectDist = 140,
            environmentDetail = 150,
            spellEffectLevel = 9,
            shadowQuality = 3,
            maxfps = 60,
            mapShadows = 1,
            vertexShaders = 1,
            pixelShaders = 1,
            M2UseShaders = 1,
            showfootprints = 1,
            showfootprintparticles = 1,
            FootstepSounds = 1,
            ffxGlow = 1,
            M2Faster = 0,
            shadowinstancing = 1,
            shadowlod = 1,
            objectFade = 1,
            timingMethod = 1,
            ffxSpecial = 1,
            gxMultisampleQuality = 3,
            gxFixLag = 1,
            textureFilteringMode = 1,
            particleDensity = 1,
            weatherDensity = 3,
            ffxDeath = 1,
            gxResolution = "1920x1080",
            gxTripleBuffer = 1,
            gxMultisample = 8,
            gxVSync = 1,
            baseMip = 0,
            sunShafts = 1,
            shadowTextureSize = 2048,
            gxTextureFilteringMode = 4,
            gxDepthBits = 24,
            gxFarclip = 1277,
            gxWindow = 0,
            gxMaximize = 1,
            gxWindowedMode = 0,
            gxRefreshRate = 144,
            Sound_OutputQuality = 2,
            Sound_EnableErrorSpeech = 1,
            Sound_EnableMusic = 1,
            Sound_MasterVolume = 1,
            Sound_SFXVolume = 1,
            Sound_EnableEmoteSounds = 1,
            Sound_EnablePetSounds = 1,
            Sound_EnableSoftwareHRTF = 1,
            Sound_EnableDSPEffects = 1,
            Sound_EnableSound = 1,
            Sound_OutputDriverName = "",
            Sound_MusicVolume = 1,
            Sound_AmbienceVolume = 1,
            gxFixLag = 1,
        }
        for _, cvar in ipairs(g_cvarsGraficos) do
            local valor = altos[cvar]
            if valor ~= nil and GetCVar(cvar) ~= nil then
                SetCVar(cvar, valor)
            end
        end
        DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Gráficos ajustados a alto (todos los parámetros posibles).")
    elseif msg == "resetconfig" then
        local reset = {
            farclip = 507,
            groundEffectDensity = 24,
            groundEffectDist = 70,
            environmentDetail = 75,
            spellEffectLevel = 5,
            shadowQuality = 1,
            maxfps = 60,
            mapShadows = 1,
            vertexShaders = 1,
            pixelShaders = 1,
            M2UseShaders = 1,
            showfootprints = 1,
            showfootprintparticles = 1,
            FootstepSounds = 1,
            ffxGlow = 1,
            M2Faster = 0,
            shadowinstancing = 1,
            shadowlod = 1,
            objectFade = 1,
            timingMethod = 1,
            ffxSpecial = 1,
            gxMultisampleQuality = 1,
            gxFixLag = 1,
            textureFilteringMode = 1,
            particleDensity = 1,
            weatherDensity = 1,
            ffxDeath = 1,
            gxResolution = "1280x1024",
            gxTripleBuffer = 1,
            gxMultisample = 2,
            gxVSync = 0,
            baseMip = 0,
            sunShafts = 0,
            shadowTextureSize = 1024,
            gxTextureFilteringMode = 1,
            gxDepthBits = 24,
            gxFarclip = 507,
            gxWindow = 1,
            gxMaximize = 0,
            gxWindowedMode = 1,
            gxRefreshRate = 60,
            Sound_OutputQuality = 1,
            Sound_EnableErrorSpeech = 1,
            Sound_EnableMusic = 1,
            Sound_MasterVolume = 0.5,
            Sound_SFXVolume = 0.5,
            Sound_EnableEmoteSounds = 1,
            Sound_EnablePetSounds = 1,
            Sound_EnableSoftwareHRTF = 1,
            Sound_EnableDSPEffects = 1,
            Sound_EnableSound = 1,
            Sound_OutputDriverName = "",
            Sound_MusicVolume = 0.7,
            Sound_AmbienceVolume = 0.6,
            gxFixLag = 1,
        }
        for cvar, valor in pairs(reset) do
            if GetCVar(cvar) ~= nil then
                SetCVar(cvar, valor)
            end
        end
        DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Configuración gráfica restaurada.")
    elseif msg:find("guardarperfil") == 1 then
        local nombre = msg:match("guardarperfil%s*(%S+)")
        if nombre then
            guardarPerfil(nombre)
        else
            DEFAULT_CHAT_FRAME:AddMessage("Uso: /rendimiento guardarperfil <nombre>")
        end
    elseif msg:find("cargarperfil") == 1 then
        local nombre = msg:match("cargarperfil%s*(%S+)")
        if nombre then
            cargarPerfil(nombre)
        else
            DEFAULT_CHAT_FRAME:AddMessage("Uso: /rendimiento cargarperfil <nombre>")
        end
    elseif msg:find("borrarperfil") == 1 then
        local nombre = msg:match("borrarperfil%s*(%S+)")
        if nombre then
            borrarPerfil(nombre)
        else
            DEFAULT_CHAT_FRAME:AddMessage("Uso: /rendimiento borrarperfil <nombre>")
        end
    elseif msg == "listarperfiles" then
        DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] Perfiles guardados:")
        listarPerfiles()
    elseif msg == "ayuda" then
        DEFAULT_CHAT_FRAME:AddMessage("|cffffff00[Rendimiento] Comandos disponibles:")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento addons - Muestra el consumo de memoria por grupo de addons.")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento limpiar - Libera memoria Lua.")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento graficosbajos - Baja la calidad gráfica para mejorar el rendimiento.")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento graficosaltos - Sube la calidad gráfica.")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento maxfps <n> - Cambia el límite de FPS.")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento resetconfig - Restaura la configuración gráfica por defecto.")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento guardarperfil <nombre> - Guarda un perfil gráfico actual.")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento cargarperfil <nombre> - Carga un perfil gráfico guardado.")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento borrarperfil <nombre> - Borra un perfil gráfico guardado.")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento listarperfiles - Lista los perfiles guardados.")
        DEFAULT_CHAT_FRAME:AddMessage("/rendimiento tips - Consejos rápidos de optimización.")
    elseif msg:find("^maxfps") == 1 then
        local valor = msg:match("maxfps%s*(%d+)")
        if valor then
            if GetCVar("maxfps") ~= nil then
                SetCVar("maxfps", valor)
                DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] maxfps ajustado a "..valor)
            else
                DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] No se puede modificar maxfps en este cliente.")
            end
        else
            local actual = GetCVar("maxfps")
            if actual then
                DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] maxfps actual: "..actual)
            else
                DEFAULT_CHAT_FRAME:AddMessage("[Rendimiento] No se puede leer maxfps en este cliente.")
            end
        end
    else
        DEFAULT_CHAT_FRAME:AddMessage("Comandos: /rendimiento addons, limpiar, graficosbajos, graficosaltos, maxfps <n>, resetconfig, tips")
    end
end