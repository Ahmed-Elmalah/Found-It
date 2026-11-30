// =====================================================================
// FOUND IT - Edge Function "ai-search"  (Story #7 AI Smart Search)
//
// The app sends what the user wrote, e.g.
//   "I was in Maadi and Downtown, took the metro on Wednesday afternoon
//    until 10 pm and lost a brown wallet with 200 EGP and an ID card"
//
// mode "analyze" (counts against the daily limit, 20 / user / day):
//   1. Gemini (gemini-3.5-flash-lite) turns the text into:
//        intent (lost / found), title, public description, PRIVATE details
//        (money, names on cards, numbers...), category, city, areas,
//        date range, keywords, missing info, and at most 1 follow-up
//        question (never after 2 answers).
//   2. Every id Gemini returns is checked against the database.
//   3. The draft is embedded (gemini-embedding-2, same format as the
//      report embeddings) and smart_search_reports() ranks the reports.
//   -> { intent, follow_up_question, missing, filters, draft, results,
//        remaining_today }
//
// mode "search" (free, no Gemini text call): the user edited a filter
// chip, the app sends the filters + draft back, we embed + search again.
//   -> { results }
//
// Secrets: GEMINI_API_KEY (SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY are
// provided automatically).
// Deploy with "Verify JWT" ON: only signed-in users can call it.
// Dashboard test: add the header x-webhook-secret (= WEBHOOK_SECRET) and
// "test_user_id": "<user uuid>" in the body to act as that user.
// =====================================================================

import { createClient } from "jsr:@supabase/supabase-js@2";

const TEXT_MODEL = "gemini-3.5-flash-lite";
const EMBED_MODEL = "gemini-embedding-2";
const EMBED_DIMENSIONS = 768;
const GEMINI_URL = "https://generativelanguage.googleapis.com/v1beta/models";

const DAILY_LIMIT = 20;
const MAX_FOLLOW_UPS = 2;
const MAX_TEXT = 2000;
const MAX_ANSWER = 300;
const RESULT_LIMIT = 20;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const admin = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
);

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-webhook-secret",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

class HttpError extends Error {
  constructor(public status: number, public code: string, message?: string) {
    super(message ?? code);
  }
}

// ---------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------
type Named = { id: string; name_en: string; name_ar: string };
type Intent = "lost" | "found" | "unclear";

type Filters = {
  city_id: string;
  search_type: "lost" | "found" | null;
  category_id: string | null;
  area_ids: string[];
  date_from: string | null;
  date_to: string | null;
  keywords: string[];
};

type Draft = {
  type: "lost" | "found";
  title: string;
  description: string;
  private_details: string;
  category_id: string | null;
  city_id: string;
  area_id: string | null;
  item_date: string;
};

// Gemini answers with short NUMBERS (1, 2, 3...) from the lists in the
// prompt, not UUIDs: long id enums make the schema too big for Gemini.
type GeminiParse = {
  intent: Intent;
  title: string;
  public_description: string;
  private_details: string;
  category: number;
  city: number;
  areas: number[];
  date_from: string;
  date_to: string;
  keywords: string[];
  missing: string[];
  follow_up_question: string;
};

// ---------------------------------------------------------------------
// Dates (Cairo time)
// ---------------------------------------------------------------------
function cairoToday(): { date: string; weekday: string } {
  const now = new Date();
  const date = new Intl.DateTimeFormat("en-CA", { timeZone: "Africa/Cairo" }).format(now);
  const weekday = new Intl.DateTimeFormat("en-US", { timeZone: "Africa/Cairo", weekday: "long" })
    .format(now);
  return { date, weekday };
}

function validDate(value: unknown, today: string): string | null {
  if (typeof value !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(value)) return null;
  const d = new Date(`${value}T00:00:00Z`);
  if (Number.isNaN(d.getTime()) || d.toISOString().slice(0, 10) !== value) return null;
  return value > today ? today : value;
}

// ---------------------------------------------------------------------
// Gemini calls
// ---------------------------------------------------------------------
function apiKey(): string {
  const key = Deno.env.get("GEMINI_API_KEY");
  if (!key) throw new HttpError(503, "ai_unavailable", "Missing secret GEMINI_API_KEY");
  return key;
}

async function geminiFetch(url: string, body: unknown): Promise<any> {
  for (let attempt = 1; attempt <= 2; attempt++) {
    const res = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json", "x-goog-api-key": apiKey() },
      body: JSON.stringify(body),
    });
    if (res.ok) return await res.json();

    const text = await res.text();
    console.error(`Gemini ${res.status}: ${text.slice(0, 400)}`);
    if ((res.status === 429 || res.status >= 500) && attempt === 1) {
      await new Promise((r) => setTimeout(r, 1200));
      continue;
    }
    throw new HttpError(503, "ai_unavailable");
  }
  throw new HttpError(503, "ai_unavailable");
}

async function embedText(text: string): Promise<number[]> {
  const res = await geminiFetch(`${GEMINI_URL}/${EMBED_MODEL}:embedContent`, {
    content: { parts: [{ text }] },
    output_dimensionality: EMBED_DIMENSIONS,
  });
  const values = res?.embedding?.values;
  if (!Array.isArray(values) || values.length !== EMBED_DIMENSIONS) {
    throw new HttpError(503, "ai_unavailable", "bad embedding");
  }
  return values;
}

function parseModelJson(res: any): GeminiParse {
  const text = (res?.candidates?.[0]?.content?.parts ?? [])
    .map((p: { text?: string }) => p.text ?? "")
    .join("")
    .trim()
    .replace(/^```(?:json)?\s*/i, "")
    .replace(/\s*```$/, "");
  try {
    return JSON.parse(text);
  } catch {
    console.error("Gemini returned non-JSON:", text.slice(0, 400));
    throw new HttpError(503, "ai_unavailable", "bad json");
  }
}

// ---------------------------------------------------------------------
// The prompt
// ---------------------------------------------------------------------
function buildSchema() {
  return {
    type: "object",
    properties: {
      intent: { type: "string", enum: ["lost", "found", "unclear"] },
      title: { type: "string", description: "3 to 50 characters" },
      public_description: { type: "string" },
      private_details: { type: "string" },
      category: { type: "integer", description: "number from the Categories list, 0 if unknown" },
      city: { type: "integer", description: "number from the Cities list" },
      areas: {
        type: "array",
        maxItems: 5,
        items: { type: "integer" },
        description: "numbers from the Areas list",
      },
      date_from: { type: "string", description: "YYYY-MM-DD or empty" },
      date_to: { type: "string", description: "YYYY-MM-DD or empty" },
      keywords: { type: "array", maxItems: 8, items: { type: "string" } },
      missing: {
        type: "array",
        items: { type: "string", enum: ["item", "category", "city", "date", "place"] },
      },
      follow_up_question: { type: "string" },
    },
    required: [
      "intent", "title", "public_description", "private_details", "category",
      "city", "areas", "date_from", "date_to", "keywords", "missing",
      "follow_up_question",
    ],
  };
}

function buildSystemPrompt(
  today: { date: string; weekday: string },
  userCityId: string,
  categories: Named[],
  cities: Named[],
  areas: Named[],
  canAskFollowUp: boolean,
): string {
  // numbered from 1 (0 = unknown)
  const list = (items: Named[]) =>
    items.map((i, n) => `${n + 1}. ${i.name_en} / ${i.name_ar}`).join("\n");
  const userCityNumber = Math.max(1, cities.findIndex((c) => c.id === userCityId) + 1);

  return `You help users of FOUND IT, a lost & found app in Egypt.
The user describes, in Arabic (often Egyptian dialect) or English, something they LOST or FOUND.
Turn the description into structured data.

Today is ${today.weekday}, ${today.date} (Cairo time).

Rules:
1. intent: "lost" if they lost it, "found" if they found it, "unclear" if you can't tell.
2. title: a short name of the ITEM itself (3 to 50 characters), e.g. "محفظة جلد بني" or "Black iPhone 13". No places, no dates.
3. public_description: what anyone may see: the item, its color, brand, shape, where and when.
   NEVER put money amounts, names written on cards/IDs, card or phone numbers, passwords or other
   private identifying details here.
4. private_details: ONLY those private identifying details (money amount, names on cards/IDs,
   numbers, hidden marks). They prove ownership later. Empty string if none.
5. Write title, public_description, private_details and follow_up_question in the SAME language
   (and dialect) the user wrote in.
6. category: the NUMBER of the category from the Categories list, or 0 if you really can't tell.
7. city: the NUMBER of the city the user mentions from the Cities list; if they don't mention
   one, use ${userCityNumber}.
8. areas: the NUMBERS of the areas the user mentions from the Areas list (several allowed,
   e.g. both ends of a metro ride). Empty if none match.
9. Dates: turn relative words ("yesterday", "يوم الأربع", "last week") into real dates using
   today's date. A single day -> date_from = date_to. A vague period -> a range. Never after
   today. Empty strings if no time is mentioned.
10. keywords: up to 8 short search words (item, color, material, brand), in the user's language,
    plus the English word for the item.
11. missing: what is important and not given: "item", "category", "city", "date", "place".
12. follow_up_question: ${
    canAskFollowUp
      ? `ONE short, friendly question ONLY if the item itself or its category is unclear;
    otherwise "". Never ask about something already given.`
      : `must be "" (the user already answered enough questions).`
  }

Categories:
${list(categories)}

Cities:
${list(cities)}

Areas (of the user's city):
${areas.length ? list(areas) : "(none)"}

Reply with JSON only.`;
}

// ---------------------------------------------------------------------
// Report embedding text (SAME format as embed-report, so scores compare)
// ---------------------------------------------------------------------
function documentText(title: string, description: string, category: Named | undefined): string {
  const cat = category ? `${category.name_en} / ${category.name_ar}` : "";
  const body = [cat, title, description]
    .map((s) => s.trim())
    .filter((s) => s.length > 0)
    .join(". ");
  return `title: ${title.trim() || "none"} | text: ${body}`;
}

async function search(
  filters: Filters,
  draft: Pick<Draft, "title" | "description" | "category_id">,
  categories: Named[],
  userId: string,
): Promise<unknown[]> {
  const category = categories.find((c) => c.id === draft.category_id);
  const queryText = [draft.title, draft.description, ...filters.keywords].join(" ");

  let embedding: number[] | null = null;
  try {
    embedding = await embedText(documentText(draft.title, draft.description, category));
  } catch (e) {
    // keyword ranking still works
    console.warn("query embedding failed:", e instanceof Error ? e.message : e);
  }

  const { data, error } = await admin.rpc("smart_search_reports", {
    p_city_id: filters.city_id,
    p_type: filters.search_type,
    p_category_id: filters.category_id,
    p_area_ids: filters.area_ids.length ? filters.area_ids : null,
    p_date_from: filters.date_from,
    p_date_to: filters.date_to,
    p_query_embedding: embedding ? JSON.stringify(embedding) : null,
    p_query_text: queryText,
    p_exclude_user: userId,
    p_limit: RESULT_LIMIT,
  });
  if (error) throw new Error(`smart_search_reports: ${error.message}`);
  return data ?? [];
}

// ---------------------------------------------------------------------
// Reference data
// ---------------------------------------------------------------------
async function loadReferenceData(cityId: string) {
  const [cats, cities, areas] = await Promise.all([
    admin.from("categories").select("id, name_en, name_ar").eq("is_active", true).order("sort_order"),
    admin.from("cities").select("id, name_en, name_ar").eq("is_active", true).order("sort_order"),
    admin.from("areas").select("id, name_en, name_ar").eq("city_id", cityId).eq("is_active", true)
      .order("sort_order"),
  ]);
  for (const r of [cats, cities, areas]) if (r.error) throw r.error;
  return {
    categories: (cats.data ?? []) as Named[],
    cities: (cities.data ?? []) as Named[],
    areas: (areas.data ?? []) as Named[],
  };
}

// ---------------------------------------------------------------------
// mode "analyze"
// ---------------------------------------------------------------------
async function analyze(userId: string, body: any) {
  const text = typeof body?.text === "string" ? body.text.trim() : "";
  if (text.length < 5 || text.length > MAX_TEXT) {
    throw new HttpError(400, "bad_request", "text must be 5..2000 characters");
  }
  const answers: { question: string; answer: string }[] = Array.isArray(body?.answers)
    ? body.answers
      .filter((a: any) => typeof a?.question === "string" && typeof a?.answer === "string")
      .slice(0, MAX_FOLLOW_UPS)
      .map((a: any) => ({
        question: a.question.slice(0, MAX_ANSWER),
        answer: a.answer.trim().slice(0, MAX_ANSWER),
      }))
    : [];

  // the user's city (profile) is the default + decides which areas we send
  const { data: profile, error: profileError } = await admin
    .from("profiles").select("city_id").eq("id", userId).maybeSingle();
  if (profileError) throw profileError;

  const { data: firstCity } = await admin.from("cities").select("id").eq("is_active", true)
    .order("sort_order").limit(1).maybeSingle();
  const requestedCity = typeof body?.city_id === "string" && UUID.test(body.city_id)
    ? body.city_id
    : null;
  const userCityId: string | undefined = requestedCity ?? profile?.city_id ?? firstCity?.id;
  if (!userCityId) throw new HttpError(400, "bad_request", "no city");

  // daily limit (counted before the AI call)
  const { data: remaining, error: usageError } = await admin.rpc("ai_search_consume", {
    p_user_id: userId,
    p_daily_limit: DAILY_LIMIT,
  });
  if (usageError) throw usageError;
  if (remaining === -1) throw new HttpError(429, "daily_limit");

  const ref = await loadReferenceData(userCityId);
  const today = cairoToday();
  const canAskFollowUp = answers.length < MAX_FOLLOW_UPS;

  const userText = answers.length === 0 ? text : `${text}\n\n${
    answers.map((a) => `Q: ${a.question}\nA: ${a.answer}`).join("\n\n")
  }`;

  const res = await geminiFetch(`${GEMINI_URL}/${TEXT_MODEL}:generateContent`, {
    systemInstruction: {
      parts: [{
        text: buildSystemPrompt(
          today, userCityId, ref.categories, ref.cities, ref.areas, canAskFollowUp,
        ),
      }],
    },
    contents: [{ role: "user", parts: [{ text: userText }] }],
    generationConfig: {
      responseMimeType: "application/json",
      responseJsonSchema: buildSchema(),
      temperature: 0.2,
    },
  });
  const ai = parseModelJson(res);

  // ---- check everything Gemini returned --------------------------------
  const intent: Intent = ["lost", "found", "unclear"].includes(ai.intent) ? ai.intent : "unclear";
  // numbers (1-based) -> real ids; anything out of range is dropped
  const pick = (items: Named[], n: unknown): string | null =>
    Number.isInteger(n) && (n as number) >= 1 && (n as number) <= items.length
      ? items[(n as number) - 1].id
      : null;

  const categoryId = pick(ref.categories, ai.category);
  const cityId = pick(ref.cities, ai.city) ?? userCityId;
  const areaIds = cityId === userCityId && Array.isArray(ai.areas)
    ? [...new Set(ai.areas.map((n) => pick(ref.areas, n)).filter((id): id is string => id !== null))]
    : [];

  let dateFrom = validDate(ai.date_from, today.date);
  let dateTo = validDate(ai.date_to, today.date);
  if (dateFrom && dateTo && dateFrom > dateTo) [dateFrom, dateTo] = [dateTo, dateFrom];
  if (!dateFrom && dateTo) dateFrom = dateTo;
  if (dateFrom && !dateTo) dateTo = dateFrom;

  const keywords = (Array.isArray(ai.keywords) ? ai.keywords : [])
    .filter((k) => typeof k === "string" && k.trim().length > 0)
    .map((k) => k.trim().slice(0, 30))
    .slice(0, 8);

  let title = typeof ai.title === "string" ? ai.title.trim().slice(0, 50) : "";
  if (title.length < 3) title = (keywords[0] ?? text).slice(0, 50).trim();

  const description = typeof ai.public_description === "string"
    ? ai.public_description.trim().slice(0, 1000)
    : "";
  const privateDetails = typeof ai.private_details === "string"
    ? ai.private_details.trim().slice(0, 1000)
    : "";

  const followUp = canAskFollowUp && typeof ai.follow_up_question === "string" &&
      ai.follow_up_question.trim().length > 0
    ? ai.follow_up_question.trim().slice(0, 200)
    : null;

  const missing = (Array.isArray(ai.missing) ? ai.missing : [])
    .filter((m) => ["item", "category", "city", "date", "place"].includes(m));

  const filters: Filters = {
    city_id: cityId,
    search_type: intent === "lost" ? "found" : intent === "found" ? "lost" : null,
    category_id: categoryId,
    area_ids: areaIds,
    date_from: dateFrom,
    date_to: dateTo,
    keywords,
  };

  const draft: Draft = {
    type: intent === "found" ? "found" : "lost",
    title,
    description,
    private_details: privateDetails,
    category_id: categoryId,
    city_id: cityId,
    area_id: areaIds[0] ?? null,
    item_date: dateFrom ?? today.date,
  };

  const results = await search(filters, draft, ref.categories, userId);

  return {
    intent,
    follow_up_question: followUp,
    missing,
    filters,
    draft,
    results,
    remaining_today: remaining,
  };
}

// ---------------------------------------------------------------------
// mode "search" (the user changed a filter chip)
// ---------------------------------------------------------------------
async function searchAgain(userId: string, body: any) {
  const f = body?.filters ?? {};
  const d = body?.draft ?? {};
  if (typeof f.city_id !== "string" || !UUID.test(f.city_id)) {
    throw new HttpError(400, "bad_request", "filters.city_id");
  }

  const ref = await loadReferenceData(f.city_id);
  const today = cairoToday().date;

  let dateFrom = validDate(f.date_from, today);
  let dateTo = validDate(f.date_to, today);
  if (dateFrom && dateTo && dateFrom > dateTo) [dateFrom, dateTo] = [dateTo, dateFrom];

  const filters: Filters = {
    city_id: ref.cities.some((c) => c.id === f.city_id) ? f.city_id : (() => {
      throw new HttpError(400, "bad_request", "unknown city");
    })(),
    search_type: f.search_type === "lost" || f.search_type === "found" ? f.search_type : null,
    category_id: ref.categories.some((c) => c.id === f.category_id) ? f.category_id : null,
    area_ids: Array.isArray(f.area_ids)
      ? f.area_ids.filter((id: string) => ref.areas.some((a) => a.id === id))
      : [],
    date_from: dateFrom ?? dateTo,
    date_to: dateTo ?? dateFrom,
    keywords: Array.isArray(f.keywords)
      ? f.keywords.filter((k: unknown) => typeof k === "string").slice(0, 8)
      : [],
  };

  const results = await search(
    filters,
    {
      title: typeof d.title === "string" ? d.title.slice(0, 50) : "",
      description: typeof d.description === "string" ? d.description.slice(0, 1000) : "",
      category_id: filters.category_id,
    },
    ref.categories,
    userId,
  );
  return { results };
}

// ---------------------------------------------------------------------
// Dashboard testing: the service role may pass "test_user_id".
// Safe only because "Verify JWT" is ON: the gateway has already checked
// the token's signature before this code runs. Keep Verify JWT ON.
// ---------------------------------------------------------------------
function isServiceRole(token: string): boolean {
  if (token.length === 0) return false;
  if (token === Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")) return true;
  const parts = token.split(".");
  if (parts.length !== 3) return false;
  try {
    const payload = JSON.parse(atob(parts[1].replace(/-/g, "+").replace(/_/g, "/")));
    return payload?.role === "service_role";
  } catch {
    return false;
  }
}

// The Dashboard "Test" panel can't pick a role, so a test can also prove
// itself with the x-webhook-secret header (same secret as send-push).
function hasWebhookSecret(req: Request): boolean {
  const secret = Deno.env.get("WEBHOOK_SECRET");
  return !!secret && req.headers.get("x-webhook-secret") === secret;
}

// ---------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------
Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  try {
    const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
    const body = await req.json().catch(() => null);

    let userId: string;
    const testUser = typeof body?.test_user_id === "string" && UUID.test(body.test_user_id)
      ? body.test_user_id
      : null;
    if (testUser && (isServiceRole(token) || hasWebhookSecret(req))) {
      // Dashboard test: act as this user
      userId = testUser;
    } else {
      const { data: auth, error: authError } = await admin.auth.getUser(token);
      if (authError || !auth?.user) throw new HttpError(401, "unauthorized");
      userId = auth.user.id;
    }

    const mode = body?.mode ?? "analyze";

    if (mode === "analyze") return json(await analyze(userId, body));
    if (mode === "search") return json(await searchAgain(userId, body));
    throw new HttpError(400, "bad_request", "unknown mode");
  } catch (e) {
    if (e instanceof HttpError) {
      if (e.status >= 500) console.error(`ai-search ${e.code}: ${e.message}`);
      return json({ error: e.code }, e.status);
    }
    console.error("ai-search failed:", e instanceof Error ? e.message : e);
    return json({ error: "internal" }, 500);
  }
});
