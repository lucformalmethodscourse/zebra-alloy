/** Original Zebra Puzzle (doc/constraints-zebra.txt).
 * Five houses form a left-to-right row. Every category is assigned
 * bijectively to the houses; the clues determine the complete grid.
 */
module zebra

open util/ordering[House] as street

// Domains

/** A house has one value from each of the five categories. */
sig House {
  color: one Color,
  nationality: one Nationality,
  drink: one Drink,
  smoke: one Brand,
  pet: one Pet
}

/** The five house colors, including ivory from the original clue sheet. */
abstract sig Color {}
one sig Red, Green, Ivory, Yellow, Blue extends Color {}

/** The nationality of each house's resident. */
abstract sig Nationality {}
one sig Englishman, Spaniard, Ukrainian, Norwegian, Japanese extends Nationality {}

/** Water completes the beverage roster but is not assigned by a clue. */
abstract sig Drink {}
one sig Coffee, Tea, Milk, OrangeJuice, Water extends Drink {}

/** Cigarette brands named by the original clues. */
abstract sig Brand {}
one sig OldGold, Kools, Chesterfields, LuckyStrike, Parliaments extends Brand {}

/** The zebra completes the pet roster but is not assigned by a clue. */
abstract sig Pet {}
one sig Dog, Snails, Fox, Horse, Zebra extends Pet {}

// Structural facts

/** Each category value occurs in exactly one house. */
fact OneToOneAssignments {
  all c: Color | one color.c
  all n: Nationality | one nationality.n
  all d: Drink | one drink.d
  all b: Brand | one smoke.b
  all p: Pet | one pet.p
}

// Puzzle predicates

/** Adjacency is symmetric; street/next alone means immediately to the right. */
pred nextTo[leftOrRight, neighbor: House] {
  neighbor in leftOrRight.(street/next + ~street/next)
}

/** A solution is a complete grid satisfying the clue sheet. */
pred solvePuzzle {
  // 1. There are five houses, fixed by the analysis scope and ordering.
  // 2. The Englishman lives in the red house.
  nationality.Englishman = color.Red
  // 3. The Spaniard owns the dog.
  nationality.Spaniard = pet.Dog
  // 4. Coffee is drunk in the green house.
  drink.Coffee = color.Green
  // 5. The Ukrainian drinks tea.
  nationality.Ukrainian = drink.Tea
  // 6. The green house is immediately to the right of the ivory house.
  color.Green = (color.Ivory).(street/next)
  // 7. The Old Gold smoker owns snails.
  smoke.OldGold = pet.Snails
  // 8. Kools are smoked in the yellow house.
  smoke.Kools = color.Yellow
  // 9. Milk is drunk in the middle (third) house.
  drink.Milk = street/first.(street/next).(street/next)
  // 10. The Norwegian lives in the first house.
  nationality.Norwegian = street/first
  // 11. The Chesterfields smoker lives next to the fox owner.
  nextTo[smoke.Chesterfields, pet.Fox]
  // 12. The Kools smoker lives next to the horse owner.
  nextTo[smoke.Kools, pet.Horse]
  // 13. The Lucky Strike smoker drinks orange juice.
  smoke.LuckyStrike = drink.OrangeJuice
  // 14. The Japanese resident smokes Parliaments.
  nationality.Japanese = smoke.Parliaments
  // 15. The Norwegian lives next to the blue house.
  nextTo[nationality.Norwegian, color.Blue]
}

/** Explore a grid subject only to the ordering and one-to-one rules. */
pred showAssignment {}

// Expected outcome

/** No grid satisfying the clues differs from these left-to-right assignments. */
assert ExpectedSolution {
  solvePuzzle implies {
    let h1 = street/first, h2 = h1.(street/next), h3 = h2.(street/next),
        h4 = h3.(street/next), h5 = street/last | {
      color = h1->Yellow + h2->Blue + h3->Red + h4->Ivory + h5->Green
      nationality = h1->Norwegian + h2->Ukrainian + h3->Englishman + h4->Spaniard + h5->Japanese
      drink = h1->Water + h2->Tea + h3->Milk + h4->OrangeJuice + h5->Coffee
      smoke = h1->Kools + h2->Chesterfields + h3->OldGold + h4->LuckyStrike + h5->Parliaments
      pet = h1->Fox + h2->Horse + h3->Snails + h4->Dog + h5->Zebra
    }
  }
}

// The ordering makes the House scope exact. The solve run prevents vacuity.
run solvePuzzle for 5 expect 1
run showAssignment for 5 expect 1
check ExpectedSolution for 5 expect 0
