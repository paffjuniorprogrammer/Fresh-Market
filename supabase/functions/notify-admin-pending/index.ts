import { createClient } from "jsr:@supabase/supabase-js@2";
import { GoogleAuth } from "npm:google-auth-library@9";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

type AdminTokenRow = {
  fcm_token: string;
  user_id: string;
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const supabaseServiceRoleKey = (Deno.env.get("CUSTOM_SERVICE_KEY") || Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"))?.trim();
    const fcmProjectId = Deno.env.get("FCM_PROJECT_ID")?.trim();
    const fcmClientEmail = Deno.env.get("FCM_CLIENT_EMAIL")?.trim();
    const fcmPrivateKey = Deno.env.get("FCM_PRIVATE_KEY")?.replace(/\\n/g, "\n").replace(/\r/g, "");

    if (!supabaseUrl || !supabaseServiceRoleKey) {
      throw new Error("Missing Supabase service credentials.");
    }

    if (!fcmProjectId || !fcmClientEmail || !fcmPrivateKey) {
      throw new Error("Missing Firebase Messaging environment variables.");
    }

    const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

    // 1. Fetch pending orders
    const { data: pendingOrders, error: ordersError } = await supabase
      .from("orders")
      .select("id, client_name")
      .eq("status", "Pending");

    if (ordersError) {
      throw new Error(`Failed to fetch orders: ${ordersError.message}`);
    }

    if (!pendingOrders || pendingOrders.length === 0) {
      return new Response(JSON.stringify({ message: "No pending orders." }), {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
        status: 200,
      });
    }

    // 2. Fetch all admin tokens
    const { data: adminTokens, error: tokenError } = await supabase
      .from("admin_tokens")
      .select("fcm_token, user_id");

    if (tokenError) {
      throw new Error(`Failed to fetch admin tokens: ${tokenError.message}`);
    }

    const rawTokens = ((adminTokens ?? []) as AdminTokenRow[])
      .filter((row) => Boolean(row.fcm_token) && row.fcm_token.length > 10);

    // Deduplicate tokens to prevent sending multiple notifications to the same device
    const tokens = rawTokens.filter((row, index, self) => 
      index === self.findIndex((t) => t.fcm_token === row.fcm_token)
    );

    if (tokens.length === 0) {
      return new Response(
        JSON.stringify({ message: "No admin tokens found." }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 3. Initialize Firebase Auth
    const auth = new GoogleAuth({
      credentials: {
        client_email: fcmClientEmail,
        private_key: fcmPrivateKey,
      },
      scopes: ["https://www.googleapis.com/auth/firebase.messaging"],
      projectId: fcmProjectId,
    });

    const accessTokenObj = await auth.getAccessToken();
    const accessToken = accessTokenObj ?? "";

    if (!accessToken) {
      throw new Error("Failed to get Google OAuth 2.0 Access Token.");
    }

    const fcmEndpoint = `https://fcm.googleapis.com/v1/projects/${fcmProjectId}/messages:send`;
    const fcmHeaders = {
      Authorization: `Bearer ${accessToken}`,
      "Content-Type": "application/json",
    };

    let sentCount = 0;
    const errors: string[] = [];

    // Send a push for each pending order to each admin
    for (const order of pendingOrders) {
      const title = `🚨 ALARM: Order #${order.id} is Pending!`;
      const body = `Customer ${order.client_name || "Client"} is still waiting. Please open PAFLY dashboard to accept it!`;

      for (const row of tokens) {
        const token = row.fcm_token;
        if (!token) continue;

        const fcmPayload = {
          message: {
            token: token,
            notification: {
              title: title,
              body: body,
            },
            data: {
              click_action: "FLUTTER_NOTIFICATION_CLICK",
              route: "/admin_dashboard",
              orderId: String(order.id),
              sound: "default",
            },
            webpush: {
              headers: {
                Urgency: "high",
              },
              notification: {
                icon: "https://www.pafly.rw/icons/Icon-192.png",
                badge: "https://www.pafly.rw/icons/Icon-192.png",
              },
            },
          },
        };

        try {
          const res = await fetch(fcmEndpoint, {
            method: "POST",
            headers: fcmHeaders,
            body: JSON.stringify(fcmPayload),
          });

          const responseText = await res.text();
          const invalidToken = isInvalidTokenResponse(res.status, responseText);

          if (invalidToken) {
            await supabase
              .from("admin_tokens")
              .delete()
              .eq("fcm_token", token);
          }

          if (!res.ok) {
            errors.push(`Failed to send to token ${token.substring(0, 10)}...: ${res.status} ${responseText}`);
          } else {
            sentCount++;
          }
        } catch (e: any) {
          errors.push(`Exception sending to token ${token.substring(0, 10)}...: ${e.message}`);
        }
      }
    }

    return new Response(
      JSON.stringify({
        success: true,
        sentCount,
        errors,
        message: `Processed ${pendingOrders.length} pending orders. Sent ${sentCount} alarms.`,
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err: any) {
    return new Response(JSON.stringify({ error: err.message }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
      status: 500,
    });
  }
});

function isInvalidTokenResponse(status: number, body: string): boolean {
  return status === 404 || status === 410 || body.includes("UNREGISTERED") || body.includes("not registered");
}
