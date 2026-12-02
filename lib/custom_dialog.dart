import 'package:flutter/material.dart';
import 'data.dart';
import 'screens.dart';
import 'theme.dart';

/// Result of the "other being" dialog.
/// `null` = cancelled, `remove == true` = delete the entry, otherwise [text].
typedef CustomResult = ({bool remove, String? text});

/// Asks the user to type a being that is not in the list.
Future<CustomResult?> showCustomBeingDialog(BuildContext context, {String? initial}) {
  final controller = TextEditingController(text: initial);
  return showDialog<CustomResult>(
    context: context,
    builder: (ctx) {
      void submit() {
        final t = cleanCustom(controller.text);
        if (t == null) {
          // Empty text: removes an existing entry, otherwise just closes.
          Navigator.pop<CustomResult>(ctx, initial != null ? (remove: true, text: null) : null);
        } else {
          Navigator.pop<CustomResult>(ctx, (remove: false, text: t));
        }
      }

      return Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('הוויה אחרת', style: ts(24, w: 800)),
                const SizedBox(height: 6),
                Text('כתבו הוויה שאינה ברשימה. היא תוצג בדיוק כפי שהוקלדה.',
                    style: ts(16, height: 1.5)),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  autofocus: true,
                  maxLength: maxCustomLength,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => submit(),
                  style: ts(20),
                  decoration: InputDecoration(
                    hintText: 'למשל: סבלנית',
                    hintStyle: ts(20, color: C.ink.withOpacity(0.4)),
                    filled: true,
                    fillColor: C.bg,
                    counterStyle: ts(13, color: C.ink.withOpacity(0.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                PillButton(label: 'אישור', onTap: submit, height: 56),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (initial != null)
                      TextButton(
                        onPressed: () =>
                            Navigator.pop<CustomResult>(ctx, (remove: true, text: null)),
                        child: Text('הסרה', style: ts(17, w: 600, color: C.orangeDark)),
                      ),
                    TextButton(
                      onPressed: () => Navigator.pop<CustomResult>(ctx),
                      child: Text('ביטול', style: ts(17, w: 600)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
