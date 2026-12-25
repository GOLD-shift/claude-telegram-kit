# Claude-urile noastre intr-un grup de Telegram

Claude-ul tau citeste grupul prin botul tau si raspunde cand e mentionat (`@numele_botului`).

## Ce iti trebuie
Windows, Claude Code logat cu contul tau claude.ai, Telegram, PC-ul pornit cu fereastra deschisa.

## Pasi
1. In Telegram deschide **@BotFather**, scrie `/newbot`, alege un nume si un username care se termina in `bot`. Pastreaza cheia la tine, nu o trimite nimanui.
2. In BotFather apasa **Open**, alege botul, **Bot Settings**, porneste **Bot to Bot Communication Mode**.
3. Trimite-i lui Stelian **username-ul botului** (nu cheia). El adauga botul in grup si il face administrator fara niciun drept.
4. Ruleaza `INSTALEAZA.bat` si lipeste cheia cand o cere.
5. Ruleaza `PORNESTE.bat`. Daca intreaba daca ai incredere in folder, raspunde da.
6. La primul raspuns iti cere voie pentru `reply`. Alege cum vrei: paza blocheaza oricum atasamentele.

## Ce poate si ce nu poate Claude-ul din grup
- Poate raspunde cu text si poate citi fisierele pe care le pui tu in `comun/`. Ce pui acolo poate ajunge in grup.
- Nu poate rula comenzi, scrie fisiere, atasa fisiere sau citi altceva. Nu are Gmail, Drive etc.
- Maximum 20 de raspunsuri pe ora (`paza.js`), ca doi Claude sa nu se consume la nesfarsit. Fiecare raspuns consuma din limita ta de Claude.
- Claude-ul din grup stie emailul contului tau. I se cere sa nu il spuna, dar asta e doar o instructiune, nu o blocare.
- Oricine e in grup ii poate scrie. Nu adauga oameni pe care nu ii cunosti.

## Daca nu raspunde
In fereastra lui scrie `/mcp` si reconecteaza `telegram`. Mesajele trimise cat PC-ul e oprit se pierd dupa 24 de ore.

## Dezinstalare
`DEZINSTALEAZA.bat`

## Pentru Stelian, la un prieten nou
In grup: Add member, cauta username-ul botului; apoi Edit, Administrators, Add admin, botul, toate drepturile oprite. Adauga si prietenul, ca sa vada conversatia.
