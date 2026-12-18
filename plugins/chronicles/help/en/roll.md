---
toc: Chronicles
summary: Roll dice pools, apply modifiers, use specialties, and customize dice mechanics.
aliases:
- dice
- roll dice
---

# Roll

The roll command allows you to roll dice pools for skill checks,
combat, supernatural abilities, and other actions.

Dice pools may consist of numbers, character statistics,
specialties, and situational modifiers. Active character
modifiers are automatically included when applicable.

## Command Syntax

`roll <dice pool>`

`roll <options> = <dice pool>`

`roll <options> = <dice pool> / <comment>`

Options and comments are optional.

## Basic Dice Pools

You can specify a number of dice or construct a dice pool
using character statistics and arithmetic.

| Command | Description |
| --- | --- |
| `roll 5` | Roll five dice. |
| `roll 6 - 2 + 1` | Roll five dice after adjustments. |
| `roll Dexterity + Athletics` | Combine two character statistics. |
| `roll Dex + Athletics` | Use an abbreviated stat name. |
| `roll Strength + Brawl - 2` | Apply a two-die penalty. |
| `roll Brawl - Strength` | Subtract one statistic from another. |

Stat names are case-insensitive. Abbreviations and unambiguous
partial names may be used.

Use `stats` to list available Attributes and Skills, or
`stat <name>` to look up an individual statistic.

## Specialties

Use a period after a Skill name to specify an applicable
specialty.

Examples:

- `roll Dexterity + Firearms.Pistols`
- `roll Strength + Brawl.Karate`
- `roll Dexterity + Athletics.Climbing`

Each recognized, active specialty contributes one additional
die when the associated Skill has a positive effective rating.

Specialty bonuses are displayed separately from the Skill's
base rating in the roll output.

See [Setting Stats](/help/setting_stats) for specialty management.

## Merits and Subtyped Statistics

Rated Merits can be referenced in dice pools through the
same statistic resolution system used by other traits.

Examples:

- `roll Resources`
- `roll Presence+Status (Police)`
- `roll Strength+Staff Fighting`

These examples demonstrate command syntax, not necessarily
prescribed dice pools from the published rules.

Parentheses identify subtyped statistics. A period continues
to identify a Skill specialty.

For example:

- `roll Presence+Status (Police)`
- `roll Strength+Brawl.Boxing`

A valid but unowned Merit normally resolves to zero.

A parent statistic that requires a subtype cannot be used
as a rated instance without specifying that subtype.

Applicable administrative overrides and persistent modifiers
are included through the normal statistic resolution system.

Purchasing or referencing a Merit does not automatically
activate its special abilities or Style maneuvers.

## Situational Modifiers

Situational modifiers are bonuses or penalties that apply only
to the current roll. They do not change character statistics
or create persistent modifier records.

### Unlabeled Modifiers

Add or subtract a number directly from the dice pool.

Examples:

- `roll Strength + Brawl + 2`
- `roll Dexterity + Firearms - 2`
- `roll 5 - 2 + 1`

### Labeled Modifiers

A modifier can include a description enclosed in square
brackets immediately following its numerical value.

Examples:

- `roll Dexterity + Firearms -2[Darkness]`
- `roll Strength + Brawl +2[Superior Position]`
- `roll Dexterity + Firearms -2[Darkness] +1[Aiming]`
- `roll 5 -2[Long-range penalty]`

Labels appear in the Modifiers section of the roll output.

For example:

    Base Pool: 5
    Modifiers: -2 (Darkness), +1 (Aiming)

This produces a final pool of four dice.

### Modifier Labels

Labels may contain spaces and ordinary punctuation,
including parentheses, apostrophes, periods, slashes,
colons, plus signs, minus signs, and equals signs.

Examples:

- `+2[Honing the Form (Life 2)]`
- `-2[Injury / fatigue]`
- `+1[Mr. Smith's assistance]`
- `+2[Equipment rating = 2]`
- `+2[Life + Matter]`

Characters inside a label are descriptive text, not
arithmetic operators or command separators.

Modifier labels cannot be empty or contain nested square
brackets. Every opening bracket requires a closing bracket.

Use parentheses for additional information within a label.

Valid:

- `-2[Darkness (Heavy)]`

Invalid:

- `-2[]`
- `-2[Darkness`
- `-2[Darkness [Heavy]]`

Malformed brackets produce a diagnostic message explaining
the problem, its location, and how to correct it.

## Administrative Overrides

Dice rolls automatically account for active administrative
overrides when resolving character statistics.

An overridden rating becomes the statistic's resolved base
rating rather than a separate dice bonus or penalty.

Applicable persistent modifiers are then included in the
effective rating.

For example, if a character has stored Strength 2,
an administrative Strength override of 6, and an active
+2 Strength modifier, the effective Strength is 8.

The roll uses base Strength 6 and reports the applicable
+2 mechanical modifier separately.

Do not manually add an administrative override or persistent
modifier to a dice pool that already incorporates it.

See [Administrative Overrides](/help/overrides).

## Persistent Character Modifiers

Persistent modifiers represent ongoing changes to character
statistics, such as supernatural effects, injuries,
equipment bonuses, and other mechanical adjustments.

Unlike situational modifiers, persistent modifiers remain
active until explicitly removed.

The roll command automatically includes applicable active
modifiers when calculating a dice pool.

You do not need to enter these adjustments again.

For example, a character with Strength 2, Brawl 5, and an
active +2 Strength modifier would use:

`roll Strength + Brawl`

The resulting breakdown would be:

    Base Pool: Strength (2) + Brawl (5)
    Modifiers: +2 (Strength: Honing the Form)

The final dice pool is nine dice.

Adding another +2 for the same effect manually would count
that bonus twice.

### Derived Statistics

Persistent modifiers also affect derived statistics when
appropriate.

For example, an active +1 Size modifier may increase Health.
A roll involving Health would display:

    Base Pool: Health (6)
    Modifiers: +1 (Size -> Health: Giant)

The arrow identifies an indirect mechanical contribution.

Only the actual contribution to the requested statistic is
included. A modifier that does not affect the resulting
rating does not contribute dice to that statistic.

See [Managing Modifiers](/help/modify) and
[Viewing Modifiers](/help/modifiers) for more information.

## Roll Options

Options appear before the equals sign. Multiple options
may be combined by separating them with spaces.

| Option | Shorthand | Description |
| --- | --- | --- |
| `again:X` | `Xa` | Set the explosion threshold. Default: 10. |
| `diff:X` | `Xd` | Set the success threshold. Default: 8. |
| `exceptional:X` | `Xe` | Set the exceptional success threshold. Default: 5. |
| `rote` | `rote` | Reroll failed dice once. |
| `willpower` | `wp` | Add three Willpower dice. |

### Explosion Threshold

Dice meeting or exceeding the explosion threshold generate
additional dice.

Examples:

- `roll again:9 = Dexterity + Firearms`
- `roll 9a = Dexterity + Firearms`
- `roll 8a = Strength + Brawl`

### Success Threshold

Dice meeting or exceeding the success threshold count as
successes.

The standard threshold is 8. Alternative thresholds are
available for house rules and compatibility with other
World of Darkness mechanics.

Examples:

- `roll diff:7 = Dexterity + Firearms`
- `roll 7d = Dexterity + Firearms`

### Exceptional Success Threshold

The standard exceptional success threshold is five successes.

Examples:

- `roll exceptional:3 = Wits + Composure`
- `roll exc:3 = Wits + Composure`
- `roll 3e = Wits + Composure`

### Rote Actions

The rote option rerolls failures from the initial roll once.

Failures on rote rerolls are not rerolled again. Successful
explosions generated by rote rerolls are handled normally.

Example:

`roll rote = Wits + Composure`

### Willpower

The Willpower option adds three dice to the current pool.

Examples:

- `roll willpower = Strength + Brawl`
- `roll wp = Strength + Brawl`

**Current implementation:** Willpower dice are added to
the roll, but a Willpower point is not automatically
deducted from the character. Expenditure must be tracked
manually until the resource management system is implemented.

### Combined Options

Multiple options can be used together.

Examples:

- `roll 9a rote = Dexterity + Firearms`
- `roll 9a 7d 3e = Wits + Composure`
- `roll 9a rote wp = Strength + Brawl.Karate -2[Darkness]`

## Comments

Add a comment after a forward slash to describe the action
being attempted.

Examples:

- `roll Dex + Stealth / Sneaking past the guard`
- `roll Strength + Brawl -2[Injury] / Fighting back`
- `roll 5 -2[Injury / fatigue] / Escaping the building`

A slash inside a modifier label does not begin a comment.

## Chance Dice

If the final dice pool is zero or negative, the command
automatically rolls a single chance die instead.

| Result | Outcome |
| --- | --- |
| 10 | Success |
| 1 | Dramatic failure |
| 2 through 9 | Failure |

Chance dice do not explode.

The output identifies the calculated pool even though
only one chance die is rolled.

Example:

    Deviant rolls a chance die (Pool: -1):

    Base Pool: 3
    Modifiers: -4 (Severe penalty)

## Understanding Roll Output

The roll output separates its mechanical components so that
players can understand how the final dice pool was calculated.

| Section | Description |
| --- | --- |
| Base Pool | Unmodified statistical ratings or the initial numeric pool. |
| Specialties | Applicable specialty contributions. |
| Modifiers | Persistent modifiers, situational adjustments, and Willpower. |
| Dice Tricks | Applicable special dice mechanics. |
| Difficulty | A nonstandard success threshold. |
| Exceptional Threshold | A nonstandard exceptional success threshold. |
| Comment | Optional description of the action. |
| Roll | Individual dice results. |
| Total Successes | Final number of successes and outcome. |

The final calculated pool is the sum of the Base Pool,
Specialties, and Modifiers.

### Complete Example

Consider a character with Strength 2, Brawl 5, the Karate
specialty, and an active +2 Strength modifier from Honing
the Form.

Command:

`roll wp = Strength + Brawl.Karate -2[Darkness] / Fighting back`

Example output:

    Deviant rolls 11 dice:

    Base Pool: Strength (2) + Brawl (5)
    Specialties: Brawl +1 (Karate)
    Modifiers: +3 (Willpower), +2 (Strength: Honing the Form), -2 (Darkness)
    Comment: Fighting back

The calculation is:

    2 + 5 + 1 + 3 + 2 - 2 = 11 dice

### Dice Colors

Where supported by your client:

- Green indicates successful dice.
- Cyan indicates dice meeting the explosion threshold.
- Red indicates a roll of 1, unless another color rule applies.
- Ordinary unsuccessful dice remain uncolored.

A roll of 1 on an ordinary dice pool does not subtract a
success.

## Warnings and Errors

Unknown statistics contribute zero dice and are listed
in the roll output as warnings.

Malformed modifier brackets produce an error identifying
the offending portion of the expression, an explanation
of the syntax rule, and examples of valid usage.

Check the spelling of statistics and specialties before
relying on a roll's result.

## Related Help

- [Chronicles of Darkness](/help/chronicles)
- [Stat Lookup](/help/stats)
- [Setting Stats](/help/setting_stats)
- [Character Sheets](/help/sheet)
- [Managing Modifiers](/help/modify)
- [Viewing Modifiers](/help/modifiers)
