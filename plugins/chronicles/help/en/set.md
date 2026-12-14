---
toc: Chronicles
summary: Set character statistics and add or remove specialties.
aliases:
- set stat
- set stats
- specialty
- specialties
---
# Setting Stats

The set command assigns statistics and specialties to your character.

## Setting Attributes and Skills

`set <stat>=<value>`

Examples:

- `set Strength=3`
- `set Dex=2`
- `set Athletics=4`
- `set Investigation=3`
- `set Firearms=0`

Setting a stat replaces its previous value. It does not add to
the existing value.

Stat names are case-insensitive. Recognized abbreviations
and unambiguous prefixes may also be used.

Use `stats` to list available attributes and skills, or
`stat <name>` to look up information about a particular stat.

## Adding Specialties

Use a period to separate the stat name from the specialty.

`set <stat>.<specialty>=1`

Examples:

- `set Firearms.Pistols=1`
- `set Investigation.Crime Scene Analysis=1`
- `set Athletics.Climbing=1`
- `set Academics.History=1`

Specialties are case-insensitive and may contain spaces.

## Removing Specialties

Set a specialty to zero to remove it.

Examples:

- `set Firearms.Pistols=0`
- `set Athletics.Climbing=0`

## Derived Statistics

Statistics defined by formulas are calculated automatically
from their component statistics.

## Viewing Your Changes

Use `sheet` to display your character sheet.

## Development Status

Stat assignment currently does not enforce character generation
limits, experience costs, or stat rating restrictions.

Players should assign statistics in accordance with the game's
character generation and advancement rules.
