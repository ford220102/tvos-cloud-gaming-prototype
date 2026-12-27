# Cloud Play Lab — tvOS 17+

Niezależny, publiczny prototyp natywnej aplikacji Apple TV. Nie jest produktem Microsoft ani Apple. Nie zawiera przeglądarki, nie podszywa się pod Xbox i nie obsługuje logowania Microsoft.

## Funkcje

- SwiftUI, docelowo tvOS 17 i nowsze.
- Test fizycznego pada przez GameController: A/B/X/Y, LB/RB/LT/RT i obie gałki.
- Test odtwarzania własnego, uprawnionego strumienia HTTPS HLS (.m3u8) przez AVKit. Bez danych logowania i bez osadzania WWW.
- Polski interfejs, komunikaty tekstowe i nawigacja pilotem/padem.

**Xbox Cloud Gaming i Remote Play: NOT IMPLEMENTED.** Roku i Apple TV nie figurują na zweryfikowanej liście oficjalnie obsługiwanych urządzeń Xbox. tvOS nie oferuje osadzonych web views. Odtwarzanie zwykłego HLS nie oznacza interaktywnego streamingu gier, wejścia do sesji Xbox ani pomiaru opóźnień.

## Kompilacja / IPA

Na macOS z Xcode i zainstalowanym SDK tvOS otwórz `CloudPlay.xcodeproj`. Wybierz scheme `CloudPlay`; dla rzeczywistego Apple TV ustaw własne podpisywanie.

Możesz również wygenerować niepodpisany plik urządzenia:
```bash
./scripts/build-unsigned-ipa.sh
```
Wynik: `dist/CloudPlay-tvOS-unsigned.ipa` i suma SHA-256. To nie jest podpisany plik instalacyjny. W repo istnieje ręczny workflow GitHub Actions na standardowym runnerze macOS. W publicznym repo standardowe GitHub Actions są bezpłatne; workflow nie uruchamia się automatycznie po pushu.

Sideloadly deklaruje wsparcie tvOS. Dla Apple TV bez USB (np. 4K) według FAQ wymaga macOS, tej samej sieci i sparowania z telewizorem. Nie podawaj danych Apple ID w repozytorium.

## Weryfikacja

```bash
python3 scripts/check_structure.py
bash -n scripts/build-unsigned-ipa.sh
```

- Struktura projektu: test lokalny.
- Kompilacja Swift/Xcode, podpis i instalacja: wymagają macOS.
- Rzeczywisty pad, odtwarzanie HLS i Xbox: NOT TESTED.

Źródła: [Apple tvOS](https://developer.apple.com/tvos/), [GameController](https://developer.apple.com/documentation/gamecontroller), [AVPlayer](https://developer.apple.com/documentation/avfoundation/avplayer), [Xbox na TV](https://www.xbox.com/en-us/xbox-on-tvs), [Apple web views](https://developer.apple.com/design/human-interface-guidelines/web-views), [Sideloadly FAQ](https://sideloadly.io/faq).
