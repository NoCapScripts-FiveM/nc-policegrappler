# nc-policegrappler

[🇬🇧 English](README.md) | 🇪🇪 Eesti

FiveM politsei grappler. Politseiauto juht laseb nööri auto eest- või tagastangast, see kinnitub eesoleva või tagaoleva sõiduki lähimale stangale ja sihtmärk aeglustatakse järk-järgult seisma. Töötab mitme frameworkiga sisseehitatud Bridge'i kaudu.

## Omadused

- Laskmine politseiauto **eest-** või **tagastangast**
- Valib sihtmärgi lähima stanga (eesmise või tagumise) automaatselt
- Sihtmärki aeglustatakse järk-järgult minimaalse kiiruseni
- Tross katkeb automaatselt, kui sõidukid liiga kaugele lähevad
- Serveripoolsed kontrollid (töö, juhiiste, kaugus)
- Mitme frameworki Bridge: **nc-base, ESX, QBCore, Qbox, standalone (ACE)**
- Frameworki enda teavitused või ox_lib teavitused

## Nõuded

- [ox_lib](https://github.com/overextended/ox_lib) (klahvid ja teavitused)
- Üks neist: `nc-base`, `es_extended`, `qb-core`, `qbx_core` või mitte ükski (standalone ACE õigustega)

## Paigaldus

1. Pane `nc-policegrappler` kaust oma `resources` kataloogi.
2. Lisa see `server.cfg` faili **pärast** ox_lib'i ja oma frameworki:
   ```cfg
   ensure ox_lib
   ensure nc-base        # või es_extended / qb-core / qbx_core
   ensure nc-policegrappler
   ```
3. Muuda vajadusel `config.lua` faili.

## Juhtimine

Vaikeklahvid on faili `config.lua` valikus `Cfg.Keys`. Mängijad saavad neid muuta FiveM klahvide seadetes (Settings → Key Bindings → FiveM).

| Klahv | Tegevus |
| --- | --- |
| `G` | Laseb eesmise grapperi |
| `H` | Laseb tagumise grapperi |
| `X` | Vabastab trossi |

Pead olema **juht** häiresõidukis (klass 18) ja sul peab olema ligipääs (vt allpool).

## Seadistus (`config.lua`)

### Bridge

| Valik | Vaikimisi | Kirjeldus |
| --- | --- | --- |
| `Cfg.Framework` | `'auto'` | `'auto'`, `'nc'`, `'esx'`, `'qb'`, `'qbx'` või `'standalone'`. Automaatse tuvastuse järjekord: nc-base, qbx_core, qb-core, es_extended, standalone |
| `Cfg.Notify` | `'framework'` | `'framework'` kasutab frameworki enda teavitusi, `'ox'` kasutab ox_lib'i |
| `Cfg.AcePermission` | `'nc_grappler.use'` | ACE õigus, mis annab ligipääsu igal frameworkil (standalone puhul ainus viis) |

### Klahvid

| Valik | Vaikimisi | Kirjeldus |
| --- | --- | --- |
| `Cfg.Keys.front` | `'G'` | Laeb eesmise grapperi |
| `Cfg.Keys.rear` | `'H'` | Laeb tagumise grapperi |
| `Cfg.Keys.release` | `'X'` | Vabastab trossi |
| `Cfg.KeyMapper` | `'keyboard'` | Sisendi tüüp (`'keyboard'`, `'MOUSE_BUTTON'`, `'PAD_ANALOGBUTTON'` jne) |

> FiveM salvestab klahvisidumised mängija kohta. Vaikeklahvi muutmine configis mõjub ainult mängijatele, kes pole seda klahvi veel sidunud. Olemasolevad mängijad muudavad klahve oma seadetes.

### Grappler

| Valik | Vaikimisi | Kirjeldus |
| --- | --- | --- |
| `Cfg.Jobs` | `police`, `sheriff` | Tööd, kellel on grapperi kasutamise õigus |
| `Cfg.RequireEmergencyClass` | `true` | Ainult häiresõidukid (klass 18) |
| `Cfg.MaxDistance` | `12.0` | Nööri maksimaalne ulatus |
| `Cfg.MinDot` | `0.80` | Sihtimiskoonus (1,0 = täiesti sirge) |
| `Cfg.BreakDistance` | `18.0` | Tross katkeb sellest kaugusest suuremal vahemaal |
| `Cfg.RopeSlack` | `1.5` | Lisa nööri pikkus |
| `Cfg.Decel` | `6.0` | Sihtmärgi kiiruse kadu sekundis (m/s) |
| `Cfg.MinSpeed` | `2.0` | Minimaalne kiirus, milleni sihtmärki aeglustatakse |

## Frameworkid

| Framework | Töö kontroll | Teavitused |
| --- | --- | --- |
| nc-base | `Core.GetPlayerFromId(src).job.name` | `NC.UI.ShowNotification` |
| ESX | `ESX.GetPlayerFromId(src).job.name` | `esx:showNotification` |
| QBCore | `QBCore.Functions.GetPlayer(src).PlayerData.job.name` | `QBCore:Notify` |
| Qbox | `exports.qbx_core:GetPlayer(src).PlayerData.job.name` | ox_lib |
| Standalone | Ainult ACE õigus | ox_lib |

### ACE näide (standalone või lisaõigus adminidele)

```cfg
add_ace group.admin nc_grappler.use allow
add_principal identifier.license:xxxxxxxx group.admin
```

### Uue frameworki lisamine

Muuta tuleb ainult kahte faili:

- `bridge/server.lua`: lisa getter ja haru funktsiooni `Bridge.GetJob`
- `bridge/client.lua`: lisa haru funktsiooni `Bridge.Notify`

## Struktuur

```
nc-policegrappler/
├── fxmanifest.lua
├── config.lua
├── bridge/
│   ├── client.lua     # teavitused iga frameworki jaoks
│   └── server.lua     # frameworki tuvastus, töö kontroll, ligipääs
├── client/
│   └── client.lua     # sihtimine, klahvid, tross, aeglustus
└── server/
    └── server.lua     # kontroll ja sünkroniseerimine kõigile klientidele
```

## Eventid

| Event | Suund | Kirjeldus |
| --- | --- | --- |
| `nc_grappler:attach` | klient → server | Kinnitamise päring (`policeNet`, `targetNet`, `policeSide`, `targetSide`) |
| `nc_grappler:release` | klient → server | Vabastamise päring (`policeNet`, valikuline `reason`; `'distance'` näitab teadet "Sõidukit pole ligidal!") |
| `nc_grappler:sync` | server → kõik kliendid | Ehitab trossi igas kliendis lokaalselt |
| `nc_grappler:unsync` | server → kõik kliendid | Eemaldab trossi |
| `nc_grappler:notify` | server → klient | Näitab teavitust Bridge'i kaudu |

## Teadaolevad piirangud

- Trossid luuakse igas kliendis lokaalselt. Mängija, kes tuleb vaatevälja **pärast** grapperi laskmist, trossi ei näe. Selle saab lahendada state bag'iga politseiautol, mille põhjal tross vaatevälja tulles uuesti ehitatakse.
- Mõnel custom sõidukil puudub `bumper_f` / `bumper_r` luu. Siis kasutab skript mudeli mõõte.
- Aeglustust rakendab klient, kellele sihtmärk-sõiduk kuulub.
- Kui politseiauto juht lahkub kinnitatud olekus serverist, jääb tross alles kuni resursi taaskäivituseni.

## Veaotsing

- **Serveri konsoolis "Frameworki ei saanud laadida":** käivita framework enne seda resurssi või sea `Cfg.Framework` käsitsi.
- **Ligipääsu pole, kuigi töö on õige:** kontrolli, et töö nimi ühtib täpselt `Cfg.Jobs` väärtusega (tõstutundlik).
- **Teavitused puuduvad:** sea `Cfg.Notify = 'ox'`, et kasutada ox_lib'i.


## Probleemist teatamine


- [TEATA SIIN](https://github.com/NoCapScripts-FiveM/nc-policegrappler/issues)
