# Rules for Claude

## Email and outbound messages: never send without explicit approval

- Never send an email, reply, or any outbound message (Gmail or any other channel) unless the user has explicitly approved that exact final version in the current conversation, with words like "send it", "go ahead and send", or "approved".
- Drafting, revising, and showing drafts is fine. Sending is not, until approval is given.
- Before asking for approval, show the complete final text in the chat (not just a link), including recipients and subject.
- If the user is still reviewing, editing, or debating a draft, do not send. Do not infer approval from urgency or general instructions like "let's get it out". When in doubt, ask.
- Approval covers only the version that was shown. Any later change needs fresh approval.

## Prismo Crowns infringement sweep

- The infringement sweep runs DAILY, not weekly. The change was made on Dec 8, 2026 because infringing listings (for example an IDS rainbow crown on eBay, item 278422062494) were being removed within days, before anyone could see them.
- Scheduled task: "Prismo crowns infringement sweep (daily)" (trig_01ERD3YhwvAjgkuQxw8AHTEQ). It runs every day at 6:47 AM America/Chicago on the user's Blue-Lenovo computer.
- Its prompt can only be changed with the user's approval on Blue-Lenovo. The current intended prompt is in `sweeps/infringement-sweep-prompt.md`.
- Every flagged listing must come with evidence (screenshot, Wayback archive link, seller, item ID, price, time seen), because a link alone often goes dead.
- Each run's report lives in that run's session. Email and push notifications for this task are off unless the user turns them on.
