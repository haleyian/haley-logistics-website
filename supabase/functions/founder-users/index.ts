// Haley Logistics Co. — Founder-only participant administration.
// Deploy as a Supabase Edge Function named "founder-users".
// Required function secrets: SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY.
// The service-role key must never be placed in browser code or Git.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function respond(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return respond({ error: "Method not allowed." }, 405);

  const authHeader = req.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) return respond({ error: "Sign-in required." }, 401);

  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) return respond({ error: "Server configuration is incomplete." }, 500);

  const admin = createClient(url, serviceKey, { auth: { autoRefreshToken: false, persistSession: false } });
  const token = authHeader.slice("Bearer ".length);
  const { data: callerData, error: callerError } = await admin.auth.getUser(token);
  if (callerError || !callerData.user || callerData.user.app_metadata?.role !== "founder_admin") {
    return respond({ error: "Founder administrator access required." }, 403);
  }

  let input: { action?: string; email?: string; user_id?: string };
  try { input = await req.json(); } catch { return respond({ error: "Invalid request body." }, 400); }

  if (input.action === "list") {
    const allUsers = [];
    for (let page = 1; page <= 50; page++) {
      const { data, error } = await admin.auth.admin.listUsers({ page, perPage: 200 });
      if (error) return respond({ error: error.message }, 400);
      allUsers.push(...data.users);
      if (data.users.length < 200) break;
    }
    const users = allUsers.map((u) => ({
      id: u.id,
      email: u.email,
      created_at: u.created_at,
      last_sign_in_at: u.last_sign_in_at,
      suspended: !!u.banned_until && new Date(u.banned_until).getTime() > Date.now(),
      email_confirmed: !!u.email_confirmed_at,
      role: u.app_metadata?.role ?? "participant",
    }));
    return respond({ users });
  }

  if (input.action === "invite") {
    const email = input.email?.trim().toLowerCase();
    if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return respond({ error: "Enter a valid email address." }, 400);
    const { data, error } = await admin.auth.admin.generateLink({
      type: "invite",
      email,
      options: { redirectTo: Deno.env.get("INVITE_REDIRECT_URL") ?? undefined },
    });
    if (error) return respond({ error: error.message }, 400);
    // Return the generated link to the authenticated Founder for manual delivery from personal email.
    return respond({ email, action_link: data.properties.action_link, message: "Copy this invitation link into a message from your personal email. Do not share it publicly." });
  }

  if (input.action === "suspend" || input.action === "reactivate" || input.action === "deactivate") {
    const userId = input.user_id;
    if (!userId) return respond({ error: "A participant account is required." }, 400);
    if (userId === callerData.user.id) return respond({ error: "The Founder account cannot be changed here." }, 400);
    const { data: targetData, error: targetError } = await admin.auth.admin.getUserById(userId);
    if (targetError || !targetData.user) return respond({ error: "Participant account not found." }, 404);
    if (targetData.user.app_metadata?.role === "founder_admin") {
      return respond({ error: "Founder administrator accounts cannot be changed through participant administration." }, 400);
    }
    if (input.action === "deactivate") {
      const { error } = await admin.auth.admin.deleteUser(userId);
      if (error) return respond({ error: error.message }, 400);
      return respond({ success: true, message: "Account deactivated and deleted." });
    }
    const ban_duration = input.action === "suspend" ? "876000h" : "none";
    const { error } = await admin.auth.admin.updateUserById(userId, { ban_duration });
    if (error) return respond({ error: error.message }, 400);
    return respond({ success: true, message: input.action === "suspend" ? "Account suspended." : "Account reactivated." });
  }

  return respond({ error: "Unsupported action." }, 400);
});
