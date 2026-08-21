/// A language shown in the app/translation language pickers.
///
/// [code] is a display identifier, not necessarily a real supported app
/// locale — only `en`/`ar` currently drive an actual UI-locale switch (see
/// `LocaleProvider`); the rest are selectable/saved preferences only.
class DisplayLanguage {
  const DisplayLanguage(this.code, this.name);

  final String code;
  final String name;
}

const List<DisplayLanguage> kDisplayLanguages = [
  DisplayLanguage('en-GB', 'English (UK)'),
  DisplayLanguage('en-US', 'English (US)'),
  DisplayLanguage('bn', 'Bengali'),
  DisplayLanguage('et', 'Eesti'),
  DisplayLanguage('da', 'Dansk'),
  DisplayLanguage('sv', 'Svenska'),
  DisplayLanguage('no', 'Norsk'),
  DisplayLanguage('fi', 'Suomi'),
  DisplayLanguage('en', 'English'),
  DisplayLanguage('de', 'Deutsch'),
  DisplayLanguage('fr', 'Français'),
  DisplayLanguage('es', 'Español'),
  DisplayLanguage('it', 'Italiano'),
  DisplayLanguage('pt', 'Português'),
  DisplayLanguage('nl', 'Nederlands'),
  DisplayLanguage('ru', 'Русский'),
  DisplayLanguage('zh', '中文'),
  DisplayLanguage('ja', '日本語'),
  DisplayLanguage('ar', 'العربية'),
];
