# Folio original como plugin do Omarchy

Este projeto porta a **página original** do Folio, suas cinco visões (Words, Orbit, Dial, Numeral e Plate) e a linha superior original para o `omarchy-shell`. Não inicia uma segunda instância do Quickshell. A linha superior usa as palavras e a disposição do Folio; Wi-Fi, Bluetooth, áudio, tela e bateria abrem os painéis nativos do Omarchy.

Na extremidade direita da linha superior, a ordem é Bluetooth, tela, volume, Wi-Fi e bateria. Bluetooth e tela usam ícones pequenos e discretos no lugar dos rótulos; o Bluetooth recebe um pequeno X no canto quando o adaptador está desligado. Os ícones continuam abrindo os painéis nativos ao clicar.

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
