# Herrcht Client — Linux Bundle

## Instalação

Extrai e instala em `/opt/herrcht-client` (removendo qualquer instalação anterior do Herrcht Client):

```bash
chmod +x install.sh uninstall.sh
sudo ./install.sh

```

Após instalar:

* Binário/link: `/usr/local/bin/herrcht_client` -> `/opt/herrcht-client/herrcht_client`
* Atalho de menu: `/usr/share/applications/io.github.herrcht.herrcht_client.desktop`
* Ícones: `/usr/share/icons/hicolor/<size>x<size>/apps/herrcht_client.png`

## Desinstalação

```bash
sudo ./uninstall.sh

```