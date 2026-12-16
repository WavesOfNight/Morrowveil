-- ---------------------------------------------------------------------------
--  DÉMARRAGE
-- ---------------------------------------------------------------------------
math.randomseed(os.time())

do
    local ok, q = pcall(WorldDBQuery, "SELECT v FROM morrowveil_meta WHERE k = 'version'")
    if ok and q then
        MV.Log("script " .. MV.VERSION .. " chargé ; SQL installé : " .. q:GetString(0) .. ".")
    else
        MV.Log("script " .. MV.VERSION .. " chargé, mais le SQL n'est pas installé (table morrowveil_meta absente).")
    end
    if not MV.Tele("MvBourg") then
        MV.Log("attention : téléport MvBourg absent de game_tele.")
    end
end
