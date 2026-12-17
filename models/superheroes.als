/** Superheroes logic-grid puzzle (doc/constraints-superheroes.txt).
 * Ages and favorite heroes are assigned bijectively to kids. The clues
 * narrow those assignments; the expected solution is checked, not assumed.
 */
module superheroes

// Domains

/** Each named kid has one age and one favorite hero. */
abstract sig Kid {
  age: one Age,
  likes: one Hero
}
one sig Bryan, Sean, Tony extends Kid {}

/** The complete roster of possible favorites. */
abstract sig Hero {}
one sig Batperson, Spiderperson, Superperson extends Hero {}

/** Named ages suffice: the clues need no arithmetic. */
abstract sig Age {}
one sig Six, Eight, Ten extends Age {}

// Structural facts

/** The inverse of each assignment is also single-valued and total. */
fact OneToOneAssignments {
  all a: Age | one age.a
  all h: Hero | one likes.h
}

// Puzzle predicates

/** A solution is a well-formed assignment satisfying all four clues. */
pred solvePuzzle {
  // 1. Bryan likes Spiderperson.
  Bryan.likes = Spiderperson
  // 2. Tony doesn't like Superperson.
  Tony.likes != Superperson
  // 3. The youngest kid likes Spiderperson; Six is the smallest listed age.
  (age.Six).likes = Spiderperson
  // 4. The kid who likes Superperson is 8.
  (likes.Superperson).age = Eight
}

/** Explore assignments subject only to the structural facts. */
pred showAssignment {}

// Expected outcome

/** No assignment satisfying the clues differs from this complete grid. */
assert ExpectedSolution {
  solvePuzzle implies {
    age = (Bryan -> Six) + (Sean -> Eight) + (Tony -> Ten)
    likes = (Bryan -> Spiderperson) + (Sean -> Superperson) + (Tony -> Batperson)
  }
}

// The satisfiable run rules out a vacuous assertion check.
run solvePuzzle for 3 expect 1
run showAssignment for 3 expect 1
check ExpectedSolution for 3 expect 0
