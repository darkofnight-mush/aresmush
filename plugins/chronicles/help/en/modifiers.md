---
toc: Chronicles
summary: View active character modifiers and historical modifier changes.
---

# Modifiers

The modifiers command displays persistent mechanical
adjustments and their historical records.

## Active Modifiers

Syntax:

`modifiers`

`modifiers <character>`

Without a character name, the command displays your
own active modifiers.

Example:

    ============================[ MODIFIERS: Deviant ]============================

    ID    Statistic           Modifier    Reason
    ------------------------------------------------------------------------------
    2     Size                      +1    Giant
    3     Defense                   -2    Injury

    ==============================================================================

Each entry identifies the modifier's ID, affected statistic,
numerical adjustment, and reason.

Use the modifier ID when removing an active modifier.

Example:

`modify/remove Deviant=2/Effect ended`

Only currently active modifiers appear in this display.

## Modifier History

Syntax:

`modifiers/log`

`modifiers/log <character>`

The modifier log displays recorded additions and removals,
including modifiers that are no longer active.

Without a character name, the command displays your
own modifier history.

Example:

    2026-12-14 04:49:36 UTC | ADDED #1
      Strength +2
      Reason: Honing the Form (Life 2)
      Applied by: Deviant

    2026-12-14 05:15:00 UTC | REMOVED #1
      Strength +2
      Original reason: Honing the Form (Life 2)
      Removed by: Deviant
      Removal reason: Spell ended

Historical entries appear in recorded order.

Timestamps are displayed in Coordinated Universal
Time (UTC).

Actor names reflect the character name recorded when
the action occurred.

## Active Modifiers vs. History

The two displays serve different purposes.

| Command | Information |
| --- | --- |
| `modifiers` | Currently active mechanical adjustments. |
| `modifiers/log` | Complete recorded history of additions and removals. |

Historical modifiers do not continue affecting character
statistics after they have been removed.

Neither display command changes character statistics
or modifier records.

## Permissions

Players may view their own active modifiers and history.

Viewing another character's modifiers or historical log
requires the view_sheets permission.

Permission to manage another character's modifiers
does not independently grant permission to inspect
their modifier history.

## Situational Modifiers

One-off dice modifiers entered directly into a roll are
not persistent character modifiers.

For example:

`roll Dexterity+Firearms-2[Darkness]`

The Darkness penalty affects that roll only. It does not
create an active modifier or a modifier history entry.

## Related Help

- [Managing Modifiers](/help/modify)
- [Dice Rolling](/help/roll)
- [Character Sheets](/help/sheet)
- [Chronicles of Darkness](/help/chronicles)
