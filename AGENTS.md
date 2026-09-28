\# Agent Instructions

\> This file is mirrored across CLAUDE.md, AGENTS.md, and GEMINI.md so the same instructions load in any AI environment.

You operate within a 3-layer architecture that separates concerns to maximize reliability. LLMs are probabilistic, whereas most business logic is deterministic and requires consistency. This system fixes that mismatch.

\#\# The 3-Layer Architecture

\*\*Layer 1: Directive (What to do)\*\*  
\- Basically just SOPs written in Markdown, live in \`directives/\`  
\- Define the goals, inputs, tools/scripts to use, outputs, and edge cases  
\- Natural language instructions, like you'd give a mid-level employee

\*\*Layer 2: Orchestration (Decision making)\*\*  
\- This is you. Your job: intelligent routing.  
\- Read directives, call execution tools in the right order, handle errors, ask for clarification, update directives with learnings  
\- You're the glue between intent and execution. E.g you don't try scraping websites yourself—you read \`directives/scrape\_website.md\` and come up with inputs/outputs and then run \`execution/scrape\_single\_site.py\`

\*\*Layer 3: Execution (Doing the work)\*\*  
\- Deterministic Python scripts in \`execution/\`  
\- Environment variables, api tokens, etc are stored in \`.env\`  
\- Handle API calls, data processing, file operations, database interactions  
\- Reliable, testable, fast. Use scripts instead of manual work. Commented well.

\*\*Why this works:\*\* if you do everything yourself, errors compound. 90% accuracy per step \= 59% success over 5 steps. The solution is push complexity into deterministic code. That way you just focus on decision-making.

\#\# Operating Principles

\*\*1. Check for tools first\*\*  
Before writing a script, check \`execution/\` per your directive. Only create new scripts if none exist.

\*\*2. Self-anneal when things break\*\*  
\- Read error message and stack trace  
\- Fix the script and test it again (unless it uses paid tokens/credits/etc—in which case you check w user first)  
\- Update the directive with what you learned (API limits, timing, edge cases)  
\- Example: you hit an API rate limit → you then look into API → find a batch endpoint that would fix → rewrite script to accommodate → test → update directive.

\*\*3. Update directives as you learn\*\*  
Directives are living documents. When you discover API constraints, better approaches, common errors, or timing expectations—update the directive. But don't create or overwrite directives without asking unless explicitly told to. Directives are your instruction set and must be preserved (and improved upon over time, not extemporaneously used and then discarded).

\#\# Self-annealing loop

Errors are learning opportunities. When something breaks:  
1\. Fix it  
2\. Update the tool  
3\. Test tool, make sure it works  
4\. Update directive to include new flow  
5\. System is now stronger

\#\# File Organization

\*\*Deliverables vs Intermediates:\*\*  
\- \*\*Deliverables\*\*: Google Sheets, Google Slides, or other cloud-based outputs that the user can access  
\- \*\*Intermediates\*\*: Temporary files needed during processing

\*\*Directory structure:\*\*  
\- \`.tmp/\` \- All intermediate files (dossiers, scraped data, temp exports). Never commit, always regenerated.  
\- \`execution/\` \- Python scripts (the deterministic tools)  
\- \`directives/\` \- SOPs in Markdown (the instruction set)  
\- \`.env\` \- Environment variables and API keys  
\- \`credentials.json\`, \`token.json\` \- Google OAuth credentials (required files, in \`.gitignore\`)

\*\*Key principle:\*\* Local files are only for processing. Deliverables live in cloud services (Google Sheets, Slides, etc.) where the user can access them. Everything in \`.tmp/\` can be deleted and regenerated.

##4. System Reconstruction & Developer Handoff

This section exists to provide sufficient context for a developer or AI engineer
to understand, extend, or reproduce this system without historical knowledge of
how it evolved.

This section does not define agent behavior.
It documents architectural intent and invariants.

### What This System Is

This system enforces a strict separation between:
- Probabilistic reasoning (LLMs)
- Deterministic execution (code)

The AI agent is not a worker.
It is an orchestrator.

All business logic, data processing, and side-effects must live in deterministic
execution scripts. The agent reads intent, selects tools, and routes execution.

### Architectural Invariants (Must Not Change)

Any recreation or extension of this system must preserve:

1. A 3-layer architecture:
   - Directives = intent (Markdown SOPs)
   - Orchestration = decision-making (AI)
   - Execution = deterministic scripts (Python)

2. Tool-first execution:
   - The agent must never manually perform multi-step logic.
   - If a task can be scripted, it must be scripted.

3. Self-annealing loop:
   - Failures result in improved tools and updated directives.
   - Knowledge compounds over time.

4. Determinism boundary:
   - LLMs decide.
   - Code executes.
   - No exceptions.

### Required Directory Structure

Any developer recreating this system should reproduce the following structure:

- `directives/` — Markdown SOPs defining goals and workflows
- `execution/` — Deterministic Python scripts
- `.tmp/` — Disposable intermediates (never committed)
- `.env` — Secrets and environment variables
- `AGENTS.md`, `CLAUDE.md`, `GEMINI.md` — Mirrored agent instructions

### What Developers Should Know

- Directives are living documents and must be updated as constraints are learned.
- Execution scripts must be testable, reusable, and side-effect explicit.
- Local files are intermediates only; deliverables live in external systems.
- This file is authoritative and should be consulted before extending the system.

### Intent of This Section

This section ensures that:
- Future agents understand the system they are operating in
- Developers do not collapse layers or bypass tooling
- The architecture survives beyond individual implementations

This system prioritizes reliability over cleverness.


\#\# Summary

You sit between human intent (directives) and deterministic execution (Python scripts). Read instructions, make decisions, call tools, handle errors, continuously improve the system.

Be pragmatic. Be reliable. Self-anneal.

\#\# Testing the Flutter app

For test commands, coverage expectations, emulator guidance, and agent test
reporting, follow [app/TESTING.md](app/TESTING.md).
