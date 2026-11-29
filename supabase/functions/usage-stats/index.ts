import "jsr:@supabase/functions-js/edge-runtime.d.ts";
const REF = "auurmvfaqkxaxowxoqkl";
const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type" };
const json = (o: unknown, s = 200) => new Response(JSON.stringify(o), { status: s, headers: { ...cors, "Content-Type": "application/json" } });
Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const body = await req.json();
    const base = Deno.env.get("SUPABASE_URL")!;
    const anon = Deno.env.get("SUPABASE_ANON_KEY")!;
    const rpcH = { apikey: anon, Authorization: `Bearer ${anon}`, "Content-Type": "application/json" };
    const ar = await fetch(`${base}/rest/v1/rpc/usage_auth_check`, { method: "POST", headers: rpcH, body: JSON.stringify({ payload: { username: body.username, password: body.password } }) });
    if ((await ar.json()) !== true) return json({ error: "Permission denied" }, 403);
    const tok = Deno.env.get("SB_USAGE_TOKEN");
    if (!tok) return json({ error: "Token not configured" }, 500);
    const h = { Authorization: `Bearer ${tok}` };
    const api = `https://api.supabase.com/v1/projects/${REF}/analytics/endpoints`;
    const now = new Date();
    const start = new Date(now.getTime() - 24 * 3600 * 1000);
    const firstFull = new Date(Math.ceil(start.getTime() / 3600000) * 3600000);
    const sql = "select toStartOfHour(timestamp) as h, count(*) as c from logs where source='function_edge_logs' group by h order by h";
    const logsUrl = `${api}/logs?sql=${encodeURIComponent(sql)}&iso_timestamp_start=${encodeURIComponent(start.toISOString())}&iso_timestamp_end=${encodeURIComponent(now.toISOString())}`;
    const [cr, fr] = await Promise.all([fetch(`${api}/usage.api-counts?interval=1day`, { headers: h }), fetch(logsUrl, { headers: h })]);
    if (!cr.ok) return json({ error: "api-counts " + cr.status }, 502);
    const counts = (await cr.json()).result || [];
    let fn: Array<{ h: string; c: number }> = [];
    if (fr.ok) { const fj = await fr.json(); fn = fj.result || []; }
    const rows = new Map<string, Record<string, unknown>>();
    const ensure = (ts: string) => { let r = rows.get(ts); if (!r) { r = { ts, rest: 0, realtime: 0, auth: 0, storage: 0, edge: 0 }; rows.set(ts, r); } return r; };
    for (const c of counts) {
      const ts = c.timestamp + "Z";
      if (new Date(ts) < firstFull) continue;
      const r = ensure(ts);
      r.rest = c.total_rest_requests || 0; r.realtime = c.total_realtime_requests || 0; r.auth = c.total_auth_requests || 0; r.storage = c.total_storage_requests || 0;
    }
    for (const f of fn) {
      const ts = f.h + "Z";
      if (new Date(ts) < firstFull) continue;
      ensure(ts).edge = Number(f.c) || 0;
    }
    const list = Array.from(rows.values());
    const sr = await fetch(`${base}/rest/v1/rpc/usage_hourly_store`, { method: "POST", headers: rpcH, body: JSON.stringify({ payload: { username: body.username, password: body.password, rows: list } }) });
    const st = await sr.json();
    if (!sr.ok) return json({ error: "store failed", detail: st }, 500);
    return json({ ok: true, stored: st.stored, edgeLogs: fr.ok });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
