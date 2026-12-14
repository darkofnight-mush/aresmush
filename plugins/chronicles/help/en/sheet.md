---
toc: Chronicles
summary: View your character sheet, base ratings, effective ratings, and derived statistics.
aliases:
- character sheet
- character stats
---

# Character Sheets

`sheet`

Displays your character's Chronicles of Darkness character sheet.

The sheet currently displays your own character's information,
including applicable game-line statistics, Attributes, Skills,
specialties, and derived statistics.

## Understanding Ratings

The character mechanics system distinguishes between three
types of statistical values:

| Rating | Meaning |
| --- | --- |
| Stored | A rating explicitly assigned to your character. |
| Base | The unmodified rating, including applicable defaults and formulas. |
| Effective | The rating after applicable mechanical modifiers. |

The character sheet displays the base and effective ratings.

If the two ratings are identical, only one number is shown.

If they differ, the sheet displays them as base(current).

Examples:

| Display | Base | Effective |
| --- | --- | --- |
| `3` | 3 | 3 |
| `3(5)` | 3 | 5 |
| `3(1)` | 3 | 1 |
| `3(0)` | 3 | 0 |
| `10(12)` | 10 | 12 |

The number in parentheses is the complete effective rating,
not the amount of the modifier.

For example, `3(5)` represents an increase of two points,
not five.

## Persistent Modifiers

Persistent modifiers temporarily alter effective character
statistics without changing their base ratings.

For example:

`modify Deviant/Strength=+2/Honing the Form (Life 2)`

A character with base Strength 3 would display Strength
as `3(5)` while this modifier remains active.

Removing the modifier restores the effective rating,
subject to any other active modifiers.

Use `modifiers` to inspect the adjustments currently
affecting your character.

Use `modifiers/log` to review their historical records.

If multiple modifiers cancel each other out, the sheet
displays only the unchanged rating. The individual
adjustments remain visible through the modifiers command.

## Derived Statistics

Derived statistics are calculated automatically from
applicable character statistics and mechanical modifiers.

For example:

- Increasing Strength may increase Speed.
- Increasing Size may increase Health.
- Increasing Stamina may increase Health.
- Increasing Resolve may increase maximum Willpower.

Derived statistics also use base(current) notation when
their effective ratings differ from their base ratings.

A modifier does not necessarily affect every statistic
that depends on its source.

For example, increasing Dexterity may not increase Defense
if Wits remains the lower component Attribute.

Health and Willpower currently represent calculated
capacities. Tracking damage and expendable Willpower
points requires additional resource management functionality.

## Specialties

Purchased specialties appear beneath their associated
Skills.

Example:

    Athletics                 3
      - Climbing
      - Swimming

Specialties do not increase the displayed Skill rating.
They contribute additional dice when explicitly included
in an applicable dice roll.

Example:

`roll Dexterity+Athletics.Climbing`

## Game-Line Statistics

The character sheet displays statistics appropriate to
the character's configured game-line template.

For example, a Mage character may display:

- Wisdom instead of Integrity.
- Gnosis.
- Arcana.

Mortal characters do not display supernatural statistics
that are not applicable to their template.

Additional game-line mechanics will appear as their
respective systems are implemented.

## Dice Rolls

Dice rolls automatically use effective character ratings.

The roll output separately identifies base ratings,
specialty contributions, and applicable modifiers.

You do not need to manually add persistent modifiers
when rolling an affected statistic.

Situational modifiers entered directly into a dice roll
do not change the character sheet.

## Related Commands

| Command | Description |
| --- | --- |
| `sheet` | View your character sheet. |
| `stats` | List available Attributes and Skills. |
| `stat <name>` | Look up a stat definition. |
| `set <stat>=<value>` | Assign a stat rating. |
| `modify <character>/<stat>=<value>/<reason>` | Apply a persistent modifier. |
| `modify/remove <character>=<id>` | Remove a persistent modifier. |
| `modifiers` | View active modifiers. |
| `modifiers/log` | View modifier history. |
| `roll <dice pool>` | Roll using character statistics. |

## Related Help

- [Chronicles of Darkness](/help/chronicles)
- [Setting Stats](/help/set)
- [Stat Lookup](/help/stats)
- [Dice Rolling](/help/roll)
- [Managing Modifiers](/help/modify)
- [Viewing Modifiers and History](/help/modifiers)
