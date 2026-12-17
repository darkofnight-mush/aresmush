---
toc: Chronicles
summary: Assign character statistics and manage specialties.
aliases:
- set stat
- set stats
- specialty
- specialties
---

# Setting Stats

Use `sheet/set` to assign permanent character statistics
and add or remove specialties.

The legacy `set` command remains supported and behaves
identically.

## Assigning Statistics

Syntax:

`sheet/set <stat>=<value>`

Examples:

- `sheet/set Strength=3`
- `sheet/set Dex=2`
- `sheet/set Animal Ken=2`
- `sheet/set Athletics=4`
- `sheet/set Firearms=0`

Setting a statistic replaces its stored rating. It does
not add to the existing rating.

Values must be whole numbers.

## Stat Names

Statistic names are case-insensitive.

Names are resolved in the following order:

1. Exact statistic name.
2. Configured abbreviation.
3. Unambiguous partial name of at least three characters.

Multiword names may contain spaces or underscores.

For example, `Animal Ken` and `animal_ken` refer to the
same statistic.

Use `stats` to list available Attributes and Skills, or
`stat <name>` to inspect a statistic's definition.

## Mechanical Rating Limits

Ordinary assignments enforce the rating limits configured
for the statistic and the character's game-line template.

Under the standard configuration:

| Statistic | Ordinary rating range |
| --- | --- |
| Attributes | 1-5 |
| Skills | 0-5 |
| Arcana | 0-5 |
| Gnosis | 1-10 |
| Integrity and Wisdom | 0-10 |

These are individual statistic limits, not a complete
character generation or advancement ruleset.

A mechanically valid rating is not necessarily permitted
under the game's character generation rules.

Exceptional ratings require staff review and may be
established through an administrative override.

## Calculated and Nonassignable Statistics

Some statistics are calculated automatically or have
standard values that are not directly assignable.

Examples include:

- Health
- Willpower
- Defense
- Initiative
- Speed
- Size

These statistics cannot be assigned through ordinary
`sheet/set` commands.

Applicable modifiers and administrative overrides may
change their resolved ratings.

## Adding Specialties

Use a period to separate the Skill name from the specialty.

`sheet/set <skill>.<specialty>=1`

Examples:

- `sheet/set Firearms.Pistols=1`
- `sheet/set Investigation.Crime Scene Analysis=1`
- `sheet/set Athletics.Climbing=1`
- `sheet/set Academics.History=1`

Specialties are case-insensitive and may contain spaces.

Only statistics configured to support specialties are
eligible.

## Removing Specialties

Set the specialty to zero to remove it.

Examples:

- `sheet/set Firearms.Pistols=0`
- `sheet/set Athletics.Climbing=0`

Specialty assignments accept only:

- `1`: Add the specialty.
- `0`: Remove the specialty.

Specialties do not change the permanent Skill rating.

## Permissions and Character Generation

Players may assign their own statistics and specialties
while their character is available for character generation.

Ordinary players cannot directly edit their statistics
after character approval or while their application is
locked.

Staff with the `manage_abilities` permission may edit
other characters, including approved characters and
characters with locked applications.

Syntax:

`sheet/set <character>/<stat>=<value>`

Examples:

- `sheet/set Deviant/Strength=3`
- `sheet/set Deviant/Firearms.Pistols=1`

Staff assignments remain subject to ordinary mechanical
rating limits unless an administrative override is used.

## Administrative Overrides

An ordinary assignment cannot replace a statistic's
underlying rating while an administrative override
is active on that statistic.

Staff must selectively clear the override before making
the ordinary assignment.

Use `sheet/override` to establish an explicit exception
instead of bypassing ordinary assignment validation.

See [Administrative Overrides](/help/overrides).

## Legacy Commands

The following command forms are interchangeable:

| Primary command | Legacy command |
| --- | --- |
| `sheet/set Strength=3` | `set Strength=3` |
| `sheet/set Brawl.Boxing=1` | `set Brawl.Boxing=1` |
| `sheet/set Deviant/Strength=3` | `set Deviant/Strength=3` |

## Development Status

Individual rating limits, specialty eligibility, character
generation locks, and staff permissions are enforced.

Complete character generation point allocations, experience
costs, advancement prerequisites, and automatic game-line
progression limits are not yet enforced.

Players and staff remain responsible for following applicable
character generation and advancement rules.

## Related Help

- [Character Sheets](/help/sheet)
- [Administrative Overrides](/help/overrides)
- [Stat Lookup](/help/stats)
- [Managing Modifiers](/help/modify)
- [Chronicles of Darkness](/help/chronicles)
