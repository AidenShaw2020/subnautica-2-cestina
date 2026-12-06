# Čeština pro Subnauticu 2

Bezplatný fanouškovský překlad rozhraní, dialogů a databanky pro **Steam a Xbox / PC Game Pass, sestavení 141370**. Čeština se ve hře vybírá jako samostatný jazyk. Překlad vychází z anglického originálu a navazuje na zavedené české názvosloví ze Subnauticy a Below Zero.

**[Stáhnout češtinu pro sestavení 141370](https://github.com/AidenShaw2020/subnautica-2-cestina/releases/tag/v141370.2)**

## Instalace

1. Ukončete hru a rozbalte **Subnautica2-Cestina-141370.zip** ze sekce **Assets** u vydání. V ZIPu je i návod INSTALACE.txt.
2. Stáhněte a rozbalte [repak 0.2.3 (ZIP s repak.exe)](https://github.com/trumank/repak/releases/download/v0.2.3/repak_cli-x86_64-pc-windows-msvc.zip). Při prvním čtení herního archivu může repak potřebovat připojení k internetu, aby si stáhl dekodér Oodle.
3. Na Steamu otevřete **Vlastnosti → Nainstalované soubory → Procházet**. V aplikaci Xbox otevřete umístění souborů hry. Najděte složku obsahující Subnautica2.exe, version.json a podsložku Subnautica2. V PowerShellu otevřete rozbalenou složku češtiny a spusťte instalátor s vlastními cestami.

   ~~~powershell
   powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Instalace.ps1 -CestaHry 'D:\XboxGames\Subnautica 2\Content' -Repak 'D:\Nastroje\repak.exe'
   ~~~

4. Spusťte hru. V nabídce **Nastavení → Jazyk** vyberte **Čeština** a stiskněte **Použít**.

Instalátor čte jazyková data ze stávající instalace a přidá tři součásti modu. Pokud narazí na existující součást lokalizace, ohlásí její cestu a skončí před přepsáním.

Pokud je instalační skript po stažení blokovaný, můžete po jeho kontrole použít volbu **Odblokovat** ve vlastnostech souboru Instalace.ps1.

## Odinstalace

Ukončete hru. Pokud byly následující součásti přidány tímto modem, odstraňte je ze složky se souborem Subnautica2.exe.

- `Subnautica2/Content/Paks/Subnautica2-Cestina_99_P.pak`
- `Subnautica2/Content/Localization/Game/cs`
- `Subnautica2/Content/Internationalization`

## Kompatibilita a hlášení chyb

Vydání podporuje sestavení 141370 na Steamu a PC Game Passu. Kompatibilita s konzolemi a novějšími sestaveními zatím nebyla ověřena. Při hlášení chyby uveďte verzi hry, kde se text objevil a pokud možno přiložte snímek obrazovky. [Nahlásit chybu](https://github.com/AidenShaw2020/subnautica-2-cestina/issues/new)

Pokud hra při spuštění hlásí `Failed to open descriptor file …/Subnautica2.uproject`, spusťte ji nejprve z aplikace Xbox nebo ze Steamu podle toho, kde je nainstalovaná. Kvůli testu dočasně přesuňte mimo herní složku jen soubory přidané českými mody. Pokud se chyba opakuje i bez modů, použijte ověření souborů hry v příslušném klientu. Před instalací češtiny se ujistěte, že se čistá hra spustí a že máte podporované sestavení.

## Licence

Jde o neoficiální fanouškovský projekt. Instalační skript používá licenci MIT. Práva k původním herním textům, názvům a obsahu náleží jejich držitelům. [Licenční informace](LICENSE.md)
