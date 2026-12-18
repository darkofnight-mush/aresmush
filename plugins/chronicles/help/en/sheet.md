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

The sheet displays applicable game-line statistics, Attributes,
Skills, specialties, Merits, derived statistics, and any
active administrative overrides.

Use `sheet me` to explicitly view your own sheet.

Use `sheet <character>` to inspect another character's sheet.

Viewing another character's sheet requires the native
`view_sheets` permission.

Permission to edit another character does not independently
grant permission to inspect their complete character sheet.

## Understanding Ratings

The character mechanics system distinguishes between four
types of statistical values:

| Rating | Meaning |
| --- | --- |
| Stored | A rating explicitly assigned to your character. |
| Normal | The base rating without that statistic's own administrative override. |
| Base | The resolved rating before mechanical modifiers, including administrative overrides. |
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

## Administrative Overrides

Administrative overrides replace a statistic's normal base
rating without changing its underlying permanent rating.

For example, a character with stored Strength 2 and an
administrative Strength override of 6 has base Strength 6.

If an active modifier grants another +2 Strength, the sheet
displays Strength as `6(8)`.

The Administrative Overrides section lists active overrides
separately at the bottom of the character sheet.

    Statistic                      Normal Rating       Override
    -----------------------------------------------------------
    Strength                                   2              6

This section does not include temporary mechanical modifiers.

It is omitted when the character has no active overrides.

Use `sheet/overrides` to inspect additional administrative
information, including attribution and timestamps.

See [Administrative Overrides](/help/overrides).

## Persistent Modifiers

Persistent modifiers temporarily alter effective character
statistics without changing their base ratings.

For example:

`sheet/modify Deviant/Strength=+2/Honing the Form (Life 2)`

A character with base Strength 3 would display Strength
as `3(5)` while this modifier remains active.

Removing the modifier restores the effective rating,
subject to any other active modifiers.

Use `sheet/modifiers` to inspect the adjustments currently
affecting your character.

Use `sheet/modlog` to review their historical records.

If multiple modifiers cancel each other out, the sheet
displays only the unchanged rating. The individual
adjustments remain visible through `sheet/modifiers`.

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

## Merits

Purchased Merits appear in the right-hand column of the
character sheet after the ordinary and game-line traits.

For example:

    --[ Merits ]-----------------------
    Contacts (Journalism)             1
    Contacts (Police)                 1
    Resources                         3
    Staff Fighting                    2

Each subtyped Merit displays its independent rating.

Merits with modified ratings use the same base(current)
notation as other statistics.

Purchased Merits remain visible if their effective rating
is temporarily reduced to zero.

Valid Merits with a positive resolved rating may also
appear as a result of administrative overrides or modifiers.

Unowned Merits with no positive rating do not occupy
character sheet space.

Use `stats/merits` to view the available catalog and
`stat <name>` to inspect individual Merit definitions.

Purchasing a Merit does not yet automatically apply its
special mechanical effects.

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
| `sheet <character>` | View another character's sheet with permission. |
| `sheet/override <stat>=<value>` | Establish an administrative override. |
| `sheet/overrides` | View active administrative overrides. |
| `sheet/clear <stat>` | Selectively clear an administrative override. |
| `stats` | List available Attributes and Skills. |
| `stats/merits` | List available Merit definitions. |
| `merits` | Convenience alias for `stats/merits`. |
| `stat <name>` | Look up a stat definition. |
| `sheet/set <stat>=<value>` | Assign a stat rating. |
| `sheet/modify <character>/<stat>=<value>/<reason>` | Apply a persistent modifier. |
| `sheet/unmodify <character>=<id>` | Remove a persistent modifier. |
| `sheet/modifiers` | View active modifiers. |
| `sheet/modlog` | View modifier history. |
| `roll <dice pool>` | Roll using character statistics. |

## Related Help

- [Chronicles of Darkness](/help/chronicles)
- [Setting Stats](/help/setting_stats)
- [Administrative Overrides](/help/overrides)
- [Stat Lookup](/help/stats)
- [Dice Rolling](/help/roll)
- [Managing Modifiers](/help/modify)
- [Viewing Modifiers and History](/help/modifiers)
