# mic-guard

Mantém o microfone interno do MacBook Pro como entrada de áudio padrão quando um fone Bluetooth conecta.

## O problema

Toda vez que um fone Bluetooth conecta ao Mac (AirPods Pro, AirPods Max ou qualquer outro), o macOS passa a usar o microfone do fone como entrada padrão. Na prática isso significa:

- chamadas e gravações saem com o microfone do fone, geralmente pior que o do MacBook;
- quando o microfone do fone está em uso, o Bluetooth troca para o perfil de chamada e a qualidade do som que você ouve cai;
- o macOS não tem uma configuração para "nunca usar o microfone do fone", então é preciso trocar à mão a cada conexão.

## A solução

O mic-guard é um pequeno serviço em segundo plano. Ele percebe quando um fone Bluetooth **acabou de conectar** e devolve a entrada padrão para o microfone interno. A saída de áudio continua no fone.

- É orientado a eventos (CoreAudio): não faz polling e fica em 0% de CPU enquanto nada acontece.
- Não tem dependências: só Swift e os frameworks do macOS.
- Inicia no login via LaunchAgent e é reiniciado automaticamente se o processo terminar.

## Como a regra funciona

A troca acontece quando um dispositivo **Bluetooth** aparece e vira a entrada padrão com até **5 segundos** de diferença. O macOS às vezes dispara esses dois eventos em ordem invertida, e a regra aceita as duas ordens.

| Situação | O que o mic-guard faz |
| --- | --- |
| Fone Bluetooth conecta e vira a entrada | Troca para o microfone interno |
| O mesmo fone desconecta e reconecta | Troca de novo |
| Você escolhe o microfone do fone na Central de Controle, com o fone já conectado | Respeita a escolha |
| Microfone USB ou entrada virtual (BlackHole, Microsoft Teams Audio) | Não mexe |
| Tampa fechada (microfone interno indisponível) | Não mexe |
| Login com o fone já conectado como entrada | Troca uma vez |
| O processo reinicia no meio da sessão | Não desfaz a sua escolha |

A regra de decisão é uma função pura (`MicGuardCore`), testada sem hardware. O executável (`mic-guard`) só traduz os eventos do CoreAudio para a regra e aplica a troca.

## Requisitos

- macOS 14 ou superior
- Xcode ou Command Line Tools com Swift 6

## Instalação

```bash
swift build -c release
```

```bash
mkdir -p ~/.local/bin && install -m 755 .build/release/mic-guard ~/.local/bin/mic-guard
```

```bash
sed "s|__HOME__|$HOME|g" launchd/local.mic-guard.plist > ~/Library/LaunchAgents/local.mic-guard.plist
```

```bash
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.mic-guard.plist
```

## Atualização

Recompile e reinstale o executável como na instalação, depois reinicie o agente:

```bash
launchctl kickstart -k gui/$(id -u)/local.mic-guard
```

## Configuração

A janela padrão é de 5 segundos. Para mudar, adicione o número de segundos como segundo item de `ProgramArguments` no plist instalado e recarregue o agente, porque o `kickstart` não relê o plist. Valores inválidos, zero ou negativos voltam para 5.

```bash
launchctl bootout gui/$(id -u)/local.mic-guard
```

```bash
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.mic-guard.plist
```

## Desinstalação

```bash
launchctl bootout gui/$(id -u)/local.mic-guard
```

```bash
rm ~/Library/LaunchAgents/local.mic-guard.plist ~/.local/bin/mic-guard
```

## Logs

- Trocas: `~/Library/Logs/mic-guard.log`, uma linha por troca, com horário, entrada anterior e entrada nova
- Erros: `~/Library/Logs/mic-guard.err.log`

É normal ver duas ou três linhas por conexão: logo depois da troca, o macOS às vezes volta sozinho para o fone, e o mic-guard troca de novo.

## Testes

```bash
scripts/test.sh
```

Os testes automatizados cobrem a regra de decisão: Bluetooth dentro e fora da janela, as duas ordens de eventos, escolha manual, USB e entradas virtuais, reconexão, inicialização e microfone interno indisponível.

Foi verificado manualmente num MacBook Pro com AirPods Pro e AirPods Max:

- reconexão dos dois fones troca a entrada para o microfone interno e mantém a saída no fone;
- escolha manual pela Central de Controle é respeitada;
- reconexão com a tampa fechada não troca, e com a tampa aberta troca (confirmado pelo log, por eliminação);
- o processo volta sozinho depois de encerrado, sem desfazer uma escolha manual.

## Desenvolvimento

| Script | O que faz |
| --- | --- |
| `scripts/test.sh` | Roda `swift test` e mostra só falhas, erros e o resumo |
| `scripts/check-comments.sh` | Falha se houver comentários `//` no código Swift |
| `scripts/smoke.sh` | Roda o executável, troca a entrada de verdade pelo CoreAudio e falha se o processo cair ou registrar erro de runtime |
| `scripts/recorder.swift` | Mostra os eventos brutos do CoreAudio: dispositivos, entrada e saída padrão, estado de cada dispositivo |
| `scripts/audio-input.swift` | Lê e troca a entrada padrão; usado pelo smoke test |

O pre-commit roda `check-comments.sh` e `test.sh`. Para ativar:

```bash
git config core.hooksPath .githooks
```

O CI no GitHub Actions roda as mesmas duas checagens a cada push.

## Limitações

- Vale só a entrada padrão do macOS. Apps que escolhem o microfone nas próprias configurações (Teams, Zoom, Meet) precisam estar em "padrão do sistema".
- Escolher na Central de Controle um fone que ainda não está conectado faz o Mac conectá-lo, e isso conta como conexão.
- O comportamento depois de logout e login ainda não foi testado manualmente.

## Documentação do projeto

- `SPEC.md`: especificação com problema, histórias de usuário e decisões
- `.scratch/mic-guard/issues/`: os tickets em que a implementação foi dividida
