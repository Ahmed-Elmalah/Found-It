// =====================================================================
// FOUND IT - Edge Function "embed-report"  (Story #2 smart matching)
//
// What it does:
//   The database calls this function (pg_net, see sql/14_smart_matching.sql)
//   every time a report is created or edited. The function:
//     1. reads the report (title, description, category, photos)
//     2. asks Gemini for 2 embeddings (768 numbers each):
//          - text  : category + title + description
//          - image : the report photos (one combined embedding)
//        Private details are NEVER sent to Gemini.
//     3. saves them on the report (text_embedding, image_embedding)
//     4. runs find_matches_for_report(report_id) - ALWAYS, even if Gemini
//        failed (then the database falls back to keyword matching).
//
// Secrets (Supabase Dashboard -> Edge Functions -> Secrets):
//   GEMINI_API_KEY   Google AI Studio key
//   WEBHOOK_SECRET   same value as for send-push (Vault 'webhook_secret')
//   (SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are provided automatically)
//
// Deploy with "Verify JWT" turned OFF: the database proves itself with
// the x-webhook-secret header instead.
// =====================================================================

import { createClient } from "jsr:@supabase/supabase-js@2";
import { encodeBase64 } from "jsr:@std/encoding@1/base64";

// Gemini embedding model: text and images share the same vector space.
const EMBED_MODEL = "gemini-embedding-2";
const EMBED_DIMENSIONS = 768; // must match vector(768) in the database
const GEMINI_URL = "https://generativelanguage.googleapis.com/v1beta/models";

// Photos: gemini-embedding-2 accepts PNG / JPEG, max 6 images per request.
const MAX_IMAGES = 4;
const MAX_IMAGE_BYTES = 5 * 1024 * 1024;

const supabase = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
);

type ReportRow = {
  id: string;
  type: "lost" | "found";
  title: string;
  description: string | null;
  images: string[] | null;
  categories: { name_en: string; name_ar: string } | null;
};

type Part =
  | { text: string }
  | { inline_data: { mime_type: string; data: string } };

// ---------------------------------------------------------------------
// Gemini embedContent with a small retry on 429 / 5xx
// ---------------------------------------------------------------------
async function embed(parts: Part[]): Promise<number[]> {
  const apiKey = Deno.env.get("GEMINI_API_KEY");
  if (!apiKey) throw new Error("Missing secret GEMINI_API_KEY");

  for (let attempt = 1; attempt <= 3; attempt++) {
    const res = await fetch(`${GEMINI_URL}/${EMBED_MODEL}:embedContent`, {
      method: "POST",
      headers: { "Content-Type": "application/json", "x-goog-api-key": apiKey },
      body: JSON.stringify({
        content: { parts },
        output_dimensionality: EMBED_DIMENSIONS,
      }),
    });

    if (res.ok) {
      const json = await res.json();
      const values = json?.embedding?.values;
      if (!Array.isArray(values) || values.length !== EMBED_DIMENSIONS) {
        throw new Error(`Unexpected embedding size: ${values?.length}`);
      }
      return values;
    }

    const retryable = res.status === 429 || res.status >= 500;
    const errorText = await res.text();
    if (!retryable || attempt === 3) {
      throw new Error(`Gemini ${res.status}: ${errorText.slice(0, 300)}`);
    }
    await new Promise((r) => setTimeout(r, 1500 * attempt));
  }
  throw new Error("unreachable");
}

// ---------------------------------------------------------------------
// Text that describes the report (document side of the embedding)
// ---------------------------------------------------------------------
function reportText(r: ReportRow): string {
  const category = r.categories
    ? `${r.categories.name_en} / ${r.categories.name_ar}`
    : "";
  const body = [category, r.title, r.description ?? ""]
    .map((s) => s.trim())
    .filter((s) => s.length > 0)
    .join(". ");
  return `title: ${r.title.trim()} | text: ${body}`;
}

// ---------------------------------------------------------------------
// Download the photos as inline JPEG/PNG parts (others are skipped)
// ---------------------------------------------------------------------
async function imageParts(urls: string[]): Promise<Part[]> {
  const parts: Part[] = [];
  for (const url of urls.slice(0, MAX_IMAGES)) {
    try {
      const res = await fetch(url);
      if (!res.ok) continue;

      const header = res.headers.get("content-type") ?? "";
      const lower = url.toLowerCase().split("?")[0];
      const mime = header.includes("png") || lower.endsWith(".png")
        ? "image/png"
        : header.includes("jpeg") || header.includes("jpg") ||
            lower.endsWith(".jpg") || lower.endsWith(".jpeg")
        ? "image/jpeg"
        : null;
      if (!mime) continue;

      const bytes = new Uint8Array(await res.arrayBuffer());
      if (bytes.byteLength === 0 || bytes.byteLength > MAX_IMAGE_BYTES) continue;

      parts.push({ inline_data: { mime_type: mime, data: encodeBase64(bytes) } });
    } catch (e) {
      console.warn(`image skipped (${url.slice(0, 60)}...):`, e instanceof Error ? e.message : e);
    }
  }
  return parts;
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

// ---------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------
Deno.serve(async (req) => {
  const secret = Deno.env.get("WEBHOOK_SECRET");
  if (!secret || req.headers.get("x-webhook-secret") !== secret) {
    return json({ error: "unauthorized" }, 401);
  }
  if (req.method !== "POST") {
    return json({ error: "method not allowed" }, 405);
  }

  let reportId: string | undefined;
  try {
    reportId = (await req.json())?.report_id;
  } catch {
    // handled below
  }
  if (!reportId) return json({ error: "report_id is required" }, 400);

  let embedded = false;
  try {
    const { data, error } = await supabase
      .from("reports")
      .select("id, type, title, description, images, categories(name_en, name_ar)")
      .eq("id", reportId)
      .maybeSingle();
    if (error) throw error;
    if (!data) return json({ skipped: true, reason: "report not found" });

    const report = data as unknown as ReportRow;

    const textEmbedding = await embed([{ text: reportText(report) }]);

    let imageEmbedding: number[] | null = null;
    const photos = await imageParts(report.images ?? []);
    if (photos.length > 0) {
      try {
        imageEmbedding = await embed(photos);
      } catch (e) {
        // the text embedding is still useful on its own
        console.warn("image embedding failed:", e instanceof Error ? e.message : e);
      }
    }

    const { error: updateError } = await supabase
      .from("reports")
      .update({
        text_embedding: JSON.stringify(textEmbedding),
        image_embedding: imageEmbedding ? JSON.stringify(imageEmbedding) : null,
        embedded_at: new Date().toISOString(),
      })
      .eq("id", reportId);
    if (updateError) throw updateError;
    embedded = true;
  } catch (e) {
    console.error(`embed-report ${reportId} failed:`, e instanceof Error ? e.message : e);
  }

  // Always match: with embeddings (AI) or without (keyword fallback).
  const { data: newMatches, error: matchError } = await supabase.rpc(
    "find_matches_for_report",
    { p_report_id: reportId },
  );
  if (matchError) {
    console.error(`find_matches_for_report ${reportId} failed:`, matchError.message);
    return json({ embedded, matched: false }, 500);
  }

  console.log(`report ${reportId}: embedded=${embedded} new_matches=${newMatches}`);
  return json({ embedded, new_matches: newMatches });
});
