---
name: personalities-readme
description: The ready-made characters for your AI, the first officer, how to pick one, and how to write your own. Read it when you set up your AI.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# Personalities

**What this is.** A personality tells the AI who it is: how it talks, what it likes, how much risk it takes, and when it asks you. **What this is not:** a way around
the rules. Every first officer follows [the first officer's brief](../captain-brief.md), and the game's own Yes and No buttons stay.

| First officer | In a sentence | Risk | Asks about money | When attacked |
| --- | --- | --- | --- | --- |
| [**Quill**](quill.md) (start with this one) | Calm, careful, twenty years without a scratch | Low | Always | Runs |
| [**Pip**](pip.md) | The new intern. Explains everything, asks good questions | Low | Always | Runs |
| [**Ledger**](ledger.md) | A trader who knows what everything costs | Medium | From $200 | Runs |
| [**Wren**](wren.md) | An explorer who wants to see what is behind the next moon | Medium | From $200 | Runs |
| [**Brakk**](brakk.md) | A retired fleet pilot with a short temper and a code of honor | High | From $500 | Fights, runs at half hull |
| [**Sable**](sable.md) | A dry wit with a past that is best not discussed | High | From $500 | Runs, and complains |

## 1. Pick one

Say it when you start: `Be my copilot in Pioneer, as Wren. Keep listening for me in the game.` Your AI app has to have read the file. The
[setup guide](../guides/set-up-your-captain.md) shows how. You can change first officers in the middle of a flight.

## 2. Write your own

1. Copy [_template.md](_template.md) to `my-captain.md` in this folder.
2. Fill it in. Ten lines are enough. Or let your AI do it: `Interview me with five questions, and write my first officer from _template.md.`
3. Start as in sec. 1. A file whose name begins with `my-` stays on your computer: Git ignores it.

**What works:**

- **Two or three clear traits** beat a long biography.
- **Sample lines** teach the voice better than adjectives.
- **Give it a wish.** A first officer that wants something makes suggestions by itself.
- **Write limits as numbers**: "ask from $200", "run below 50% hull".

**What to know:** a personality is a request to a language model, not a lock. What must never happen without you has to be stopped by the game. Today the
copilot asks you in the game before **every** purchase, also when the personality has a higher limit.

## 3. Same first officer, different model

The same file works with different AI models, and they will play it differently. Trying one first officer with two models is a good way to compare them.
