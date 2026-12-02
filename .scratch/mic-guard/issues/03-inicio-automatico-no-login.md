# 03: Início automático no login

**What to build:** O mic-guard roda sozinho a partir do login, sem abrir nada, e volta a rodar se o processo terminar. Depois de reiniciar a sessão e conectar um fone Bluetooth, a entrada padrão volta para o microfone interno. Existe um jeito simples de desativar e voltar ao comportamento padrão do macOS. Consulte a SPEC.md na raiz do projeto.

**Blocked by:** 02 (Detecção da conexão em tempo real)

**Status:** ready-for-agent

- [ ] Existe um build de release do executável instalado num local fixo do usuário
- [ ] Um LaunchAgent do usuário inicia o executável no login
- [ ] O LaunchAgent reinicia o processo se ele terminar
- [ ] Teste manual: após encerrar o processo, ele volta a rodar sozinho
- [ ] Teste manual: depois de fazer logout e login com o AirPods já conectado como entrada, a entrada passa para o interno
- [ ] Teste manual: conectar o fone depois do login troca a entrada para o interno
- [ ] Estão documentados os comandos para descarregar e remover o LaunchAgent
- [ ] Nenhum arquivo de configuração ou script contém comentários
