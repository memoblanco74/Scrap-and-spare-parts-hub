var BK_URL="https://auurmvfaqkxaxowxoqkl.supabase.co";
var BK_FOLDER="1s-bB_CfYAUSMoh462P6QjPeOkDrTotEv";
var BK_KEEP=14;
var BK_PAGE=1000;
var BK_PART_ROWS=20000;
var BK_BUDGET_MS=270000;

function bkKey(){
  var k=PropertiesService.getScriptProperties().getProperty("SB_SERVICE_KEY");
  if(!k)throw new Error("SB_SERVICE_KEY missing in Script Properties");
  return k;
}

function bkFetch(path,extra){
  var k=bkKey();
  var h={apikey:k,Authorization:"Bearer "+k};
  if(extra)for(var x in extra)h[x]=extra[x];
  var r;
  for(var i=0;i<3;i++){
    r=UrlFetchApp.fetch(BK_URL+"/rest/v1/"+path,{headers:h,muteHttpExceptions:true});
    if(r.getResponseCode()<300)return r;
    Utilities.sleep(1500*(i+1));
  }
  throw new Error("HTTP "+r.getResponseCode()+" "+path.slice(0,60)+" "+r.getContentText().slice(0,200));
}

function bkTables(){
  var spec=JSON.parse(bkFetch("").getContentText());
  var defs=spec.definitions||{};
  return Object.keys(defs).sort().map(function(n){
    var props=defs[n].properties||{};
    var cols=Object.keys(props);
    var pk=cols.filter(function(c){return String(props[c].description||"").indexOf("<pk/>")>=0});
    return {t:n,order:(pk.length?pk:cols).join(",")};
  });
}

function bkTotal(r){
  var h=r.getHeaders();
  for(var k in h)if(k.toLowerCase()==="content-range"){
    var p=String(h[k]).split("/")[1];
    var n=parseInt(p,10);
    return isNaN(n)?-1:n;
  }
  return -1;
}

function bkLoad(){
  var s=PropertiesService.getScriptProperties().getProperty("BK_STATE");
  return s?JSON.parse(s):null;
}

function bkSave(s){
  PropertiesService.getScriptProperties().setProperty("BK_STATE",JSON.stringify(s));
}

function bkClearContinue(){
  ScriptApp.getProjectTriggers().forEach(function(t){
    if(t.getHandlerFunction()==="bkContinue")ScriptApp.deleteTrigger(t);
  });
}

function bkContinue(){
  bkClearContinue();
  dailyBackup();
}

function bkPrune(){
  var root=DriveApp.getFolderById(BK_FOLDER);
  var it=root.getFolders();
  var names=[];
  while(it.hasNext()){
    var f=it.next();
    if(/^Backup_ScrapHub_\d{4}-\d{2}-\d{2}/.test(f.getName()))names.push({n:f.getName(),f:f});
  }
  names.sort(function(a,b){return a.n<b.n?-1:(a.n>b.n?1:0)});
  names.slice(0,Math.max(0,names.length-BK_KEEP)).forEach(function(x){x.f.setTrashed(true)});
}

function bkNotify(subject,body){
  try{MailApp.sendEmail(Session.getEffectiveUser().getEmail(),subject,body)}catch(e){}
}

function bkRun(){
  var t0=Date.now();
  var tz="Africa/Cairo";
  var now=new Date();
  var today=Utilities.formatDate(now,tz,"yyyy-MM-dd");
  var s=bkLoad();
  if(!s||s.done||s.day!==today){
    var name="Backup_ScrapHub_"+today+"_"+Utilities.formatDate(now,tz,"HHmm");
    var folder=DriveApp.getFolderById(BK_FOLDER).createFolder(name);
    s={day:today,name:name,folder:folder.getId(),started:now.toISOString(),queue:bkTables(),cur:null,manifest:{},done:false};
    bkSave(s);
  }
  var out=DriveApp.getFolderById(s.folder);
  while(s.queue.length){
    var q=s.queue[0];
    if(!s.cur||s.cur.t!==q.t)s.cur={t:q.t,offset:0,part:0,total:null,rows:0};
    var c=s.cur;
    var buf=[];
    var finished=false;
    while(true){
      if(Date.now()-t0>BK_BUDGET_MS)break;
      var r=bkFetch(encodeURIComponent(q.t)+"?select=*&order="+encodeURIComponent(q.order)+"&limit="+BK_PAGE+"&offset="+c.offset,c.total===null?{Prefer:"count=exact"}:null);
      if(c.total===null)c.total=bkTotal(r);
      var rows=JSON.parse(r.getContentText());
      for(var i=0;i<rows.length;i++)buf.push(rows[i]);
      c.offset+=rows.length;
      c.rows+=rows.length;
      if(rows.length<BK_PAGE){finished=true;break}
      if(buf.length>=BK_PART_ROWS)break;
    }
    if(buf.length>0||(finished&&c.part===0)){
      c.part++;
      var pn=("000"+c.part).slice(-3);
      out.createFile(q.t+".part"+pn+".json",JSON.stringify(buf),"application/json");
    }
    if(finished){
      s.manifest[q.t]={rows:c.rows,expected:c.total,parts:c.part,ok:(c.total<0||c.total===c.rows)};
      s.queue.shift();
      s.cur=null;
    }
    bkSave(s);
    if(!finished&&Date.now()-t0>BK_BUDGET_MS){
      bkClearContinue();
      ScriptApp.newTrigger("bkContinue").timeBased().after(60000).create();
      return "continue";
    }
  }
  var bad=Object.keys(s.manifest).filter(function(k){return !s.manifest[k].ok});
  var report={day:s.day,folder:s.name,started:s.started,finished:new Date().toISOString(),tables:Object.keys(s.manifest).length,totalRows:Object.keys(s.manifest).reduce(function(a,k){return a+s.manifest[k].rows},0),mismatch:bad,manifest:s.manifest};
  out.createFile("_manifest.json",JSON.stringify(report,null,2),"application/json");
  s.done=true;
  s.queue=[];
  bkSave(s);
  bkClearContinue();
  bkPrune();
  if(bad.length)bkNotify("Backup finished with mismatches",s.name+"\n"+bad.join(", "));
  return "done";
}

function dailyBackup(){
  var lock=LockService.getScriptLock();
  if(!lock.tryLock(10000))return;
  try{
    return bkRun();
  }catch(e){
    bkNotify("Backup FAILED",String(e&&e.stack||e));
    throw e;
  }finally{
    lock.releaseLock();
  }
}

function setupDailyBackup(){
  var old=["dailyBackupToExcel","autoBackupDB","dailyBackup","bkContinue"];
  ScriptApp.getProjectTriggers().forEach(function(t){
    if(old.indexOf(t.getHandlerFunction())>=0)ScriptApp.deleteTrigger(t);
  });
  ScriptApp.newTrigger("dailyBackup").timeBased().everyDays(1).atHour(3).inTimezone("Africa/Cairo").create();
}
