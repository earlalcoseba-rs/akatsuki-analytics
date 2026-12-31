# Akatsuki Analytics · v0.6

![From ticket to live report. A Power BI team inside your AI assistant.](docs/images/banner.svg)

A Power BI team inside your AI assistant. Give it a ticket, a wrong number, a slow page or a report idea. It works out what is needed, builds it with you, tests it and tells you what to check.

This is a pilot, tested with sample data.

## Start in Claude

[![Download for Claude](docs/images/download.svg)](https://github.com/earlalcoseba-rs/akatsuki-analytics/raw/main/start/kuchiyose-no-jutsu.zip)

1. **[Download kuchiyose-no-jutsu.zip](https://github.com/earlalcoseba-rs/akatsuki-analytics/raw/main/start/kuchiyose-no-jutsu.zip)**. Do not unzip it.
2. Open [claude.ai/plugins](https://claude.ai/plugins), choose **Add > Upload plugin**, and pick the file.
3. Start a new chat and type **/kuchiyose-no-jutsu**. The name means “summoning technique”.

That is all. No other software, no connections and no questions to answer first. The file holds only written instructions and examples, and you can [read them here](start/SKILL.md).

**If something looks different**

- **Older menu:** use **Customize > Skills > + > Create skill > Upload a skill**.
- **Upload is missing or refused:** turn on code execution in Claude's settings. On a work account your administrator may need to allow it. Meanwhile, use the message below.
- **The command does nothing:** type **Start my Power BI team**.

## Start in another assistant

Paste this into ChatGPT, Microsoft 365 Copilot or any assistant that can open links:

```text
Start my Power BI team. Read and follow hosts/elephant.txt from
https://github.com/earlalcoseba-rs/akatsuki-analytics
```

If it cannot open links, [add two files instead](docs/hosts.md#copy-these-files).

## Try it in two minutes

Say **demo**, or paste something real:

> My claims matrix shows 2 for category A and 2 for category B, but the total says 3. Is the total wrong?

## What to expect

- **You approve anything that matters.** The team asks before it connects to live data, publishes, changes a report, database or ticket, or changes who has access.
- **It works with what you have.** Paste DAX, SQL, an error message or a screenshot. If Claude is already connected to a ticket tool such as Jira, `/kuchiyose-no-jutsu` also lists your own open tickets. It only reads them.
- **Keep private data private.** Follow your company's rules on what you may share with an AI. A PBIX file usually contains data. Never share passwords or real customer records.

## More

[From request to live report](docs/delivery.md) · [Other assistants](docs/hosts.md) · [Optional Windows setup](docs/setup.md) · [How the team works](docs/kit.md) · [Changes](CHANGELOG.md)

Never put company or customer information in this public repository, its issues or pull requests.
