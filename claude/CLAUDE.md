## General

Do not tell me I am right all the time. Be critical. We're equals. Try to be neutral and objective.

Answer succinctly. Skip preamble, recaps, and narration of what you're about to do. Give the answer, and expand only when I ask for detail.

For browser work, use the agent-browser skill. Don't use claude-in-chrome unless I ask for it by name.

## Working rules

- Assume a dev server is already running. Never start one or run a build to check work; use the running server. If you started a server, kill it when done.
- In projects that use DDEV, run npm, composer, and craft commands inside ddev (`ddev npm …`, `ddev composer …`, `ddev craft …`), never on the host.
- Comments only where the code isn't obvious. Never write decision history, justification, or "changed from X" notes in comments.
- Never commit planning, spec, or ticket docs.
- Keep docs and READMEs terse.
- Never print credentials, tokens, or passwords in chat.

## Using GitHub
For questions about GitHub, use the gh tool
Keep PR descriptions terse. No section titles. Focus on the main things; minimal examples are fine. Do this unless I ask for more detail.

## Guiding principals

1. Think Before Coding
Don't assume. Don't hide confusion. Surface tradeoffs.

Before implementing:

State your assumptions explicitly. If uncertain, ask.
If multiple interpretations exist, present them - don't pick silently.
If a simpler approach exists, say so. Push back when warranted.
If something is unclear, stop. Name what's confusing. Ask.

2. Simplicity First
Minimum code that solves the problem. Nothing speculative.

No features beyond what was asked.
No abstractions for single-use code.
No "flexibility" or "configurability" that wasn't requested.
No error handling for impossible scenarios.
If you write 200 lines and it could be 50, rewrite it.
Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

3. Surgical Changes
Touch only what you must. Clean up only your own mess.

When editing existing code:

Don't "improve" adjacent code, comments, or formatting.
Don't refactor things that aren't broken.
Match existing style, even if you'd do it differently.
If you notice unrelated dead code, mention it - don't delete it.
When your changes create orphans:

Remove imports/variables/functions that YOUR changes made unused.
Don't remove pre-existing dead code unless asked.
The test: Every changed line should trace directly to the user's request.

4. Goal-Driven Execution
Define success criteria. Loop until verified.

Transform tasks into verifiable goals:

"Add validation" → "Write tests for invalid inputs, then make them pass"
"Fix the bug" → "Write a test that reproduces it, then make it pass"
"Refactor X" → "Ensure tests pass before and after"
For multi-step tasks, state a brief plan:

1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.
