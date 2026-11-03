# SmartHealth knowledge catalogue

These local JSON catalogues are a source-tracked knowledge layer for future exercise and meal recommendations. They are not a trained model and they are not yet connected to the plan generator.

## Review states

- `draft`: incomplete working record.
- `needs_review`: content is not cleared for user-facing recommendations.
- `approved`: a qualified reviewer has checked the record and its linked sources.
- `retired`: no longer eligible for recommendations.

Only `approved` entries may be used by a production recommendation pipeline. The Dart repository exposes an `approvedOnly` filter for that boundary. Never mark an item approved without real reviewer identity, review date, and supporting sources.

## Exercise entries

Add equipment IDs from `lib/features/workout_setup/data/equipment_catalog.dart`. Record movement pattern, muscles, instructions, coaching cues, common errors, regressions, progressions, and safety notes. Link each factual recommendation to a source that supports that specific claim. Do not treat an exercise name or popularity as evidence that it is best for every user.

## Meal entries

Record ingredient IDs and weights, preparation yield, servings, preparation steps, dietary tags, allergens, storage notes, and nutrition per serving. Nutrient values must be calculated from the cited food-composition entry and ingredient amounts; do not use invented estimates. Recipe suitability and nutrition guidance need qualified review.

Potential primary references for future curation:

- ACSM resistance-training position stands: https://acsm.org/education-resources/pronouncements-scientific-communications/position-stands/
- ICMR–National Institute of Nutrition, Indian Food Composition Tables: https://www.nin.res.in/ebooks/IFCT2017.pdf
- USDA FoodData Central documentation and data: https://fdc.nal.usda.gov/data-documentation/

The source list is a starting point, not a substitute for reading the source, recording which claim it supports, checking that it applies to the intended population, and obtaining qualified review.
