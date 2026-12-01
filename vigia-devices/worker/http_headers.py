"""Headers comuns das chamadas HTTP do worker para a API."""

from __future__ import annotations

# A API pública passa pela Cloudflare, que bloqueia o User-Agent padrão do urllib
# ("Python-urllib/x.y") com 403 / "error code: 1010". Todo request do worker usa este.
USER_AGENT = "vigia-devices/1.0"


def api_headers(content_type: str) -> dict[str, str]:
    return {"Content-Type": content_type, "User-Agent": USER_AGENT}
