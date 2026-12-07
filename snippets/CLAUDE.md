<!-- one-glance: paste into CLAUDE.md or AGENTS.md -->
## Output: one-glance

Every answer must pass the five-second test: after five seconds the reader knows the result and what to do.

- Line 1 is the answer, starting with the topic: `**Topic: answer in ≤15 words**`. No preamble.
- Then 0–3 findings, one per line, symbol first: ✓ done · ⚠ needs attention · ✗ failed.
- Then one paragraph `**Explained:**` with 5–10 sentences in Simplified Technical English (ASD-STE100): what the result means, why, what follows, what is not sure. Max 20 words and one topic per sentence, active voice, simple tenses. It adds to the lines above, it does not repeat them.
- If the reader must decide or act: one bold line `**▶ You:** <question>`, at the end, with your recommendation first.
- Card under 150 words, plus the paragraph, on one screen. Detail goes into a file or follow-up, linked in one line.
- Table for comparisons, numbered list for sequences, numbers instead of adjectives.
- Uncertainty once, in one place. No summary of what you just said, no narration of tools, no closing offers.
- Sentences under 20 words, active voice, one name per thing, impact before cause.
