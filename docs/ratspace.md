# Guia do Ratspace

O [Ratspace](https://ratspace.io/) é um tmux que também abre apps gráficos: terminais e programas como o Firefox
ficam lado a lado, numa **sessão** que continua rodando quando você sai dela.

Instalado e configurado em `home/cli/ratspace.nix`, no desktop e no laptop. Os atalhos usam `Alt`, e não o `Super` do padrão:
dentro do niri e do Umbriel, o `Super` é deles. Vale também no TTY.

## Como funciona

| Palavra | O que é |
|---|---|
| **Sessão** | o "desktop" que roda por trás, com seus programas. Tem um nome, como `work` |
| **Visor** | a janela (ou o TTY) que mostra a sessão. Pode fechar e abrir de novo |
| **Painel** | um terminal ou app dentro da sessão |
| **Aba** | um grupo de painéis |
| **Space** | um quadro livre com todos os painéis, para arrastar e dar zoom |
| **Componente** | uma ferramenta pronta do Ratspace: arquivos, diff, sessões, remotos... |

O que ele vira depende de onde você roda `ratspace`:

- **no Ghostty, dentro do niri:** uma janela comum;
- **num TTY** (`Ctrl+Alt+F2`): o desktop inteiro, em tela cheia;
- **com `--headless`:** só a sessão, sem mostrar nada, para conectar de outro lugar.

## No niri e no Umbriel

| Atalho | O que faz |
|---|---|
| `Super+O` | abre a sessão `work` no LG |
| `Super+Shift+O` | abre a sessão `lateral` no AOC |

As duas abrem maximizadas e são separadas: um painel não passa de uma para a outra. No notebook, abrem na tela dele.
Fechar a janela (`Super+Q`) só desconecta; o mesmo atalho traz tudo de volta. Uma sessão aparece em um lugar por vez:
se estiver aberta no TTY, desconecte lá primeiro.

`Super+C` e `Super+V` não funcionam dentro do Ratspace: use `Ctrl+Alt+C` e `Ctrl+Alt+V`.

## Monitores no TTY

No TTY o Ratspace usa um monitor só e não gira a tela. O patch `pkgs/ratspace.patch` faz ele escolher o LG (`DP-3`,
a 144 Hz); sem o LG ligado, vale o primeiro que ele achar. O AOC fica sem uso.

Dá para deixar o niri ou o Umbriel aberto em outro TTY. Enquanto o Ratspace está na tela, janelas de abrir/salvar arquivo
e apps abertos pelo sistema vão para ele; ao trocar de TTY ou sair, voltam para o niri ou Umbriel.

## Primeiros 5 minutos

1. Vá para um TTY com `Ctrl+Alt+F2` e faça login. Para voltar ao niri, use `Ctrl+Alt+F1` (ou o número em que ele estiver).
2. Rode `ratspace open work`. Isso cria a sessão `work`, ou volta para ela se já existir, e ocupa a tela toda.
3. Se aparecer a tela inicial, aperte `Enter` para abrir um terminal.
4. `Alt+N` abre outro terminal ao lado. `Alt+H` e `Alt+L` trocam de painel.
5. Rode `firefox` num terminal: ele ocupa aquele painel. `Alt+Shift+Enter` alterna entre o Firefox e o terminal.
6. `Alt+Shift+D` desconecta: você volta ao TTY, e tudo continua rodando.
7. `ratspace attach work` volta para onde você estava.

## Atalhos essenciais

### Painéis

| Atalho | O que faz |
|---|---|
| `Alt+N` ou `Alt+Enter` | novo terminal na pasta atual |
| `Alt+Shift+N` | novo terminal na home |
| `Alt+H` / `Alt+L`, ou `Alt+setas` | troca de painel |
| `Alt+Shift+Enter` | alterna entre o app e o terminal dele |
| `Alt+W` | fecha o app |
| `Alt+Q` | fecha o painel |
| `Alt+Z` | tela cheia |
| `Alt+F` | painel flutuante |
| `Alt+M` / `Alt+R` | mover / redimensionar com as setas; `Enter` termina |
| `Alt+\` | muda a organização: dividido, principal, grade, rolagem |

### Abas

| Atalho | O que faz |
|---|---|
| `Alt+T` | nova aba |
| `Alt+1` a `Alt+0` | vai para a aba 1 a 10 |
| `Alt+[` / `Alt+]` | aba anterior / próxima |
| `Alt+Shift+1` a `Alt+Shift+0` | leva o painel para a aba |
| `Alt+X` | fecha a aba |

### Space e ferramentas

| Atalho | O que faz |
|---|---|
| `Alt+Space` | entra e sai do Space |
| `Alt+Ctrl+=` / `Alt+Ctrl+-` | zoom no Space |
| `Alt+O` | arruma os painéis no Space |
| `Alt+C` | lista de componentes |
| `Alt+Y` | histórico de cópias |
| `Alt+.` | emojis |

### Terminal e sessão

| Atalho | O que faz |
|---|---|
| `Ctrl+Alt+C` / `Ctrl+Alt+V` | copiar / colar |
| `Ctrl+Shift+Space` | navega pelo histórico com teclas do vi; `i` volta |
| `Alt+=` / `Alt+-` | tamanho da fonte |
| `Alt+Shift+D` | **desconecta** e deixa tudo rodando |
| `Alt+Shift+L` | bloqueia a tela |

## Comandos essenciais

| Comando | O que faz |
|---|---|
| `ratspace open work` | cria a sessão `work` ou volta para ela |
| `ratspace open work --headless` | cria sem abrir o visor |
| `ratspace attach work` | conecta numa sessão que está rodando |
| `ratspace attach --tui work` | mostra a sessão dentro do próprio terminal |
| `ratspace detach work` | desconecta |
| `ratspace session list` | sessões rodando |
| `ratspace session saved` | layouts salvos |
| `ratspace session stop work` | **encerra** a sessão e os programas; guarda o layout |
| `ratspace --help` | todos os comandos; `ratspace help <comando>` detalha um |

Controlar a sessão por comando (útil em scripts):

```sh
ratspace -s work run --label build -- cargo build   # roda num painel novo
ratspace -s work wait build                         # espera terminar
ratspace -s work capture -b build                   # lê o que apareceu na tela
```

## Usar o desktop pelo notebook

O desktop precisa estar ligado, acordado e com o Ratspace instalado. O notebook também.

**1. Crie a sessão no desktop** (ou por SSH, com `ssh desktop`):

```sh
ratspace open work --headless
```

**2. No notebook, abra o Ratspace** no TTY (`Ctrl+Alt+F2`, faça login):

```sh
ratspace
```

**3. Abra um terminal dentro dele e conecte:**

```sh
ratspace attach desktop:work
```

Você vê a sessão do desktop, com os apps gráficos. Eles rodam no desktop; o notebook só mostra.
`desktop` é o nome do SSH em `home/cli/tools.nix`, que passa pelo Tailscale e por isso também vale fora de casa.
O login por SSH não pode pedir senha: se `ssh desktop` pedir a da chave, entre uma vez antes.

`Alt+Shift+D` volta para a sessão do notebook.

**Só alguns painéis:** `Alt+C` → **Remotes** mostra as máquinas. `Enter` lista as sessões, `i` traz um painel para a sua
sessão e `a` abre o desktop remoto inteiro.

**Só com SSH,** sem Ratspace no notebook: `ssh desktop` e depois `ratspace attach work`. Serve para terminais;
apps gráficos viram blocos coloridos, e os atalhos são os mesmos.

## O que é bom saber

- **Ele não mostra as janelas do niri.** Só aparece o que foi aberto dentro da sessão do Ratspace.
- **Sair não encerra nada.** `Alt+Shift+D` e fechar a janela só desconectam. Para encerrar de propósito, use
  `ratspace session stop work`.
- **Reiniciar o PC encerra os programas.** `ratspace open work` refaz abas, painéis e pastas, com terminais novos.
- **Ele bloqueia a tela após 5 minutos parado.** Para mudar, use `ratspace config`, em Desktop → Screen lock.
- **Não há isolamento.** Os programas têm as mesmas permissões que você; só pareie aparelhos seus.
- **Wi-Fi, Bluetooth e mixer** (`Alt+Shift+W`, `B` e `V`) não abrem: precisam de `impala`, `bluetui` e `wiremix`, que não estão instalados.
- **Brilho:** no TTY, as teclas usam o `light`, que também não está instalado.

## Configurar

As opções ficam em `home/cli/ratspace.nix`, que gera o `~/.config/ratspace/ratspace.toml`. Por isso o `ratspace config` não
consegue salvar: use-o para experimentar e copie o que gostar para o flake. Depois do `nrs`, `ratspace -s work reload`
aplica numa sessão aberta.

Atualizar: `nix flake update ratspace` e `nrs`. Ele é compilado do código-fonte, o que leva alguns minutos.

## Documentação oficial

[Início](https://ratspace.io/docs/) · [Atalhos](https://ratspace.io/docs/key-bindings.html) ·
[Sessões](https://ratspace.io/docs/sessions.html) · [Remotos](https://ratspace.io/docs/remotes.html) ·
[Componentes](https://ratspace.io/docs/components.html) · [Configuração](https://ratspace.io/docs/configuration.html)
