import 'package:flutter/material.dart';

class LanguageSelector extends StatelessWidget {
  final void Function(Locale) onLocaleChanged;
  const LanguageSelector({super.key, required this.onLocaleChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButton<Locale>(
      value: Localizations.localeOf(context),
      items: const [
        DropdownMenuItem(value: Locale('en', ''), child: Text('English')),
        DropdownMenuItem(value: Locale('hi', ''), child: Text('हिन्दी')),
        DropdownMenuItem(value: Locale('es', ''), child: Text('Español')),
      ],
      onChanged: (locale) {
        if (locale != null) onLocaleChanged(locale);
      },
    );
  }
}

