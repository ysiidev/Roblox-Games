# ☄️ Steal a Meteor (Roblox 3D)

A 3D **Steal-a-___ + AFK + Clicker + Infinite Money Grind** Roblox game built in Luau (Rojo-ready).

Grab glowing meteors falling into the **Center Impact Crater**, carry them back to your **Neon Space Base** pedestals for nonstop AFK cash, click your **Energy Core** for Overdrive & faster shield recharges, lock your **Laser Shield**, and raid rival bases while defending yours with a **Gravity Bat**!

---

## 📁 Project Structure

```text
default.project.json          # Rojo project config
src/
├── shared/
│   ├── Config.luau           # Crater/Base geometry, Rarities (1/1M Secret), Mutations, Shield & Event timers
│   ├── Meteors.luau          # 18 unique Meteors (Common -> Rare -> Epic -> Legendary -> Mythic -> Secret)
│   └── Remotes.luau          # Centralized RemoteEvent & RemoteFunction registry
├── server/
│   ├── Main.server.luau      # Server entry point
│   ├── DataManager.luau      # DataStore persistence, leaderstats, Overdrive, AFK income math
│   ├── MapBuilder.luau       # Auto-builds 3D Space Arena, Impact Crater & 8 Neon Space Bases
│   ├── BaseManager.luau      # Base assignment, 3D Pedestal orbs, Laser Shield, Energy Core, Cash Pad
│   ├── MeteorSpawner.luau    # Sky-fall 3D meteors streaking into the Crater with rarity/mutation rolls
│   ├── StealSystem.luau      # Carrying, stealing from unlocked bases, Gravity Bat knockback, anti-leave
│   ├── EventSystem.luau      # Cosmic Shop (Speed Coil, Plasma Bat, Cosmic Crate) + Meteor Shower events
│   └── RebirthSystem.luau    # Rebirths (+50% permanent Cash & +25% permanent Luck)
└── client/
    ├── Main.client.luau      # Client entry point
    └── UIController.luau     # Top HUD, Shield panel, Steal/Event alerts, Action bar & Cosmic Shop modal
```

---

## 🚀 How to Run in Roblox Studio

1. Open your terminal in this folder and run:
   ```powershell
   rojo serve
   ```
2. Open **Roblox Studio** → open a blank **Baseplate** → **Plugins** → **Rojo** → **Connect**.
3. Press **Play (F5)** — the entire 3D Neon Space Arena, Impact Crater, 8 Space Bases, and falling meteors will generate automatically!
