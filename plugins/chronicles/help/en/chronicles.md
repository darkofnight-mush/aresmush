---
toc: Chronicles
summary: Overview of the Chronicles of Darkness character mechanics and dice system.
aliases:
- cod
- mechanics
---

# Chronicles of Darkness

Dark of Night uses a custom Chronicles of Darkness system
for character statistics, Merits, specialties, character sheets,
mechanical modifiers, and dice rolls.

## Character Statistics

| Command | Description |
| --- | --- |
| `stats` | List available Attributes and Skills. |
| `stats/merits` | List Merit definitions available to your template. |
| `merits` | Convenience alias for `stats/merits`. |
| `stat <name>` | Look up information about a statistic. |
| `sheet/set <stat>=<value>` | Assign a character stat rating. |
| `sheet/set <stat>.<specialty>=1` | Add a specialty. |
| `sheet/set <stat>.<specialty>=0` | Remove a specialty. |
| `sheet` | View your character sheet. |
| `sheet <character>` | View another character's sheet with permission. |

Stat names are case-insensitive. Abbreviations and
unambiguous partial names may be used.

## Merits

Merits participate in the same statistic system as
Attributes, Skills, Arcana, and other rated traits.

Examples:

- `stats/merits`
- `stat Resources`
- `stat Contacts (Police)`
- `sheet/set Resources=3`
- `sheet/set Contacts (Police)=1`

Some Merits support independently rated subtypes.
Parentheses identify the particular subtype being assigned.

Style Merits use ordinary statistic ratings to represent
progressive levels of training or capability.

Merits appear in the right-hand column of the character
sheet beneath Other Traits and applicable game-line traits.

The system enforces configured rating restrictions and
subtype requirements. Prerequisites and special Merit
effects remain informational until their respective
mechanical systems are implemented.

See [Stat Lookup](/help/stats) and [Setting Stats](/help/setting_stats).

## Administrative Overrides

| Command | Description |
| --- | --- |
| `sheet/override <stat>=<value>` | Establish an administrative override. |
| `sheet/override <character>/<stat>=<value>` | Override another character's statistic. |
| `sheet/overrides` | View your active overrides. |
| `sheet/overrides <character>` | Inspect another character's overrides with permission. |
| `sheet/clear <stat>` | Selectively clear an override. |
| `sheet/clear <character>/<stat>` | Clear another character's override. |

Applying and clearing overrides require the `manage_abilities`
permission.

Overrides replace ordinary base ratings without destroying
the underlying character statistic or formula.

See [Administrative Overrides](/help/overrides).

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
| `sheet/modify <character>/<stat>=<value>/<reason>` | Apply a persistent modifier. |
| `sheet/unmodify <character>=<id>` | Remove an active modifier. |
| `sheet/unmodify <character>=<id>/<reason>` | Remove a modifier with an explanation. |
| `sheet/modifiers` | View your active modifiers. |
| `sheet/modifiers <character>` | View a character's active modifiers. |
| `sheet/modlog` | View your modifier history. |
| `sheet/modlog <character>` | View a character's modifier history. |

Managing or viewing another character's modifiers requires
the appropriate permissions.

## Understanding Character Ratings

The character mechanics system distinguishes between stored,
normal, base, and effective ratings.

| Rating | Meaning |
| --- | --- |
| Stored | An explicitly assigned permanent statistic. |
| Normal | The base rating without that statistic's own administrative override. |
| Base | The resolved rating before mechanical modifiers, including administrative overrides. |
| Effective | The resolved rating after applicable mechanical modifiers. |

Administrative overrides replace base ratings.
Persistent modifiers adjust effective ratings.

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

`sheet/modify Deviant/Strength=+2/Honing the Form (Life 2)`

Persistent modifiers automatically affect applicable dice
rolls. They do not need to be entered again when rolling.

All successful persistent modifier additions and removals
are retained in the character's modifier history.

## Legacy Command Aliases

The sheet command family is the primary character management
interface. Existing standalone commands remain supported.

| Primary command | Legacy command |
| --- | --- |
| `sheet/set` | `set` |
| `sheet/override` | `set/force` |
| `sheet/modify` | `modify` |
| `sheet/unmodify` | `modify/remove` |
| `sheet/modifiers` | `modifiers` |
| `sheet/modlog` | `modifiers/log` |

Both forms use the same mechanical and authorization systems.

## Related Help

### Character Management

- [Setting Stats](/help/setting_stats)
- [Administrative Overrides](/help/overrides)
- [Stat Lookup](/help/stats)
- [Character Sheets](/help/sheet)

### Dice Mechanics

- [Dice Rolling](/help/roll)

### Modifiers

- [Managing Modifiers](/help/modify)
- [Viewing Modifiers and History](/help/modifiers)

## Development Status

The character mechanics system is currently under
development.

Merit registration, rating validation, subtype management,
character sheet presentation, and statistical resolution
are implemented.

Complete character generation budgets, prerequisite
enforcement, advancement, automatic Merit effects, resource
management, Conditions, and additional game-line mechanics
remain under development.
