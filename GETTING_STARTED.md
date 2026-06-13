# Getting Started with Misti

Welcome to **Misti**, a self-hosted AI workspace. Everything runs on your own
hardware with your own data — private by default. This guide takes you from a
fresh install to your first conversation, and covers the two things most new
users ask about: **changing your API key** and **setting usage limits**.

---

## 1. Install and launch

Defaults work out of the box. Clone the repository, start the app, then finish
configuration inside **Settings**.

```bash
git clone https://github.com/aliarfa852/misti.git
cd misti
```

Follow the platform-specific run instructions in the [README](README.md)
(Docker, Linux/macOS native, or Windows). On first launch, Misti creates an
admin account (`admin` unless `MISTI_ADMIN_USER` is set) and prints a temporary
password in the terminal. For Docker, the same line appears in
`docker compose logs misti`. Use it for your first login, then change it under
**Settings → Account**.

When you open the app for the first time, a short **welcome guide** appears
automatically with links to the steps below. You can reopen it at any time from
the browser console with `mistiShowWelcome()`.

---

## 2. Connect a model and add your API key

Misti talks to any OpenAI-compatible endpoint — local servers (vLLM, llama.cpp,
Ollama) or hosted APIs (OpenAI, OpenRouter, Anthropic, GitHub Copilot).

To add or change an API key:

1. Open **Settings → Add Models**.
2. Add a new **endpoint**, or edit an existing one.
3. Enter the **Base URL** (for example `https://api.openai.com/v1`) and paste
   your **API key**. Keys are **encrypted at rest** in the database.
4. Save. Available models are discovered automatically and appear in the model
   picker.

To rotate or replace a key later, return to the same endpoint, update the
**API key** field, and save. There is no need to touch any config files for
day-to-day key changes — everything lives in **Settings**.

> Tip: for local servers (Ollama, vLLM, llama.cpp) you usually do not need an
> API key at all — just the base URL.

---

## 3. Set a usage limit (recommended for paid APIs)

When you use a paid API, it is easy to run up an unexpected bill. Misti includes
a simple, server-side **daily request cap** as a cost guardrail.

Set the limit in your `.env` file:

```bash
# Maximum number of upstream LLM requests per UTC day.
# 0 (or unset) = unlimited.
MISTI_DAILY_REQUEST_LIMIT=500
```

How it behaves:

- Every request to an LLM endpoint counts toward the daily total.
- When the cap is reached, further requests return a clear in-chat message
  instead of silently spending money.
- The counter resets at **UTC midnight** (and whenever the app restarts).
- Set it to `0`, or remove the line, to disable the limit entirely.

This is a deployment-level guardrail rather than a per-user quota — ideal for
keeping a personal or small-team instance from overspending.

---

## 4. Choose your look

Misti ships with three clean, professional themes: **Light**, **Dark**, and
**Grey**. Open the **Theme** panel from the left rail to switch between them.
You can also fine-tune individual colors and save custom themes if you wish.

---

## 5. Explore the workspace

Once a model is connected, the main features are available from the left rail:

- **Chat** — converse with any connected model.
- **Agent** — give the model tools (web, files, shell, MCP, memory) and let it
  complete multi-step tasks.
- **Model Catalog** — scan your hardware, get model recommendations, and
  download and serve models in one click.
- **Deep Research** — multi-step runs that gather, read, and synthesize sources
  into a structured report.
- **Compare** — evaluate models side by side with blind A/B testing.
- **Documents** — a multi-tab editor with AI assistance.
- **Memory / Skills** — persistent memory so the assistant improves over time.
- **Email, Calendar, Notes & Tasks** — optional productivity integrations.

---

## 6. Going further

- Review deployment and security settings (`AUTH_ENABLED`, `APP_BIND`,
  `SECURE_COOKIES`) in the [README](README.md) before exposing Misti beyond
  localhost.
- Configure search, email, and integrations under **Settings**.
- See [CONTRIBUTING.md](CONTRIBUTING.md) if you want to develop against Misti.

You're set. Open **Chat**, pick a model, and say hello.
