#!/usr/bin/env python3
"""Buduje źródło JSON dla AltStore dla aplikacji «Honorarium adwokata».

Format zgodny z dokumentacją AltStore: źródło zawiera nazwę i tablicę
aplikacji, każda aplikacja ma tablicę wersji. Dla AltStore Classic
notaryzacja i marketplaceID nie są potrzebne.
"""

import argparse
import json

DESCRIPTION = (
    "Kalkulator wynagrodzenia adwokata oparty na metodyce MCDA "
    "Denysa Keshkentiia.\n\n"
    "Kryteria oceny sprawy zgrupowane w pięciu obszarach: geografia i "
    "logistyka, kwalifikacje adwokata, charakter sprawy, zasoby i "
    "pracochłonność, okoliczności procesowe.\n\n"
    "Osobny moduł liczy czas poświęcony sprawie, a podsumowanie pokazuje "
    "oddzielnie stawkę godzinową, wynagrodzenie umowne i success fee.\n\n"
    "Opłaty za czynności adwokackie ustala umowa z klientem "
    "(art. 16 ust. 1 ustawy - Prawo o adwokaturze). Wynik kalkulatora jest "
    "materiałem pomocniczym do negocjacji, a nie wiążącą taryfą."
)

VERSION_NOTES = (
    "Pierwsza wersja na iPhone'a i iPada. Ten sam kalkulator co w wersji "
    "przeglądarkowej: kryteria metodyki, moduł czasu pracy, zapisywanie "
    "obliczeń i wysyłanie wyniku na pocztę."
)


def build(args: argparse.Namespace) -> dict:
    icon_url = args.icon or (
        "https://github.com/%s/releases/latest/download/icon.png" % args.repo
        if args.repo else ""
    )

    return {
        "name": "Key Legal Factors",
        "subtitle": "Kalkulator wynagrodzenia adwokata",
        "description": (
            "Aplikacje Key Legal Factors B.V. dla adwokatów: "
            "obliczanie wynagrodzenia według metodyki naukowej."
        ),
        "website": "https://keylegalfactors.com/",
        "apps": [
            {
                "name": "Honorarium adwokata",
                "bundleIdentifier": "com.keylegalfactors.honorarium",
                "developerName": "Key Legal Factors B.V.",
                "subtitle": "Wynagrodzenie adwokata według metodyki MCDA",
                "localizedDescription": DESCRIPTION,
                "iconURL": icon_url,
                "category": "business",
                "screenshotURLs": [],
                "appPermissions": {
                    "entitlements": [],
                    "privacy": {},
                },
                "versions": [
                    {
                        "version": args.version,
                        "buildVersion": args.build,
                        "date": args.date,
                        "localizedDescription": VERSION_NOTES,
                        "downloadURL": args.url,
                        "size": int(args.size),
                        "minOSVersion": "15.0",
                    }
                ],
            }
        ],
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--version", required=True)
    parser.add_argument("--build", required=True)
    parser.add_argument("--date", required=True)
    parser.add_argument("--size", required=True)
    parser.add_argument("--url", required=True)
    parser.add_argument("--icon", default="")
    parser.add_argument("--repo", default="")
    parser.add_argument("--out", default="source.json")
    args = parser.parse_args()

    with open(args.out, "w", encoding="utf-8") as handle:
        json.dump(build(args), handle, ensure_ascii=False, indent=2)
        handle.write("\n")


if __name__ == "__main__":
    main()
