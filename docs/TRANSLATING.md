# Translating the resident app

The app can be shown in English, Malayalam, Tamil, Hindi and Telugu, the same languages as Pavio Communities.
English is the source. A message a language has not translated is shown in English, never left blank.

## Where things are

| What | Where |
| --- | --- |
| Every message, in English | `lib/l10n/app_en.arb` |
| A language's translations | `lib/l10n/app_ml.arb`, `app_ta.arb`, `app_hi.arb`, `app_te.arb` |
| The list of languages, which are reviewed, and the saved choice | `lib/l10n/app_language.dart` |
| `context.l10n` and `activeStrings` | `lib/l10n/l10n.dart` |
| The language picker | `lib/widgets/pavio_language_picker.dart` |
| Generated code (do not edit) | `lib/l10n/gen/` |

## Adding the text of a screen

1. Add the message to `app_en.arb` with a key that says where it is used (`leaseTitle`). Words that change are
   `{name}`, declared under `@leaseTitle` > `placeholders`. Use ICU plurals:
   `{count, plural, one{1 bill} other{{count} bills}}`.
2. Add it to the other four `.arb` files. A test fails until all four have it.
3. `flutter gen-l10n` (also run by `flutter pub get`), then use `context.l10n.leaseTitle`.
4. Put the screen in its area's `*_language_test.dart`, which shows it in Malayalam and fails on leftover English.

`dart run tool/l10n_lint.dart` finds words written straight into a screen; CI runs it. A line that really must keep
its literal ends with `// l10n-ok`.

Do not build a sentence from pieces: word order differs between languages. Never translate a value that is sent to
the server, stored or compared in code. Do not keep translated text in a field or a cache: keep the code and
translate when building, so a change of language shows at once. Format dates with `core/date_utils.dart`.

## Reviewing a language

**The translations are drafts.** No native reader has checked them, so each language is marked "draft" in the
picker and is never chosen just because the phone is set to it. A person who picks it sees it, with the mark.

To sign a language off, have a reviewer read the whole `.arb` file against the screens, apply their changes
keeping every `{name}`, then set `reviewed: true` for it in `lib/l10n/app_language.dart`.

## Still English

- The terms of service and privacy policy. A draft translation could mislead people about their rights; they
  need a translation someone qualified has checked.
- Messages the services send, and push notifications, emails and WhatsApp messages, which come from the server.
- Text a person typed: names, notes.
- The iPhone camera permission line (`NSCameraUsageDescription`), which needs per-language files in the Xcode
  project.
- The language choice is kept on the phone; it does not follow the person to another phone.
