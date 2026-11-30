# Acid Reflux Diet Tracker

Flutter app (English and Arabic): a food and symptom log for people with acid reflux.

**Status: leaner-than-ideal v1.2 (guide 11 sections, food table deepened from 45 to 76 examples, same tools). Nothing published.**

## What is in it
- The 7 food and drink groups NIDDK names as commonly linked to GERD symptoms, with 76 example foods and drinks (the examples are ours; filter by group)
- Food and symptom log (none/mild/moderate/severe; free limit 14 entries, rest behind Pro)
- Pattern finder: symptom counts per group and per food from the user's own log (3 entries minimum per item; not a diagnosis)
- Meal-timing calculator: last meal to earliest lie-down, or bedtime to latest last meal, at 3 hours
- Guide: 11 sections from NIDDK pages (4 added in this pass: symptoms and when to see a doctor, causes, Barrett's esophagus, infants; kept in tools/extra_guide.json, re-run the merge after regenerating)
- Store assets, fastlane metadata (EN/AR), AdMob and RevenueCat placeholders (pro_weekly, monthly, yearly, lifetime)

## Not included
- No list of "safe" foods: the source gives none
- No medicine dosing or treatment advice beyond what NIDDK says in brief
- Example foods are our own classification into NIDDK's groups, not NIDDK's food list
- No reminders, no export, no CI, no signing keys

## Sources
NIDDK (NIH): acid-reflux-ger-gerd-adults, /eating-diet-nutrition, /treatment. The main page says 2 to 3 hours before lying down; the diet page says at least 3 hours. The app uses 3 and says so. Regenerate data with `python3 tools/gen_data.py`.

Not medical advice. Check with your doctor.
