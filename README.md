# Folio original como plugin do Omarchy

Este projeto porta a **página original** do Folio, suas cinco visões (Words, Orbit, Dial, Numeral e Plate) e a linha superior original para o `omarchy-shell`. Não inicia uma segunda instância do Quickshell. A linha superior usa as palavras e a disposição do Folio; Wi-Fi, Bluetooth, áudio, tela e bateria abrem os painéis nativos do Omarchy.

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

O passo de ativação decodifica os shaders originais, desliga o serviço Folio anterior e instala o hook `theme-set.d/90-folio-bar`. Quando o tema ativo é `folio`, o hook usa a barra Folio; ao escolher outro tema, volta à barra padrão do Omarchy. A página também só é desenhada enquanto `folio` estiver selecionado.

As visões e a exibição da barra foram testadas no G14. Para atualizar os painéis em uma instalação existente, rode `omarchy plugin update carlos.folio-original --yes` e `omarchy restart shell`. Se a barra não carregar, restaure a barra com `omarchy bar use omarchy.bar` e consulte `qs log -p "$OMARCHY_PATH/shell" --tail 100 --no-color`.

Para trocar de visão após ativar:

```bash
omarchy-shell carlos.folio-original show orbit
omarchy-shell carlos.folio-original show words
```

`omarchy theme install` instala apenas temas visuais. Ele não instala plugins; por isso, as visões interativas usam `omarchy plugin add`.
