# mic-guard

Mantém o microfone interno do MacBook Pro como entrada padrão quando um fone Bluetooth conecta. Veja a `SPEC.md`.

## Testes

```bash
swift test
```

## Instalar ou atualizar

```bash
swift build -c release
```

```bash
install -m 755 .build/release/mic-guard ~/.local/bin/mic-guard
```

```bash
launchctl bootout gui/$(id -u)/local.mic-guard; launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.mic-guard.plist
```

O LaunchAgent fica em `~/Library/LaunchAgents/local.mic-guard.plist`, inicia no login e reinicia o processo se ele terminar. A janela padrão é de 5 s; para mudar, adicione o número de segundos como segundo item de `ProgramArguments`.

## Desativar

```bash
launchctl bootout gui/$(id -u)/local.mic-guard
```

```bash
rm ~/Library/LaunchAgents/local.mic-guard.plist ~/.local/bin/mic-guard
```

## Logs

- Trocas: `~/Library/Logs/mic-guard.log`
- Erros: `~/Library/Logs/mic-guard.err.log`
