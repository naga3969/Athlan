# Écrire une fiche de poisson

Version : 0.2.0 — 2027-01-02

Les poissons qu'on pêche (M4-6a et M4-6b, `docs/mecaniques/peche.md` § 4). Un fichier `.txt` par région (`geberg.txt`), et dedans une petite fiche par **espèce**. Une faute fait échouer `tools/check.sh` avec le nom du fichier et le numéro de la ligne.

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
| `coin : oui` | Facultatif. Il se tient à moins de cinq cases d'un ponton ou de roseaux ; ailleurs, cinq fois plus rare. `coin : embouchure` : dans le lac, seulement à moins de cinq cases d'un torrent qui s'y jette. |
| `rarete : commun` | `tres_commun`, `commun`, `peu_commun`, `rare`. |
| `poids : 0,1-0,6` | La taille des prises, en kg ; les gros sont plus rares. |
| `force : 0,75` | Le combat : ce qu'il tire (0,35 un gardon, 0,95 une lotte). Sans `force`, il vient à la main dès qu'il est ferré. |
| `endurance : 8` | Secondes qu'il faut pour l'épuiser, la canne toujours à l'opposé. |
| `change : 1-2,2` | Secondes entre deux changements de côté. `force`, `endurance` et `change` vont ensemble. |
| `notes : …` | Ses notes au grand livre de la faune aquatique ; plusieurs lignes se mettent bout à bout. |

Un appât est un objet de type `appat` : **E Monter** dans le sac. Le vif est le `vairon`. Un appât inconnu fait échouer les tests.
