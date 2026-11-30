# Acid Reflux Diet Tracker

Flutter app (English and Arabic): a food and symptom log for people with acid reflux.

**Status: leaner-than-ideal v1.3 (guide 13 sections, food table 76 examples, same tools). Nothing published.**

## What is in it
- The 7 food and drink groups NIDDK names as commonly linked to GERD symptoms, with 76 example foods and drinks (the examples are ours; filter by group)
- Food and symptom log (none/mild/moderate/severe; free limit 14 entries, rest behind Pro)
- Pattern finder: symptom counts per group and per food from the user's own log (3 entries minimum per item; not a diagnosis)
- Meal-timing calculator: last meal to earliest lie-down, or bedtime to latest last meal, at 3 hours
- Guide: 13 sections from NIDDK pages plus 2 original practical sections (eating out with reflux, reading labels for triggers). NOTE: tools/gen_data.py regenerates only the 7 base sections and the old 45-food table; the deepened assets are the source of truth, so merge tools/extra_guide.json into assets after any regeneration instead of running the generator blind.
- Store assets, fastlane metadata (EN/AR), AdMob and RevenueCat placeholders (pro_weekly, monthly, yearly, lifetime)

## Not included
- No list of "safe" foods: the source gives none
- No medicine dosing or treatment advice beyond what NIDDK says in brief
- Example foods are our own classification into NIDDK's groups, not NIDDK's food list
- No reminders, no export, no CI, no signing keys

## Sources
NIDDK (NIH): acid-reflux-ger-gerd-adults, /eating-diet-nutrition, /treatment. The main page says 2 to 3 hours before lying down; the diet page says at least 3 hours. The app uses 3 and says so. Regenerate data with `python3 tools/gen_data.py`.

Not medical advice. Check with your doctor.
