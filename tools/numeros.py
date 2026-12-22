#!/usr/bin/env python3
# version 0.1.0
"""Numéros libres de décisions (D-…) et de questions (Q…), toutes branches comprises.

Plusieurs PR peuvent attendre en même temps : chacune prend des numéros de
décision et de question qui ne sont pas encore sur `main`. Cet outil lit `main`
et chaque branche `claude/*` non fusionnée, et dit :
  - les numéros que chaque branche ajoute (ceux qui ne sont pas sur `main`) ;
  - les doublons : un même numéro ajouté par deux branches, ou deux fois dans un fichier ;
  - le prochain numéro libre de chaque sorte.

Usage : python3 tools/numeros.py [--base origin/main] [--sans-fetch]
Code de sortie : 0 si aucun doublon, 1 sinon.
"""
import argparse
import datetime as dt
import re
import subprocess
import sys
from collections import defaultdict

KINDS = {
    # sorte : (fichier, motif d'un titre, format du numéro)
    "D": ("docs/DECISIONS.md", re.compile(r"^## D-(\d+)( bis)?\b(.*)$"), "D-{:03d}"),
    "Q": ("docs/QUESTIONS.md", re.compile(r"^### Q(\d+)( bis)?\b(.*)$"), "Q{}"),
}
# Un numéro « bis » (D-013 bis) est un doublon ancien renommé : il compte à part.
RECENT = dt.timedelta(hours=2)  # CLAUDE.md § 2, étape 0


def git(*args, check=True):
    out = subprocess.run(["git", *args], capture_output=True, text=True)
    if check and out.returncode != 0:
        sys.exit(f"git {' '.join(args)} : {out.stderr.strip()}")
    return out.stdout


def headings(ref, kind):
    """Titres {(numéro, bis): [titre, …]} d'une sorte, dans le fichier de `ref` (vide s'il manque)."""
    path, pattern, _ = KINDS[kind]
    out = subprocess.run(["git", "show", f"{ref}:{path}"], capture_output=True, text=True)
    found = defaultdict(list)
    for line in out.stdout.splitlines():
        m = pattern.match(line)
        if m:
            found[(int(m.group(1)), m.group(2) or "")].append(m.group(3).strip(" —-").strip())
    return found


def branches(base):
    """Branches distantes `claude/*` qui ont des commits absents de `base`, les plus récentes d'abord."""
    refs = git("for-each-ref", "--sort=-committerdate",
               "--format=%(refname:short) %(committerdate:unix)", "refs/remotes/origin/claude/")
    result = []
    for line in refs.splitlines():
        ref, stamp = line.rsplit(" ", 1)
        if git("rev-list", "--count", f"{base}..{ref}").strip() != "0":
            result.append((ref, dt.datetime.fromtimestamp(int(stamp), dt.timezone.utc)))
    return result


def label(kind, key):
    return KINDS[kind][2].format(key[0]) + key[1]


def short(title, width=60):
    return title if len(title) <= width else title[: width - 1] + "…"


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--base", default="origin/main", help="branche de référence (origin/main)")
    parser.add_argument("--sans-fetch", action="store_true", help="ne pas lancer git fetch avant")
    args = parser.parse_args()

    if not args.sans_fetch:
        subprocess.run(["git", "fetch", "-q", "--prune", "origin"], check=False)

    now = dt.datetime.now(dt.timezone.utc)
    base = {k: headings(args.base, k) for k in KINDS}
    taken = {k: defaultdict(list) for k in KINDS}  # numéro -> [(branche, titre)]
    problems = []

    for kind in KINDS:
        for num, titles in base[kind].items():
            if len(titles) > 1:
                problems.append(f"{label(kind, num)} deux fois sur {args.base}")

    print(f"Branches claude/* non fusionnées dans {args.base} qui ajoutent des numéros :")
    shown = 0
    for ref, when in branches(args.base):
        added = []
        for kind in KINDS:
            for num, titles in sorted(headings(ref, kind).items()):
                if num in base[kind]:
                    continue
                if len(titles) > 1:
                    problems.append(f"{label(kind, num)} deux fois sur {ref}")
                taken[kind][num].append((ref, titles[0]))
                added.append(f"    {label(kind, num)} — {short(titles[0])}")
        if not added:
            continue
        shown += 1
        age = now - when
        mark = "  ← moins de 2 h" if age < RECENT else ""
        print(f"  {ref.removeprefix('origin/')} (dernier commit {when:%Y-%m-%d %H:%M} UTC){mark}")
        print("\n".join(added))
    if not shown:
        print("  aucune")

    for kind in KINDS:
        for num, owners in sorted(taken[kind].items()):
            if len(owners) > 1:
                names = ", ".join(r.removeprefix("origin/") for r, _ in owners)
                problems.append(f"{label(kind, num)} pris par {names}")

    print()
    for kind in KINDS:
        last_base = max((n for n, _ in base[kind]), default=0)
        last = max([last_base] + [n for n, _ in taken[kind]])
        fmt = KINDS[kind][2]
        print(f"Prochain numéro libre : {fmt.format(last + 1)}"
              f" (dernier sur {args.base} : {fmt.format(last_base)})")

    if problems:
        print("\nDoublons :")
        for p in problems:
            print(f"  {p}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
