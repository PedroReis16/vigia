import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A build de release carrega `production.env` (ver `main.dart`). Com
/// `KEYCLOAK_URL` vazio o app nem abre a tela do Keycloak e só mostra o
/// snackbar genérico de erro de login — regressão que já chegou ao APK
/// instalado. Este teste trava o arquivo versionado; a pipeline valida o
/// arquivo final de novo após hidratar o secret.
void main() {
  test('production.env traz API, stream e Keycloak preenchidos', () {
    final file = File('production.env');
    expect(
      file.existsSync(),
      isTrue,
      reason: 'production.env deve existir na raiz do pacote',
    );

    final env = <String, String>{};
    for (final line in file.readAsLinesSync()) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final separator = trimmed.indexOf('=');
      if (separator <= 0) continue;
      env[trimmed.substring(0, separator).trim()] = trimmed
          .substring(separator + 1)
          .trim();
    }

    for (final key in [
      'API_URL',
      'STREAM_BASE_URL',
      'KEYCLOAK_URL',
      'KEYCLOAK_REALM',
      'KEYCLOAK_CLIENT_ID',
    ]) {
      expect(
        env[key],
        isNotEmpty,
        reason: '$key vazio em production.env quebra a build instalada',
      );
    }

    // Só o issuer público HTTPS serve: é o `iss` que a API aceita
    // (Keycloak:ValidIssuer) e a base de authorize/token do app.
    expect(env['KEYCLOAK_URL'], startsWith('https://'));
  });
}
