# AGENTS.md — Kaya

## 1. Project Overview

**Kaya** is a volleyball match statistics and scouting application designed primarily for volleyball coaches and teams.

The initial goal is to make live match tracking significantly easier than traditional paper sheets or complicated statistics software, while still producing useful post-match insights.

Kaya should help a coach answer questions such as:

- Where are we losing points?
- Where is the opponent scoring?
- Which rotations are performing poorly?
- Who is receiving well or struggling?
- Which attack zones are effective?
- Where should we serve?
- What patterns are emerging during the match?
- What should we change tactically?

The application is **not intended to be a generic sports statistics dashboard**. The central product problem is:

> **Capture useful volleyball information during a live match with minimal friction, then turn that information into actionable insight.**

The first target user is a volleyball coach who may be sitting courtside while actively watching and managing a match.

---

# 2. Current Product Stage

Kaya is currently in the **preliminary concept / product exploration stage**.

Do NOT assume that the product requirements, data model, architecture, navigation, or visual design are final.

Agents are expected to:

1. Explore ideas.
2. Compare alternatives.
3. Identify problems.
4. Propose solutions.
5. Create prototypes or mock implementations when useful.
6. Clearly distinguish assumptions from confirmed requirements.

Do not prematurely lock the project into a large architecture.

---

# 3. Design Philosophy

Kaya should feel like a **professional coaching tool**, not an accounting application.

The interface should prioritize:

- speed
- clarity
- low cognitive load
- touch interaction
- visibility during a live match
- large interaction targets
- minimal typing
- immediate feedback
- useful visualizations
- reliable offline operation

A coach should not have to stop watching the match for several seconds just to record one event.

The interface should favor:

> **Tap → record → continue watching**

over:

> **Open menu → choose category → fill form → confirm → return**

---

# 4. Platform

The primary technology target is:

**Flutter**

Kaya should be designed with cross-platform development in mind.

Potential target devices include:

- iPad
- Android tablets
- phones
- potentially desktop/web in the future

The first serious use case is expected to be a **tablet in landscape orientation**.

The UI must therefore not simply be a stretched phone interface.

Design for tablets intentionally.

---

# 5. Offline-First Requirement

Kaya must be usable without an internet connection during a volleyball match.

A tournament may have:

- poor Wi-Fi
- no Wi-Fi
- unstable mobile signal
- overloaded networks
- no internet access at all

A coach must never depend on connectivity to record a match.

Therefore:

- match recording must work offline
- match data must persist locally
- closing/reopening the application should not destroy an active match
- accidental app termination should not lose recorded events
- synchronization, accounts, cloud backup, or analytics services must not be required for live recording

Cloud functionality can be added later.

---

# 6. Core UX Principle: Live Match Mode

The most important part of Kaya is the live match experience.

The coach should be able to record events while the match is happening.

The live interface should answer:

**What just happened?**

and make recording the next event extremely fast.

Possible interaction styles may include:

- large buttons
- court diagrams
- player selection
- zone selection
- contextual actions
- swipe gestures
- quick actions
- keyboard shortcuts for desktop/tablet accessories
- undo
- event timeline

Do not assume that every event needs a complex form.

---

# 7. Volleyball Domain

Agents should understand basic volleyball concepts before designing features.

Relevant concepts include:

### Rotations

The six players on court rotate through positions.

The system may need to know:

- current rotation
- player positions
- serving team
- receiving team
- front row
- back row

Rotation context can be important for identifying tactical weaknesses.

---

### Serve

Potential information:

- serving player
- target zone
- serve type
- result
- ace
- error
- opponent reception quality

---

### Reception

Potential information:

- receiving player
- serve origin/target
- reception quality
- resulting play

---

### Set

Potential information may include:

- setter
- target hitter
- attack zone
- tempo/type

The exact level of detail is **not yet finalized**.

Do not overcomplicate the initial version.

---

### Attack

Potential information:

- attacker
- attack zone
- attack type
- result

Possible outcomes:

- point
- blocked
- defended
- error
- continuation

---

### Block

Potential information:

- blocker(s)
- attack zone
- result

---

### Defense

Potential information:

- defender
- zone
- quality/result

---

### Errors

Potential categories may include:

- serve error
- reception error
- attack error
- setting error
- blocking error
- defensive error
- communication/rotation error

These categories should remain configurable if appropriate.

---

# 8. Product Questions Kaya Should Eventually Answer

The product should not merely collect statistics.

It should transform events into useful coaching information.

Examples:

### Team-level

- Side-out percentage
- Break-point percentage
- Serve efficiency
- Attack efficiency
- Reception efficiency
- Points won/lost by rotation
- Points won/lost by phase

### Player-level

- Serve performance
- Reception performance
- Attack efficiency
- Blocking performance
- Defensive performance

### Tactical

- Opponent scoring zones
- Our attack zones
- Serve target effectiveness
- Weak rotations
- Strong rotations
- Player matchups
- Repeated scoring patterns

### Temporal

- Performance by set
- Performance by rotation
- Momentum changes
- Runs
- Performance before/after substitutions or timeouts

The exact metrics are still open for exploration.

Agents should prioritize **useful metrics over quantity**.

---

# 9. Court Visualization

Court-based visualizations are highly encouraged.

Possible concepts:

- attack heatmaps
- serve target maps
- reception maps
- opponent scoring maps
- defensive coverage
- attack success by zone
- serve effectiveness by zone

However, visualizations must have a clear coaching purpose.

Do not add a heatmap simply because it looks impressive.

Every visualization should answer:

> **What decision could a coach make from this?**

---

# 10. UI Direction

The UI should feel:

- modern
- focused
- professional
- athletic
- fast
- visual
- trustworthy

Avoid:

- excessive cards
- unnecessary gradients
- generic SaaS dashboards
- tiny controls
- information overload
- excessive forms
- decorative elements that compete with match data

The live-match screen should feel closer to a **control panel** than a traditional CRUD application.

---

# 11. Reference Designs

The user may provide screenshots, applications, websites, or other visual references.

Treat these references as **inspiration**, not requirements.

When analyzing a reference:

Identify:

- layout ideas
- interaction patterns
- visual hierarchy
- useful components
- navigation ideas
- information density
- strengths
- weaknesses

Do not blindly reproduce another application's UI.

Ask:

> What problem is this design solving?

and determine whether that solution makes sense for Kaya.

---

# 12. MVP Philosophy

The first version should prove that Kaya can make live volleyball tracking practical.

Do not attempt to build the ultimate volleyball analytics platform immediately.

A potential MVP could focus on:

1. Create team
2. Add players
3. Configure starting lineup
4. Configure rotation
5. Start match
6. Record live events
7. Undo/edit events
8. Navigate between sets
9. Save match locally
10. Review basic statistics
11. View basic court visualizations
12. Export/share match data

This list is **a starting hypothesis, not a finalized specification**.

Agents should challenge it when there is a strong reason.

---

# 13. Data Model Philosophy

The underlying model should ideally represent **events**, rather than storing only aggregated statistics.

For example:

```text
Match
 ├── Set
 │    ├── Rotation
 │    │    ├── Event
 │    │    ├── Event
 │    │    └── Event
 │    └── Rotation
 └── Set
```

An event might conceptually contain:

```text
Event
- timestamp
- set
- score
- rotation
- team
- player
- action
- zone
- result
- metadata
```

This is intentionally conceptual.

Do not prematurely decide the final database schema.

The raw event history should ideally allow statistics and visualizations to be recalculated later.

---

# 14. Architecture Expectations

Use simple architecture appropriate for the current stage.

Avoid unnecessary:

- microservices
- complex backend infrastructure
- premature cloud architecture
- GraphQL
- distributed systems
- excessive abstractions

For the initial prototype, local-first architecture is preferred.

Possible structure:

```text
Presentation
    ↓
Application / State
    ↓
Domain
    ↓
Data
```

The exact implementation can evolve.

Flutter code should remain readable and maintainable.

---

# 15. AI Agent Rules

Agents working on Kaya should:

### Do

- explain important design decisions
- identify assumptions
- propose alternatives
- keep implementations simple
- prioritize UX
- consider real match conditions
- preserve offline functionality
- write modular Flutter code
- reuse components when appropriate
- think about tablet layouts
- consider accessibility and touch targets
- consider future evolution without overengineering

### Do not

- invent requirements and treat them as confirmed
- build unnecessary backend infrastructure
- assume internet connectivity
- copy another app's design blindly
- add features merely because they are technically interesting
- optimize prematurely
- create huge abstractions for tiny features
- turn the project into a generic CRUD dashboard

---

# 16. Product vs Implementation Decisions

Agents must distinguish between:

### Confirmed

Decisions explicitly made by the project owner.

### Proposed

Ideas suggested by an agent.

### Experimental

Ideas being tested in a prototype.

### Rejected

Ideas that were considered and intentionally discarded.

Do not silently convert a proposal into a requirement.

When making a major assumption, state it explicitly.

---

# 17. Working With the User

The user is the product owner and final decision-maker.

Agents should challenge ideas when appropriate.

If a proposed feature introduces:

- unnecessary complexity
- poor live UX
- excessive development cost
- questionable coaching value
- unnecessary technical debt

say so directly.

Do not agree merely because an idea came from the user.

At the same time, avoid blocking progress with endless questions.

When uncertainty exists, make a reasonable assumption, document it, and continue with a prototype when possible.

---

# 18. Prototype Strategy

The preferred workflow is:

```text
Idea
 ↓
Quick prototype
 ↓
Evaluate interaction
 ↓
Identify problems
 ↓
Revise
 ↓
Implement properly
```

Do not spend days designing architecture for an interaction that has never been tested.

UI prototypes and small throwaway implementations are encouraged.

---

# 19. Current Goal

The immediate goal is **not to finish Kaya**.

The immediate goal is to develop a strong preliminary product concept.

Agents should help answer:

- What should Kaya actually do?
- What should the coach see?
- What information is worth collecting?
- What can realistically be recorded live?
- What interaction is fastest?
- Which statistics actually matter?
- What should the MVP contain?
- What should explicitly NOT be included?
- What should the first prototype look like?

The result should be a clear enough concept that implementation can begin confidently afterward.

---

# 20. Definition of Success

A successful preliminary concept should allow someone to look at Kaya and understand:

> **“I can use this during a real volleyball match without fighting the software, and afterward it will tell me something useful about what happened.”**

That is the standard every feature should be evaluated against.
