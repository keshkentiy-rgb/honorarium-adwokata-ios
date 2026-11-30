# Honorarium adwokata — wersja na iPhone'a i iPada

Powłoka iOS dla polskiego kalkulatora wynagrodzenia adwokackiego
`honorarium-adwokata.netlify.app`. Rozpowszechniana przez **AltStore Classic**,
bez App Store i bez płatnego konta dewelopera Apple.

Interfejs aplikacji jest polski. W tym pliku drobne uwagi techniczne po
ukraińsku zostają tylko w komentarzach w kodzie.

## Co to za aplikacja

Cienka natywna powłoka (`WKWebView`) wokół wersji webowej kalkulatora:

- obliczenia żyją w witrynie, więc zmiany Metodyki docierają do użytkownika
  **bez nowej kompilacji i bez nowego wydania**;
- profil adwokata i zapisane obliczenia są przechowywane na stałe
  (`WKWebsiteDataStore.default()`), czyli przeżywają restart aplikacji;
- odnośniki poza `honorarium-adwokata.netlify.app` otwierają się w Safari,
  żeby aplikacja nie zamieniała się w przeglądarkę;
- poczta, telefon i karty są przekazywane aplikacjom systemowym;
- jest „przeciąganie" odświeżania, pasek postępu i ekran „Brak połączenia"
  z przyciskiem ponowienia;
- w User-Agent dopisano znacznik `KLFHonorariumIOS/1.0` — strona może
  odróżnić uruchomienie z aplikacji od zwykłego Safari.

Identyfikator: `com.keylegalfactors.honorarium`. Minimalna wersja iOS 15.0,
iPhone i iPad.

## Kompilacja bez Maca

Kompiluje GitHub Actions na darmowym runnerze macOS. Mac nie jest potrzebny.

1. Utwórz **publiczne** repozytorium `honorarium-adwokata-ios` i wgraj
   tam całą zawartość tego katalogu.
   Katalogu `.github` przeglądarka pomija przy przeciąganiu, bo nazwa zaczyna
   się od kropki. Dodaj plik skryptu osobno: **Add file** →
   **Create new file** → w polu nazwy wpisz `.github/workflows/build-ipa.yml`
   i wklej treść.
2. Zakładka **Actions** → **Build unsigned IPA** → **Run workflow** →
   wersja `1.0.0`.
3. Po 4–6 minutach w sekcji **Releases** pojawi się wydanie `v1.0.0`
   z trzema plikami: `HonorariumAdwokata.ipa`, `source.json`, `icon.png`.

Kompilacja jest niepodpisana (`CODE_SIGNING_ALLOWED=NO`). Podpis nakłada
AltStore na urządzeniu użytkownika jego własnym Apple ID — tak właśnie
działa AltStore Classic.

## Adres źródła AltStore

Po pierwszym wydaniu źródło jest dostępne pod stałym odnośnikiem:

```
https://github.com/keshkentiy-rgb/honorarium-adwokata-ios/releases/latest/download/source.json
```

Wskazuje ono zawsze na ostatnie wydanie, więc nie trzeba go zmieniać przy
aktualizacjach. Ten adres użytkownik dodaje w AltStore → **Sources**.

## Strona instalacji

Strona z przyciskiem „Pobierz i zainstaluj":

```
https://keshkentiy-rgb.github.io/honorarium-adwokata-ios/web/altstore.html
```

Bezpośredni odnośnik otwierający AltStore (używany w sekcji „Nasze
aplikacje" w witrynie Key Legal Factors):

```
altstore://install?url=https%3A%2F%2Fgithub.com%2Fkeshkentiy-rgb%2Fhonorarium-adwokata-ios%2Freleases%2Flatest%2Fdownload%2FHonorariumAdwokata.ipa
```

## Nowa wersja

```
git tag v1.0.1 && git push origin v1.0.1
```

Tag `v*` sam uruchamia kompilację. Można też ręcznie przez **Run workflow**.
`buildVersion` jest podstawiany z numeru uruchomienia, więc rośnie automatycznie.

## Ograniczenia AltStore Classic

To nie są wady kompilacji, lecz warunki samego sposobu rozpowszechniania:

- **podpis działa 7 dni** — raz w tygodniu aplikację trzeba odświeżyć
  w AltStore, inaczej się nie uruchomi;
- **nie więcej niż 3 aplikacje** spoza App Store jednocześnie na urządzeniu
  (limit darmowego Apple ID);
- użytkownik podpisuje aplikację **własnym Apple ID**;
- pierwsza instalacja AltStore wymaga komputera z AltServer.

Dlatego zarówno w aplikacji, jak i na stronie instalacji osobno wskazano
prostszą alternatywę: otworzyć witrynę w Safari i dodać ją do ekranu
„Dom". Tam nie ma ani siedmiodniowego terminu, ani limitu trzech aplikacji.

## Struktura

```
project.yml                 opis projektu dla XcodeGen
Sources/                    AppDelegate, WebViewController, OfflineView
Resources/Info.plist        nazwa, orientacje, ekran startowy
Resources/Assets.xcassets   ikona 1024, logo ekranu startowego, kolor tła
altstore/make_source.py     generuje source.json dla AltStore
web/altstore.html           strona instalacji po polsku
build-assets/               źródłowe SVG ikony i planszy
.github/workflows/          skrypt kompilacji
```

## Różnica względem wersji ukraińskiej

Wspólna jest tylko powłoka — sam kalkulator i metodyka w wersji polskiej
są własne i żyją na osobnej witrynie. Ikona i plansza są wspólne z wersją
ukraińską: to samo ciemnoniebieskie tło, złota Σ i podpis KLF. Na ekranie
„Dom" aplikacje rozróżnia podpis: «Гонорар адвоката» i «Honorarium adwokata».
