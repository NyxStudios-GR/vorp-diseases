# 🦠 VORP Diseases

> Ένα ολοκληρωμένο σύστημα ασθενειών για **RedM / VORP Core**, σχεδιασμένο για serious και hardcore Wild West roleplay servers.

Το `vorp_diseases` προσθέτει μεταδοτικές ασθένειες, μολυσμένα τραύματα, θεραπείες, γιατρούς, στάδια συμπτωμάτων και πραγματικές terminal ασθένειες. Όλα αποθηκεύονται ανά **VORP character** και συνεχίζουν να εξελίσσονται ακόμη κι όταν ο παίκτης είναι offline.

---

## ✨ Βασικά χαρακτηριστικά

- ✅ Υποστήριξη VORP Core και `oxmysql`
- ✅ Ξεχωριστά δεδομένα για κάθε character
- ✅ Incubation, mild, moderate, severe και terminal stages
- ✅ Offline progression με πραγματικά UTC timestamps
- ✅ Μετάδοση μέσω επαφής, νερού, τροφής, τραυμάτων και ζώων
- ✅ Γιατροί με εξέταση και πιθανή διάγνωση
- ✅ Φάρμακα μέσω `vorp_inventory`
- ✅ ACE-protected admin και testing commands
- ✅ Ελληνικό και αγγλικό locale
- ✅ SQL audit logs και safe RP Death Mode

> [!IMPORTANT]
> Η φυματίωση, η λύσσα, ο τέτανος και οι υπόλοιπες σοβαρές ασθένειες είναι επίτηδες **εξαιρετικά σπάνιες**. Δεν λειτουργούν ως συνηθισμένα random status effects.

---

## 📦 Απαιτήσεις

- `vorp_core`
- `oxmysql`
- `vorp_inventory` — όταν τα φάρμακα αφαιρούνται ως inventory items

Προτεινόμενη σειρά στο `server.cfg`:

```cfg
ensure oxmysql
ensure vorp_core
ensure vorp_inventory
ensure vorp_diseases
```

---

## 🚀 Εγκατάσταση

1. Βάλε τον φάκελο ως `resources/[vorp]/vorp_diseases`.
2. Κάνε import το `sql/diseases.sql` στη βάση δεδομένων.
3. Άνοιξε το `config.lua` και ρύθμισε locale, doctor jobs και death mode.
4. Πρόσθεσε στο `server.cfg`:

```cfg
add_ace group.admin vorp_diseases.admin allow
ensure vorp_diseases
```

5. Πρόσθεσε τα medicine items του `shared/medicines.lua` στο inventory.
6. Κάνε restart και έλεγξε την console για dependency ή SQL errors.

### Προτεινόμενο production config

```lua
Config.Locale = 'el'
Config.Debug = false
Config.TerminalDeath.RequireRPDeath = true
Config.TerminalDeath.AutoDeleteCharacter = false
Config.AllowRareTerminalCure = false
```

---

## ⚙️ Σημαντικές ρυθμίσεις

| Ρύθμιση | Τι κάνει |
|---|---|
| `Config.Locale` | Επιλέγει `el` ή `en`. |
| `Config.Debug` | Ενεργοποιεί testing εργαλεία. Να είναι `false` σε production. |
| `ProgressionCheckMinutes` | Κάθε πόσα λεπτά ελέγχεται η εξέλιξη. |
| `GlobalMultiplier` | Αυξάνει ή μειώνει όλες τις πιθανότητες μόλυνσης. |
| `DoctorJobs` | Ποια jobs θεωρούνται γιατροί. |
| `DefaultRealDays` | Πραγματικές ημέρες μέχρι terminal deadline. |
| `GraceHours` | Επιπλέον περίοδος προστασίας. |
| `RequireRPDeath` | Περιμένει staff finalization για τελικό RP. |
| `AutoDeleteCharacter` | Διαγράφει τον συγκεκριμένο character. Προτείνεται `false`. |
| `UseInventoryMedicines` | Αφαιρεί τα φάρμακα από το inventory. |

---

## 🧬 Πώς λειτουργεί

```text
Μόλυνση → Επώαση → Ήπια → Μέτρια → Σοβαρά συμπτώματα → Ανάρρωση ή Terminal Stage
```

Η εξέλιξη βασίζεται σε timestamps στη βάση δεδομένων και όχι σε ένα μεγάλο `Citizen.Wait`. Επομένως:

- συνεχίζει όταν ο παίκτης είναι offline,
- δεν μηδενίζεται μετά από restart,
- δεν επηρεάζεται από τις in-game ημέρες,
- δεν μεταφέρεται σε άλλο character του ίδιου account.

### Φυματίωση

Η φυματίωση απαιτεί παρατεταμένη έκθεση. Το να περάσει ένας παίκτης δίπλα από ασθενή για λίγα δευτερόλεπτα δεν αρκεί. Η έκθεση συσσωρεύεται, οι έλεγχοι έχουν cooldown και η τελική πιθανότητα παραμένει εξαιρετικά χαμηλή. Με το default config, το terminal deadline είναι περίπου 15 πραγματικές ημέρες.

---

## 💬 Commands

### Παίκτες και γιατροί

| Command | Περιγραφή |
|---|---|
| `/health` | Γενική κατάσταση χωρίς hidden IDs ή ακριβή διάγνωση. |
| `/examine` | Εξέταση του κοντινότερου παίκτη από γιατρό. |
| `/examine [serverId]` | Εξέταση συγκεκριμένου κοντινού παίκτη. |

Η διάγνωση δεν είναι πάντα απόλυτη. Εξαρτάται από το stage και το grade του γιατρού.

### Administrators

```text
/disease give [serverId] [disease]
/disease remove [serverId] [disease]
/disease cure [serverId] [disease]
/disease list [serverId]
/disease stage [serverId] [disease] [0-4]
/disease deadline [serverId]
/disease postpone [serverId] [hours]
/disease finalizeDeath [serverId]
/disease debug
```

### Debug testing

```text
/disease test [serverId] infect [disease]
/disease test [serverId] advance
/disease test [serverId] deadline [seconds]
```

Τα debug commands χρειάζονται ACE permission και ενεργό `Config.Debug`.

---

## 🩺 Διαθέσιμες ασθένειες

| Κατηγορία | Ασθένειες |
|---|---|
| Common | Common Cold, Influenza, Food Poisoning, Fever |
| Uncommon | Dysentery, Pneumonia, Bronchitis, Infected Wound, Parasites |
| Rare | Cholera, Typhoid Fever, Tetanus, Severe Pneumonia |
| Extremely Rare | Tuberculosis, Rabies, Sepsis |

Οι τιμές αλλάζουν από το `shared/diseases.lua`.

---

## 💊 Medicine items

- `herbal_remedy`
- `medicinal_tonic`
- `fever_medicine`
- `disinfectant`
- `bandage`
- `rehydration_tonic`
- `antiparasitic`
- `antibiotics`

Πρόσθεσέ τα στο inventory ή απενεργοποίησε το `Config.UseInventoryMedicines` και χρησιμοποίησε το treatment export.

---

## 🔌 Server exports

```lua
local sick = exports.vorp_diseases:HasDisease(source, 'tuberculosis')
local diseases = exports.vorp_diseases:GetDiseases(source)

exports.vorp_diseases:ExposePlayer(source, 'cholera', 'water', 1.0, {
    zone = 'swamp'
})

exports.vorp_diseases:RegisterWound(source, 'dirty_puncture', 3)
exports.vorp_diseases:TreatDisease(source, 'infected_wound', 'disinfectant', doctorSource)

local terminal = exports.vorp_diseases:IsTerminal(source)
local deadline = exports.vorp_diseases:GetTerminalDeadline(source)
```

### Trusted server events

```lua
TriggerEvent('vorp_diseases:server:consumeFood', source, itemName, qualityPercent)
TriggerEvent('vorp_diseases:server:registerWound', source, woundType, severity)
TriggerEvent('vorp_diseases:server:animalBite', source, animalType, severity)
TriggerEvent('vorp_diseases:server:contaminatedWater', source, intensity)
```

> [!CAUTION]
> Μην επιτρέπεις σε client scripts να προωθούν ελεύθερα disease IDs ή character IDs σε trusted server events.

---

## 📡 Events που εκπέμπει το resource

```text
vorp_diseases:server:diseaseContracted
vorp_diseases:server:diseaseProgressed
vorp_diseases:server:diseaseRecovered
vorp_diseases:server:diseaseDiagnosed
vorp_diseases:server:terminalStage
vorp_diseases:server:terminalCharacterDeath
```

```lua
AddEventHandler('vorp_diseases:server:terminalCharacterDeath', function(source, characterId, diseaseId)
    print(('Character %s died from %s'):format(characterId, diseaseId))
end)
```

---

## ☠️ RP Death Mode

Προτείνεται:

```lua
RequireRPDeath = true
AutoDeleteCharacter = false
```

Όταν λήξει το deadline:

1. Ο character γίνεται `death_pending`.
2. Ο παίκτης ολοκληρώνει το τελικό RP.
3. Το staff χρησιμοποιεί `/disease finalizeDeath [serverId]`.
4. Εκπέμπεται το `terminalCharacterDeath` event.

Το automatic deletion πρέπει να ενεργοποιηθεί μόνο μετά από έλεγχο του database schema, staging test και πλήρες backup. Δεν γίνεται διαγραφή μέσω Discord ή Rockstar ID.

---

## 🗄️ Database

| Table | Χρήση |
|---|---|
| `character_diseases` | Ασθένειες, stages, deadlines και death state. |
| `character_disease_exposure` | Συσσωρευμένη έκθεση. |
| `character_disease_resistance` | Προσωρινή ανοσία ή resistance. |
| `character_disease_logs` | Audit log για treatments και admin actions. |

---

## 🛠️ Troubleshooting

### Δεν ξεκινά το resource

- Έλεγξε ότι ξεκινούν πρώτα `oxmysql` και `vorp_core`.
- Επιβεβαίωσε το import του `sql/diseases.sql`.
- Ο φάκελος πρέπει να ονομάζεται `vorp_diseases`.

### Δεν λειτουργούν τα admin commands

```cfg
add_ace group.admin vorp_diseases.admin allow
```

### Δεν λειτουργούν τα medicines

- Πρόσθεσε τα σωστά item names.
- Ξεκίνα πρώτα το `vorp_inventory`.
- Για custom inventory, χρησιμοποίησε το `TreatDisease` export.

### Άλλος character κληρονόμησε ασθένεια

Έλεγξε ότι το custom character resource επιστρέφει μοναδικό `character.charIdentifier` για κάθε character.

---

## 📜 Terms of Service

Οι πλήρεις όροι βρίσκονται στο [TERMS_OF_SERVICE.md](TERMS_OF_SERVICE.md). Με την εγκατάσταση ή χρήση του resource θεωρείται ότι αποδέχεσαι αυτούς τους όρους.

## 💬 Discord

Έτοιμα announcement, player guide, doctor guide, rules και support template βρίσκονται στο [DISCORD.md](DISCORD.md).

---

## 👤 Credits

**Project owner / custom edition:** Dekss  
**Resource:** `vorp_diseases`  
**Version:** `1.0.0`

