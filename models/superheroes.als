/** Starter model for the Superheroes puzzle (constraints-superheroes.txt).
 * The smoke run fixes the roster sizes; it does not encode the clues.
 */
module superheroes

/** A kid in the puzzle. */
sig Kid {}

/** A superhero in the puzzle. */
sig Hero {}

// Smoke run: generate both rosters before modeling who likes which hero.
run {} for exactly 3 Kid, exactly 3 Hero