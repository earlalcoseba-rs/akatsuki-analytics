# Akatsuki Analytics · v0.6

![From ticket to live report](docs/images/banner.svg)

**Wrong numbers hide in the shadows. This team hunts them down.**

Summon a Power BI team in your AI assistant with a ticket, a wrong number, a slow page or a report idea. It works out what is needed, builds it and tests it.

This is a pilot, tested with sample data.

## Summon the team in Claude

[![Download for Claude](docs/images/download.svg)](https://github.com/earlalcoseba-rs/akatsuki-analytics/raw/main/start/kuchiyose-no-jutsu.zip)

1. **[Download kuchiyose-no-jutsu.zip](https://github.com/earlalcoseba-rs/akatsuki-analytics/raw/main/start/kuchiyose-no-jutsu.zip)**. Do not unzip it.
2. Open [claude.ai/plugins](https://claude.ai/plugins), choose **Add > Upload plugin**, and pick the file.
3. Start a new chat and type **/kuchiyose-no-jutsu**. The name means “summoning technique”.

You need no other software or connections. The file holds only written instructions and examples: [read them here](start/SKILL.md).

**If the summoning fails**

- **Older menu:** use **Customize > Plugins**, or [upload a skill](docs/hosts.md).
- **Updating:** remove the old copy first.
- **Upload is missing or refused:** turn on code execution in Claude's settings. Work accounts may need an administrator. Meanwhile, use the message below.
- **The command does nothing:** type **Start my Power BI team**.

## Summon it in another assistant

Paste this into an assistant that opens links:

```text
Start my Power BI team. Read and follow hosts/elephant.txt from
https://github.com/earlalcoseba-rs/akatsuki-analytics
```

If it cannot open links, [add two files instead](docs/hosts.md#copy-these-files).

## First mission: two minutes

Say **demo**, or paste something real:

> My orders matrix shows 2 for category A and 2 for category B, but the total says 3. Is the total wrong?

## Pass the mission on

Out of usage? [A teammate can continue](docs/handoff.md). **/aa-save-changes** saves progress.

## The rules we follow

- **You approve anything that matters.** The team asks before it connects to live data, publishes, changes a report, database or ticket, or changes who has access.
- **We work with what you have.** Paste DAX, SQL, an error message or a screenshot. If Claude is already connected to a ticket tool such as Jira, `/kuchiyose-no-jutsu` also lists your own open tickets. It only reads them.
- **Secrets stay secret.** Follow your company's rules on what you may share with an AI. A PBIX file usually contains data. Never share passwords or real customer records.

## More scrolls

[From request to live report](docs/delivery.md) · [Other assistants](docs/hosts.md) · [Optional Windows setup](docs/setup.md) · [How the team works](docs/kit.md) · [Changes](CHANGELOG.md)

Never put company or customer information in this public repository, its issues or pull requests.
