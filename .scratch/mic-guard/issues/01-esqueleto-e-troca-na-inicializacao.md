# 01: Esqueleto + troca na inicialização

**What to build:** O Swift Package do mic-guard com três alvos: a biblioteca com a regra de decisão, o executável que integra com o CoreAudio e os testes. Ao rodar o executável manualmente com um fone Bluetooth (AirPods Pro ou AirPods Max) definido como entrada padrão, a entrada padrão do macOS passa para o microfone interno do MacBook Pro, a saída continua no fone, e a troca é registrada no arquivo de log. Se o microfone interno não estiver disponível (tampa fechada), nada é feito. Consulte a SPEC.md na raiz do projeto.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] O Swift Package compila e tem alvos separados para a regra, o executável e os testes
- [ ] A regra de decisão é uma função pura, sem dependência de CoreAudio
- [ ] Na inicialização com entrada padrão Bluetooth e microfone interno disponível, a regra decide trocar para o interno
- [ ] Na inicialização com entrada padrão interna, USB ou virtual, a regra decide não fazer nada
- [ ] Com o microfone interno indisponível, a regra decide não fazer nada
- [ ] Testes automatizados cobrem os três casos acima, verificando só a ação produzida
- [ ] O adaptador CoreAudio identifica o transporte dos dispositivos e encontra o dispositivo built-in com canais de entrada
- [ ] Executado manualmente com o AirPods como entrada, o executável troca a entrada padrão para o microfone interno e não altera a saída
- [ ] Cada troca gera uma linha no log com horário, entrada anterior e entrada nova
- [ ] Nenhuma notificação é exibida
- [ ] O código não tem comentários
