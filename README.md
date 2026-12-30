# Akatsuki Analytics · v0.6

A Power BI team inside your AI assistant. Give it a ticket, a wrong number, a slow page or a report idea. It works out what is needed, builds it with you, tests it and tells you what to check.

## Start in Claude

1. **[Download start-team.zip](https://github.com/earlalcoseba-rs/akatsuki-analytics/raw/main/start/start-team.zip)**. Do not unzip it.
2. In Claude, open **Customize > Skills**, choose **+**, then **Create skill > Upload a skill**, and pick the file.
3. Start a new chat and type **/start-team**.

That is all. There is nothing to install or connect, and no questions to answer first.

*No Skills page? Turn on code execution under **Settings > Capabilities**. On a work account, your administrator may need to allow it.*

## Start in another assistant

Paste this into ChatGPT, Copilot or any assistant that can open links:

```text
Start my Power BI team. Read and follow hosts/elephant.txt from
https://github.com/earlalcoseba-rs/akatsuki-analytics
```

If it cannot open links, [add two files instead](docs/hosts.md#copy-these-files).

## Try it in two minutes

Say **demo**, or paste something real:

> My claims matrix shows 2 for category A and 2 for category B, but the total says 3. Is the total wrong?

## What to expect

- **You approve anything that matters.** The team asks before it publishes, changes a live report, database or ticket, or changes who has access.
- **It works with what you have.** Paste or attach files. If your assistant is already connected to a tool such as Jira, the team can use it.
- **Keep private data private.** Follow your company's rules on what you may share with an AI. Never paste passwords or real customer records.

## More

[From request to live report](docs/delivery.md) · [Other assistants](docs/hosts.md) · [Optional Windows setup](docs/setup.md) · [How the team works](docs/kit.md) · [Changes](CHANGELOG.md)

This is a pilot, tested with sample data. Never put company or customer information in this public repository, its issues or pull requests.
