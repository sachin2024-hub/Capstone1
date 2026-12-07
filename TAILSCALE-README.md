# Pag-install ug Paggamit sa Tailscale sa PC sa Office

Ang Tailscale mohatag og **permanente nga link** aron maabot sa APK sa cellphone ang server sa PC sa office, bisan naka mobile data.

**Sa dili pa magsugod:** na-install na dapat sa PC ang system ug database (tan-awa ang [README.md](README.md), D5), ug naay internet.

---

## 1. I-install

1. I-double-click ang `tailscale-setup` nga installer (o download sa https://tailscale.com/download).
2. Sunda ang install.
3. Inig gawas sa **Installation Successfully Completed**, i-click ang **Close**.

## 2. Sign in

1. Sa **Welcome to Tailscale**, i-click ang **Get Started**.
2. **Sign in** (o i-click ang notification nga *Authentication Needed*).
3. Sa browser, pilia ang account ug i-click ang **Connect**.
4. Inig gawas sa **Connect to your tailnet devices**, i-click ang **Close**.

> Gamita ang account nga magpabilin sa office. Kung naa nay APK nga na-build, **parehas nga account** gyud sa gigamit niadto.

## 3. Pangalani ang PC

1. Ablihi ang https://login.tailscale.com/admin/machines
2. I-click ang **⋯** tupad sa PC → **Edit machine name**.
3. I-off ang auto-generate ug i-type: `cdrrmo-server`

> Kung naa pay laing device nga `cdrrmo-server` sa listahan (pananglitan ang laptop), **Remove** una to.

## 4. Padagana ang backend

I-double-click ang `START-OFFICE.bat`. Hulata nga mogawas ang `CDRRMO server running`. **Ayaw isira ang window.**

## 5. I-on ang Funnel

Ablihi ang **PowerShell** ug i-type:

```powershell
tailscale funnel --bg 5000
```

**Sa unang higayon**, mahimong mogawas ni:

```
Funnel is not enabled on your tailnet.
To enable, visit:
        https://login.tailscale.com/f/funnel?node=...
```

1. Ablihi ang maong link ug i-enable.
2. Hulata ang **Tailscale Funnel is ready to use**.
3. Balik sa PowerShell. Kung naghulat gihapon, pindota ang `Ctrl + C`.
4. I-type pag-usab: `tailscale funnel --bg 5000`

**Sakto na kung makita nimo:**

```
Available on the internet:
https://cdrrmo-server.XXXX.ts.net/
|-- proxy http://127.0.0.1:5000

Funnel started and running in the background.
```

Isulat ang link.

## 6. Sulayi ang link

Sa cellphone nga **naka mobile data**, ablihi (ilisi ang `XXXX`):

```
https://cdrrmo-server.XXXX.ts.net/api/health
```

Kung makita ang `"ok":true`, gana na.

## 7. Susiha ang link sa app

Ablihi ang `mobile/RapidRescue/constants/api.ts` ug tan-awa ang `TUNNEL_URL`.

| Resulta | Buhaton |
| --- | --- |
| **Parehas** sa link sa step 5, ug na-build na ang APK ani | Wala nay buhaton |
| **Lahi** | Ilisi ang `TUNNEL_URL` (walay `/` sa tumoy), i-build og bag-o ang APK, ug i-install pag-usab |

Pag-build sa APK:

```powershell
cd mobile\RapidRescue
npm install -g eas-cli
eas login
eas build -p android --profile preview
```

## 8. Aron dili ma-expire ug dili mapalong

1. Admin console → **⋯** tupad sa `cdrrmo-server` → **Disable key expiry**.
2. Tailscale icon sa taskbar → **Preferences** → **Run unattended**.
3. Windows **Settings → System → Power & sleep** → Sleep: **Never**.
4. `Win + R` → `shell:startup` → `Enter`. Copy ang `START-OFFICE.bat`, dayon **Paste shortcut** didto.

---

## Kada adlaw

1. I-on ang PC ug mag-login sa Windows.
2. Mo-andar ra ang backend ug dashboard (kung nabuhat ang step 8). Kung dili, i-double-click ang `START-OFFICE.bat`.
3. Dili na kinahanglan i-type pag-usab ang `tailscale funnel`.

## Mga command

| Gusto nimo | Command |
| --- | --- |
| Tan-awon kung naka-on ang funnel | `tailscale funnel status` |
| I-on | `tailscale funnel --bg 5000` |
| Palongon | `tailscale funnel reset` |

## Kung naay problema

| Problema | Solusyon |
| --- | --- |
| `tailscale is not recognized` | Isira ang PowerShell ug abli og bag-o |
| `No serve config` | Wala pa naka-on: step 5 |
| Dili maablihan ang link | Hulat og pipila ka minuto, susiha nga nagdagan ang backend |
| Ang link naay `-1` sa pangalan | Naa pay laing `cdrrmo-server`: step 3 |
| APK: "Cannot reach CDRRMO" | PC, internet, backend, ug funnel |

## ⚠️ Importante

- **Ayaw gamita** ang `START-CDRRMO.bat` o `INSTALL-STARTUP.bat`. Mausab nila ang link sa app.
- Wala pay login check ang kadaghanan sa admin routes, ug bukas sa internet ang link. **Ayaw gamita sa tinuod nga data sa mga residente hangtod maayo ni.**
