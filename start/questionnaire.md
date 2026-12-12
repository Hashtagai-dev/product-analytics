# Questionnaire: ask before building

**How to use it:**
- Ask in **one message**, in the person's language. The questions are written for people who
  have never programmed.
- Skip what the request already answers.
- ★ marks the default.
- Record the answers in `specs/000-foundation/spec.md`.

---

**1. Who will use it?**
- a) ★ Our own team, for our own product
- b) Many companies (an analytics product we sell)

**2. What do you want to learn or do?** (several)
- a) ★ How many people do things, over time
- b) ★ Where people give up (funnels)
- c) Whether people come back (retention)
- d) ★ Turn features on for some people first (feature flags)
- e) Test two versions to see which works better (A/B tests)
- f) Watch recordings of sessions

→ f is a large separate feature (privacy-sensitive); plan it later.

**3. Roughly how many events per month?**
- a) ★ Under 10 million
- b) 10 million – 1 billion
- c) More

→ a can start on PostgreSQL; b and c need ClickHouse (`decisions/001`).

**4. Where do events come from?** (several: website, mobile app, our servers)

**5. Privacy:**
- a) ★ Ask for consent; anonymise IPs; store data in the EU
- b) No cookies at all (anonymous counts only, like Plausible)
- c) Our own rules (tell us)
