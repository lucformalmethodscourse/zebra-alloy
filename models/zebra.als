/** Starter model for the Zebra Puzzle (constraints-zebra.txt).
 * The smoke run fixes the number of houses; it does not encode the clues.
 */
module zebra

/** A house in the puzzle. */
sig House {}

// Smoke run: generate the five houses before modeling their attributes.
run {} for exactly 5 House