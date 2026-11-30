# Writes assets/reflux/foods.json, assets/reflux/guide.json and lib/l10n/strings.dart.
# Category list is from NIDDK "Eating, Diet, & Nutrition for GER & GERD".
# Example foods per category are this app's own examples.
import json, re, subprocess, os
CATS = ['acidic', 'alcohol', 'chocolate', 'caffeine', 'highfat', 'mint', 'spicy']
# id, en, ar, categories
F = [
 ('orange','Orange','برتقال',['acidic']),('orange_juice','Orange juice','عصير برتقال',['acidic']),
 ('lemon','Lemon','ليمون',['acidic']),('lime','Lime','ليمون أخضر',['acidic']),
 ('grapefruit','Grapefruit','جريب فروت',['acidic']),('tomato','Tomato','طماطم',['acidic']),
 ('tomato_sauce','Tomato sauce','صلصة الطماطم',['acidic']),('ketchup','Ketchup','كاتشب',['acidic']),
 ('pineapple','Pineapple','أناناس',['acidic']),
 ('beer','Beer','بيرة',['alcohol']),('wine','Wine','نبيذ',['alcohol']),('spirits','Spirits and cocktails','مشروبات كحولية وكوكتيلات',['alcohol']),
 ('dark_choc','Dark chocolate','شوكولاتة داكنة',['chocolate']),('milk_choc','Milk chocolate','شوكولاتة بالحليب',['chocolate','highfat']),
 ('cocoa','Hot cocoa','كاكاو ساخن',['chocolate']),('choc_cake','Chocolate cake','كعكة الشوكولاتة',['chocolate','highfat']),
 ('choc_ice','Chocolate ice cream','آيس كريم الشوكولاتة',['chocolate','highfat']),
 ('coffee','Coffee','قهوة',['caffeine']),('espresso','Espresso','إسبرسو',['caffeine']),
 ('black_tea','Black tea','شاي أسود',['caffeine']),('green_tea','Green tea','شاي أخضر',['caffeine']),
 ('cola','Cola','مشروب كولا',['caffeine']),('energy','Energy drink','مشروب طاقة',['caffeine']),
 ('fries','French fries','بطاطس مقلية',['highfat']),('fried_chicken','Fried chicken','دجاج مقلي',['highfat']),
 ('bacon','Bacon','لحم مقدد',['highfat']),('sausage','Sausage','سجق',['highfat']),
 ('burger','Cheeseburger','برجر بالجبن',['highfat']),('pizza','Pizza','بيتزا',['highfat','acidic']),
 ('chips','Potato chips','رقائق البطاطس',['highfat']),('cream_sauce','Cream sauce','صلصة كريمة',['highfat']),
 ('donut','Doughnut','دونات',['highfat']),('butter','Butter','زبدة',['highfat']),
 ('full_cheese','Full-fat cheese','جبن كامل الدسم',['highfat']),('ice_cream','Ice cream','آيس كريم',['highfat']),
 ('pep_tea','Peppermint tea','شاي النعناع الفلفلي',['mint']),('mint_gum','Mint gum','علكة بالنعناع',['mint']),
 ('mint_candy','Mint candy','حلوى النعناع',['mint']),('mint_choc','Mint chocolate','شوكولاتة بالنعناع',['mint','chocolate']),
 ('chili','Chili pepper','فلفل حار',['spicy']),('hot_sauce','Hot sauce','صلصة حارة',['spicy']),
 ('curry','Spicy curry','كاري حار',['spicy']),('jalapeno','Jalapeno','هالابينو',['spicy']),
 ('salsa','Salsa','صلصة سالسا',['spicy','acidic']),('chili_flakes','Chili flakes','رقائق الفلفل الحار',['spicy']),
]
foods = [dict(id=i, en=e, ar=a, cats=c) for i,e,a,c in F]
assert len({f['id'] for f in foods}) == len(foods)
for c in CATS: assert any(c in f['cats'] for f in foods)
json.dump(foods, open('assets/reflux/foods.json','w',encoding='utf8'), ensure_ascii=False, indent=0)

G = [
 ('what', 'NIDDK-M', 'What reflux and GERD are',
  'ما هو الارتجاع المريئي ومرض GERD',
  'Gastroesophageal reflux (GER) happens when stomach contents come back up into the esophagus. Gastroesophageal reflux disease (GERD) is a more severe and long-lasting condition in which reflux causes repeated symptoms or leads to complications over time. Common symptoms are heartburn and regurgitation. GERD may develop when the lower esophageal sphincter becomes weak or relaxes when it should not.',
  'الارتجاع المعدي المريئي (GER) يحدث عندما يعود محتوى المعدة إلى المريء. أما مرض الارتجاع المعدي المريئي (GERD) فهو حالة أشد وأطول مدة يسبب فيها الارتجاع أعراضاً متكررة أو مضاعفات مع الوقت. من الأعراض الشائعة حرقة المعدة والقلس. قد ينشأ GERD عندما يضعف العضلة العاصرة السفلية للمريء أو ترتخي في غير وقتها.'),
 ('foods', 'NIDDK-E', 'Foods and drinks commonly linked to symptoms',
  'أطعمة ومشروبات ترتبط عادة بالأعراض',
  'Some people with GERD find that certain foods or drinks trigger symptoms or make them worse. Commonly linked: acidic foods such as citrus fruits and tomatoes, alcoholic drinks, chocolate, coffee and other sources of caffeine, high-fat foods, mint and spicy foods. Talk with your doctor about your diet and the foods or drinks that seem to increase your symptoms. Your doctor may suggest reducing or avoiding some of them to see if symptoms improve. The source does not give a list of foods that are safe, and neither does this app.',
  'يجد بعض المصابين بـ GERD أن أطعمة أو مشروبات معينة تثير الأعراض أو تزيدها. الأكثر ارتباطاً: الأطعمة الحمضية مثل الحمضيات والطماطم، والمشروبات الكحولية، والشوكولاتة، والقهوة ومصادر الكافيين الأخرى، والأطعمة عالية الدهون، والنعناع، والأطعمة الحارة. تحدث مع طبيبك عن نظامك الغذائي والأطعمة أو المشروبات التي تبدو أنها تزيد أعراضك. قد ينصحك طبيبك بتقليل بعضها أو تجنبها لمعرفة هل تتحسن الأعراض. لا يقدم المصدر قائمة بأطعمة آمنة، ولا يقدمها هذا التطبيق.'),
 ('timing', 'NIDDK-E', 'Meal timing and weight',
  'توقيت الوجبات والوزن',
  'If you have symptoms at night or when lying down, eating meals at least 3 hours before you lie down or go to bed may improve symptoms. The main NIDDK GERD page words this as 2 to 3 hours; this app uses 3 hours. If you are overweight or have obesity, your doctor may suggest losing weight to reduce symptoms and can recommend a healthy eating plan.',
  'إذا كانت لديك أعراض في الليل أو عند الاستلقاء، فقد يحسّنها تناول الوجبات قبل الاستلقاء أو النوم بثلاث ساعات على الأقل. تذكر صفحة NIDDK الرئيسية عن GERD المدة بين ساعتين وثلاث ساعات، ويستخدم هذا التطبيق ثلاث ساعات. إذا كان وزنك زائداً أو كنت تعاني من السمنة فقد يقترح طبيبك إنقاص الوزن لتخفيف الأعراض ويمكنه التوصية بخطة غذائية صحية.'),
 ('life', 'NIDDK-T', 'Other lifestyle changes',
  'تغييرات أخرى في نمط الحياة',
  'Your doctor may recommend elevating your head during sleep by placing a foam wedge or extra pillows under your head and upper back so your body is inclined and your head is raised 6 to 8 inches off the bed (about 15 to 20 cm). Quitting smoking is also on the list if you smoke.',
  'قد يوصي طبيبك برفع رأسك أثناء النوم بوضع وسادة إسفنجية مائلة أو وسائد إضافية تحت رأسك وأعلى ظهرك بحيث يميل جسمك ويرتفع رأسك عن السرير من 6 إلى 8 بوصات (نحو 15 إلى 20 سم). كما أن الإقلاع عن التدخين مذكور في القائمة إذا كنت مدخناً.'),
 ('meds', 'NIDDK-T', 'Medicines and procedures: what the source says',
  'الأدوية والإجراءات: ما يقوله المصدر',
  'Many GERD medicines can be bought over the counter. Antacids can relieve mild symptoms but should not be used every day or for severe symptoms without talking to your doctor. H2 blockers and proton pump inhibitors (PPIs) lower the amount of acid the stomach makes. If symptoms do not go away with over-the-counter medicines, talk with your doctor. Surgery is considered if symptoms do not improve with lifestyle changes and medicines. This app gives no dosing or medicine advice.',
  'يمكن شراء كثير من أدوية GERD دون وصفة. تخفف مضادات الحموضة الأعراض الخفيفة لكن لا ينبغي استخدامها يومياً أو للأعراض الشديدة دون التحدث إلى طبيبك. تقلل حاصرات H2 ومثبطات مضخة البروتون كمية الحمض التي تنتجها المعدة. إذا لم تزل الأعراض بالأدوية بدون وصفة فتحدث مع طبيبك. يُنظر في الجراحة إذا لم تتحسن الأعراض بتغيير نمط الحياة والأدوية. لا يقدم هذا التطبيق جرعات أو نصائح دوائية.'),
 ('diag', 'NIDDK-M', 'Seeing a doctor',
  'مراجعة الطبيب',
  'A doctor diagnoses reflux and GERD by reviewing your symptoms and medical history. If symptoms do not improve with lifestyle changes and medicines, you may need medical tests. A food log can be something to show your doctor, but it does not diagnose anything.',
  'يشخّص الطبيب الارتجاع ومرض GERD بمراجعة أعراضك وتاريخك الطبي. إذا لم تتحسن الأعراض بتغيير نمط الحياة والأدوية فقد تحتاج إلى فحوصات طبية. يمكن أن يكون سجل الطعام شيئاً تريه لطبيبك، لكنه لا يشخّص شيئاً.'),
 ('app', 'APP', 'How this app works',
  'كيف يعمل هذا التطبيق',
  'The food list uses the seven groups NIDDK names. The example foods inside each group are our own and are only examples: triggers differ from person to person. The log and the pattern finder only count what you enter on your own device. A higher symptom rate for a food in your own log is not proof that it causes symptoms.',
  'تستخدم قائمة الأطعمة المجموعات السبع التي يذكرها NIDDK. أمثلة الأطعمة داخل كل مجموعة من عندنا وهي أمثلة فقط: تختلف المحفزات من شخص إلى آخر. يعدّ السجل وكاشف الأنماط ما تدخله أنت على جهازك فقط. ارتفاع نسبة الأعراض لطعام ما في سجلك لا يثبت أنه سبب الأعراض.'),
]
json.dump([dict(id=i, src=s, title=dict(en=te, ar=ta), body=dict(en=be, ar=ba)) for i,s,te,ta,be,ba in G],
          open('assets/reflux/guide.json','w',encoding='utf8'), ensure_ascii=False, indent=1)

# ---- strings.dart: keep generic keys from the template, add this app's.
src = open('lib/l10n/strings.dart', encoding='utf8').read()
KEEP = 'tabMore all cancel save logDelete logClear srcLabel proSupport paywallRestore language about getPro proUnavailable sources'.split()
lines = src.split('\n')
head = lines[:lines.index("  static const Map<String, Map<String, String>> _v = {")+1]
kept = []
for l in lines:
    m = re.match(r"    '(\w+)':", l)
    if m and m.group(1) in KEEP: kept.append(l)
assert len(kept) == len(KEEP), (len(kept), len(KEEP))
def q(s): return "'" + s.replace('\\','\\\\').replace("'", "\\'").replace('$','\\$') + "'"
N = {
 'appTitle': ('Acid Reflux Diet Tracker','متتبع حمية الارتجاع الحمضي'),
 'tabFoods': ('Foods','الأطعمة'), 'tabLog': ('Log','السجل'), 'tabPatterns': ('Patterns','الأنماط'), 'tabTiming': ('Timing','التوقيت'),
 'foodsTitle': ('Foods and drinks','الأطعمة والمشروبات'),
 'foodsIntro': ('NIDDK names seven groups of foods and drinks commonly linked to GERD symptoms. The examples in each group are ours. Triggers differ from person to person, and neither NIDDK nor this app lists foods that are safe.',
                'يذكر NIDDK سبع مجموعات من الأطعمة والمشروبات المرتبطة عادة بأعراض GERD. الأمثلة في كل مجموعة من عندنا. تختلف المحفزات من شخص لآخر، ولا يذكر NIDDK ولا هذا التطبيق أطعمة آمنة.'),
 'cat_acidic': ('Acidic foods','أطعمة حمضية'), 'cat_alcohol': ('Alcoholic drinks','مشروبات كحولية'), 'cat_chocolate': ('Chocolate','شوكولاتة'),
 'cat_caffeine': ('Coffee and caffeine','قهوة وكافيين'), 'cat_highfat': ('High-fat foods','أطعمة عالية الدهون'), 'cat_mint': ('Mint','نعناع'), 'cat_spicy': ('Spicy foods','أطعمة حارة'),
 'foodNote': ('Commonly linked, individual triggers vary. Not a list of foods to avoid.','مرتبط عادة بالأعراض، والمحفزات تختلف من شخص لآخر. ليست قائمة بما يجب تجنبه.'),
 'logTitle': ('Food and symptom log','سجل الطعام والأعراض'),
 'logEmpty': ('Nothing logged yet. Add what you ate or drank and how you felt afterwards.','لا شيء مسجل بعد. أضف ما أكلته أو شربته وكيف شعرت بعده.'),
 'logAdd': ('Add entry','إضافة'), 'logWhat': ('What did you eat or drink?','ماذا أكلت أو شربت؟'),
 'logFree': ('Other food or drink (optional)','طعام أو مشروب آخر (اختياري)'), 'logSymptom': ('Symptoms afterwards','الأعراض بعد ذلك'),
 'sev0': ('None','لا شيء'), 'sev1': ('Mild','خفيفة'), 'sev2': ('Moderate','متوسطة'), 'sev3': ('Severe','شديدة'),
 'errLog': ('Pick at least one food or drink, or type one.','اختر طعاماً أو مشروباً واحداً على الأقل، أو اكتبه.'),
 'logNote': ('Stored on this device only.','محفوظ على هذا الجهاز فقط.'),
 'patTitle': ('Patterns in your log','الأنماط في سجلك'),
 'patIntro': ('Counts from your own entries only. A higher rate is not proof that a food causes symptoms.','أعداد من إدخالاتك فقط. ارتفاع النسبة لا يثبت أن الطعام سبب الأعراض.'),
 'patEmpty': ('Not enough entries yet. An item needs at least 3 entries to show here.','لا توجد إدخالات كافية. يحتاج العنصر إلى 3 إدخالات على الأقل ليظهر هنا.'),
 'patGroups': ('By group','حسب المجموعة'), 'patFoods': ('By food or drink','حسب الطعام أو المشروب'),
 'patRate': ('with symptoms','مع أعراض'), 'patOf': ('of','من'),
 'patTotal': ('Entries in your log','الإدخالات في سجلك'),
 'timeTitle': ('Meal timing','توقيت الوجبات'),
 'timeIntro': ('NIDDK: if you have symptoms at night or when lying down, eating meals at least 3 hours before you lie down or go to bed may improve symptoms.',
               'يذكر NIDDK: إذا كانت لديك أعراض ليلاً أو عند الاستلقاء، فقد يحسّنها تناول الوجبات قبل الاستلقاء أو النوم بثلاث ساعات على الأقل.'),
 'timeLast': ('I finish my last meal at','أنهي آخر وجبة في'), 'timeEarliest': ('Earliest time to lie down','أبكر وقت للاستلقاء'),
 'timeBed': ('I go to bed at','أنام في'), 'timeLatest': ('Finish the last meal by','أنهِ آخر وجبة قبل'),
 'timeNextDay': ('next day','اليوم التالي'), 'timeSet': ('Set time','حدد الوقت'),
 'timeNote': ('The main NIDDK GERD page says 2 to 3 hours; the diet page says at least 3 hours. This app uses 3. Your doctor may advise something different.',
              'تذكر صفحة NIDDK الرئيسية ساعتين إلى ثلاث، وتقول صفحة الغذاء ثلاث ساعات على الأقل. يستخدم التطبيق ثلاثاً. قد ينصحك طبيبك بغير ذلك.'),
 'bedTitle': ('Night habits from NIDDK','عادات الليل من NIDDK'),
 'bedBody': ('Elevate your head 6 to 8 inches (about 15 to 20 cm) with a foam wedge or extra pillows under your head and upper back. Quit smoking if you smoke. Talk with your doctor first.',
             'ارفع رأسك من 6 إلى 8 بوصات (نحو 15 إلى 20 سم) بوسادة إسفنجية مائلة أو وسائد إضافية تحت رأسك وأعلى ظهرك. أقلع عن التدخين إن كنت مدخناً. تحدث مع طبيبك أولاً.'),
 'src_NIDDK-M': ('NIDDK, NIH: Acid Reflux (GER & GERD) in Adults (niddk.nih.gov/health-information/digestive-diseases/acid-reflux-ger-gerd-adults)','NIDDK، المعاهد الوطنية للصحة: الارتجاع الحمضي (GER وGERD) عند البالغين (niddk.nih.gov/health-information/digestive-diseases/acid-reflux-ger-gerd-adults)'),
 'src_NIDDK-E': ('NIDDK, NIH: Eating, Diet, & Nutrition for GER & GERD (niddk.nih.gov/health-information/digestive-diseases/acid-reflux-ger-gerd-adults/eating-diet-nutrition)','NIDDK، المعاهد الوطنية للصحة: الأكل والحمية والتغذية في GER وGERD (niddk.nih.gov/health-information/digestive-diseases/acid-reflux-ger-gerd-adults/eating-diet-nutrition)'),
 'src_NIDDK-T': ('NIDDK, NIH: Treatment for GER & GERD (niddk.nih.gov/health-information/digestive-diseases/acid-reflux-ger-gerd-adults/treatment)','NIDDK، المعاهد الوطنية للصحة: علاج GER وGERD (niddk.nih.gov/health-information/digestive-diseases/acid-reflux-ger-gerd-adults/treatment)'),
 'src_APP': ('This app: example foods and how the tools work','هذا التطبيق: أمثلة الأطعمة وطريقة عمل الأدوات'),
 'aboutBody': ('A food and symptom log for people who get acid reflux: the seven food groups NIDDK links to GERD symptoms with 45 example foods and drinks, a log, a pattern finder that counts your own entries, a meal-timing calculator and a short guide. English and Arabic.',
               'سجل للطعام والأعراض لمن يعانون من الارتجاع الحمضي: المجموعات السبع التي يربطها NIDDK بأعراض GERD مع 45 طعاماً ومشروباً كأمثلة، وسجل، وكاشف أنماط يعدّ إدخالاتك، وحاسبة توقيت الوجبات، ودليل قصير. بالعربية والإنجليزية.'),
 'sourcesBody': ('Food groups, meal timing and lifestyle points come from NIDDK (NIH) pages, in our own words. Example foods are ours. Details are in the guide.',
                 'مجموعات الأطعمة وتوقيت الوجبات ونقاط نمط الحياة من صفحات NIDDK (المعاهد الوطنية للصحة)، بصياغتنا. أمثلة الأطعمة من عندنا. التفاصيل في الدليل.'),
 'medicalNote': ('Not medical advice. Check with your doctor before you change your diet or medicines. Seek medical care for symptoms that are severe or do not go away. This app does not diagnose or treat any condition.',
                 'ليس نصيحة طبية. استشر طبيبك قبل تغيير نظامك الغذائي أو أدويتك. اطلب الرعاية الطبية إذا كانت الأعراض شديدة أو لا تزول. لا يشخّص هذا التطبيق أي حالة ولا يعالجها.'),
 'proFeature1': ('Full food and symptom log','سجل كامل للطعام والأعراض'),
 'proFeature2': ('Supports new foods and features','يدعم أطعمة وميزات جديدة'),
 'guideTitle': ('Reflux guide','دليل الارتجاع'),
 'proTitle': ('Reflux Tracker Pro','النسخة الاحترافية'),
 'logFreeNote': ('Free: your latest 14 entries. Pro keeps the full log.','المجاني: آخر 14 إدخالاً. النسخة الاحترافية تحتفظ بالسجل كاملاً.'),
 'privacy': ('All data stays on your device. No account, no sign-up. Your food and symptom log is never sent anywhere.','كل بياناتك تبقى على جهازك. بلا حساب ولا تسجيل. لا يُرسل سجل طعامك وأعراضك إلى أي مكان.'),
 'openGuide': ('Reflux guide and sources','دليل الارتجاع والمصادر'),
}
assert len(foods) == 45, len(foods)
new = [f"    {q(k)}: {{'en': {q(v[0])}, 'ar': {q(v[1])}}}," for k,v in N.items()]
tail = ['  };','}','']
open('lib/l10n/strings.dart','w',encoding='utf8').write('\n'.join(head+kept+new+tail))
print(len(foods),'foods', len(G),'guide', len(kept)+len(new),'keys')
