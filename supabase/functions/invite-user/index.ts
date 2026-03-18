import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-user-jwt",
};

type InviteBody = {
  nome: string;
  login: string;
  empresa_contratada_id?: string | null;
  ativo?: boolean;
};

function jsonResponse(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");

    if (!supabaseUrl || !serviceRoleKey || !anonKey) {
      return jsonResponse(500, {
        error:
          "Missing env vars: SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, SUPABASE_ANON_KEY",
      });
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    const jwt = (req.headers.get("x-user-jwt") ?? "").trim();
    if (!jwt) {
      return jsonResponse(401, { error: "Missing x-user-jwt header" });
    }

    const userClient = createClient(supabaseUrl, anonKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    const {
      data: { user: requesterAuthUser },
      error: requesterAuthError,
    } = await userClient.auth.getUser(jwt);

    if (requesterAuthError || !requesterAuthUser) {
      return jsonResponse(401, {
        error: `Invalid user token: ${requesterAuthError?.message ?? "unknown"}`,
      });
    }

    const { data: requesterProfile, error: requesterProfileError } =
      await adminClient
        .from("tb_usuarioContratante")
        .select("id, ativo")
        .eq("id", requesterAuthUser.id)
        .maybeSingle();

    if (requesterProfileError || !requesterProfile) {
      return jsonResponse(403, {
        error: "Only tb_usuarioContratante can create tb_usuarioContratado",
      });
    }

    if (!requesterProfile.ativo) {
      return jsonResponse(403, {
        error: "Inactive tb_usuarioContratante cannot create users",
      });
    }

    const rawBody = await req.text();
    if (!rawBody.trim()) {
      return jsonResponse(400, { error: "Missing request body" });
    }

    const body = JSON.parse(rawBody) as InviteBody;
    const nome = (body.nome ?? "").trim();
    const login = (body.login ?? "").trim().toLowerCase();
    const ativo = body.ativo ?? true;
    const empresaContratadaId = body.empresa_contratada_id ?? null;

    if (!nome || nome.length < 2) {
      return jsonResponse(400, { error: "Invalid nome" });
    }

    if (!login || !login.includes("@")) {
      return jsonResponse(400, { error: "Invalid login email" });
    }

    if (!empresaContratadaId) {
      return jsonResponse(400, {
        error: "empresa_contratada_id is required",
      });
    }

    const { data: empresa, error: empresaError } = await adminClient
      .from("tb_empresaContratada")
      .select("id, ativo")
      .eq("id", empresaContratadaId)
      .maybeSingle();

    if (empresaError || !empresa) {
      return jsonResponse(400, { error: "empresa_contratada_id not found" });
    }

    if (!empresa.ativo) {
      return jsonResponse(400, {
        error: "empresa_contratada_id is inactive",
      });
    }

    const { data: existingContratado } = await adminClient
      .from("tb_usuarioContratado")
      .select("id")
      .eq("login", login)
      .maybeSingle();

    if (existingContratado) {
      return jsonResponse(409, {
        error: "Email already registered in tb_usuarioContratado",
      });
    }

    const { data: existingContratante } = await adminClient
      .from("tb_usuarioContratante")
      .select("id")
      .eq("login", login)
      .maybeSingle();

    if (existingContratante) {
      return jsonResponse(409, {
        error: "Email already registered in tb_usuarioContratante",
      });
    }

    const { data: invited, error: inviteError } =
      await adminClient.auth.admin.inviteUserByEmail(login);

    if (inviteError || !invited.user) {
      return jsonResponse(500, {
        error: `Invite error: ${inviteError?.message ?? "unknown"}`,
      });
    }

    const { error: insertError } = await adminClient
      .from("tb_usuarioContratado")
      .insert({
        id: invited.user.id,
        nome,
        login,
        empresa_contratada_id: empresaContratadaId,
        ativo,
      });

    if (insertError) {
      return jsonResponse(500, {
        error: `Failed creating tb_usuarioContratado row: ${insertError.message}`,
      });
    }

    return jsonResponse(200, {
      ok: true,
      user_id: invited.user.id,
      message: "User invited and assigned successfully",
    });
  } catch (e) {
    return jsonResponse(500, {
      error: `Unexpected error: ${e instanceof Error ? e.message : String(e)}`,
    });
  }
});
