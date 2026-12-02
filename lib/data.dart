/// A single "being" (הוויה) in its feminine and masculine forms.
/// The order of this list is the order shown in the selection grid
/// (right-to-left, three per row) and on the final image.
class Being {
  final String f; // נקבה
  final String m; // זכר
  const Being(this.f, this.m);
  String text(bool female) => female ? f : m;
}

const beings = <Being>[
  Being('נושמת', 'נושם'),
  Being('אוהבת', 'אוהב'),
  Being('אותנטית', 'אותנטי'),
  Being('אמיצה', 'אמיץ'),
  Being('בהירה', 'בהיר'),
  Being('בטוחה', 'בטוח'),
  Being('חומלת', 'חומל'),
  Being('ישירה', 'ישיר'),
  Being('ישרה', 'ישר'),
  Being('מודה', 'מודה'),
  Being('מוקירה', 'מוקיר'),
  Being('מכבדת', 'מכבד'),
  Being('מכילה', 'מכיל'),
  Being('ממוקדת', 'ממוקד'),
  Being('מצחיקה', 'מצחיק'),
  Being('מקבלת', 'מקבל'),
  Being('מתחשבת', 'מתחשב'),
  Being('מתעניינת', 'מתעניין'),
  Being('נדיבה', 'נדיב'),
  Being('נהנית', 'נהנה'),
  Being('נועזת', 'נועז'),
  Being('נינוחה', 'נינוח'),
  Being('נעימה', 'נעים'),
  Being('ערנית', 'ערני'),
  Being('פשוטה', 'פשוט'),
  Being('פתוחה', 'פתוח'),
  Being('צנועה', 'צנוע'),
  Being('קלילה', 'קליל'),
  Being('קשובה', 'קשוב'),
  Being('רגועה', 'רגוע'),
  Being('רגישה', 'רגיש'),
  Being('שמחה', 'שמח'),
  Being('שקטה', 'שקט'),
];

const maxBeings = 5;
