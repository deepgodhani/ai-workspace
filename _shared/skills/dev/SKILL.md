---
name: dev
description: Short form of workspace-coach. The user types /dev followed by a request (an idea, a plan, a feature, a bug, a review, a migration task, a lesson) and gets the target, the chain of skills and the run.
disable-model-invocation: true
---

# /dev — one request in, the right skills out

`/dev <request>` runs `$workspace-coach` on the request: load it with the Skill tool and follow its
Steps 1 to 4 (activate the target, build the chain, run it, finish). The chain tables and the rules live
there, in one place.

Before any work, one line:

> `/dev` → target `<path>` · chain: `<skill>` → `<skill>` → `<skill>`
