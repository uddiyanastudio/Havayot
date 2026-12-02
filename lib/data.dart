/// A single "being" (הוויה) in its feminine and masculine forms.
///
/// The order of this list is the order shown in the selection grid
/// (right-to-left, three per row) and on the final image.
///
/// [id] is a stable identifier that is saved on the device. Never change or
/// reuse an id: new beings get a new, higher id wherever they are placed.
class Being {
  final int id;
  final String f; // נקבה
  final String m; // זכר
  const Being(this.id, this.f, this.m);
  String text(bool female) => female ? f : m;
}

const beings = <Being>[
  Being(0, 'נושמת', 'נושם'),
  Being(1, 'אוהבת', 'אוהב'),
  Being(2, 'אותנטית', 'אותנטי'),
  Being(3, 'אמיצה', 'אמיץ'),
  Being(4, 'בהירה', 'בהיר'),
  Being(5, 'בטוחה', 'בטוח'),
  Being(6, 'חומלת', 'חומל'),
  Being(7, 'ישירה', 'ישיר'),
  Being(8, 'ישרה', 'ישר'),
  Being(9, 'מודה', 'מודה'),
  Being(10, 'מוקירה', 'מוקיר'),
  Being(11, 'מכבדת', 'מכבד'),
  Being(12, 'מכילה', 'מכיל'),
  Being(13, 'ממוקדת', 'ממוקד'),
  Being(14, 'מצחיקה', 'מצחיק'),
  Being(15, 'מקבלת', 'מקבל'),
  Being(16, 'מתחשבת', 'מתחשב'),
  Being(17, 'מתעניינת', 'מתעניין'),
  Being(18, 'נדיבה', 'נדיב'),
  Being(19, 'נהנית', 'נהנה'),
  Being(33, 'נוכחת', 'נוכח'), // added in V1.1
  Being(20, 'נועזת', 'נועז'),
  Being(21, 'נינוחה', 'נינוח'),
  Being(22, 'נעימה', 'נעים'),
  Being(23, 'ערנית', 'ערני'),
  Being(24, 'פשוטה', 'פשוט'),
  Being(25, 'פתוחה', 'פתוח'),
  Being(26, 'צנועה', 'צנוע'),
  Being(27, 'קלילה', 'קליל'),
  Being(28, 'קשובה', 'קשוב'),
  Being(29, 'רגועה', 'רגוע'),
  Being(30, 'רגישה', 'רגיש'),
  Being(31, 'שמחה', 'שמח'),
  Being(32, 'שקטה', 'שקט'),
];

final Set<int> validBeingIds = {for (final b in beings) b.id};

const maxBeings = 5;

/// Longest free-text being the user may enter.
const maxCustomLength = 16;

/// Cleans user text: trims and collapses whitespace. Returns null if empty.
String? cleanCustom(String? raw) {
  if (raw == null) return null;
  final t = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (t.isEmpty) return null;
  return t.length > maxCustomLength ? t.substring(0, maxCustomLength) : t;
}
