# Écrire une fiche de poisson

Version : 0.1.0 — 2027-01-01

Les poissons qu'on pêche (M4-6a, `docs/mecaniques/peche.md` § 4). Un fichier `.txt` par région (`geberg.txt`), et dedans une petite fiche par **espèce**. Une faute fait échouer `tools/check.sh` avec le nom du fichier et le numéro de la ligne.

```
== vairon
objet : vairon
eau : torrent, lac
fond : 1-2
quand : jour
appats : ver, mie, nu
rarete : tres_commun
poids : 0,01-0,03
notes : Le plus petit, et le plus hardi.
```

| Ligne | Effet |
|---|---|
| `== vairon` | L'identifiant de l'espèce (minuscules sans accent, chiffres, `_`). |
| `objet : vairon` | L'objet pris (`game/objets/nourriture.txt`, type `poisson`) : il donne le nom et l'icône. |
| `eau : torrent, lac` | `lac` : l'eau qui dort (`~` des cartes) ; `torrent` : l'eau qui court (`>` `<` `^` `v`). |
| `fond : 1-2` | Distance à la rive, en cases : 1 le bord, 5 le large. |
| `quand : jour` | `jour`, `crepuscule`, `nuit`, `aube` : il ne mord qu'à ces moments. |
| `appats : ver, mie, nu` | Les appâts qui lui plaisent ; un autre le rend dix fois plus rare. `nu` : l'hameçon nu. |
| `coin : oui` | Facultatif. Il se tient à moins de cinq cases d'un ponton ou de roseaux ; ailleurs, cinq fois plus rare. |
| `rarete : commun` | `tres_commun`, `commun`, `peu_commun`, `rare`. |
| `poids : 0,1-0,6` | La taille des prises, en kg ; les gros sont plus rares. |
| `notes : …` | Ses notes au grand livre de la faune aquatique ; plusieurs lignes se mettent bout à bout. |

Un appât est un objet de type `appat` : **E Monter** dans le sac. La `mie` et le `vif` sont déjà écrits dans les fiches, leurs objets viendront.
