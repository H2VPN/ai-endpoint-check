# ai-endpoint-check

Лёгкая кроссплатформенная CLI-утилита на чистом Bash (`curl` + `dig`/`python3`) для диагностики проблем с доступом к нейросетям и AI API: **Google Gemini**, **Google AI Studio**, **Anthropic Claude / Claude Code**, **ChatGPT / OpenAI API**, **Cursor**, **Grok** и **Perplexity**.

## Что проверяет за 5 секунд

1. **Внешний IPv4 и утечку IPv6** — частая причина, когда браузер показывает европейский IPv4, а Google/Anthropic всё равно видят старый регион по IPv6.
2. **DNS-заглушки (`0.0.0.0` / `127.0.0.1`)** — если DNS-резолвер отдаёт sinkhole-адрес для `gemini.google.com` или `claude.ai`.
3. **HTTP-статус и коды региона (`403` / `451`)** — отличает гео-блокировку/WAF от сетевого таймаута или ошибки TLS.
4. **TTFB (время первого байта)** — помогает увидеть медленные или перегруженные маршруты.

## Быстрый запуск (macOS / Linux / WSL / Git Bash)

```bash
curl -fsSL https://raw.githubusercontent.com/H2VPN/ai-endpoint-check/main/ai-endpoint-check.sh | bash
```

Или локально:

```bash
git clone https://github.com/H2VPN/ai-endpoint-check.git
cd ai-endpoint-check
chmod +x ai-endpoint-check.sh
./ai-endpoint-check.sh
```

## Как расшифровать результат

| Статус | Что означает | Что делать |
| :--- | :--- | :--- |
| `DNS_SINKHOLE` (`0.0.0.0`) | Резолвер подменяет IP-адрес нулём | Переключить системный DNS на туннельный / включить TUN-режим |
| `GEO_BLOCKED_451` / `WAF_OR_GEO_403` | Выходной IP помечен как неподдерживаемый регион или перегруженный датацентр | Сменить выходную локацию на чистый европейский IP (подробнее: [Разбор Gemini 403/451](https://h2corp.org/gemini-nedostupen/), [Разбор Claude 403](https://h2corp.org/claude-nedostupen/)) |
| `TIMEOUT_OR_TLS_ERR` | Обрыв TLS или нет маршрута из терминала | Включить системный TUN-режим (актуально для Claude Code, Cursor, Codex — см. [гайд](https://h2corp.org/claude-code-cursor-vpn/)) |
| `OK` (`200`/`301`/`302`/`404` на корне API) | TLS-соединение и маршрут до API исправны | Если в приложении ошибка остаётся — очистите кэш/перезапустите приложение |

## Полезные гайды

- База знаний и инструкции: [H2VPN/h2vpn-docs](https://github.com/H2VPN/h2vpn-docs)
- Готовое решение с чистыми европейскими локациями, TUN-режимом и оплатой СБП/картами РФ (3 дня бесплатно): [h2corp.org](https://h2corp.org/)

## Лицензия

MIT License
