/**
 * WattSplit — Google Sheets backup backend (Apps Script Web App).
 *
 * One-time setup:
 *   1. Open your sheet ▸ Extensions ▸ Apps Script.
 *   2. Delete anything there, paste this whole file.
 *   3. Set SECRET below to a value you choose (letters/numbers, no spaces).
 *   4. Deploy ▸ New deployment ▸ type "Web app".
 *        Execute as:   Me
 *        Who has access: Anyone
 *      Deploy, authorise, and COPY the Web app URL.
 *   5. In the app: Settings ▸ Backup & Sync ▸ paste the URL + the same SECRET.
 *
 * The app authenticates with SECRET (a shared password). Nothing else — no
 * Google sign-in, no key file — is shipped in the APK.
 */

var SECRET = 'CHANGE_ME';

// Leave blank when the script is bound to its sheet (Extensions ▸ Apps Script
// from inside the sheet), which is the setup in the README — it then backs up
// that sheet automatically. Only set an ID to run the script standalone.
var SPREADSHEET_ID = '';

var SHEETS = {
  snapshot: {
    name: 'Snapshots',
    headers: ['id', 'updatedAt', 'deleted', 'date', 'mainMeter', 'subMeter', 'json']
  },
  bill: {
    name: 'Bills',
    headers: ['id', 'updatedAt', 'deleted', 'period', 'totalAmount', 'yourShare', 'json']
  }
};

function doGet() {
  return _json({ ok: true, service: 'WattSplit backup', hint: 'POST JSON to sync.' });
}

function doPost(e) {
  var lock = LockService.getScriptLock();
  lock.waitLock(30000);
  try {
    var req = JSON.parse(e.postData.contents);
    if (req.token !== SECRET) return _json({ ok: false, error: 'Unauthorized' });

    if (req.action === 'pull') {
      return _json({ ok: true, snapshots: _read('snapshot'), bills: _read('bill') });
    }
    if (req.action === 'push') {
      _write(req.ops || []);
      return _json({ ok: true, written: (req.ops || []).length });
    }
    return _json({ ok: false, error: 'Unknown action' });
  } catch (err) {
    return _json({ ok: false, error: String(err) });
  } finally {
    lock.releaseLock();
  }
}

function _ss() {
  return SPREADSHEET_ID ? SpreadsheetApp.openById(SPREADSHEET_ID)
                        : SpreadsheetApp.getActiveSpreadsheet();
}

function _sheet(type) {
  var def = SHEETS[type];
  var ss = _ss();
  var sh = ss.getSheetByName(def.name);
  if (!sh) sh = ss.insertSheet(def.name);
  var first = sh.getRange(1, 1, 1, def.headers.length).getValues()[0];
  var ok = true;
  for (var i = 0; i < def.headers.length; i++) {
    if (first[i] !== def.headers[i]) { ok = false; break; }
  }
  if (!ok) {
    sh.getRange(1, 1, 1, def.headers.length).setValues([def.headers]);
    sh.setFrozenRows(1);
  }
  return sh;
}

function _read(type) {
  var def = SHEETS[type];
  var sh = _sheet(type);
  var last = sh.getLastRow();
  if (last < 2) return [];
  var values = sh.getRange(2, 1, last - 1, def.headers.length).getValues();
  var col = {};
  def.headers.forEach(function (h, i) { col[h] = i; });
  var out = [];
  for (var r = 0; r < values.length; r++) {
    var row = values[r];
    var id = row[col.id];
    if (id === '' || id === null) continue;
    out.push({
      id: String(id),
      updatedAt: Number(row[col.updatedAt]) || 0,
      deleted: row[col.deleted] === true || row[col.deleted] === 'TRUE',
      json: row[col.json] ? String(row[col.json]) : ''
    });
  }
  return out;
}

function _write(ops) {
  var maps = {};
  for (var t in SHEETS) maps[t] = _index(t);
  for (var i = 0; i < ops.length; i++) {
    var op = ops[i];
    if (SHEETS[op.type]) _upsert(op, maps[op.type]);
  }
}

function _index(type) {
  var def = SHEETS[type];
  var sh = _sheet(type);
  var last = sh.getLastRow();
  var map = { sheet: sh, def: def, ids: {}, next: last + 1 };
  if (last >= 2) {
    var ids = sh.getRange(2, 1, last - 1, 1).getValues();
    for (var r = 0; r < ids.length; r++) {
      var id = ids[r][0];
      if (id !== '' && id !== null) map.ids[String(id)] = r + 2;
    }
  }
  return map;
}

function _upsert(op, map) {
  var def = map.def;
  var rowNum = map.ids[String(op.id)];
  if (!rowNum) { rowNum = map.next; map.next++; map.ids[String(op.id)] = rowNum; }
  var values = def.headers.map(function (h) {
    if (h === 'id') return op.id;
    if (h === 'updatedAt') return Number(op.updatedAt) || 0;
    if (h === 'deleted') return op.deleted === true;
    if (h === 'json') return op.record ? JSON.stringify(op.record) : (op.json || '');
    return (op.fields && op.fields[h] !== undefined && op.fields[h] !== null)
      ? op.fields[h] : '';
  });
  map.sheet.getRange(rowNum, 1, 1, def.headers.length).setValues([values]);
}

function _json(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}
