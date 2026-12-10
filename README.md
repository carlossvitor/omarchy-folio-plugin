# Folio original como plugin do Omarchy

Este projeto porta a **página original** do Folio, suas cinco visões (Words, Orbit, Dial, Numeral e Plate) e a linha superior original para o `omarchy-shell`. Não inicia uma segunda instância do Quickshell. A linha superior usa as palavras e a disposição do Folio; Wi-Fi, Bluetooth, áudio, tela e bateria abrem os painéis nativos do Omarchy.

Na extremidade direita da linha superior ficam volume, Wi-Fi e bateria. O primeiro clique em Wi-Fi abre a rede; outro clique, com esse painel aberto, troca para Bluetooth. O primeiro clique em bateria abre a energia; outro clique, com esse painel aberto, troca para tela. Um clique fora fecha o painel, e o próximo clique no mesmo rótulo começa novamente pelo painel principal. Todos são os painéis nativos do Omarchy.

## Instalação limpa no G14

```bash
omarchy theme install https://github.com/carlossvitor/omarchy-folio-theme.git
if [[ -d ~/.config/omarchy/plugins/carlos.folio-original/.git ]]; then
    omarchy plugin update carlos.folio-original --yes
else
    omarchy plugin add https://github.com/carlossvitor/omarchy-folio-plugin.git --yes
fi
bash ~/.config/omarchy/plugins/carlos.folio-original/activate.sh
```

O passo de ativação decodifica os shaders originais, prepara as fontes Departure Mono e Newsreader fornecidas com o plugin e instala o hook `theme-set.d/90-folio-bar`. Ele desativa o serviço Folio anterior e guarda uma cópia da barra vazia, dos hooks antigos e do script que podia reativá-los em `~/.local/state/folio-omarchy/legacy-bar.*`. Quando o tema ativo é `folio`, o hook usa a barra Folio. Ao escolher outro tema, volta à barra padrão do Omarchy. A página também só é desenhada enquanto `folio` estiver selecionado.

As visões e a exibição da barra foram testadas no G14. Para atualizar uma instalação existente e retirar a integração antiga, rode:

```bash
omarchy plugin update carlos.folio-original --yes &&
  bash ~/.config/omarchy/plugins/carlos.folio-original/activate.sh &&
  omarchy restart shell
```

O rodapé do Folio mostra cidade, data e hora. Para definir a cidade na primeira ativação, execute `FOLIO_CITY="Sua cidade" bash ~/.config/omarchy/plugins/carlos.folio-original/activate.sh`. O rodapé lê `place` ou `city` do `who.json` na pasta do plugin. O controle **QUIET** usa o mesmo modo silencioso do Omarchy.

No rodapé, clique na cidade para abrir o painel de clima, na data para abrir o calendário e na hora para abrir o relógio mundial Elsewhen. Os painéis são os da versão do Omarchy instalada e abrem acima do rodapé. O painel de clima usa a localização configurada no próprio Omarchy.

Os indicadores nativos de Stay Awake, Night Light, lembretes e gravação de tela ficam à esquerda do bloco da música quando ela está tocando, antes de "playing" e do título. Quando a música para, voltam para a esquerda dos ícones do tray. Passe o mouse pelo espaço dos indicadores para revelar os desligados. Clique em um ícone para usar a mesma ação da barra padrão do Omarchy. O rodapé mantém apenas cidade, data, hora, MISSED e QUIET.

O segundo clique em bateria abre Screen, com a seção **GPU MODE**: Integrated, Hybrid e Smart. Ela lê o modo atual com `cardwire get` e muda o modo com `cardwire set`. A seção usa uma cópia do painel Screen do Omarchy Quattro, sob a licença MIT original em `screen/LICENSE.omarchy`.

Ao executar `activate.sh`, a instalação também substitui atalhos antigos do G14 que apontam diretamente para `amdgpu_bl1` por `omarchy-brightness-display`, guardando um backup em `~/.local/state/folio-omarchy/backups/`. Se esses atalhos antigos não existirem, os arquivos de atalhos não são alterados.

## Fundo e janelas

A visão selecionada, Orbit, Dial, Numeral, Plate ou Words, continua desenhada nos espaços livres entre as janelas. A área sob cada janela fica preta para que os pontos não apareçam através das janelas transparentes; a faixa acima do rodapé, o topo e as laterais também escurecem gradualmente quando há janelas abertas. Em Words, a letra sincronizada acompanha a música mesmo com janelas abertas. Com o tema Folio ativo, a janela em foco permanece opaca e as outras usam 72% de opacidade. O plugin salva os valores anteriores do Hyprland por sessão e os restaura ao trocar de tema. A alteração é aplicada quando o serviço do plugin lê a mudança de tema ou inicia após o login.

Ao lado de **QUIET**, clique em **MISSED** para consultar até dez notificações recentes do histórico local do Omarchy, incluindo as recebidas durante o modo silencioso.
Clique em uma notificação da lista para reabri-la como cartão, com as ações que o Omarchy ainda consegue oferecer. Essa opção usa a cópia do serviço preparada por `activate.sh`.

A ativação prepara uma cópia local do serviço de notificações da versão do Omarchy instalada. Essa cópia usa o canto inferior direito no tema Folio e a posição padrão nos outros temas. Execute `activate.sh` novamente depois de atualizar o Omarchy para atualizar a cópia. Para voltar ao serviço de notificações fornecido com o Omarchy, rode `omarchy plugin enable omarchy.notifications` e reinicie o shell.

Com **QUIET** desligado, os avisos que chegam aparecem acima do rodapé. O clique no cartão usa a ação padrão oferecida pelo aplicativo ou o comportamento de foco do Omarchy.

Se a barra não carregar, restaure a barra com `omarchy bar use omarchy.bar` e consulte `qs log -p "$OMARCHY_PATH/shell" --tail 100 --no-color`.

Para trocar de visão após ativar:

```bash
omarchy-shell carlos.folio-original show orbit
omarchy-shell carlos.folio-original show words
```

`omarchy theme install` instala apenas temas visuais. Ele não instala plugins; por isso, as visões interativas usam `omarchy plugin add`.
