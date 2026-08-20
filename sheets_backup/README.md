# WattSplit cloud backup — one-time setup

This connects the app to your Google Sheet so **every snapshot and bill is
backed up**, and a fresh install on another family member's phone **pulls the
full history**. It uses a tiny Google Apps Script "Web App" bound to your sheet
— no Google sign-in and no key files are shipped inside the APK.

Use any Google Sheet you own as the backup — you paste the script into that
sheet (step 1), so the script and the sheet stay bound together.

## 1. Add the script

1. Open the sheet → **Extensions ▸ Apps Script**.
2. Delete the default `myFunction` stub and **paste all of [`Code.gs`](./Code.gs)**.
3. Change the first line:
   ```js
   var SECRET = 'CHANGE_ME';
   ```
   to a password you pick, e.g. `var SECRET = 'wubet-2018';`
   (letters/numbers, no spaces). Keep it — you'll type it into the app.
4. Click the **Save** (💾) icon.

## 2. Deploy it as a Web App

1. Click **Deploy ▸ New deployment**.
2. Click the gear ⚙ next to "Select type" → **Web app**.
3. Set:
   - **Execute as:** `Me`
   - **Who has access:** `Anyone`
4. **Deploy**. Google asks you to authorise — approve it (it's your own script).
   If it warns "Google hasn't verified this app", click **Advanced ▸ Go to
   (project) ▸ Allow** — this is expected for a personal script.
5. Copy the **Web app URL** (ends in `/exec`).

> Changed the code later? Use **Deploy ▸ Manage deployments ▸ ✏️ Edit ▸
> Version: New version** so the URL stays the same.

## 3. Connect the app

On each phone: **Settings ▸ Backup & Sync**
- Turn on **Auto-backup to Google Sheets**.
- Paste the **Web app URL** into *Web App URL*.
- Type the **same SECRET** into *Shared secret*.
- Tap **Sync now**. You should see *All records backed up*.

That's it. From now on every change is backed up automatically, and each install
pulls the shared history on launch.

### Optional: ship a pre-configured APK (zero setup for family)

Bake the URL + secret into the build so relatives don't type anything:

```bash
/opt/flutter/bin/flutter build apk \
  --dart-define=WATT_SYNC_URL='https://script.google.com/macros/s/…/exec' \
  --dart-define=WATT_SYNC_TOKEN='wubet-2018'
```

Anyone who installs that APK is connected on first launch (they can still change
it in Settings).

## How it works / notes

- Two tabs are created automatically: **Snapshots** and **Bills**. The last
  column, `json`, is the exact record the app restores from; the other columns
  (`date`, `mainMeter`, period, amount…) are there so you can read the sheet.
- Sync is **last-write-wins** by `updatedAt`. Editing the same record on two
  offline phones keeps the most recently saved edit.
- Deletes are stored as a tombstone (`deleted = TRUE`) so a deletion on one
  phone also removes the record on the others after they sync. Don't delete
  those rows by hand or the record can reappear.
- The `SECRET` is a shared password, not bank-grade security. Anyone with the
  URL **and** the secret can read/write the sheet — fine for a private family
  app. Rotate it by changing `SECRET`, re-deploying a new version, and updating
  each phone.
