const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

type CoachRequest = {
  type?: string;
  moodSummary?: string;
  focusSummary?: string;
  burnoutScore?: number;
  burnoutRisk?: string;
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const apiKey = Deno.env.get("GEMINI_API_KEY");
    if (!apiKey) {
      return json({ error: "GEMINI_API_KEY is not configured." }, 500);
    }

    const body = (await req.json()) as CoachRequest;
    const prompt = buildPrompt(body);
    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${apiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          systemInstruction: {
            parts: [
              {
                text:
                  "You are PulseCampus AI, a student wellbeing and productivity coach. Be practical, concise, warm, and non-clinical. Never diagnose medical conditions.",
              },
            ],
          },
          generationConfig: {
            temperature: 0.55,
            topP: 0.9,
            topK: 40,
            maxOutputTokens: 700,
          },
          contents: [{ role: "user", parts: [{ text: prompt }] }],
        }),
      },
    );

    if (!response.ok) {
      const detail = await response.text();
      return json({ error: "Gemini request failed.", detail }, 502);
    }

    const data = await response.json();
    const content = extractText(data);
    if (!content) {
      return json({ error: "Gemini returned an empty response." }, 502);
    }

    return json({ content });
  } catch (error) {
    return json({ error: String(error) }, 500);
  }
});

function buildPrompt(body: CoachRequest): string {
  const moodSummary = body.moodSummary || "No mood check-ins yet.";
  const focusSummary = body.focusSummary || "No focus sessions yet.";
  const burnoutScore = Number(body.burnoutScore ?? 0);
  const burnoutRisk = body.burnoutRisk || "Unknown";

  const context = `
Mood data:
${moodSummary}

Focus data:
${focusSummary}

Burnout score:
${burnoutScore}/100

Burnout risk:
${burnoutRisk}
`;

  if (body.type === "daily_plan") {
    return `${context}
Create a realistic study day plan for a university student.

Rules:
- Return exactly 4 short lines.
- Each line must be a complete sentence.
- Each line starts with a time block or priority label.
- Include one recovery break.
- Include one focus session suggestion.
- Keep the tone calm and professional.
- No medical diagnosis.
- Do not write an introduction.
- Do not end with an unfinished clause.`;
  }

  if (body.type === "weekly_report") {
    return `${context}
Create a weekly student wellbeing report.

Rules:
- Use exactly 4 short bullet points.
- Each bullet must be one complete sentence.
- Maximum 12 words per bullet.
- Mention energy trend, stress trend, focus activity, and one recommendation.
- No medical diagnosis.
- Do not say you are an AI.
- Do not write an introduction.
- Do not end with an unfinished clause.`;
  }

  return `${context}
Generate a personalized recommendation for the student.

Rules:
- Use 2 complete sentences.
- Maximum 45 words total.
- Be practical and supportive.
- Mention study focus, rest, stress, or energy.
- Do not give medical diagnosis.
- Do not say you are an AI.
- Do not end with an unfinished clause.
- Return only the recommendation.`;
}

function extractText(data: unknown): string {
  if (!isRecord(data)) return "";

  const candidates = data.candidates;
  if (!Array.isArray(candidates)) return "";

  const first = candidates[0];
  if (!isRecord(first) || !isRecord(first.content)) return "";

  const parts = first.content.parts;
  if (!Array.isArray(parts)) return "";

  return parts
    .map((part) => (isRecord(part) && typeof part.text === "string" ? part.text : ""))
    .join("")
    .trim();
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null;
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
