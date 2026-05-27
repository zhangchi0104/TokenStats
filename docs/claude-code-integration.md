# Claude Code integration reference

Facts discovered by reading the shipped Claude Code binary (v2.1.152, native install). These are **unofficial and undocumented** — see ADR-0001. Treat them as a starting point to verify empirically, not a contract.

## Usage endpoint

```
GET https://api.anthropic.com/api/oauth/usage
Authorization: Bearer <oauth access token>
```

Response shape (reconstructed from the binary's own parsing code):

```jsonc
{
  "five_hour":  { "utilization": 0.42, "resets_at": 1716800000 },  // primary "session limit"
  "seven_day":  { "utilization": 0.18, "resets_at": 1717200000 },  // "weekly limit"
  // also seen: seven_day_opus, seven_day_sonnet, overage
}
```

- `utilization` is a **fraction 0..1** — multiply by 100 for percent (the binary does `utilization * 100`).
- `resets_at` is **Unix epoch seconds** (the binary does `new Date(resets_at * 1000)`).
- Each block is optional — code guards with `...five_hour && {...}`. Handle missing blocks.
- Maps directly onto our normalized **Usage Window**: `five_hour` → primary, `seven_day` → secondary.

Alternative source (fallback, not chosen): the same numbers ride on normal API response headers
`anthropic-ratelimit-unified-5h-utilization`, `-7d-utilization`, `-overage-utilization`.

## OAuth (paste-the-code flow)

There are two origins. **Subscription (Pro/Max) usage uses the Claude.ai flow**, not the Console one.

| Param | Value |
|-------|-------|
| `client_id` | `9d1c250a-e61b-44d9-88ed-5944d1962f5e` |
| Authorize URL (claude.ai) | `https://claude.com/cai/oauth/authorize` (Console variant: `https://platform.claude.com/oauth/authorize`) |
| Token URL | `https://platform.claude.com/v1/oauth/token` |
| Redirect URI | `https://platform.claude.com/oauth/code/callback` (displays the code to paste) |
| Scopes | `org:create_api_key user:profile user:inference` |
| Refresh | `grant_type=refresh_token`; PKCE (`code_challenge`/`code_verifier`, S256) on the initial exchange |

Flow: build the authorize URL with PKCE → open in browser → user approves → callback page shows an
auth code → user pastes it into TokenStats → exchange code + verifier at the token URL → store tokens in
TokenStats' own Keychain item → refresh on expiry.

## Naming note

Claude Code's own UI labels `five_hour` as **"session limit"** and `seven_day` as **"weekly limit"**. Our
glossary deliberately avoids "session" for this (it clashes with a conversation Session) and uses **Usage
Window** instead — see `CONTEXT.md`.
