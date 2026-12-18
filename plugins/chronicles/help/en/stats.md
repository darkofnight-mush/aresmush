---
toc: Chronicles
summary: List available statistics and Merits, and look up their definitions.
aliases:
- stat
- attributes
- skills
- merits
- merit
---
# Stat Lookup

## Listing Stats

`stats`

Lists the game's attributes and skills, organized by category.

## Listing Merits

`stats/merits`

The convenience command `merits` produces the same output.

Lists Merit definitions available to your character's
current game-line template, organized by category.

The list includes both ordinary Merits and Style Merits,
together with their permitted acquisition ratings.

For example, Mage characters can access both universal
Merits and Mage-specific Merit definitions.

The catalog lists definitions, not your character's
purchased Merits. Use `sheet` to view purchased ratings.

## Merit Rating Formats

| Display | Meaning |
| --- | --- |
| 1 | A fixed one-dot Merit. |
| 3 | A fixed three-dot Merit. |
| 1-5 | Any rating from one through five. |
| 1, 2, 4 | Only the listed ratings are permitted. |
| 3+ | A minimum rating of three, with no configured upper cap. |

Zero is omitted from acquisition rating summaries.
Assigning zero removes a purchased Merit.

## Looking Up a Stat

`stat <name>`

Displays information about an individual statistic, including
its type, category, abbreviation, description, and sourcebook
reference where available.

Merit definitions additionally display permitted ratings,
subtype requirements, Style classifications, prerequisites,
historical indicators, and informational notes where applicable.

Examples:

- `stat Strength`
- `stat Dexterity`
- `stat Dex`
- `stat Investigation`
- `stat Defense`
- `stat Willpower`
- `stat Resources`
- `stat Giant`
- `stat Staff Fighting`
- `stat Contacts`
- `stat Contacts (Police)`

Stat names are case-insensitive.

Recognized abbreviations and unambiguous prefixes of at least
three characters may also be used.

If a name matches multiple statistics, the game will display
the possible matches.

The stat command displays the definition of a statistic,
not your character's current rating. Use `sheet` to view
your character's statistics.

## Subtyped Statistics

Some statistics represent independently rated instances
of a shared definition.

Examples:

- `Contacts (Police)`
- `Contacts (Journalism)`
- `Allies (City Government)`
- `Language (Spanish)`

The parent definition identifies whether a subtype is required
and whether its selection is restricted to configured choices
or may be freely specified by the player.

You may inspect valid subtype definitions even if your
character does not currently possess them.

Subtype lookups do not create character records or assign ratings.

## Style Merits

Style Merits are identified as Merit (Style) in stat lookups.

Their ratings represent progressive levels within the same
Merit rather than independently purchased maneuver statistics.

## Prerequisites and Special Effects

Configured prerequisites are displayed for reference.

A successful assignment does not establish that every
published prerequisite or character generation requirement
has been satisfied.

Individual Merit effects and Style maneuvers are not yet
automatically applied by the mechanical engine.

Historical definitions identify their setting-specific origin.
Their presence in the catalog does not automatically establish
that they are appropriate for the game's current setting.

Players and staff remain responsible for eligibility decisions.

## Related Help

- [Setting Stats](/help/setting_stats)
- [Character Sheets](/help/sheet)
- [Administrative Overrides](/help/overrides)
- [Chronicles of Darkness](/help/chronicles)
