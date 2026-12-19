var DS_ORDER = ['main', 'keys', 'disks', 'health', 'bitlocker', 'apps', 'odi_main', 'odi_apps', 'odi_disks', 'odi_health'];
var DS_TITLE = {
  main: 'All Xceed Computers main report',
  keys: 'Windows 10 installed key',
  disks: 'Hard Disk serial number reports',
  health: 'Disk Health Percentage',
  bitlocker: 'BitLocker Recovery Password',
  apps: 'All Installed Applications',
  odi_main: 'Odigeo Computers main report',
  odi_apps: 'Odigeo Installed Applications',
  odi_disks: 'Odigeo Hard Disk serial number report',
  odi_health: 'Odigeo Disk Health Percentage'
};
var MAX_RUN_MS = 270000;

function installTrigger() {
  ScriptApp.getProjectTriggers().forEach(function (t) {
    if (t.getHandlerFunction() === 'autoReportsTick') ScriptApp.deleteTrigger(t);
  });
  ScriptApp.newTrigger('autoReportsTick').timeBased().everyMinutes(5).create();
}

function cfg_(k) {
  var v = PropertiesService.getScriptProperties().getProperty(k);
  if (!v) throw new Error('Missing script property: ' + k);
  return v;
}

function rpc_(fn, extra) {
  var url = cfg_('SUPABASE_URL').replace(/\/+$/, '') + '/rest/v1/rpc/' + fn;
  var anon = cfg_('SUPABASE_ANON_KEY');
  var body = JSON.stringify({ payload: Object.assign({ username: '__autoreports__', password: cfg_('AUTO_TOKEN') }, extra || {}) });
  var last = null;
  for (var t = 0; t < 3; t++) {
    try {
      var r = UrlFetchApp.fetch(url, {
        method: 'post',
        contentType: 'application/json',
        headers: { apikey: anon, Authorization: 'Bearer ' + anon },
        payload: body,
        muteHttpExceptions: true
      });
      var code = r.getResponseCode();
      var txt = r.getContentText();
      if (code >= 200 && code < 300) return txt ? JSON.parse(txt) : null;
      var msg = txt;
      try { var j = JSON.parse(txt); msg = j.message || txt; } catch (e) {}
      last = new Error(msg + ' (HTTP ' + code + ')');
      if (code >= 400 && code < 500 && code !== 429 && code !== 408) throw last;
    } catch (e) {
      last = e;
      if (/Permission denied|\(HTTP 4(?!29|08)/.test(String(e.message))) throw e;
    }
    Utilities.sleep(1000 * (t + 1));
  }
  throw last;
}

function getFailed_() {
  try { return JSON.parse(PropertiesService.getScriptProperties().getProperty('FAILED_IDS') || '{}'); } catch (e) { return {}; }
}

function setFailed_(o) {
  var cut = Date.now() - 20 * 86400000;
  Object.keys(o).forEach(function (k) { if (o[k] < cut) delete o[k]; });
  PropertiesService.getScriptProperties().setProperty('FAILED_IDS', JSON.stringify(o));
}

function notifyFallback_(subject, body) {
  try { MailApp.sendEmail(Session.getEffectiveUser().getEmail(), subject, body); } catch (e) {}
}

function logRemote_(o) {
  try {
    rpc_('dl_auto_agent_log', o);
  } catch (e) {
    if (o.notify) notifyFallback_('Auto Report ' + o.status + ' - ' + o.dataset, String(o.details || '') + '\n\n(App log unavailable: ' + e.message + ')');
  }
}

var IDLE_POLL_MIN = 30;
var PRE_WINDOW_MIN = 5;

function cairoNow_() {
  var d = new Date();
  var dow = Number(Utilities.formatDate(d, 'Africa/Cairo', 'u')) % 7;
  var hm = Utilities.formatDate(d, 'Africa/Cairo', 'HH:mm').split(':');
  return { dow: dow, mins: Number(hm[0]) * 60 + Number(hm[1]), date: Utilities.formatDate(d, 'Africa/Cairo', 'yyyy-MM-dd') };
}

function windowSlot_(s, now, windowMin) {
  var times = [s.send_time || '08:00'];
  if (s.send_time2) times.push(s.send_time2);
  for (var i = 0; i < times.length; i++) {
    var r = slotFor_(s, times[i], now, windowMin);
    if (r) return r;
  }
  return null;
}

function slotFor_(s, tm, now, windowMin) {
  var p = String(tm).split(':');
  var t = Number(p[0]) * 60 + Number(p[1]);
  var diff = (now.mins - t + 1440) % 1440;
  var pre = diff >= 1440 - PRE_WINDOW_MIN;
  if (!pre && diff > windowMin) return null;
  var day = pre ? (now.dow + 1) % 7 : now.dow;
  if (s.freq === 'weekly' && Number(s.weekday) !== day) return null;
  return (pre ? 'next:' : '') + now.date + ' ' + tm;
}

function sendOutbox_() {
  var rows = rpc_('sp_mail_pull', {});
  if (!rows || !rows.length) return;
  var ok = [], fail = [];
  rows.forEach(function (r) {
    try { MailApp.sendEmail(r.to, r.subject, r.body); ok.push(r.id); }
    catch (e) { fail.push({ id: r.id, err: String(e && e.message ? e.message : e) }); }
  });
  rpc_('sp_mail_done', { ok: ok, fail: fail });
}

function runOutbox_() {
  var lock = LockService.getScriptLock();
  if (!lock.tryLock(25000)) return ContentService.createTextOutput('busy');
  try { sendOutbox_(); return ContentService.createTextOutput('ok'); }
  catch (err) { return ContentService.createTextOutput('error'); }
  finally { lock.releaseLock(); }
}

function doPost(e) { return runOutbox_(); }

function doGet(e) { return runOutbox_(); }

function autoReportsTick() {
  var lock = LockService.getScriptLock();
  if (!lock.tryLock(15000)) return;
  var started = Date.now();
  try { runOutbox_(); } catch (e) {}
  try {
    var props = PropertiesService.getScriptProperties();
    var cache = null;
    try { cache = JSON.parse(props.getProperty('CONF_CACHE') || 'null'); } catch (e) {}
    var now = cairoNow_();
    var windowMin = cache && cache.window ? cache.window : 15;
    var inWin = {};
    if (cache && cache.enabled) {
      (cache.settings || []).forEach(function (s) {
        var slot = windowSlot_(s, now, windowMin);
        if (slot && props.getProperty('OK_' + s.dataset) !== slot) inWin[s.dataset] = slot;
      });
    }
    var lastPoll = cache ? Number(cache.at || 0) : 0;
    var due = !cache || Date.now() - lastPoll >= IDLE_POLL_MIN * 60000 - 30000 || Object.keys(inWin).length > 0;
    if (!due) return;

    var conf = rpc_('dl_auto_agent_config', {});
    props.setProperty('CONF_CACHE', JSON.stringify({ at: Date.now(), enabled: !!(conf && conf.enabled), window: (conf && conf.check_every_min) || 15, settings: (conf && conf.settings) || [] }));
    if (!conf || !conf.enabled) return;
    var forced = conf.flags && conf.flags.run_requested;
    if (conf.flags && conf.flags.retry_requested) props.setProperty('FAILED_IDS', '{}');

    windowMin = conf.check_every_min || 15;
    var overdueSet = {};
    (conf.overdue || []).forEach(function (o) {
      overdueSet[o.dataset] = true;
      logRemote_({
        dataset: o.dataset, status: 'missing', ukey: o.ukey, notify: true,
        details: DS_TITLE[o.dataset] + ' was expected at ' + o.expected + ' (Cairo time) but no matching email has been processed yet.'
      });
    });

    var done = {};
    (conf.done || []).forEach(function (k) { done[k] = true; });
    var settings = {};
    (conf.settings || []).forEach(function (s) { settings[s.dataset] = s; });
    var slots = {};
    Object.keys(settings).forEach(function (ds) {
      var sl = windowSlot_(settings[ds], now, windowMin);
      if (sl) slots[ds] = sl;
    });

    DS_ORDER.forEach(function (ds) {
      var s = settings[ds];
      if (!s) return;
      if (!forced && !slots[ds] && !overdueSet[ds]) return;
      if (!forced && slots[ds] && props.getProperty('OK_' + ds) === slots[ds]) return;
      if (Date.now() - started > MAX_RUN_MS) return;
      try {
        var ok = processDataset_(ds, s, done, conf.counts || {});
        if (ok && slots[ds]) props.setProperty('OK_' + ds, slots[ds]);
      } catch (e) {
        logRemote_({ dataset: ds, status: 'failed', notify: true, details: 'Unexpected error while checking email for ' + DS_TITLE[ds] + ': ' + (e && e.message ? e.message : e) });
      }
    });
  } finally {
    lock.releaseLock();
  }
}

function runNow() {
  PropertiesService.getScriptProperties().deleteProperty('CONF_CACHE');
  autoReportsTick();
}

function esc_(v) { return String(v).replace(/"/g, ''); }

function findCandidates_(ds, s, done) {
  var days = s.freq === 'weekly' ? 10 : 4;
  var q = 'from:(' + esc_(s.sender) + ') has:attachment newer_than:' + days + 'd';
  if (s.subject_contains) q += ' subject:("' + esc_(s.subject_contains) + '")';
  var threads = GmailApp.search(q, 0, 30);
  var failed = getFailed_();
  var senderLc = String(s.sender).toLowerCase();
  var subjLc = s.subject_contains ? String(s.subject_contains).toLowerCase() : '';
  var fileLc = s.filename_contains ? String(s.filename_contains).toLowerCase() : '';
  var cutoff = Date.now() - days * 86400000;
  var out = [];
  threads.forEach(function (th) {
    th.getMessages().forEach(function (m) {
      if (m.getDate().getTime() < cutoff) return;
      if (String(m.getFrom()).toLowerCase().indexOf(senderLc) === -1) return;
      if (subjLc && String(m.getSubject()).toLowerCase().indexOf(subjLc) === -1) return;
      var att = m.getAttachments({ includeInlineImages: false, includeAttachments: true }).filter(function (a) {
        var n = String(a.getName()).toLowerCase();
        return /\.xlsx$/.test(n) && (!fileLc || n.indexOf(fileLc) !== -1);
      });
      if (!att.length) return;
      var key = ds + ':' + m.getId();
      if (done[key] || failed[key]) return;
      out.push({ key: key, id: m.getId(), date: m.getDate(), subject: m.getSubject(), att: att[0] });
    });
  });
  out.sort(function (a, b) { return a.date - b.date; });
  return out;
}

function processDataset_(ds, s, done, counts) {
  var cands = findCandidates_(ds, s, done);
  if (!cands.length) return false;
  var newest = cands[cands.length - 1];
  cands.slice(0, -1).forEach(function (c) {
    logRemote_({ dataset: ds, status: 'skipped', ukey: c.key, subject: c.subject, fileName: c.att.getName(), details: 'Skipped: a newer email with the same report was available.', notify: false });
  });
  var stage = 'reading attachment';
  var fileName = newest.att.getName();
  var info = 'Email: "' + newest.subject + '" (' + Utilities.formatDate(newest.date, 'Africa/Cairo', 'yyyy-MM-dd HH:mm') + '), file: ' + fileName + '. ';
  try {
    var grid = xlsxToRows_(newest.att.copyBlob());
    stage = 'validating the report';
    var data = PARSERS[ds](grid);
    if (!data.length || (ds === 'apps' && !data.length)) throw new Error('No data rows were found in the file.');
    var current = Number(counts[ds] || 0);
    var size = data.length;
    if (current >= 200 && size < current * 0.5) {
      throw new Error('The file has only ' + size + ' ' + (ds === 'apps' ? 'computers' : 'rows') + ' but the current data has ' + current + '. This looks like a partial or wrong report.');
    }
    stage = 'uploading';
    var res = UPLOADERS[ds](data, fileName);
    logRemote_({ dataset: ds, status: 'success', ukey: newest.key, subject: newest.subject, fileName: fileName, rows: size, notify: true, details: DS_TITLE[ds] + ' updated successfully. ' + res + ' ' + info });
    return true;
  } catch (e) {
    var failed = getFailed_();
    failed[newest.key] = Date.now();
    setFailed_(failed);
    var partial = stage === 'uploading' ? ' Update was stopped; part of the rows may already be updated. Fix the cause then press Retry in Auto Reports settings.' : ' Nothing was changed in the data. After fixing the report press Retry in Auto Reports settings.';
    logRemote_({
      dataset: ds, status: 'failed', ukey: 'failed:' + newest.key, subject: newest.subject, fileName: fileName, notify: true,
      details: 'Update of ' + DS_TITLE[ds] + ' STOPPED while ' + stage + '. Reason: ' + (e && e.message ? e.message : e) + '.' + partial + ' ' + info
    });
    return true;
  }
}

function xlsxToRows_(blob) {
  blob.setContentType('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
  var meta = { name: 'tmp-autoreport-' + Date.now(), mimeType: 'application/vnd.google-apps.spreadsheet' };
  var f;
  if (Drive.Files.create) f = Drive.Files.create(meta, blob);
  else f = Drive.Files.insert({ title: meta.name, mimeType: meta.mimeType }, blob, { convert: true });
  try {
    var ss = SpreadsheetApp.openById(f.id);
    var sh = ss.getSheets()[0];
    var tz = ss.getSpreadsheetTimeZone();
    var vals = sh.getDataRange().getValues();
    var out = new Array(vals.length);
    for (var i = 0; i < vals.length; i++) {
      var r = vals[i], n = new Array(r.length);
      for (var j = 0; j < r.length; j++) {
        var v = r[j];
        if (v === '') n[j] = null;
        else if (v instanceof Date) n[j] = { d: Utilities.formatDate(v, tz, "yyyy-MM-dd'T'HH:mm:ss") };
        else n[j] = v;
      }
      out[i] = n;
    }
    return out;
  } finally {
    try { DriveApp.getFileById(f.id).setTrashed(true); } catch (e) {}
  }
}

function s_(v) {
  if (v == null) return '';
  if (typeof v === 'object' && v.d) return v.d;
  return String(v).trim();
}

function ser_(v) {
  if (v && typeof v === 'object' && v.d) return v.d;
  if (typeof v !== 'number') return '';
  var d = new Date(Math.round((v - 25569) * 86400) * 1000);
  return isNaN(d.getTime()) ? '' : d.toISOString().slice(0, 19);
}

function findHeader_(rows, need, label) {
  var best = null;
  for (var i = 0; i < Math.min(rows.length, 10); i++) {
    var r = rows[i] || [], m = {};
    r.forEach(function (v, j) { if (v != null) m[s_(v)] = j; });
    var miss = need.filter(function (n) { return !(n in m); });
    if (!miss.length) return { i: i, m: m };
    if (!best || miss.length < best.miss.length) best = { miss: miss };
  }
  throw new Error('This is not the "' + label + '" report. Missing columns: ' + (best ? best.miss.join(', ') : need.join(', ')));
}

function parseMain_(rows) {
  var h = findHeader_(rows, ['Computer Name', 'Computer Serial Number', 'Computer AD Path', 'Computer MAC Address', 'Computer Current User Name', 'Computer Successful Scan Date', 'Computer IP Address', 'Computer O/S Name', 'Computer SP / Release', 'Computer Memory', 'Computer TPM State', 'Computer TPM Version'], DS_TITLE.main);
  var m = h.m, out = [];
  for (var j = h.i + 1; j < rows.length; j++) {
    var r = rows[j]; if (!r) continue;
    var n = s_(r[m['Computer Name']]); if (!n) continue;
    out.push([n, s_(r[m['Computer Serial Number']]), s_(r[m['Computer AD Path']]), s_(r[m['Computer Current User Name']]).replace(/\s*\(locked\)\s*$/i, ''), s_(r[m['Computer O/S Name']]), s_(r[m['Computer SP / Release']]), s_(r[m['Computer MAC Address']]), s_(r[m['Computer IP Address']]), ser_(r[m['Computer Successful Scan Date']]), s_(r[m['Computer Memory']]), ('Computer Current User Display Name' in m) ? s_(r[m['Computer Current User Display Name']]) : '', s_(r[m['Computer TPM State']]), s_(r[m['Computer TPM Version']])]);
  }
  return out;
}

function parseHealth_(rows) {
  var P = 'PowerShell (Disk Health Percentage) ';
  var h = findHeader_(rows, ['Computer Name', 'Computer Serial Number', P + 'Model', P + 'Serial', P + 'Health', P + 'Temp', P + 'Letter'], DS_TITLE.health);
  var m = h.m, out = [];
  for (var j = h.i + 1; j < rows.length; j++) {
    var r = rows[j]; if (!r) continue;
    var n = s_(r[m['Computer Name']]); if (!n) continue;
    var sn = s_(r[m[P + 'Serial']]); if (!sn) continue;
    var pm = /\(\s*(\d+)\s*%\s*\)/.exec(s_(r[m[P + 'Health']])), tm = /(-?\d+)\s*C/i.exec(s_(r[m[P + 'Temp']]));
    var sm = /^[A-Za-z]+/.exec(s_(r[m[P + 'Health']]));
    out.push([n, s_(r[m[P + 'Model']]), sn, pm ? pm[1] : '', tm ? tm[1] : '', s_(r[m[P + 'Letter']]), sm ? sm[0] : '']);
  }
  return out;
}

function parseKeys_(rows) {
  var h = findHeader_(rows, ['Computer Name', 'Computer O/S Architecture', 'PowerShell (Get insatlled windows key) String'], DS_TITLE.keys);
  var m = h.m, out = [], re = /Installed Key:\s*([A-Z0-9]{5}(?:-[A-Z0-9]{5}){4})/i;
  for (var j = h.i + 1; j < rows.length; j++) {
    var r = rows[j]; if (!r) continue;
    var n = s_(r[m['Computer Name']]); if (!n) continue;
    var mk = re.exec(s_(r[m['PowerShell (Get insatlled windows key) String']]));
    var key = mk ? mk[1].toUpperCase() : '', arch = s_(r[m['Computer O/S Architecture']]);
    if (key || arch) out.push([n, arch, key, ('Computer Serial Number' in m) ? s_(r[m['Computer Serial Number']]) : '']);
  }
  return out;
}

function parseDisks_(rows) {
  var found = false, cur = null, out = [];
  for (var i = 0; i < rows.length; i++) {
    var r = rows[i]; if (!r) continue;
    var a = r[0];
    if (a === 'Computer Model') { if (String(r[6]).indexOf('SMART') !== -1) found = true; continue; }
    if (a != null && s_(a) !== '' && r[1] == null && r[2] == null && rows[i + 1] && rows[i + 1][0] === 'Computer Model') { cur = s_(a); continue; }
    if (cur && (r[2] != null || r[3] != null)) out.push([cur, s_(r[2]), s_(r[3]), s_(r[4]), r[5] == null ? '' : String(r[5]), s_(r[6])]);
  }
  if (!found) throw new Error('This is not the "' + DS_TITLE.disks + '" report. The Computer Model / SMART header was not found.');
  return out;
}

function goodSerial_(v) {
  var t = s_(v).toLowerCase();
  if (t.length < 4) return false;
  if (/^(invalid|none|n\/a|na|null|unknown|default string|to be filled by o\.?e\.?m\.?|system serial number|not applicable|not specified|oem|o\.e\.m\.?|0+|x+|-+|\.+)$/.test(t)) return false;
  if (/^(.)\1+$/.test(t)) return false;
  return true;
}

function parseApps_(rows) {
  var h = -1, ci = -1, si = -1, ni = -1, vi = -1, di = -1;
  for (var i = 0; i < Math.min(rows.length, 10); i++) {
    var r = rows[i]; if (!r) continue;
    var c = -1, sr = -1, n = -1, v = -1, d = -1;
    for (var j = 0; j < r.length; j++) {
      var t = s_(r[j]).toLowerCase();
      if (t === 'computer name') c = j;
      else if (t === 'computer serial number' || t === 'serial number') sr = j;
      else if (t === 'name') n = j;
      else if (t.indexOf('application version') === 0 || t === 'version') v = j;
      else if (t.indexOf('scan date') !== -1) d = j;
    }
    if (sr >= 0 && n >= 0) { h = i; ci = c; si = sr; ni = n; vi = v; di = d; break; }
  }
  if (h < 0) throw new Error('This is not the "' + DS_TITLE.apps + '" report by Computer Serial Number (columns Computer Serial Number and Name were not found).');
  var map = {}, order = [];
  for (var k = h + 1; k < rows.length; k++) {
    var x = rows[k]; if (!x) continue;
    var sv = s_(x[si]), an = s_(x[ni]), cn = ci >= 0 ? s_(x[ci]) : '';
    if (!an) continue;
    var gs = goodSerial_(sv);
    if (!gs && !cn) continue;
    var key = gs ? 's:' + sv.toLowerCase() : 'n:' + cn.toLowerCase();
    if (!map[key]) { map[key] = { s: gs ? sv : '', names: {}, nord: [] }; order.push(key); }
    var g = map[key], nk = cn.toLowerCase();
    if (!g.names[nk]) { g.names[nk] = { c: cn || sv, s: g.s, d: '', a: [] }; g.nord.push(nk); }
    var o = g.names[nk];
    o.a.push([an, vi >= 0 && x[vi] != null ? s_(x[vi]) : '']);
    if (di >= 0) { var dd = ser_(x[di]); if (dd && dd > o.d) o.d = dd; }
  }
  var out = [];
  order.forEach(function (key) {
    var g = map[key], best = null;
    g.nord.forEach(function (nk) { var o = g.names[nk]; if (!best || o.d >= best.d) best = o; });
    if (best && best.a.length) out.push(best);
  });
  return out;
}

function parseOdiMain_(rows) {
  var h = findHeader_(rows, ['Computer Name', 'Computer Serial Number', 'Computer AD Path', 'Computer Successful Scan Date', 'PowerShell (Travel Port Client ID (2)) String'], DS_TITLE.odi_main);
  var m = h.m, out = [];
  function g(r, k) { return (k in m) ? s_(r[m[k]]) : ''; }
  for (var j = h.i + 1; j < rows.length; j++) {
    var r = rows[j]; if (!r) continue;
    var n = s_(r[m['Computer Name']]); if (!n) continue;
    var cid = g(r, 'PowerShell (Travel Port Client ID (2)) String').replace(/^\s*Client Identifier\s*:\s*/i, '').trim();
    out.push([n, g(r, 'Computer Serial Number'), g(r, 'Computer AD Path'), g(r, 'Computer Current User Name').replace(/\s*\(locked\)\s*$/i, ''), g(r, 'Computer O/S Name'), g(r, 'Computer SP / Release'), g(r, 'Computer MAC Address'), g(r, 'Computer IP Address'), ser_(r[m['Computer Successful Scan Date']]), g(r, 'Computer Memory'), g(r, 'Computer Current User Display Name'), g(r, 'Computer TPM State'), g(r, 'Computer TPM Version'), cid]);
  }
  return out;
}

function parseOdiDisks_(rows) {
  var h = findHeader_(rows, ['Computer Name', 'Computer Serial Number', 'Disk Drive Physical Disk Type', 'Disk Drive Model', 'Disk Drive Serial Number', 'Disk Drive Size GB', 'Disk Drive SMART Status'], DS_TITLE.odi_disks);
  var m = h.m, items = [], newest = {};
  var di = 'Computer Successful Scan Date' in m ? m['Computer Successful Scan Date'] : -1;
  for (var j = h.i + 1; j < rows.length; j++) {
    var r = rows[j]; if (!r) continue;
    var n = s_(r[m['Computer Name']]); if (!n) continue;
    var dt = s_(r[m['Disk Drive Physical Disk Type']]), dm = s_(r[m['Disk Drive Model']]);
    if (!dt && !dm) continue;
    var cs = s_(r[m['Computer Serial Number']]), sc = di >= 0 ? ser_(r[di]) : '';
    var key = goodSerial_(cs) ? cs.toLowerCase() : 'n:' + n.toLowerCase();
    if (!newest[key] || sc > newest[key].sc || (sc === newest[key].sc && n.toLowerCase() === newest[key].n)) newest[key] = { n: n.toLowerCase(), sc: sc };
    items.push({ key: key, n: n.toLowerCase(), row: [n, dt, dm, s_(r[m['Disk Drive Serial Number']]), r[m['Disk Drive Size GB']] == null ? '' : String(r[m['Disk Drive Size GB']]), s_(r[m['Disk Drive SMART Status']]), goodSerial_(cs) ? cs : ''] });
  }
  return items.filter(function (x) { return newest[x.key].n === x.n; }).map(function (x) { return x.row; });
}

var PARSERS = { main: parseMain_, keys: parseKeys_, disks: parseDisks_, health: parseHealth_, bitlocker: parseBitlocker_, apps: parseApps_, odi_main: parseOdiMain_, odi_apps: parseApps_, odi_disks: parseOdiDisks_, odi_health: parseHealth_ };

function parseBitlocker_(rows) {
  var P = 'PowerShell (Bitlocker Recovery Password) ';
  var h = findHeader_(rows, ['Computer Name', P + 'KeyProtectorId', P + 'RecoveryPassword'], DS_TITLE.bitlocker);
  var m = h.m, out = [];
  for (var j = h.i + 1; j < rows.length; j++) {
    var r = rows[j]; if (!r) continue;
    var n = s_(r[m['Computer Name']]); if (!n) continue;
    var id = s_(r[m[P + 'KeyProtectorId']]), pw = s_(r[m[P + 'RecoveryPassword']]);
    if (id || pw) out.push([n, id, pw, ('Computer Current User Name' in m) ? s_(r[m['Computer Current User Name']]) : '', ('Computer Serial Number' in m) ? s_(r[m['Computer Serial Number']]) : '']);
  }
  return out;
}

function groupChunks_(data, size) {
  var gm = {}, order = [];
  data.forEach(function (r) {
    var g = String(r[0]).toLowerCase();
    if (!gm[g]) { gm[g] = []; order.push(g); }
    gm[g].push(r);
  });
  var chunks = [], cur = [];
  order.forEach(function (g) {
    var rows = gm[g];
    if (cur.length && cur.length + rows.length > size) { chunks.push(cur); cur = []; }
    cur = cur.concat(rows);
  });
  if (cur.length) chunks.push(cur);
  return chunks;
}

function uploadMerge_(ds, data, fileName) {
  var chunks = [];
  if (ds === 'main') {
    var mm = {}, order = [];
    data.forEach(function (r) {
      var k = String(r[0]).toLowerCase();
      if (!(k in mm)) order.push(k);
      mm[k] = r;
    });
    var arr = order.map(function (k) { return mm[k]; });
    for (var i = 0; i < arr.length; i += 300) chunks.push(arr.slice(i, i + 300));
  } else {
    chunks = groupChunks_(data, 2000);
  }
  for (var c = 0; c < chunks.length; c++) rpc_('dl_merge_chunk', { dataset: ds, rows: chunks[c] });
  var fin = rpc_('dl_merge_finish', { dataset: ds, fileName: fileName });
  return 'Total now: ' + fin.rows + ' (file rows: ' + data.length + ').';
}

function uploadHealth_(data, fileName) {
  var chunks = groupChunks_(data, 1500);
  var tot = { total: 0, matched: 0, no_computer: 0, unmatched: 0 };
  for (var i = 0; i < chunks.length; i++) {
    var r = rpc_('dl_health_chunk', { mode: 'update', first: i === 0, rows: chunks[i] });
    tot.total += r.total; tot.matched += r.matched; tot.no_computer += r.no_computer; tot.unmatched += r.unmatched;
  }
  rpc_('dl_health_finish', { fileName: fileName, mode: 'update' });
  return tot.matched + ' of ' + tot.total + ' disks matched, ' + tot.no_computer + ' skipped (computer not in Hard Disk report), ' + tot.unmatched + ' unmatched.';
}

function uploadApps_(data, fileName) {
  var chunks = [], cur = [], cnt = 0;
  data.forEach(function (c) {
    if (cur.length && (cnt + c.a.length > 6000 || cur.length >= 400)) { chunks.push(cur); cur = []; cnt = 0; }
    cur.push(c); cnt += c.a.length;
  });
  if (cur.length) chunks.push(cur);
  var ad = 0, up = 0, sk = 0;
  for (var i = 0; i < chunks.length; i++) {
    var r = rpc_('installed_apps_merge_chunk', { computers: chunks[i] });
    ad += r.added; up += r.updated; sk += r.skipped;
  }
  var fin = rpc_('installed_apps_merge_finish', { fileName: fileName });
  return fin.computers + ' computers, ' + fin.apps + ' apps (' + ad + ' added, ' + up + ' updated' + (sk ? ', ' + sk + ' skipped as older' : '') + ').';
}

var UPLOADERS = {
  main: function (d, f) { return uploadMerge_('main', d, f); },
  keys: function (d, f) { return uploadMerge_('keys', d, f); },
  disks: function (d, f) { return uploadMerge_('disks', d, f); },
  bitlocker: function (d, f) { return uploadMerge_('bitlocker', d, f); },
  health: uploadHealth_,
  apps: uploadApps_,
  odi_main: function (d, f) { return uploadMerge_('main', d, '[Odigeo] ' + f); },
  odi_apps: function (d, f) { return uploadApps_(d, '[Odigeo] ' + f); },
  odi_disks: function (d, f) { return uploadMerge_('disks', d, '[Odigeo] ' + f); },
  odi_health: function (d, f) { return uploadHealth_(d, '[Odigeo] ' + f); }
};
