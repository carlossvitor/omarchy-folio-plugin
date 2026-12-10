# Folio original como plugin do Omarchy

Este projeto porta a **página original** do Folio e suas cinco visões (Words, Orbit, Dial, Numeral e Plate) para um plugin de serviço do `omarchy-shell`. Os componentes visuais vêm do código Folio já usado no G14; os adaptadores de janelas usam Hyprland. Não inicia uma segunda instância do Quickshell. A barra e os painéis de Wi-Fi, bateria, áudio e tela permanecem nativos do Omarchy.

## Instalação experimental

```bash
omarchy plugin add https://github.com/carlossvitor/omarchy-folio-plugin.git --yes
bash ~/.config/omarchy/plugins/carlos.folio-original/activate.sh
```

O passo de ativação decodifica os shaders originais, desliga o serviço Folio anterior, restaura a barra do Omarchy e ativa o plugin.

**Ainda não foi testado no G14.** Os arquivos passaram por revisão estática, mas a execução do QML e a ordem das camadas da tela precisam ser verificadas na máquina. A interface do Omarchy pode mudar entre versões.

Para trocar de visão após ativar:

```bash
omarchy-shell carlos.folio-original show orbit
omarchy-shell carlos.folio-original show words
```

`omarchy theme install` instala apenas temas visuais. Ele não instala plugins; por isso, as visões interativas usam `omarchy plugin add`.
