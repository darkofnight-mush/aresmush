---
toc: Chronicles
summary: Apply and remove persistent character stat modifiers.
---

# Modify

The `sheet/modify` command manages persistent bonuses and penalties
to character statistics.

Persistent modifiers represent ongoing mechanical effects,
such as supernatural abilities, injuries, equipment,
Merits, and other circumstances that alter character ratings.

Modifiers do not change permanent character statistics.

Administrative overrides are a separate mechanical system.

An override establishes a replacement base rating, while
a modifier adjusts the effective rating.

Modifiers may affect statistics with active administrative
overrides without changing those overrides.

See [Administrative Overrides](/help/overrides).

## Legacy Commands

| Primary command | Legacy command |
| --- | --- |
| `sheet/modify` | `modify` |
| `sheet/unmodify` | `modify/remove` |

## Applying Modifiers

Syntax:

`sheet/modify <character>/<stat>=<value>/<reason>`

Examples:

- `sheet/modify Deviant/Strength=+2/Honing the Form (Life 2)`
- `sheet/modify Deviant/Size=+1/Giant`
- `sheet/modify Deviant/Defense=-2/Injury`
- `sheet/modify Deviant/Dexterity=-1/Restrictive clothing`

Positive values increase ratings. Negative values decrease
ratings.

A modifier must have a nonzero whole-number value and a
descriptive reason.

Stat names are case-insensitive. Abbreviations and
unambiguous partial names may be used.

## Modifying Merits and Subtypes

Merits and rated subtype instances use the same mechanical
modifier system as other statistics.

For example:

`sheet/modify Deviant/Status (Police)=+1/Temporary authority`

The modifier affects only the specified subtype. Other Status
instances are unaffected.

Persistent modifiers adjust effective ratings without changing
permanent Merit ownership or ordinary acquisition limits.

A statistic requiring a subtype must identify a particular
valid instance.

Use the ordinary modifier identifier and removal commands
to remove these adjustments.

## Modifier Identifiers

Each modifier receives a unique numeric identifier for
the affected character.

Example:

    Applied modifier #1 to Deviant:
    Strength +2 (Honing the Form (Life 2)).

Use `sheet/modifiers` to view active modifiers and their IDs.

Modifier IDs are not reused during ordinary character
management, even after a modifier has been removed.

## Removing Modifiers

Syntax:

`sheet/unmodify <character>=<id>`

An optional removal reason may also be supplied:

`sheet/unmodify <character>=<id>/<reason>`

Examples:

- `sheet/unmodify Deviant=1`
- `sheet/unmodify Deviant=1/Spell ended`
- `sheet/unmodify Deviant=2/Equipment removed`

Removing a modifier ends its mechanical effect immediately.

Its historical record is retained.

## Duration

Persistent modifiers remain active until explicitly removed.

The system does not currently track spell durations,
expiration times, scene boundaries, or other conditions
that automatically end an effect.

Players and staff are responsible for removing modifiers
when their effects end.

## Multiple Modifiers

Multiple modifiers may affect the same statistic.

For example, a character with Strength 3 might have:

    +2 Strength (Honing the Form)
    -1 Strength (Injury)

The resulting effective Strength is 4.

Removing either modifier does not remove the other.

The modifier system does not automatically enforce
supernatural stacking restrictions. Players must follow
the applicable game mechanics.

## Mechanical Effects

Modifiers automatically affect:

- Effective character statistics.
- Character sheet ratings.
- Applicable derived statistics.
- Dice pools using affected statistics.

For example, increasing Strength may also increase Speed.
Increasing Size may also increase Health.

A modifier does not necessarily affect every statistic
that depends on its source. For example, increasing
Dexterity may not increase Defense if Wits remains lower.

## Character Sheet Notation

Modified statistics appear as base(current).

Examples:

| Display | Meaning |
| --- | --- |
| `3` | Base and effective ratings are both 3. |
| `3(5)` | Base rating 3, effective rating 5. |
| `3(1)` | Base rating 3, effective rating 1. |
| `3(0)` | Base rating 3, effective rating 0. |

Permanent ratings are preserved while modifiers are active.

## Dice Rolls

Persistent modifiers are automatically included when
rolling affected statistics.

Their contributions and reasons appear in the Modifiers
section of the roll output.

Do not manually add the same bonus or penalty again.

For adjustments that apply only to one roll, use a
situational modifier instead.

Example:

`roll Strength+Brawl-2[Darkness]`

See [Dice Rolling](/help/roll).

## Permissions

Players may apply and remove modifiers on their own
characters.

Managing another character's modifiers requires the
manage_abilities permission.

All successful additions and removals are recorded,
including the character responsible for the change.

## Historical Records

Removing a modifier does not erase its history.

The modifier log records:

- Modifier identifier.
- Affected statistic.
- Mechanical adjustment.
- Original reason.
- Character responsible for the action.
- Timestamp.
- Removal reason, if supplied.

To correct an incorrectly assigned modifier, remove it
and apply a corrected modifier.

Both changes remain in the historical log.

## Related Help

- [Viewing Modifiers](/help/modifiers)
- [Dice Rolling](/help/roll)
- [Character Sheets](/help/sheet)
- [Chronicles of Darkness](/help/chronicles)
