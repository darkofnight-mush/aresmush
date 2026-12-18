---
toc: Chronicles
summary: Assign character statistics, Merits, subtypes, and specialties.
aliases:
- sheet_set
- set_stat
- set_stats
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

Use `stats` to list available Attributes and Skills,
`stats/merits` to list available Merit definitions, or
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

## Assigning Merits

Merits use ordinary statistic assignments.

Examples:

- `sheet/set Resources=3`
- `sheet/set Giant=3`
- `sheet/set Staff Fighting=2`

Assigning another rating replaces the previous rating.

Each definition determines which ratings are permitted.

For example, Giant has a fixed acquisition rating of three.
Meditative Mind permits ratings of one, two, or four.

Merits with open-ended acquisition ratings may exceed five
when their configured rating restrictions permit it.

Style Merits are assigned their ordinary cumulative rating.
Individual Style maneuvers are not separately assigned.

## Assigning Subtyped Statistics

Use parentheses to identify an independently rated subtype.

Syntax:

`sheet/set <stat> (<subtype>)=<rating>`

Examples:

- `sheet/set Contacts (Police)=1`
- `sheet/set Contacts (Journalism)=1`
- `sheet/set Allies (City Government)=3`
- `sheet/set Language (Spanish)=1`
- `sheet/set Status (University)=2`

Each subtype has its own independent rating.

Subtype names are case-insensitive. Spaces and underscores
are normalized to the same stored identifier.

Some subtypes are player-defined. Others must match an
available choice in the statistic's definition.

Inspect the parent using `stat <name>` to determine its
subtype requirements.

When a subtype is required, the parent name cannot itself
receive a rating.

## Contacts

Dark of Night treats Contacts as independently purchased
one-dot Merit instances.

For example:

- `sheet/set Contacts (Police)=1`
- `sheet/set Contacts (Journalism)=1`

These represent two separately rated Contacts.

Each individual Contact has an ordinary rating of one.
There is no shared five-dot Contacts rating or aggregate
mechanical subtype cap.

Other character generation requirements continue to apply.

## Removing Merits and Subtypes

Assign zero to remove a purchased Merit or subtype.

Examples:

- `sheet/set Resources=0`
- `sheet/set Contacts (Police)=0`
- `sheet/set Language (Spanish)=0`

Removing one subtype does not remove other instances of
the same parent statistic.

Ordinary zero-rated Skills continue to behave as Skills.

Removing a Merit does not automatically refund experience,
remove mechanical modifiers, or clear administrative overrides.

## Subtypes and Specialties

Parentheses and periods represent different mechanics.

| Syntax | Meaning |
| --- | --- |
| `sheet/set Status (Police)=3` | Assign a rated subtype. |
| `sheet/set Brawl.Boxing=1` | Add a Skill specialty. |

Subtypes have independent numerical ratings.

Specialties are binary associations with an eligible
statistic and accept only zero or one.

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

Individual rating limits, discrete Merit ratings, subtype
requirements, specialty eligibility, character generation
locks, and staff permissions are enforced.

Complete character generation point allocations, experience
costs, Merit and advancement prerequisites, automatic Merit
effects, and game-line progression limits are not yet enforced.

Players and staff remain responsible for following applicable
character generation and advancement rules.

## Related Help

- [Character Sheets](/help/sheet)
- [Administrative Overrides](/help/overrides)
- [Stat Lookup](/help/stats)
- [Managing Modifiers](/help/modify)
- [Chronicles of Darkness](/help/chronicles)
