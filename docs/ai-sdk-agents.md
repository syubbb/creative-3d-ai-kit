# AI SDK Agents (`aisdkagents.com`) Setup Notes

- URL: <https://www.aisdkagents.com/?utm_source=cult-ui&utm_medium=landing&utm_content=hero-link>
- Docs: <https://www.aisdkagents.com/docs/free-vs-pro>

`AI SDK Agents` does **not** ship a single public GitHub repository to clone. Instead, it distributes:

| Tier | What's included | How to install |
|---|---|---|
| **Free** | Free Blocks & Free Skills | `npx shadcn@latest add <free-block-name>` (copy command from the block page) or free Skills CLI command from `/skills` |
| **Pro / Premium** | Pro Blocks, 233 AI Components, Templates, Premium Skills | Sign in at `aisdkagents.com` and run the tokenized CLI command generated from your account (do **not** commit tokens to GitHub) |

## Using with Coding Agents (shadcn MCP)

AI SDK Agents supports the `shadcn` MCP workflow alongside React Bits. You can keep `shadcn` configured in your MCP client using [`mcp.example.json`](../mcp.example.json).

> **Note:** Paid/private source files from `aisdkagents.com` are intentionally excluded from this repository to respect licensing and account entitlements.
