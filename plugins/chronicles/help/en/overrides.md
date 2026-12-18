---
toc: Chronicles
summary: Establish, inspect, and selectively clear administrative statistic overrides.
aliases:
- administrative overrides
- override
- force
---

# Administrative Overrides

Administrative overrides establish explicit exceptions
to ordinary character statistic rules.

They are intended for staff-approved exceptional ratings,
special circumstances, and mechanical exceptions that
cannot be represented through ordinary assignments.

An override replaces a statistic's normal base rating
without changing its underlying stored rating or formula.

## Applying an Override

Syntax:

`sheet/override <stat>=<value>`

`sheet/override <character>/<stat>=<value>`

Examples:

- `sheet/override Deviant/Strength=7`
- `sheet/override Deviant/Size=7`
- `sheet/override Deviant/Speed=20`

The legacy `set/force` command performs the same operation.

Example:

`set/force Deviant/Size=7`

Applying another override to the same statistic replaces
the existing override. It does not create a second override
or change the underlying permanent rating.

## Mechanical Limits

Administrative overrides bypass ordinary assignment limits,
including restrictions against directly assigning calculated
or normally nonassignable statistics.

They do not bypass the statistic's absolute rating limits.

Under the standard configuration, for example:

- Strength may be overridden above its ordinary maximum.
- Size may be overridden but cannot be lower than 1.
- Gnosis must remain between 1 and 10.
- Integrity and Wisdom must remain between 0 and 10.
- Health and Speed may receive explicit overrides.

Overrides must be whole numbers and must respect the
statistic's configured absolute constraints.

An explicit zero is a valid override where permitted.

Overrides cannot create statistics unavailable to the
character's current template or assign specialties.

## Overrides vs. Mechanical Modifiers

Administrative overrides and mechanical modifiers are
different systems.

| Operation | Effect |
| --- | --- |
| Ordinary assignment | Changes the stored rating. |
| Administrative override | Replaces the normal base rating. |
| Mechanical modifier | Adjusts the effective rating. |
| Situational modifier | Adjusts one dice roll. |

For example, a character may have:

- Stored Strength: 2
- Administrative Strength override: 6
- Active Strength modifier: +2

The resulting base Strength is 6 and the effective Strength
is 8.

The character sheet displays this as `6(8)`.

The underlying permanent Strength of 2 is preserved.

An administrative override is not a temporary spell,
equipment bonus, injury penalty, or other ordinary
mechanical adjustment.

Use [Managing Modifiers](/help/modify) for those effects.

## Overriding Merits and Subtypes

Merits use the ordinary administrative override system.

For example:

`sheet/override Deviant/Status (Police)=6`

This replaces the base rating of the specified Status
instance while preserving its underlying permanent rating.

Other Status instances remain unaffected.

Clear that specific override with:

`sheet/clear Deviant/Status (Police)`

Administrative overrides may bypass ordinary Merit acquisition
rating restrictions, but they remain subject to configured
absolute limits.

An override must identify a valid statistic instance.
It cannot establish a rating on an unqualified parent that
requires a subtype or create an unavailable subtype.

Administrative overrides do not automatically implement
published Merit powers or Style maneuvers.

## Derived Statistics

Other statistics automatically incorporate applicable
administrative overrides.

For example, if Size is overridden to 7, Health normally
recalculates using the overridden Size.

If a calculated statistic itself receives an override,
its ordinary formula is replaced while that override
remains active.

Applicable mechanical modifiers may still directly
affect the overridden statistic.

Clearing the override restores its normal calculation.

## Inspecting Overrides

Syntax:

`sheet/overrides`

`sheet/overrides <character>`

Without a character name, the command displays your
own administrative overrides.

For example:

    Statistic                      Normal Rating       Override
    -----------------------------------------------------------
    Size                                       5              7
    Strength                                   2              6

The detailed display also identifies the administrator
responsible for the active override and its application
timestamp.

Normal Rating previews the base rating that would result
from clearing that specific override while retaining
all other administrative overrides.

Temporary mechanical modifiers are not included in this
comparison.

The ordinary character sheet also includes an Administrative
Overrides section when active overrides exist.

## Clearing an Override

Syntax:

`sheet/clear <stat>`

`sheet/clear <character>/<stat>`

Examples:

- `sheet/clear Strength`
- `sheet/clear Deviant/Size`
- `sheet/clear Deviant/Speed`

Clearing an override restores the underlying normal rating
or calculation.

It does not remove other overrides, specialties, permanent
ratings, or active mechanical modifiers.

There is no bulk-clear command.

## Obsolete Overrides

An override may remain stored after a character's template
changes and the affected statistic becomes unavailable.

Such overrides remain visible for administrative review.

Staff may clear an obsolete override using its full
statistic name or canonical storage key.

An obsolete override does not make an unavailable
statistic accessible to the character.

## Permissions

Applying or clearing any administrative override requires
the `manage_abilities` permission, including overrides
to one's own character.

Players may inspect their own overrides.

Inspecting another character's administrative overrides
requires either `view_sheets` or `manage_abilities`.

## Duration and Attribution

Administrative overrides remain active until replaced
or explicitly cleared.

Each active override retains the identity of the
administrator who applied it and its application timestamp.

Unlike the persistent modifier system, administrative
overrides do not currently maintain a separate historical
ledger of every replacement and removal.

## Legacy Commands

`set/force <character>/<stat>=<value>`

is equivalent to:

`sheet/override <character>/<stat>=<value>`

Both use the same authorization, validation, persistence,
and statistic resolution systems.

## Related Help

- [Setting Stats](/help/setting_stats)
- [Character Sheets](/help/sheet)
- [Managing Modifiers](/help/modify)
- [Viewing Modifiers and History](/help/modifiers)
- [Chronicles of Darkness](/help/chronicles)
