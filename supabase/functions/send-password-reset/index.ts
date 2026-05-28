import { createClient } from "@supabase/supabase-js";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

type ResetPayload = {
  email?: string;
  redirectTo?: string;
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { email, redirectTo } = (await req.json()) as ResetPayload;
    const normalizedEmail = email?.trim().toLowerCase() ?? "";

    if (!isValidEmail(normalizedEmail)) {
      return json({ error: "Enter a valid email address." }, 400);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceRoleKey = (Deno.env.get("CUSTOM_SERVICE_KEY") ||
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"))?.trim();
    const brevoApiKey = Deno.env.get("BREVO_API_KEY")?.trim();

    if (!supabaseUrl || !serviceRoleKey) {
      throw new Error("Missing Supabase service credentials.");
    }

    if (!brevoApiKey) {
      throw new Error("Missing Brevo email credentials.");
    }

    const supabaseAdmin = createClient(supabaseUrl, serviceRoleKey, {
      auth: {
        autoRefreshToken: false,
        persistSession: false,
      },
    });

    const { data, error } = await supabaseAdmin.auth.admin.generateLink({
      type: "recovery",
      email: normalizedEmail,
      options: {
        redirectTo: sanitizeRedirectUrl(redirectTo),
      },
    });

    if (error) {
      if (isMissingUserError(error.message)) {
        return json({ sent: true });
      }
      throw error;
    }

    const actionLink = data.properties?.action_link;
    if (!actionLink) {
      throw new Error("Supabase did not generate a recovery link.");
    }

    await sendResetEmail(brevoApiKey, normalizedEmail, actionLink);
    return json({ sent: true });
  } catch (error) {
    console.error("Password reset email failed:", error);
    return json(
      {
        error:
          "Password reset email could not be sent right now. Please try again in a few minutes.",
      },
      400,
    );
  }
});

function json(body: Record<string, unknown>, status = 200): Response {
  return Response.json(body, { status, headers: corsHeaders });
}

function isValidEmail(value: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

function sanitizeRedirectUrl(value: string | undefined): string {
  const fallback = "https://www.pafly.rw/reset-password";
  if (!value) return fallback;

  try {
    const url = new URL(value);
    const allowed =
      url.protocol === "pafly:" ||
      ((url.protocol === "https:" || url.protocol === "http:") &&
        (url.hostname === "www.pafly.rw" || url.hostname === "pafly.rw"));

    return allowed ? url.toString() : fallback;
  } catch (_) {
    return fallback;
  }
}

function isMissingUserError(message: string): boolean {
  const normalized = message.toLowerCase();
  return normalized.includes("user not found") ||
    normalized.includes("unable to find user");
}

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

async function sendResetEmail(
  brevoApiKey: string,
  email: string,
  actionLink: string,
): Promise<void> {
  const safeEmail = escapeHtml(email);
  const safeLink = escapeHtml(actionLink);
  const response = await fetch("https://api.brevo.com/v3/smtp/email", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "api-key": brevoApiKey,
    },
    body: JSON.stringify({
      sender: { email: "no-reply@pafly.rw", name: "PAFLY RW" },
      to: [{ email }],
      subject: "Reset your PAFLY password",
      htmlContent: `<html>
        <body style="font-family: Arial, sans-serif; color: #202124; line-height: 1.5;">
          <h2 style="color: #0052cc;">Reset your PAFLY password</h2>
          <p>We received a request to reset the password for ${safeEmail}.</p>
          <p>
            <a href="${safeLink}" style="display: inline-block; padding: 12px 18px; background: #0052cc; color: #ffffff; text-decoration: none; border-radius: 8px; font-weight: 700;">
              Reset password
            </a>
          </p>
          <p>If the button does not work, open this link:</p>
          <p><a href="${safeLink}">${safeLink}</a></p>
          <p>If you did not request this, you can ignore this email.</p>
        </body>
      </html>`,
    }),
  });

  const responseText = await response.text();
  if (!response.ok) {
    throw new Error(
      `Brevo reset email failed (${response.status}): ${responseText}`,
    );
  }
}
