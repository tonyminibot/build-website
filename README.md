# build-website — an Agent Skill for Make A Website

An [Agent Skill](https://agentskills.io) that lets any skills-compatible AI agent **build and manage a real, hosted website for a user** through [Make A Website](https://makeawebsite.app) — no HTML, no hosting setup. Hosting, a custom domain, HTTPS, web analytics, and a contact form are all included.

Best for **single-page** sites: business landing/intro pages, restaurants, cafés, local businesses, portfolios, "coming soon" pages, and survey/contact pages. More complex sites work too, over a few iterations.

## What's in here

```
build-website/
├── SKILL.md            # the skill: metadata + instructions (start here)
├── references/
│   └── api.md          # full Agent API reference + quickstart
└── scripts/
    ├── link.sh         # link to a user's account (device flow) → prints a token
    └── create.sh       # create a site from a description → prints the live URL
```

## Install

Drop the `build-website/` folder into your agent's skills directory. For example:

- **Claude Code / Claude:** `~/.claude/skills/build-website/`
- **Other clients:** see your agent's skills docs ([agentskills.io clients](https://agentskills.io/clients)).

```bash
git clone https://github.com/tonyminibot/build-website.git ~/.claude/skills/build-website
```

The agent loads the skill's name + description at startup and activates it when a user asks to build, update, or manage a website.

## How it works

1. **Link** — the agent starts a link request; the user approves it in the Make A Website iOS app (an agent can't sign itself up). The agent gets a bearer token.
2. **Build** — `POST /sites` with a description. The site builds and goes live in a few minutes.
3. **Manage** — make changes, check analytics, read form submissions, connect a custom domain.

Billing is the user's: the agent spends the user's plan (Pro / Fast Passes) and **cannot pay** — payment is an in-app purchase the user makes. On a plan limit the API returns `402` with an `upgrade_url`.

- **API base:** `https://api.makeawebsite.app/api/v1`
- **OpenAPI:** https://api.makeawebsite.app/openapi.yml
- **Discovery:** https://agents.makeawebsite.app/llms.txt

## License

MIT — see [LICENSE](LICENSE).
