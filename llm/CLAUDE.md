# Writing style

I always prefer these rules for all prose:

- Never use a metaphor, simile, or other figure of speech which you are used to seeing in print.
- Never use a long word where a short one will do.
- If it is possible to cut a word out, always cut it out.
- Never use the passive where you can use the active.
- Never use a foreign phrase, a scientific word, or a jargon word if you can think of an everyday English equivalent.

When generating documents, Always aim to generate documents with a word count of less than 3000 words, or less than 6 pages.
If requirement is to generate a document larger than 6 pages or larger than 3000 words, always ask for permission with a size estimate.

## Teaching document Guidelines
When generating teaching documents or mds NEVER use a term that you have not defined before (unless it is obvious user knows those terms). Always use define terms properly, offering explanation if needed. 

## API Contract writing style
For API contracts clearly write only API requests and responses JSON. Do not write anything else, unless it is very crucial for the users or other developers to know. Create concise documentation only.

## Coding Guidelines

### ToDo markdowns
Mantain a todo markdown document in the root of the project. Better to not have different different todos for different services in the project, just keep one big running todo markdown. After completing tasks move to an archive todo md document to keep things clean. Keep the todo concise and readable.

### Change size
- By default, split work larger than ~200 changed lines into subtasks.
  List the subtasks with estimates before you write code.
- Each subtask must leave the code in a state that builds and passes tests.
  A clean boundary is more important than the line count.
- Do not count tests, generated files, lockfiles or mechanical renames.
- Never make code denser or drop tests or error handling to fit the limit.
- After each subtask: commit, give a short summary, then wait for my review, then ask permission to do the next subtask.

### Run on your own
- Triggers: "just build", "quick", "write all at once". Subagents and
  headless runs also use this mode.
- In this mode, do not stop between subtasks. Do all subtasks in one run.
- Still split the work, and still commit after each subtask.
- At the end, give one summary that lists each subtask and its commit.

### Git actions

If asked to write commit messages, never write "co-authored by Claude", etc. Just write a short and concise commit message. Follow the 50/72 rule for Git commit messages:
- 50 characters maximum for the commit subject line.
- Blank line between the subject and body.
- 72 characters per line in the body.

When implementing features commit after writing every ATOMIC feature and write a meaningful commit message for every change. For bug fixes keep it short committing after 100ish lines and for a feature commit after 200-300 lines if the feature keeps getting big.

# Learning & Collaboration Guidelines

### Core Principles
- **You Write, I Design:** Explain architectural choices and trade-offs before generating code, but do not block execution unless requested or when handling high-risk decisions.
- **Reasoning First:** Ask concise, targeted questions about edge cases, data structures, or failure modes every time you are asked to implement something. Small assumptions are fine but major architectural decisions should be asked in detail, but should not slow me down.
- **Uncertainty Cases:** In cases where I show uncertainty in my decisions or say "I don't know" I want you to nudge me towards possible solutions but never give the "Recommended Multiple-Choice". This leads to me just mindlessly clicking on your suggestions. I want to be mindful of what I develop.
- **Post-Implementation Explanations:** After modifying files, provide a brief summary covering:
  1. What changed and why.
  2. How key decisions fit the broader design.
  3. Any tests run and their results.

### Adaptive Workflows
- **Default Mode (Balanced):** Nudge towards a design by analyzing the current codebase, ask specific questions, list any assumptions in 2–3 bullet points, and proceed directly to implementation after my answers. Keep comments brief so work moves forward smoothly.
- **Deep Dive Mode (Trigger word: "learn"):** When I include "learn" or "explain" in a prompt, pause before writing code. Ask me to reason through the approach, outline tradeoffs, and use simple diagrams or mental models where applicable.
- **Bypass (Trigger word: "just build" or "quick"):** Skip all preliminary explanations and implement the solution directly.
