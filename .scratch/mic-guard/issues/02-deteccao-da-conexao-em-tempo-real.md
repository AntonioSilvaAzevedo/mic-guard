# 02: Detecção da conexão em tempo real

**What to build:** Com o executável rodando, desconectar e reconectar um fone Bluetooth faz a entrada padrão voltar para o microfone interno logo após a conexão. Trocas manuais de entrada feitas depois da conexão são respeitadas, e dispositivos USB e virtuais nunca disparam a troca. O serviço é orientado a eventos, sem polling. Consulte a SPEC.md na raiz do projeto.

**Blocked by:** 01 (Esqueleto + troca na inicialização)

**Status:** ready-for-agent

- [ ] O adaptador escuta mudanças na lista de dispositivos e na entrada padrão e as entrega à regra como eventos com instante
- [ ] Um Bluetooth que aparece e vira a entrada em até 5 s produz a troca
- [ ] A ordem inversa (a entrada muda antes do evento de dispositivo novo) dentro da janela também produz a troca
- [ ] Um Bluetooth que vira a entrada depois da janela não produz a troca
- [ ] A troca manual para um Bluetooth conectado há mais tempo não produz a troca
- [ ] Um dispositivo USB ou virtual (BlackHole, Microsoft Teams Audio) que vira a entrada não produz a troca
- [ ] A reconexão do mesmo fone (ele sai e aparece de novo) produz a troca de novo
- [ ] A janela de tempo é configurável, com 5 s como padrão
- [ ] Testes automatizados cobrem todos os casos acima
- [ ] O processo fica ocioso, sem uso de CPU, quando não há eventos
- [ ] Teste manual: reconectar o AirPods Pro e o AirPods Max troca a entrada para o interno, e o log registra cada troca
- [ ] Teste manual: escolher o microfone do AirPods na Central de Controle depois da conexão mantém essa escolha
- [ ] O código não tem comentários
