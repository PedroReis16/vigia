import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A build de release carrega `production.env` (ver `main.dart`), mas no CI o
/// `build_apk` sobrescreve esse arquivo com o secret `MOBILE_PRODUCTION_ENV`
/// antes de compilar. Por isso o arquivo versionado é só o fallback/default:
/// ele precisa declarar todas as chaves e trazer preenchidos os valores que
/// não vêm do secret. O `KEYCLOAK_URL` pode ficar vazio aqui — quem garante
/// que o APK final não sai sem ele (o que vira "Erro ao fazer login" ao tocar
/// em Entrar) é a validação do arquivo já hidratado em `mobile-release.yml`,
/// não este teste, que roda no checkout sem acesso ao secret.
void main() {
  test('production.env declara as chaves de release com os defaults', () {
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
        env.containsKey(key),
        isTrue,
        reason: '$key precisa estar declarado em production.env',
      );
    }

    // Defaults que não vêm do secret precisam sair preenchidos do repo.
    for (final key in [
      'API_URL',
      'STREAM_BASE_URL',
      'KEYCLOAK_REALM',
      'KEYCLOAK_CLIENT_ID',
    ]) {
      expect(
        env[key],
        isNotEmpty,
        reason: '$key vazio em production.env quebra a build instalada',
      );
    }

    // Se um dia o KEYCLOAK_URL for preenchido no repo, só o issuer público
    // HTTPS serve: é o `iss` que a API aceita (Keycloak:ValidIssuer) e a base
    // de authorize/token do app. Vazio é válido aqui (vem do secret no CI).
    final keycloakUrl = env['KEYCLOAK_URL'] ?? '';
    if (keycloakUrl.isNotEmpty) {
      expect(keycloakUrl, startsWith('https://'));
    }
  });
}
