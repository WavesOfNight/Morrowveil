-- ---------------------------------------------------------------------------
--  MorrowveilVoix (WoW 3.3.5a) : voix de proximité du serveur Morrowveil
--
--  Un addon ne peut ni lancer Mumble ni ouvrir de connexion : il affiche l'état
--  renvoyé par le serveur, et donne à copier le lien Mumble et la clé de l'appli
--  Morrowveil Voix (son 3D). La clé est aussi gardée dans les SavedVariables,
--  où l'appli la retrouve seule.
--
--  /voix ou /mvvoix : panneau       /voix on | off | reset
--  Bouton : clic gauche = panneau, clic droit = couper / réactiver, glisser = déplacer
-- ---------------------------------------------------------------------------
local PREFIXE = "MVVOIX"
local VERSION = "1.0.0"
local VIOLET = "|cff9f7fff"

local E = { serveur = nil, actif = 0, code = "", cle = "", lien = "", etat = "", salon = "", d3 = "0", proches = "" }
local DB

local ETATS = {
    lie       = { "Connecté", 0.35, 1, 0.35, "Ready" },
    attente   = { "Connexion à Mumble en cours", 1, 0.82, 0, "Waiting" },
    absent    = { "Pas connecté à Mumble", 1, 0.82, 0, "Waiting" },
    conflit   = { "Ton nom Mumble est lié à un autre ordinateur : bouton « Nouveau code »", 1, 0.5, 0.2, "NotReady" },
    mumble_hs = { "Serveur Mumble injoignable", 1, 0.3, 0.3, "NotReady" },
    pont      = { "Service vocal hors ligne", 1, 0.3, 0.3, "NotReady" },
    OFF       = { "Voix coupée (clic droit pour la réactiver)", 0.7, 0.7, 0.7, "NotReady" },
    SANS      = { "Voix pas encore activée", 0.7, 0.7, 0.7, "Waiting" },
    NV        = { "Voix de proximité non installée sur ce serveur", 0.5, 0.5, 0.5, nil },
    inconnu   = { "En attente du serveur", 0.6, 0.6, 0.6, "Waiting" },
}

local function decouper(s, sep)
    local out, debut = {}, 1
    while true do
        local i = string.find(s, sep, debut, true)
        if not i then
            table.insert(out, string.sub(s, debut))
            return out
        end
        table.insert(out, string.sub(s, debut, i - 1))
        debut = i + string.len(sep)
    end
end

local function envoyer(msg)
    SendAddonMessage(PREFIXE, msg, "WHISPER", UnitName("player"))
end

local function info(msg)
    DEFAULT_CHAT_FRAME:AddMessage(VIOLET .. "[Voix]|r " .. msg)
end

local function etatCourant()
    if E.serveur == "nv" then return ETATS.NV, "NV" end
    if E.serveur ~= "ok" then return ETATS.inconnu, "inconnu" end
    local cle = E.etat ~= "" and E.etat or (E.code == "" and "SANS" or "inconnu")
    return ETATS[cle] or ETATS.inconnu, cle
end

-- ---------------------------------------------------------------------------
--  Bouton d'état
-- ---------------------------------------------------------------------------
local bouton = CreateFrame("Button", "MorrowveilVoixBouton", UIParent)
bouton:SetWidth(32)
bouton:SetHeight(32)
bouton:SetPoint("TOPRIGHT", Minimap, "BOTTOMLEFT", 4, 4)
bouton:SetFrameStrata("MEDIUM")
bouton:SetMovable(true)
bouton:SetClampedToScreen(true)
bouton:EnableMouse(true)
bouton:RegisterForDrag("LeftButton")
bouton:RegisterForClicks("LeftButtonUp", "RightButtonUp")

local icone = bouton:CreateTexture(nil, "ARTWORK")
icone:SetTexture("Interface\\Icons\\Ability_Warrior_BattleShout")
icone:SetAllPoints(bouton)
icone:SetTexCoord(0.07, 0.93, 0.07, 0.93)

local pastille = bouton:CreateTexture(nil, "OVERLAY")
pastille:SetWidth(16)
pastille:SetHeight(16)
pastille:SetPoint("BOTTOMRIGHT", bouton, "BOTTOMRIGHT", 4, -4)

local reflet = bouton:CreateTexture(nil, "HIGHLIGHT")
reflet:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
reflet:SetBlendMode("ADD")
reflet:SetAllPoints(bouton)

local function majBouton()
    local d = etatCourant()
    if d[5] then
        pastille:SetTexture("Interface\\RAIDFRAME\\ReadyCheck-" .. d[5])
        pastille:Show()
    else
        pastille:Hide()
    end
    icone:SetDesaturated(E.serveur ~= "ok" or E.etat == "OFF" or E.code == "")
end

bouton:SetScript("OnEnter", function(self)
    local d = etatCourant()
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(VIOLET .. "Morrowveil|r - Voix de proximité")
    GameTooltip:AddLine(d[1], d[2], d[3], d[4], true)
    if E.etat == "lie" then
        if E.salon ~= "" then GameTooltip:AddLine("Salon : " .. E.salon, 0.8, 0.8, 0.8) end
        GameTooltip:AddLine(E.d3 == "1" and "Son 3D actif (appli Morrowveil Voix)" or "Son 3D inactif : lance l'appli Morrowveil Voix",
            0.8, 0.8, 0.8, true)
        if E.proches ~= "" then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Tu entends :", 1, 0.82, 0)
            for _, nom in ipairs(decouper(E.proches, ",")) do GameTooltip:AddLine("  " .. nom, 1, 1, 1) end
        else
            GameTooltip:AddLine("Personne à portée de voix pour l'instant.", 0.6, 0.6, 0.6, true)
        end
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Clic gauche : panneau   Clic droit : couper / réactiver", 0.5, 0.5, 0.5)
    GameTooltip:AddLine("Glisser : déplacer ce bouton", 0.5, 0.5, 0.5)
    GameTooltip:Show()
end)
bouton:SetScript("OnLeave", function() GameTooltip:Hide() end)
bouton:SetScript("OnDragStart", function(self) self:StartMoving() end)
bouton:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    if DB then DB.bouton = { p, rp, x, y } end
end)

-- ---------------------------------------------------------------------------
--  Panneau
-- ---------------------------------------------------------------------------
local panneau = CreateFrame("Frame", "MorrowveilVoixPanneau", UIParent)
panneau:SetWidth(460)
panneau:SetHeight(350)
panneau:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
panneau:SetFrameStrata("DIALOG")
panneau:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
})
panneau:EnableMouse(true)
panneau:SetMovable(true)
panneau:SetClampedToScreen(true)
panneau:RegisterForDrag("LeftButton")
panneau:SetScript("OnDragStart", function(self) self:StartMoving() end)
panneau:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
panneau:Hide()
tinsert(UISpecialFrames, "MorrowveilVoixPanneau")

local function texteP(parent, gabarit, x, y, largeur)
    local t = parent:CreateFontString(nil, "OVERLAY", gabarit)
    t:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    t:SetWidth(largeur or 410)
    t:SetJustifyH("LEFT")
    return t
end

local titre = panneau:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
titre:SetPoint("TOP", panneau, "TOP", 0, -20)
titre:SetText(VIOLET .. "Morrowveil|r - Voix de proximité")

local fermer = CreateFrame("Button", nil, panneau, "UIPanelCloseButton")
fermer:SetPoint("TOPRIGHT", panneau, "TOPRIGHT", -6, -6)

local etatTxt = texteP(panneau, "GameFontHighlight", 26, -50)
local procheTxt = texteP(panneau, "GameFontHighlightSmall", 26, -68)

local t1 = texteP(panneau, "GameFontNormal", 26, -96)
t1:SetText("1. Recommandé : appli Morrowveil Voix pour Windows (Mumble inclus, son 3D)")
local t1b = texteP(panneau, "GameFontHighlightSmall", 26, -112)
t1b:SetText("Copie cette clé (clic dedans, Ctrl+C) puis lance l'appli : elle installe Mumble et le connecte toute seule.")

local function champCopie(nom, y)
    local e = CreateFrame("EditBox", nom, panneau, "InputBoxTemplate")
    e:SetWidth(400)
    e:SetHeight(20)
    e:SetPoint("TOPLEFT", panneau, "TOPLEFT", 32, y)
    e:SetAutoFocus(false)
    e:SetFontObject(ChatFontNormal)
    e.valeur = ""
    e:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    e:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    e:SetScript("OnTextChanged", function(self)
        if self:GetText() ~= self.valeur then
            self:SetText(self.valeur)
            self:HighlightText()
        end
    end)
    function e:Valeur(v)
        self.valeur = v or ""
        self:SetText(self.valeur)
        self:SetCursorPosition(0)
    end
    return e
end

local champCle = champCopie("MorrowveilVoixCle", -140)

local t2 = texteP(panneau, "GameFontNormal", 26, -176)
t2:SetText("2. Sans l'appli : ton propre Mumble (proximité, sans son 3D)")
local t2b = texteP(panneau, "GameFontHighlightSmall", 26, -192)
t2b:SetText("Copie ce lien (Ctrl+C), puis Windows+R, Ctrl+V et Entrée : Mumble se connecte avec ton nom.")
local champLien = champCopie("MorrowveilVoixLien", -220)

local t3 = texteP(panneau, "GameFontHighlightSmall", 26, -252)
t3:SetText("Pour le 2, Mumble se télécharge sur mumble.info. Le serveur te place tout seul avec les joueurs proches de ton "
    .. "personnage ; hors jeu, tu restes dans le salon Accueil.")

local bActiver = CreateFrame("Button", nil, panneau, "UIPanelButtonTemplate")
bActiver:SetWidth(140)
bActiver:SetHeight(22)
bActiver:SetPoint("BOTTOMLEFT", panneau, "BOTTOMLEFT", 26, 22)
bActiver:SetScript("OnClick", function() envoyer((E.actif == 1 and E.code ~= "") and "OFF" or "ON") end)

local bCode = CreateFrame("Button", nil, panneau, "UIPanelButtonTemplate")
bCode:SetWidth(140)
bCode:SetHeight(22)
bCode:SetPoint("BOTTOM", panneau, "BOTTOM", 0, 22)
bCode:SetText("Nouveau code")
bCode:SetScript("OnClick", function() StaticPopup_Show("MORROWVEILVOIX_RESET") end)

local bFermer = CreateFrame("Button", nil, panneau, "UIPanelButtonTemplate")
bFermer:SetWidth(120)
bFermer:SetHeight(22)
bFermer:SetPoint("BOTTOMRIGHT", panneau, "BOTTOMRIGHT", -26, 22)
bFermer:SetText(CLOSE)
bFermer:SetScript("OnClick", function() panneau:Hide() end)

StaticPopupDialogs["MORROWVEILVOIX_RESET"] = {
    text = "Créer un nouveau code de voix ?\n\nL'ancien ne marchera plus, et le prochain ordinateur qui se connecte à Mumble sous ton nom sera lié à ton compte.",
    button1 = YES,
    button2 = NO,
    OnAccept = function() envoyer("RESET") end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
}

local function majPanneau()
    local d = etatCourant()
    local txt = d[1]
    if E.etat == "lie" and E.salon ~= "" then txt = txt .. " (" .. E.salon .. ")" end
    if E.etat == "lie" then txt = txt .. (E.d3 == "1" and ", son 3D actif" or ", son 3D inactif") end
    etatTxt:SetText("État : " .. txt)
    etatTxt:SetTextColor(d[2], d[3], d[4])
    if E.etat == "lie" then
        procheTxt:SetText(E.proches ~= "" and ("Tu entends : " .. string.gsub(E.proches, ",", ", ")) or "Personne à portée de voix.")
    else
        procheTxt:SetText("")
    end
    champCle:Valeur(E.cle)
    champLien:Valeur(E.lien)
    bActiver:SetText((E.actif == 1 and E.code ~= "") and "Couper la voix" or "Activer la voix")
    if E.serveur == "ok" then bActiver:Enable() bCode:Enable() else bActiver:Disable() bCode:Disable() end
end

local function majTout()
    majBouton()
    if panneau:IsShown() then majPanneau() end
end

panneau:SetScript("OnShow", function()
    majPanneau()
    if E.serveur == "ok" then envoyer("INFO") end
end)

bouton:SetScript("OnClick", function(self, clic)
    if clic == "RightButton" then
        if E.serveur ~= "ok" then info("serveur sans voix de proximité.") return end
        envoyer((E.actif == 1 and E.code ~= "") and "OFF" or "ON")
    elseif panneau:IsShown() then
        panneau:Hide()
    else
        panneau:Show()
    end
end)

-- ---------------------------------------------------------------------------
--  Échanges avec le serveur
-- ---------------------------------------------------------------------------
local hello, relance = nil, nil
local annonce = false

local function recevoir(msg)
    local p = decouper(msg, "\t")
    local cmd = p[1]
    if cmd == "NV" then
        E.serveur = "nv"
    elseif cmd == "CF" then
        E.serveur = "ok"
        E.actif = tonumber(p[2]) or 0
        E.code, E.cle = p[3] or "", p[4] or ""
        if DB and E.cle ~= "" then
            DB.cle, DB.code, DB.royaume, DB.maj = E.cle, E.code, GetRealmName(), time()
        end
        if E.cle ~= "" and not annonce then
            annonce = true
            info("voix de proximité prête : /voix pour la clé de l'appli et le lien Mumble.")
        end
    elseif cmd == "LK" then
        E.lien = p[2] or ""
        if DB then DB.lien = E.lien end
    elseif cmd == "ST" then
        E.serveur = "ok"
        E.etat, E.salon, E.d3, E.proches = p[2] or "", p[3] or "", p[4] or "0", p[5] or ""
    elseif cmd == "MSG" then
        info(p[2] or "")
    end
    relance = nil
    majTout()
end

local moteur = CreateFrame("Frame")
moteur:RegisterEvent("ADDON_LOADED")
moteur:RegisterEvent("PLAYER_ENTERING_WORLD")
moteur:RegisterEvent("CHAT_MSG_ADDON")
moteur:SetScript("OnEvent", function(self, event, a1, a2)
    if event == "ADDON_LOADED" and a1 == "MorrowveilVoix" then
        MorrowveilVoixDB = MorrowveilVoixDB or {}
        DB = MorrowveilVoixDB
        DB.version = VERSION
        if DB.bouton then
            bouton:ClearAllPoints()
            bouton:SetPoint(DB.bouton[1], UIParent, DB.bouton[2], DB.bouton[3], DB.bouton[4])
        end
        majBouton()
    elseif event == "PLAYER_ENTERING_WORLD" then
        if not E.serveur then hello = 3 end
    elseif event == "CHAT_MSG_ADDON" and a1 == PREFIXE then
        recevoir(a2 or "")
    end
end)
moteur:SetScript("OnUpdate", function(self, dt)
    if hello then
        hello = hello - dt
        if hello <= 0 then
            hello = nil
            envoyer("HELLO\t" .. VERSION)
            if not E.serveur then relance = 12 end
        end
    end
    if relance then
        relance = relance - dt
        if relance <= 0 then
            relance = nil
            if not E.serveur then
                E.serveur = "nv"
                majTout()
            end
        end
    end
end)

SLASH_MORROWVEILVOIX1 = "/mvvoix"
SLASH_MORROWVEILVOIX2 = "/voix"
SlashCmdList["MORROWVEILVOIX"] = function(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "on" then envoyer("ON")
    elseif msg == "off" then envoyer("OFF")
    elseif msg == "reset" then StaticPopup_Show("MORROWVEILVOIX_RESET")
    elseif panneau:IsShown() then panneau:Hide()
    else panneau:Show() end
end
