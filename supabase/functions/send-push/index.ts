import { createClient } from "npm:@supabase/supabase-js@2";
import webpush from "npm:web-push@3.6.7";

const PUSH_SECRET = Deno.env.get("PUSH_SECRET")!;
const VAPID_PUBLIC = Deno.env.get("VAPID_PUBLIC")!;
const VAPID_PRIVATE = Deno.env.get("VAPID_PRIVATE")!;
const VAPID_SUBJECT = Deno.env.get("VAPID_SUBJECT") || "mailto:mido5002031@gmail.com";

webpush.setVapidDetails(VAPID_SUBJECT, VAPID_PUBLIC, VAPID_PRIVATE);

const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

Deno.serve(async (req) => {
  if (req.headers.get("x-push-secret") !== PUSH_SECRET) return new Response("Forbidden", { status: 403 });
  let body: any = {};
  try { body = await req.json(); } catch (_) {}
  const { data: allSubs } = await supabase.from("push_subscriptions").select("endpoint,p256dh,auth,username");
  if (!allSubs || allSubs.length === 0) return new Response("no subscribers");
  const names = [...new Set(allSubs.map((x: any) => x.username))];
  const { data: us } = await supabase.from("users").select("username,permissions_json").in("username", names);
  const allowed = new Set((us || []).filter((x: any) => {
    let p = x.permissions_json;
    if (typeof p === "string") { try { p = JSON.parse(p); } catch (_) { p = {}; } }
    if (!(p && p.notifications && p.notifications.receive === true)) return false;
    if (body.perm && body.perm.section && body.perm.key) {
      const sec = p[body.perm.section];
      return !!(sec && sec[body.perm.key] === true);
    }
    return true;
  }).map((x: any) => x.username));
  const subs = allSubs.filter((x: any) => allowed.has(x.username));
  if (subs.length === 0) return new Response("no permitted subscribers");
  const payload = JSON.stringify({
    title: String(body.title || body.action || "New log"),
    body: body.title ? String(body.body || "").slice(0, 300) : `${body.user || ""}: ${body.details || ""}`.slice(0, 300),
    url: "./",
    tag: body.tag ? String(body.tag) : undefined,
  });
  const dead: string[] = [];
  await Promise.all(subs.map(async (s: any) => {
    try {
      await webpush.sendNotification({ endpoint: s.endpoint, keys: { p256dh: s.p256dh, auth: s.auth } }, payload, { TTL: 86400, urgency: "high" });
    } catch (e: any) {
      if (e && (e.statusCode === 404 || e.statusCode === 410)) dead.push(s.endpoint);
    }
  }));
  if (dead.length) await supabase.from("push_subscriptions").delete().in("endpoint", dead);
  return new Response("sent " + (subs.length - dead.length));
});
