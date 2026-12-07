# CDRRMO RapidRescue: Giya sa Pagpadagan ug Pag-deploy

| Bahin | Folder | Gamit |
| --- | --- | --- |
| Backend (API) | `backend/` | Node.js + Express, port 5000 |
| Web dashboard (admin) | `frontend/rapidrescue/` | React + Vite |
| Mobile app | `mobile/RapidRescue/` | Expo (React Native) |
| Database | PostgreSQL | `rapidrescue_db` |

- [Bahin A: Pagpadagan sa localhost](#bahin-a-pagpadagan-sa-localhost)
- [Bahin B: Pag-deploy sa cloud](#bahin-b-pag-deploy-sa-cloud)
- [Bahin C: Mga kasagarang problema](#bahin-c-mga-kasagarang-problema)
- [Bahin D: Setup sa office sa CDRRMO](#bahin-d-setup-sa-office-sa-cdrrmo) (PC sa office ang server)

---

## Bahin A: Pagpadagan sa localhost

### A1. I-install una (kausa ra)

1. **Node.js 24 LTS**: https://nodejs.org
2. **PostgreSQL** (apil ang pgAdmin): https://www.postgresql.org/download/windows/
   Hinumdomi ang password sa `postgres` nga imong gibutang.
3. **Git**: https://git-scm.com
4. Sa cellphone: **Expo Go** (para sa mobile app).

Susiha sa PowerShell:

```powershell
node -v
npm -v
git --version
```

### A2. I-setup ang database

> Kung nagdagan na ang database sa imong computer, adto na sa A3.

Ang repo **walay kompleto nga SQL** para sa mga table (`users`, `admin`, `incidents`, ug uban pa). Sa bag-ong computer, kinahanglan nimo ang **backup** gikan sa daan nga computer.

1. Sa daan nga computer, pgAdmin → right-click `rapidrescue_db` → **Backup** → Format: **Custom**.
2. Sa bag-o nga computer, pgAdmin → right-click **Databases** → **Create** → Database → ngalan: `rapidrescue_db`.
3. Right-click `rapidrescue_db` → **Restore** → pilia ang backup file.
4. Kopyaha usab ang folder nga `backend/data/` (mga litrato, valid ID, ug JSON files). Wala ni sa Git.

### A3. I-setup ang backend

```powershell
cd backend
npm install
```

Paghimo og file nga `backend/.env` (kung wala pa):

```env
DATABASE_URL=postgresql://postgres:IMONG_PASSWORD@localhost:5432/rapidrescue_db
JWT_SECRET=taas-nga-random-nga-teksto
SMTP_USER=imong-gmail@gmail.com
SMTP_PASS=gmail-app-password
ADMIN_RESET_EMAIL=email-nga-modawat-sa-reset-code
```

- Para makahimo og `JWT_SECRET`: `node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"`
- **Ayaw ilisi ang `JWT_SECRET` kung naa nay data.** Gigamit usab ni sa pag-hash sa mga ID number.
- `SMTP_PASS` kay **App Password** sa Google, dili ang imong normal nga password.
- Ayaw gyud i-commit ang `.env` sa Git.

### A4. Padagana ang backend

Pili og **usa**:

| Sitwasyon | Command (sulod sa `backend/`) |
| --- | --- |
| Cellphone ug laptop **parehas og WiFi** | `npm run start:local` |
| Cellphone naa sa **mobile data o laing WiFi** | `npm run start:all` (o double-click `START-CDRRMO.bat`) |

Ablihi ang http://localhost:5000. Kung makita nimo ang `CDRRMO API is running.`, okay na. **Ayaw isira ang window.**

### A5. Padagana ang web dashboard

Double-click ang `START-FRONTEND.bat`, o:

```powershell
cd frontend\rapidrescue
npm install
npm run dev
```

Ablihi ang http://localhost:5173. Kung wala pa kay admin account, adto sa **Register** nga page.

(Opsyonal) Para sa Google Street View, kopyaha ang `.env.example` ngadto sa `.env` ug ibutang ang `VITE_GOOGLE_MAPS_API_KEY`.

### A6. Padagana ang mobile app

```powershell
cd mobile\RapidRescue
npm install
npm start
```

Ablihi ang Expo Go sa cellphone ug i-scan ang QR code.

> Ang project naggamit og **Expo SDK 54**. Kung moingon ang Expo Go nga dili compatible, kinahanglan nimo ang Expo Go nga para sa SDK 54 (Android: https://expo.dev/go).

### A7. Sunod-sunod kada adlaw

1. Siguroha nga nagdagan ang PostgreSQL.
2. Backend (A4).
3. Web dashboard (A5).
4. Mobile app (A6).

---

## Bahin B: Pag-deploy sa cloud

Gamiton: **DigitalOcean Droplet**, Ubuntu 24.04, rehiyon sa Singapore.

> ### ⚠️ Basaha una: dili pa luwas para sa tinuod nga data
>
> Sa karon nga code, **walay login check** ang kadaghanan sa admin nga mga route. Sa internet, bisan kinsa nga makahibalo sa address mahimong:
> - maghimo og kaugalingong admin account (`/api/admin/register`)
> - makakita sa listahan sa mga user ug sa ilang valid ID (`/api/auth/users`, `/uploads/valid-ids`)
> - mag-usab o magpapas og incidents, responders, ug records
>
> **Test data lang ang gamita** hangtod maayo kini. Ayaw ibalhin ang tinuod nga valid ID sa mga residente.

### Mga kinahanglanon

- DigitalOcean account (naay bayad kada bulan; susiha ang presyo sa ilang website)
- Usa ka **domain name** (pananglitan `imongdomain.com`)
- Ang imong code naa na sa GitHub

Sa mga command sa ubos, **ilisi** ang `IP_SA_SERVER` ug `imongdomain.com`.

### B1. I-push ang code gikan sa imong laptop

```powershell
git add -A
git status
git commit -m "Andam na para i-deploy"
git push -u origin branch39
```

Susiha sa `git status` nga **walay** `.env` o `backend/data/` sa listahan.

### B2. Paghimo og backup sa database (sa laptop)

pgAdmin → right-click `rapidrescue_db` → **Backup**:
- Filename: `C:\Users\Sachin\Desktop\rapidrescue.backup`
- Format: **Custom**
- Sa **Data/Objects** o **Options** nga tab: i-on ang **Do not save → Owner** ug **Privilege**

### B3. Paghimo og server

1. DigitalOcean → **Create** → **Droplets**.
2. Region: **Singapore**. Image: **Ubuntu 24.04 LTS**.
3. Size: **2 GB RAM**.
4. Authentication: password o SSH key. Lig-on nga password gyud.
5. Kopyaha ang **IP address**.
6. Sa imong domain provider, paghimo og **A record**: `imongdomain.com` → `IP_SA_SERVER`.

### B4. Unang setup sa server

Gikan sa PowerShell sa laptop:

```powershell
ssh root@IP_SA_SERVER
```

Sa server na:

```bash
apt update && apt upgrade -y
timedatectl set-timezone Asia/Manila

# Swap, para dili mahutdan og memory
fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

# User nga dili root
adduser deploy
usermod -aG sudo deploy
rsync --archive --chown=deploy:deploy ~/.ssh /home/deploy

# Firewall (sirado ang port 5000 gikan sa gawas)
ufw allow OpenSSH
ufw allow 80
ufw allow 443
ufw --force enable

exit
```

Sulod usab isip `deploy`:

```powershell
ssh deploy@IP_SA_SERVER
```

### B5. I-install ang mga kinahanglanon

```bash
# Node.js 24
curl -fsSL https://deb.nodesource.com/setup_24.x | sudo -E bash -
sudo apt install -y nodejs

# PostgreSQL 18
sudo apt install -y postgresql-common
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y
sudo apt install -y postgresql-18

# Web server, Git, PM2
sudo apt install -y nginx git
sudo npm install -g pm2
```

### B6. Kuhaa ang code

```bash
cd ~
git clone -b branch39 https://github.com/sachin2024-hub/Capstone1.git rapidrescue
```

Kung private ang repo, mangayo og username ug password. Ang password kay **Personal Access Token** gikan sa GitHub (Settings → Developer settings → Personal access tokens).

### B7. Ibalhin ang database ug mga file

**Sa laptop** (bag-ong PowerShell window, sulod sa project folder):

```powershell
scp C:\Users\Sachin\Desktop\rapidrescue.backup deploy@IP_SA_SERVER:/tmp/
scp backend\.env deploy@IP_SA_SERVER:/home/deploy/rapidrescue/backend/
scp -r backend\data deploy@IP_SA_SERVER:/home/deploy/rapidrescue/backend/
```

> Tan-awa ang pasidaan sa taas. Kung tinuod ang data sa `backend\data` ug sa database, ayaw una ni ibalhin.

**Sa server:**

```bash
sudo -u postgres createuser --pwprompt rapidrescue
```

Pagbutang og password nga **letra ug numero ra** (dili `@ : / #`). Dayon:

```bash
sudo -u postgres createdb -O rapidrescue rapidrescue_db
sudo -u postgres pg_restore --no-owner --no-privileges --role=rapidrescue -d rapidrescue_db /tmp/rapidrescue.backup
rm /tmp/rapidrescue.backup
```

I-edit ang `.env`:

```bash
nano ~/rapidrescue/backend/.env
```

Ilisi ang linya sa `DATABASE_URL`:

```env
DATABASE_URL=postgresql://rapidrescue:PASSWORD_SA_DB@localhost:5432/rapidrescue_db
```

Ayaw hilabti ang `JWT_SECRET`. I-save: `Ctrl+O`, `Enter`, `Ctrl+X`.

```bash
chmod 600 ~/rapidrescue/backend/.env
```

### B8. Padagana ang backend

```bash
cd ~/rapidrescue/backend
rm -rf node_modules
npm ci
pm2 start server.js --name rapidrescue
pm2 save
pm2 startup
```

Ang `pm2 startup` mohatag og usa ka command. **Kopyaha ug padagana kana** aron mo-andar ang backend human mag-restart ang server.

Susiha:

```bash
curl http://localhost:5000/api/health
pm2 logs rapidrescue --lines 30
```

Kinahanglan makita ang `"ok":true` ug `[db] Using local PostgreSQL`. (`Ctrl+C` para mogawas sa logs.)

> Ayaw gamita ang `start:all`, `start:local`, o `.bat` files sa server. Para ra to sa laptop.

### B9. I-build ang web dashboard

```bash
cd ~/rapidrescue/frontend/rapidrescue
sed -i "s#http://localhost:5000/api#/api#" src/services/api.js
rm -rf node_modules
npm ci
npm run build

sudo mkdir -p /var/www/rapidrescue
sudo cp -r dist/. /var/www/rapidrescue/
```

Kung mogamit ka og Google Street View, paghimo una og `.env` nga naay `VITE_GOOGLE_MAPS_API_KEY` sa dili pa mag-`npm run build`.

### B10. I-setup ang Nginx

```bash
sudo nano /etc/nginx/sites-available/rapidrescue
```

I-paste (ilisi ang domain):

```nginx
server {
    listen 80;
    server_name imongdomain.com;

    root /var/www/rapidrescue;
    index index.html;
    client_max_body_size 25m;

    location /api/ {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /uploads/ {
        proxy_pass http://127.0.0.1:5000;
    }

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/rapidrescue /etc/nginx/sites-enabled/
sudo rm /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl reload nginx
```

### B11. HTTPS (libre)

```bash
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d imongdomain.com
```

Sulayi sa browser:
- `https://imongdomain.com` → login sa dashboard
- `https://imongdomain.com/api/health` → `"ok":true`

### B12. I-build ang mobile app (APK)

**Sa laptop.** I-edit ang `mobile/RapidRescue/constants/api.ts`:

```ts
export const TUNNEL_URL = 'https://imongdomain.com';
export const CONNECTION_MODE: 'tunnel' | 'local' | 'auto' = 'tunnel';
```

> Ang `start:all` ug `start:local` **mag-usab** niining file. Susiha pag-usab sa dili pa mag-build.

Paghimo og `mobile/RapidRescue/eas.json`:

```json
{
  "build": {
    "preview": {
      "distribution": "internal",
      "android": { "buildType": "apk" }
    }
  }
}
```

Dayon (kinahanglan og libre nga account sa https://expo.dev):

```powershell
cd mobile\RapidRescue
npm install -g eas-cli
eas login
eas build:configure
eas build -p android --profile preview
```

Pagkahuman, mohatag og link. I-download ang APK ug i-install sa Android. Para sa iPhone, kinahanglan og bayad nga Apple Developer account.

### B13. Backup kada adlaw

Sa server:

```bash
mkdir -p ~/backups
crontab -e
```

Idugang sa ubos (duha ka linya):

```cron
0 2 * * * pg_dump "$(grep ^DATABASE_URL= /home/deploy/rapidrescue/backend/.env | cut -d= -f2-)" -Fc -f /home/deploy/backups/db-$(date +\%a).backup
15 2 * * * tar -czf /home/deploy/backups/data-$(date +\%a).tar.gz -C /home/deploy/rapidrescue/backend data
```

Magtipig ni og 7 ka adlaw. Kopyaha usab usahay ngadto sa imong laptop, kay kung maguba ang server, apil ang backup.

### B14. Pag-update human mag-usab og code

**Sa laptop:** `git add -A`, `git commit`, `git push`.

**Sa server:**

```bash
cd ~/rapidrescue
git fetch origin
git reset --hard origin/branch39     # papason ang bisan unsang gi-edit sa server mismo

cd backend && rm -rf node_modules && npm ci && pm2 restart rapidrescue

cd ../frontend/rapidrescue
sed -i "s#http://localhost:5000/api#/api#" src/services/api.js
rm -rf node_modules && npm ci && npm run build
sudo cp -r dist/. /var/www/rapidrescue/
```

Ang `.env` ug `backend/data/` dili mapapas kay wala sila sa Git. Kung nausab ang mobile app, balika ang B12.

---

## Bahin C: Mga kasagarang problema

| Problema | Solusyon |
| --- | --- |
| `Port 5000 is already in use` | Nagdagan na ang backend. `npm run restart` |
| Dili maka-login ang cellphone (localhost) | Parehas ba og WiFi? Padagana ang terminal isip Administrator kausa para maablihan ang port 5000 |
| `password authentication failed` | Sayop ang password sa `DATABASE_URL` |
| `relation "users" does not exist` | Wala ma-restore ang database (A2 o B7) |
| `502 Bad Gateway` | Patay ang backend: `pm2 logs rapidrescue` |
| `413 Request Entity Too Large` | Susiha ang `client_max_body_size 25m;` sa Nginx |
| Dashboard moingon nga dili maabot ang server | Nalimtan ang `sed` sa dili pa mag-build (B9) |
| Walay moabot nga reset code sa email (cloud) | Tan-awa sa ubos |

**Email sa DigitalOcean:** [gi-block nila ang SMTP ports 25, 465, ug 587](https://docs.digitalocean.com/support/why-is-smtp-blocked/), mao nga **dili modagan ang Gmail reset code** sa Droplet. Pwede ka mangayo sa ilang support nga i-unblock (dili sigurado nga aprobahan), o ilisan ang [mailer.js](backend/utils/mailer.js) aron mogamit og email service nga naay API.

---

## Bahin D: Setup sa office sa CDRRMO

PC sa office ang server. Dili kinahanglan ang Bahin B (cloud). Sunda gikan sa D1 hangtod D7.

- Dashboard sa office: `http://localhost:5173`
- Cellphone (APK): moagi sa internet pinaagi sa Tailscale link

**Ang sekreto:** ang link gikan sa **Tailscale account** + **machine name**. Kung parehas ang duha sa laptop ug sa office PC, parehas ang link, ug **dili na mag-install og APK pag-usab**.

> ⚠️ Walay login check ang kadaghanan sa admin routes (tan-awa ang pasidaan sa Bahin B). Mahitabo usab ni pinaagi sa Tailscale link. Ayoha una sa dili pa gamiton ang tinuod nga data.

### D1. Sa laptop: andama ang permanente nga link (sa dili pa i-build ang APK)

1. Pilia ang account nga magpabilin sa office (mas maayo ang Gmail sa CDRRMO).
   Kung mag-ilis og account: right-click Tailscale icon → **Log out**, dayon **Log in** sa bag-o.
2. https://login.tailscale.com/admin/machines → **⋯** tupad sa laptop → **Edit machine name** → i-off ang auto-generate → `cdrrmo-server`.
3. Sa PowerShell:
   ```powershell
   tailscale funnel reset
   tailscale funnel --bg 5000
   ```
   Kopyaha ang link, sama sa `https://cdrrmo-server.XXXX.ts.net`.
4. Sa `mobile/RapidRescue/constants/api.ts`, ilisi ang link (walay `/` sa tumoy):
   ```ts
   export const TUNNEL_URL = 'https://cdrrmo-server.XXXX.ts.net';
   ```
5. Padagana ang `START-OFFICE.bat`. Sa cellphone nga **naka mobile data**, ablihi ang `https://cdrrmo-server.XXXX.ts.net/api/health`. Kinahanglan `"ok":true`.

### D2. Sa laptop: i-build ang APK

```powershell
cd mobile\RapidRescue
npm install -g eas-cli
eas login
eas build -p android --profile preview
```

I-download ang APK, i-save, i-install sa usa ka cellphone, ug sulayi ang login ug SOS.

### D3. Sa laptop: andama ang dad-onon (USB)

- [ ] Backup sa database: pgAdmin → right-click `rapidrescue_db` → **Backup** → Format: **Custom**
- [ ] Tibuok `rapidrescue` nga folder (apil ang `backend\.env` ug `backend\data`)
- [ ] Installers: Node.js, PostgreSQL 18, Tailscale
- [ ] Ang APK file

> Naa sa USB ang mga password ug valid ID. Ayaw ipahulam, ug papasa pagkahuman.

### D4. Sa laptop: buhii ang link

Buhata ni **sa dili pa** i-setup ang Tailscale sa office PC. Kung dili, mahimong `cdrrmo-server-1` ang ilang pangalan ug mausab ang link.

1. `tailscale funnel reset`
2. Sa admin console → **⋯** tupad sa `cdrrmo-server` → **Remove**.

### D5. Sa office PC: i-install ang system

1. I-install ang Node.js ug PostgreSQL 18. Isulat ang password sa `postgres`.
2. Kopyaha ang `rapidrescue` folder, pananglitan sa `C:\rapidrescue`.
3. pgAdmin → **Create** → Database `rapidrescue_db` → right-click → **Restore** → ang backup file.
4. I-edit ang `backend\.env`: ilisi ang password sa `DATABASE_URL` sa password sa office PC. **Ayaw hilabti ang `JWT_SECRET`.**
5. Sa PowerShell:
   ```powershell
   cd C:\rapidrescue\backend
   npm install
   ```
6. I-double-click ang `START-OFFICE.bat`. Ablihi ang `http://localhost:5173` ug mag-login.

### D6. Sa office PC: Tailscale

1. I-install ang Tailscale ug mag-sign in sa **parehas nga account** sa D1.
2. Admin console → **Edit machine name** → `cdrrmo-server`.
3. `tailscale funnel --bg 5000`
4. **Susiha nga parehas gyud ang link** sa naa sa `api.ts`. Kung lahi, ayaw padayon: ayoha una ang machine name o account.
5. Admin console → **⋯** → **Disable key expiry**.
6. Tailscale icon → **Preferences** → **Run unattended**.

### D7. Sa office PC: auto-start ug katapusang test

1. Windows **Settings → System → Power & sleep** → Sleep: **Never**.
2. `Win + R` → `shell:startup` → `Enter`. Copy ang `START-OFFICE.bat`, dayon **Paste shortcut** sa maong folder.

Mo-andar ang system **inig login sa Windows**. Human mag-brownout, kinahanglan naay mo-login.

**Ayaw gamita** ang `START-CDRRMO.bat` o `INSTALL-STARTUP.bat`: mausab nila ang link sa mobile app. Kung na-install na ang daan nga auto-start, tangtanga:

```powershell
Unregister-ScheduledTask -TaskName 'CDRRMO-AutoStart' -Confirm:$false
```

Test:

- [ ] Naka **mobile data** ang cellphone: maka-login, makapadala og SOS, ug mogawas sa dashboard
- [ ] I-restart ang office PC: mogana gihapon ang APK nga walay usbon
- [ ] Palonga ang WiFi, padala og SOS, i-on pag-usab: moabot ang SOS

### Kung naay problema

| Problema | Susiha |
| --- | --- |
| APK: "Cannot reach CDRRMO" | Naka-on ba ang PC? Nagdagan ba ang backend? `tailscale funnel status` |
| Lahi ang link sa office PC | Account ug machine name (D6) |
| Dili maka-login sa dashboard | PostgreSQL ug password sa `DATABASE_URL` |
| `Port 5000 is already in use` | Nagdagan na ang backend, ayaw na padagana og usab |
