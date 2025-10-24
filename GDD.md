# 🏕️ Roadbound 
*A minimalist side-scrolling adventure about consequence, morality, and legacy.*

---

## 1. Game Overview

**Title:** Roadbound  
**Genre:** Minimalist 2D Side-Scrolling Adventure / Roguelite  
**Perspective:** 2D, Side-on (similar to *Kingdom: Two Crowns*)  
**Platform:** PC (initial)  
**Engine:** Godot 4.x  

### Elevator Pitch
> *Roadbound* is a minimalist side-scrolling adventure where you play as a lone traveler drifting from town to town, helping or harming those you meet. Every choice shapes your legacy. When you die, your descendants carry fragments of your past deeds — your name may fade, but your reputation endures.

---

## 2. Core Vision

A quiet, reflective game about **emergent morality, legacy, and consequence** — told through simple, repeatable interactions rather than complex combat or dialogue systems.

**Player Fantasy:**  
> “I am a wanderer whose fleeting choices leave permanent marks on the world.”

**Themes:**
- Impermanence — every life ends, but deeds echo.  
- Morality without metrics — right and wrong are judged through consequence, not color-coded choices.  
- Minimalism — few inputs, deep meaning.  

---

## 3. Gameplay Overview

### Core Loop
1. **Arrive in a Town**
   - Explore the limited side-scrolling space.
   - Meet NPCs and interact with objects.

2. **Accept or Ignore Quests**
   - Choose whether to help, exploit, or betray others.
   - Every action consumes *time*, your most valuable resource.
   - Each town can only be explored for a single day's worth of time.

3. **Complete, Fail, or Twist Quests**
   - Outcomes affect the town’s disposition and your legacy.

4. **Travel Onward or Die**
   - Leaving advances your journey and resets the day; death ends the run.
   - A Chronicle records your actions and reputation.
   - Descendants inherit fragments of past runs.

---

## 4. Player Mechanics

### Controls
| Action | Key |
|--------|-----|
| Move Left/Right | A / D or Arrow Keys |
| Sprint | Shift |
| Interact | E |
| Pause / Journal | ESC |

### Resources
- **Time:** Spent when performing actions or traveling.  
- **Gold:** Earned from quests, used for trade or bribes.  
- **Health:** Lost during combat or certain events.  
- **Morality (Hidden):** Reflected through NPC behavior and future town reactions.

---

## 5. Systems

### 5.1 Interaction System
All interactions rely on a **unified one-button system**.  
Each interactable inherits from a common base and falls into one of two main types:

- **Tasks:** Simple, resource-based actions (harvest, deliver, repair).  
- **Quests:** Narrative-driven interactions with dialogue and branching outcomes.

---

### 5.2 Quest System
Each Quest contains:
- **States:** `Inactive → Active → Completed → Failed`  
- **Dialogue Sets:** Unique lines for each state.  
- **Fail Conditions:**  
  - Defined via a dictionary referencing other Quests, Tasks, or environmental triggers (e.g., time of day).  
  - Emit signals to trigger automatic state changes.  

**Example:**
> Quest: “Deliver the Letter to the Mayor”  
> - Fails if `time_of_day > sunset`.  
> - Fails if `Deliver to Thief` quest completes first.

---

### 5.3 Combat System (Reaction-Based)
Combat is **reaction-focused**, not action-heavy.  
Triggered through an interaction prompt → opens a contained encounter screen.

**Rules:**
- Wait for enemy attack telegraph → react with correct timing.  
- Weapon defines counter-timing:
  - **Sword:** Parry *on impact* (balanced).  
  - **Spear:** Intercept *before* impact (precise).  
  - **Axe:** Counter *after* impact (slow but powerful).  
- Successful counters deal damage or stagger enemies.  
- Failed counters deal damage to the player and trigger a cooldown.

Goal: Deliver tension and skill expression through timing, not mechanical complexity.

---

### 5.4 Legacy & Chronicle System
When the player dies:
- A **Chronicle** is generated summarizing:
  - Completed and failed quests.  
  - Reputation by town.  
  - Cause of death.  
  - Carried items or gold.  

**Legacy Features:**
- Future descendants inherit:
  - Items or perks from the previous run.  
  - Reputation or renown (positive or negative).  
  - Access to new dialogue or quest branches based on past deeds.  

---

### 5.5 Town System
**For the demo:**
- One handcrafted town with:
  - 2–3 NPCs  
  - 2–3 Quests (with at least one fail condition)
  - Time-based events (e.g. shops close at night)

**Long-term goal:**
- Procedural town generation via modular templates.  
- Controlled randomness ensuring coherent quest/task distribution.

---

## 6. Progression

Each run continues until:
- Player death (combat, starvation, or event).  
- Or reaching the end of the current world/region.

After death:
- Chronicle is recorded.
- Unlocks (cosmetics, perks) persist between runs.
- Descendant begins with inherited advantages or consequences.

---

## 7. Art & Presentation

**Art Style:**
- Minimalist pixel art reminiscent of *Kingdom: Two Crowns*.  
- Parallax backgrounds for visual depth.  
- Muted, atmospheric palette to reinforce solitude and impermanence.  

**Animation:**
- Fully animated player (idle, walk, sprint, interact, combat).  
- NPCs have 2–3 frame idle/talk animations.  

**UI / HUD:**
- Minimal design showing:
  - Time of day  
  - Gold  
  - Health  
- Dialogue appears as floating text above NPCs with typing effect.

---

## 8. Audio Design

- **Music:** Sparse and ambient, dynamically shifting with morality/town state.  
- **Sound Effects:** Environmental loops, footsteps, ambient wind.  
- **Combat Audio:** Focused on timing cues — clear telegraphs and feedback for perfect counters.

---

## 9. Scope & Milestones

### 9.1 Demo Scope
Deliver a **vertical slice** showcasing:
- Full gameplay loop within one handcrafted town.  
- 3 quests with at least one fail and one alternate outcome.  
- 1–2 reaction-based combat encounters.  
- Chronicle generation after death.  
- Cosmetic unlock example (e.g., clothing piece).  

### 9.2 Roadmap
| Milestone | Focus | Description |
|------------|--------|-------------|
| **Prototype** | Systems | Functional interaction, quest, and dialogue systems in one level. |
| **Demo** | Gameplay Loop | Town progression, morality tracking, and Chronicle screen. |
| **Alpha** | Expansion | Multiple towns, more items, legacy carryover, and unlocks. |
| **Beta** | Polish | Procedural towns, full art pass, audio, and QoL improvements. |
| **Release** | Content | Additional towns, quests, and expanded legacy system. |

---

## 10. Design Pillars

1. **Minimalism with Depth**  
   → Simple systems; lasting consequences.

2. **Player-Driven Morality**  
   → No explicit “good/evil” alignment — morality emerges through results.

3. **Legacy over Power**  
   → Death is not failure. Each life adds to a greater whole.

4. **Every Action Costs Time**  
   → Forces meaningful choices and creates natural tension.

---

## 11. Technical Notes (Development Reference)

- **Engine:** Godot 4.x  
- **Language:** GDScript  
- **Data Structure:** Quests and tasks as external `.tres` or `.res` files for modularity.  
- **Scene Structure:**
  - `SceneManager` → holds the Scene 'Canvas', NPCs, interactables, environment layers.  
  - `Player` → persistent object carrying inventory, morality, and state.  
  - `GameManager` → singleton for state tracking and saving.  
  - `CutsceneManager` → handles intro/outro and transitions.
  - `RNGManager` → holds and provides all rng-instances. RNG is divided into global, scene-level and category-levels
- **RNG Structure:**
  - `Global` → Top-level RNG to create location-names and the order they are visited in
  - `Local` → Scene-level RNG assignes the locations meta-data, like biome and size
  - `Prop` → Prop-level RNG defines how the scene-layout is generated
  - `Combat` → tbd
  - `Loot` → tbd

**Persistence Plan:**
- Save System stores:
  - Player state (stats, items).  
  - Town state (quest progress).  
  - Global legacy data (chronicles, unlocks).  

---

## 12. Future Considerations
- NPC disposition memory across generations.  
- Random world events (e.g., drought, raids, traveling merchants).  
- Unlockable starting conditions tied to past deeds.  
- Optional journal screen summarizing moral choices visually.  
- Town rebuilding mechanic based on positive legacies.

---

*Document Version:* `v0.1`  
*Last Updated:* `2025-10-20`  
*Author:* Mercuriin  
