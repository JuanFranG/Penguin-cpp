# Liberation 2.1.5 para el modo Windows

Licencia SIL OFL 1.1 ([LICENSE](LICENSE), [AUTHORS](AUTHORS)). Solo las ve Wine; no se instalan en el sistema.

- `*.ttf`: Mono, Sans y Serif sin modificar, del paquete `fonts-liberation` 1:2.1.5-3 de Ubuntu. Las usa `graphics.h`, para que el texto se vea igual en macOS y Linux.
- `windows-names/`: las mismas familias renombradas como Arial, Courier New y Times New Roman, con sus medidas. Son copias exactas de las que ya lleva el entorno Wine de macOS (script de renombrado en sus fuentes); aquí sirven para el paquete Linux. No son fuentes de Microsoft.

SHA-256:

```
395fa5ab8d40c8eba390ced528744ea75a7f69aabf3e68b6f925ca0e39a27370  LiberationMono-Regular.ttf
4659bc0c58c5028dd488ec928d41d9265db43d9b669fc14ca8b0832daca7b144  LiberationSans-Regular.ttf
705903ae1382f0150f115d6f10a30f5b2f3d6ade649c474afe6366c39174fb65  LiberationSerif-Regular.ttf
3bd96cd7ced6459ca642a7c75c7b56a50a2aa741c7f53f6b0b245fba826da88a  windows-names/arial.ttf
e2e13e13b55f65c309e97e91a645ef0c1e134ab73fff35ea7ade2a34d79c1296  windows-names/arialbd.ttf
447f5e92736534d94d54cef7e70f90ff3f60ad1f4f73a888a9648c5d9a42a6f6  windows-names/arialbi.ttf
e89029eb0f74ce79b2db1c96fedd00582de35db302771b557a4826cab5e210c8  windows-names/ariali.ttf
bccfc4b3808cbeb8f6d3458d841d1f2e4680b143b428cbb3312bb3e6c88bea18  windows-names/cour.ttf
52e37403153c362757fba563e47a8c7dedff7beffa51e0fb96e4db41b444c92c  windows-names/courbd.ttf
ed84d8fcfdc0912cc1ac175270418194f1008dc5c1aa74a712dc819741a27c45  windows-names/courbi.ttf
6ee8c785c749ba467dbc2390fae7faef3a0d748f9445db44ab37c29f1bb17331  windows-names/couri.ttf
472416af7cd7bf760759fcbb287783b933b1fb29dda81c1730de132c9201ec6b  windows-names/times.ttf
a1689e94dfa615e9db978aed7a79cba72caf68ee4c604baa58b32cf6598e817b  windows-names/timesbd.ttf
ec690c18e78f33376e1786c085fcedcba0963ed9fd91880cb9b4b64bc6e153d2  windows-names/timesbi.ttf
0c010cc125f64bc07c876e065fde9022b8ea33bb82e974b8c8c5651285b8b3f3  windows-names/timesi.ttf
```
