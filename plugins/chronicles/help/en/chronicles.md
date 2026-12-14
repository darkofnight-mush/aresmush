---
toc: Chronicles
summary: Overview of the Chronicles of Darkness character mechanics and dice system.
aliases:
- cod
- mechanics
---

# Chronicles of Darkness

Dark of Night uses a custom Chronicles of Darkness system
for character statistics, specialties, character sheets,
mechanical modifiers, and dice rolls.

## Character Statistics

| Command | Description |
| --- | --- |
| `stats` | List available Attributes and Skills. |
| `stat <name>` | Look up information about a statistic. |
| `set <stat>=<value>` | Assign a character stat rating. |
| `set <stat>.<specialty>=1` | Add a specialty. |
| `set <stat>.<specialty>=0` | Remove a specialty. |
| `sheet` | View your character sheet. |

Stat names are case-insensitive. Abbreviations and
unambiguous partial names may be used.

## Dice Rolling

| Command | Description |
| --- | --- |
| `roll <pool>` | Roll a numeric or statistical dice pool. |
| `roll <options> = <pool>` | Roll with additional dice mechanics. |
| `roll <pool> / <comment>` | Roll with a descriptive comment. |

Examples:

- `roll 5`
- `roll Strength+Brawl`
- `roll Dexterity+Firearms.Pistols`
- `roll Dexterity+Firearms-2[Darkness]`
- `roll 9a rote wp = Strength+Brawl`

## Persistent Modifiers

| Command | Description |
| --- | --- |
| `modify <character>/<stat>=<value>/<reason>` | Apply a persistent modifier. |
| `modify/remove <character>=<id>` | Remove an active modifier. |
| `modify/remove <character>=<id>/<reason>` | Remove a modifier with an explanation. |
| `modifiers` | View your active modifiers. |
| `modifiers <character>` | View a character's active modifiers. |
| `modifiers/log` | View your modifier history. |
| `modifiers/log <character>` | View a character's modifier history. |

Managing or viewing another character's modifiers requires
the appropriate permissions.

## Understanding Character Ratings

The character mechanics system distinguishes between base
and effective ratings.

A base rating represents a character's unmodified statistic.
An effective rating includes applicable active modifiers.

Character sheets display modified ratings as base(current).

For example, `3(5)` represents a base rating of 3 and an
effective rating of 5.

Derived statistics automatically account for applicable
changes to their component statistics.

## Types of Modifiers

Situational modifiers affect only the current dice roll.

Example:

`roll Strength+Brawl-2[Darkness]`

Persistent modifiers affect character statistics until
explicitly removed.

Example:

`modify Deviant/Strength=+2/Honing the Form (Life 2)`

Persistent modifiers automatically affect applicable dice
rolls. They do not need to be entered again when rolling.

All successful persistent modifier additions and removals
are retained in the character's modifier history.

## Related Help

### Character Management

- [Setting Stats](/help/set)
- [Stat Lookup](/help/stats)
- [Character Sheets](/help/sheet)

### Dice Mechanics

- [Dice Rolling](/help/roll)

### Modifiers

- [Managing Modifiers](/help/modify)
- [Viewing Modifiers and History](/help/modifiers)

## Development Status

The character mechanics system is currently under
development. Additional game-line mechanics, advancement,
resource management, Merits, and Conditions will be
introduced as their respective systems are implemented.
