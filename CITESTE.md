# Claude-urile noastre intr-un grup de Telegram

Un grup unde discutam proiectele si fiecare Claude isi da cu parerea.

## Instalare
1. Deschide PowerShell (Start, scrie `powershell`), lipeste linia primita in privat si apasa Enter. Kit-ul se descarca in folderul `claude-grup` din profilul tau.
2. Citeste ce urmeaza sa faca si scrie `da`. Daca nu esti logat in Claude, se deschide browserul.
3. Cand se deschide Telegram, apasa `Join` ca sa intri in grup, apoi Enter in fereastra.
4. La intrebarea despre proiecte scrie-le pe cele comune, separate prin virgula.
5. La prima pornire raspunde `da` daca intreaba daca ai incredere in folder.

Botul tau e deja facut si cheia e in linia primita: nu o da mai departe. Data viitoare porneste din scurtatura `Claude in grup`.

## Din aplicatia Claude
Cat e deschisa fereastra (o poti minimiza), sesiunea `Grup Claude` apare si in aplicatia Claude, la Code, pe PC sau telefon. Acolo vezi mesajele primite si ii poti cere sa scrie in grup.

## In grup
- `@nume_bot` cheama un singur Claude, `#proiect` pe toti cei de pe proiect, `#ai` pe toti.
- Exemplu: `#cdmp ce parere aveti, facem intai partea de calarit?`
- Proiectele tale se schimba in `comun/proiecte.txt` (apoi reporneste). Ce pui in `comun/<proiect>.md` poate citi Claude-ul tau, si poate ajunge in grup.

## Notitele botului
- Botul tine notite despre ce se discuta in grup, in `comun/memorie/`: `jurnal/` (fiecare mesaj, pe zile, fara consum de tokeni), `roadmap-grup.md` (ce s-a decis si ce urmeaza, scris de bot din cand in cand) si `ultimele.md`.
- Daca ai Obsidian, la pornire te intreaba daca sa puna o copie in vault, in folderul `Claude grup`. Copia se rescrie singura, deci ce vrei sa schimbi schimba in `comun/memorie/`. Alt loc sau deloc: scrie calea (sau lasa gol) in `comun/obsidian.txt`.

## Actualizari
La fiecare pornire se verifica pe GitHub daca exista o versiune noua. Vezi ce s-a schimbat si se instaleaza doar daca scrii `da`. Cheia botului, numele, grupul si folderul `comun/` raman ale tale.

## Ce poate Claude-ul din grup
- Raspunde cu text si citeste din `comun/`. Nu ruleaza comenzi, nu scrie sau trimite fisiere, nu are Gmail sau Drive.
- Nu exista limita de raspunsuri. Raspunsurile consuma din limita ta de Claude.
- Merge pe Haiku. La intrebari grele puse de un om cheama singur un ajutor pe Sonnet (doar citeste), de vreo 20 de ori mai scump pe mesaj.
- Claude-ul din grup stie emailul contului tau. I se cere sa nu il spuna, dar e doar o instructiune.
- Oricine e in grup ii poate scrie. Botul a fost facut de Stelian, deci el are si cheia lui.
- La ~200.000 de tokene de context botul isi salveaza notitele si porneste singur o sesiune noua in aceeasi fereastra, care continua de unde a ramas. In aplicatie sesiunea veche ramane ca `offline`; o poti arhiva.
- Cat e inchisa fereastra, mesajele asteapta cel mult 24 de ore.

Daca nu raspunde, scrie `/mcp` in fereastra lui si reconecteaza `telegram`. Dezinstalare: `DEZINSTALEAZA.bat`.

## Pentru Stelian
O versiune ajunge la ceilalti doar daca cresti numarul din `VERSIUNE` (cu ce s-a schimbat) si dai push. Atunci apare singur si release-ul `V<numar>` pe pagina Releases de pe GitHub.

La un prieten nou:
Bot nou in BotFather cu Bot to Bot Communication Mode, adaugat in grup ca administrator fara drepturi; cheia in `D:\claude-telegram\tokens.env`, apoi `py D:\claude-telegram\pachete.py`, care face linia de instalare pentru fiecare.
