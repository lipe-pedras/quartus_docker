# Quartus Prime Lite 18.1 — em Docker

🇺🇸 [English version](README.md)

Rode o **Intel Quartus Prime Lite 18.1** (software de projeto de FPGA) dentro do Docker —
com interface gráfica, simulador e gravador USB — sem instalar nada na sua máquina além
do Docker.

## O que está incluído

- **Quartus Prime Lite** — síntese, place & route, análise de tempo e o Programmer
- **Todas as famílias de dispositivos** — Arria II, Cyclone IV / V / 10 LP, MAX V / 10
- **ModelSim-Intel FPGA Starter Edition** — simulador HDL (funciona com o NativeLink)
- **Acesso ao USB-Blaster** — grave uma placa real via USB
- **Pasta `projects/` compartilhada** — seus arquivos ficam no host

## Requisitos

- **Linux** com ambiente gráfico **X11** (a interface é exibida via X11; XWayland funciona)
- **Docker** (o BuildKit é ativado automaticamente pelo script de build)
- Máquina **x86-64** (o ModelSim de 32 bits não roda em ARM)
- **~30 GB** livres em disco para a imagem instalada
- O **instalador do Quartus** (`Quartus-lite-18.1.0.625-linux.tar`, ~6.6 GB). Ele não vem
  neste repositório — baixe do
  [arquivo do Quartus 18.1 da Intel](https://www.altera.com/downloads/fpga-development-tools/quartus-prime-lite-edition-design-software-version-18-1-linux).

## Como usar

**1. Construa a imagem (uma vez só):**

```bash
./build.sh                       # instalador ao lado do script
./build.sh /caminho/installer.tar  # ou aponte para onde você baixou
```

A primeira construção é demorada (instalação de ~30 GB). As próximas são rápidas.

**2. Rode o Quartus:**

```bash
./run.sh                  # abre a interface gráfica
./run.sh shell            # abre um terminal no lugar
./run.sh /caminho/projects  # usa uma pasta de projetos diferente
```

Seus projetos ficam em **`./projects`** (montada em `/root/projects` no container) e são
salvos no host. O `run.sh` configura a interface gráfica (X11), o acesso ao USB-Blaster e
a montagem da pasta de projetos para você. Conecte sua placa **antes** de rodar, se quiser
gravá-la.

## O que a imagem Docker faz

O Dockerfile transforma um Ubuntu 18.04 limpo em um host funcional do Quartus:

- instala as bibliotecas gráficas X11 e as bibliotecas de 32 bits que o ModelSim precisa
- recoloca a **`libpng12`** (removida no Ubuntu 18.04, mas ainda exigida pelo ModelSim)
- roda o instalador automático do Quartus (Quartus + todos os dispositivos + ModelSim)
- corrige o script de inicialização **`vco`** quebrado do ModelSim
- compila o **FreeType 2.4.12** (32 bits) para o ModelSim e o NativeLink não travarem
- ajusta o ambiente para que `quartus` e `vsim` simplesmente funcionem

O resultado é a imagem `quartus-lite:18.1`.

## Observações

O Quartus Prime Lite é gratuito e não precisa de licença para os dispositivos suportados.
Este é um wrapper de conveniência não oficial; o Quartus, o ModelSim e o instalador
pertencem à Intel e seguem os termos de licença da Intel.

Encontrou um bug ou precisa de ajuda? Abra uma issue no GitHub descrevendo o
problema e seu ambiente (SO, versão do Docker, etc).
</content>
