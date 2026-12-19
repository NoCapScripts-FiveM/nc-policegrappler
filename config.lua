Cfg = {}

-- ==================== BRIDGE ====================
-- 'auto' leiab frameworki ise (nc-base > qbx_core > qb-core > es_extended > standalone)
-- Käsitsi: 'nc', 'esx', 'qb', 'qbx', 'standalone'
Cfg.Framework = 'auto'

-- Teavituse tüüp: 'framework' (frameworki enda teavitus) või 'ox' (ox_lib)
Cfg.Notify = 'framework'

-- ACE õigus: töötab igal frameworkil lisaõigusena, standalone puhul ainus viis
-- server.cfg:  add_ace group.admin nc_grappler.use allow
Cfg.AcePermission = 'nc_grappler.use'

-- ==================== KLAHVID ====================
-- Vaikeklahvid uutele mängijatele. Mängija saab need ise ära muuta:
-- Settings -> Key Bindings -> FiveM. Pärast esimest sidumist ei kirjuta
-- config muudatus mängija enda valikut üle.
-- Klahvide nimed: https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
Cfg.Keys = {
    front   = 'G',   -- laeb eesmise grapperi
    rear    = 'H',   -- laeb tagumise grapperi
    release = 'X',   -- vabastab trossi
}
Cfg.KeyMapper = 'keyboard'   -- 'keyboard', 'MOUSE_BUTTON', 'PAD_ANALOGBUTTON' jne

-- ==================== GRAPPLER ====================
Cfg.Jobs = { police = true, sheriff = true }  -- töökesed
Cfg.RequireEmergencyClass = true               -- sõiduki klassid
Cfg.MaxDistance   = 12.0   -- nööri kaugus maksimaalne
Cfg.MinDot        = 0.80   -- sihipunkt (1,0 = täiesti sirge)
Cfg.BreakDistance = 18.0   -- nööri purunemise kaugus
Cfg.RopeSlack     = 1.5    -- lisa nööri pikkus
Cfg.Decel         = 6.0    -- m/s kaotus sekundis sihtmärgi suhtes
Cfg.MinSpeed      = 2.0    -- minimaalne kiirus rakendatult?
