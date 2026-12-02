# mic-guard: manter o microfone interno do MacBook como entrada ao conectar fones Bluetooth

## Problem Statement

Toda vez que conecto um fone Bluetooth ao MacBook Pro (AirPods Pro, AirPods Max ou qualquer outro), o macOS passa a usar o microfone do fone como entrada padrão. Eu quero ouvir pelo fone, mas falar pelo microfone interno do MacBook Pro. Hoje preciso trocar a entrada manualmente a cada conexão, e quando esqueço, as chamadas e gravações saem com o microfone do fone.

## Solution

Um pequeno serviço em segundo plano, iniciado automaticamente no login, que percebe quando um fone Bluetooth acabou de conectar e virou a entrada padrão, e devolve a entrada padrão do sistema para o microfone interno do MacBook Pro. A saída de áudio continua no fone. Se depois da conexão eu escolher de propósito o microfone do fone, essa escolha é respeitada. Cada troca feita pelo serviço fica registrada em um arquivo de log, sem notificações na tela.

## User Stories

1. Como usuário de MacBook Pro, quero que, ao conectar meu AirPods Pro, a entrada padrão volte para o microfone interno, para não precisar trocar manualmente.
2. Como usuário de MacBook Pro, quero que, ao conectar meu AirPods Max, a entrada padrão volte para o microfone interno, para que minhas chamadas usem o microfone do Mac.
3. Como usuário, quero que a regra valha para qualquer fone Bluetooth, e não só para modelos específicos, para não precisar configurar cada fone novo.
4. Como usuário, quero que a saída de áudio continue no fone conectado, para continuar ouvindo por ele.
5. Como usuário, quero que a troca aconteça sozinha logo após a conexão, para não perceber atraso no início de uma chamada.
6. Como usuário, quero que, se depois da conexão eu escolher manualmente o microfone do fone na Central de Controle, o serviço não desfaça minha escolha, para poder usar o microfone do fone quando eu quiser.
7. Como usuário, quero que trocas manuais de entrada feitas a qualquer momento depois da conexão sejam respeitadas, para manter o controle do meu áudio.
8. Como usuário que usa o AirPods também no iPhone, quero que a reconexão automática do AirPods ao Mac seja tratada como uma nova conexão, para que a entrada volte ao microfone interno também nesse caso.
9. Como usuário, quero que, se eu ligar ou reiniciar o Mac com o fone já conectado e definido como entrada, o serviço troque para o microfone interno uma vez ao iniciar, para que o comportamento seja o mesmo de uma conexão nova.
10. Como usuário de microfone USB, quero que o serviço não mexa na entrada quando eu escolher um microfone USB, para usar equipamentos externos sem interferência.
11. Como usuário de BlackHole, quero que o serviço não mexa na entrada quando eu escolher uma entrada virtual, para que minhas rotas de áudio continuem funcionando.
12. Como usuário do Microsoft Teams, quero que a entrada virtual do Teams não seja afetada, para não quebrar as chamadas no Teams.
13. Como usuário que trabalha com a tampa fechada e monitor externo, quero que o serviço não faça nada quando o microfone interno não estiver disponível, para não ficar sem entrada nenhuma.
14. Como usuário, quero que o serviço altere só a entrada padrão do macOS, e não as configurações de microfone dentro de apps como Teams, Zoom ou Meet, para que essas escolhas continuem sob meu controle.
15. Como usuário, quero que o serviço inicie sozinho no login, para não precisar abrir nada.
16. Como usuário, quero que o serviço volte a rodar se for encerrado inesperadamente, para que a regra continue valendo.
17. Como usuário, quero que o serviço não consuma CPU enquanto nada acontece, para não afetar a bateria.
18. Como usuário, quero que cada troca automática gere uma linha de log com horário, dispositivo anterior e novo, para entender o que aconteceu caso algo pareça errado.
19. Como usuário, quero que o serviço não mostre notificações, para não ser interrompido.
20. Como usuário, quero que o serviço não dependa de apps de terceiros nem de pacotes externos, para não instalar nada além dele.
21. Como usuário, quero poder desativar o serviço descarregando o agente de inicialização, para voltar ao comportamento padrão do macOS quando quiser.
22. Como mantenedor, quero que a regra de decisão tenha testes automatizados que não dependam de hardware, para poder alterar a regra com segurança.
23. Como mantenedor, quero poder ajustar a janela de tempo entre "dispositivo apareceu" e "virou entrada padrão", para corrigir casos em que o AirPods Max demora a se tornar a entrada.

## Implementation Decisions

- O projeto é um Swift Package independente, fora de qualquer repositório existente, com três alvos: uma biblioteca com a regra de decisão, um executável que integra com o CoreAudio, e um alvo de testes.
- A integração com o sistema usa apenas o CoreAudio, que já vem no macOS. Não há dependências externas nem Homebrew.
- O serviço é orientado a eventos. Ele escuta mudanças na lista de dispositivos de áudio e mudanças na entrada padrão, sem polling.
- **Regra de decisão (módulo profundo, função pura).** Ela recebe eventos e devolve uma ação: trocar a entrada padrão para o microfone interno, ou não fazer nada. Interface conceitual:
  - Eventos: dispositivo apareceu (identificador, tipo de transporte, instante); entrada padrão mudou (identificador, tipo de transporte, instante); serviço iniciou (entrada padrão atual e seu transporte).
  - Contexto: se o microfone interno está disponível.
  - Saída: trocar para o interno, ou nada.
  - A regra guarda internamente os dispositivos Bluetooth que apareceram recentemente.
- Regras da decisão:
  - Só dispositivos com transporte Bluetooth disparam a troca.
  - A troca acontece só quando um dispositivo Bluetooth que apareceu há até 5 segundos se torna a entrada padrão. A janela é configurável, e 5 segundos é o valor padrão.
  - Mudanças de entrada padrão fora dessa janela são tratadas como manuais e ignoradas.
  - Na inicialização do serviço, se a entrada padrão atual for Bluetooth, a troca acontece uma vez.
  - Se o microfone interno não estiver disponível (tampa fechada), nada é feito.
  - Os eventos são processados em ordem. Se a entrada padrão mudar antes do evento de dispositivo novo chegar, a regra precisa cobrir isso, aceitando também a ordem inversa dentro da mesma janela.
- **Adaptador CoreAudio (módulo raso).** Ele traduz os callbacks do CoreAudio em eventos para a regra e executa a ação de trocar a entrada padrão para o dispositivo de transporte "built-in" com canais de entrada. Ele não decide nada.
- A saída padrão de áudio nunca é alterada.
- O log é um arquivo de texto com uma linha por troca automática (horário, entrada anterior e nova). Não há notificações.
- O serviço é iniciado por um LaunchAgent do usuário, com início no login e reinício automático se o processo terminar.
- O código não tem comentários, por regra do usuário.

## Testing Decisions

- Um bom teste verifica só o comportamento externo da regra de decisão: dada uma sequência de eventos com instantes, qual ação é produzida. Os testes não inspecionam o estado interno.
- Há um único seam de teste, que é a regra de decisão. Ela é testada com eventos simulados, sem CoreAudio e sem fone.
- Casos a cobrir:
  - Bluetooth aparece e vira a entrada dentro da janela: troca.
  - Bluetooth aparece e vira a entrada depois da janela: nada.
  - Ordem inversa dos eventos dentro da janela: troca.
  - Troca manual para um Bluetooth já conectado há tempo: nada.
  - Dispositivo USB ou virtual vira a entrada: nada.
  - Inicialização com Bluetooth como entrada: troca uma vez.
  - Inicialização com microfone interno como entrada: nada.
  - Microfone interno indisponível: nada.
  - Reconexão do mesmo fone (sai e aparece de novo): troca de novo.
- O adaptador CoreAudio e o LaunchAgent são verificados manualmente: desconectar e reconectar o AirPods Pro e o AirPods Max, conferir a entrada padrão atual e o log.
- Não há testes anteriores no codebase. O projeto é novo e usa o framework de testes padrão do Swift Package.

## Out of Scope

- Escolha de microfone dentro de apps (Teams, Zoom, Meet, navegador).
- Qualquer alteração da saída de áudio.
- Interface gráfica, ícone na barra de menus ou notificações.
- Regras por fone específico ou lista de exceções.
- Uso de microfone USB ou externo como alternativa quando o interno está indisponível.
- Distribuição para outros usuários, assinatura de código ou notarização.

## Further Notes

- Ambiente: macOS 27.2.1, Apple Silicon, Swift 6.4.
- Dispositivos presentes hoje: AirPods Max (Bluetooth), MacBook Pro Microphone (built-in), BlackHole 16ch (virtual), Microsoft Teams Audio (virtual).
- Incerteza: o AirPods Max às vezes demora para virar a entrada padrão depois de conectar. Se 5 segundos não bastarem no teste manual, aumentar a janela.
- Para desativar, basta descarregar e remover o LaunchAgent.
