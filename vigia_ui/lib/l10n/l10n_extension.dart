import 'package:cupertino_ui/cupertino_ui.dart' as cupertino_ui;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:vigia_ui/l10n/app_localizations.dart';

/// Delegates de localização do app.
///
/// Montados aqui, e não em `AppLocalizations.localizationsDelegates`, porque
/// `app_localizations.dart` é gerado: a regeneração (checkout limpo no CI,
/// `flutter gen-l10n`, SDK cujo template ainda usa `flutter_localizations`)
/// devolve os delegates legados Material/Cupertino, que o `MaterialApp` do
/// `material_ui` não reconhece — locale `pt` fica sem suporte e o teste da
/// `AuthPage` falha. Estes delegates vêm sempre dos pacotes novos.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      material_ui.GlobalMaterialLocalizations.delegate,
      cupertino_ui.GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ];

extension AppLocalizationsX on BuildContext {
  AppLocalizations get translations => AppLocalizations.of(this);
}
