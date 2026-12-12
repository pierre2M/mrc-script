# MRC v5.7 — Manifeste de l'état de référence

*État au 11/12/2026 (décisions n° 64 à 71 et n° 73 à 162 ; décompte ProfReg 751 = 709 + 42 reporté au Consolidé §1, §1.2, §2 et §2.2, à NT-ARCH §8 et §11, renvoi sans nombre à l'Annexe méthodologique §D.3 ; ProfReg publié le 09/12, section 2 ; mrc-script publié le 09/12, fichier d'état n° 140 : report du set ; n° 141 : décision D-g ; n° 142 : report publié le 10/12, CI verte ; n° 143 : module ProfReg de la couche B différé ; n° 144 : étape 7, cas ; n° 145 : décisions D-i suspendues ; n° 146 : Annexe K §K.6 conforme à §8.5.5 ; n° 147 : report publié, CI verte ; n° 148 : « trois livres », option (b) ; n° 149 : instruction de D-i5 ; n° 150 : D-i5 exécutée ; n° 151 : ProfReg publié et reporté ; n° 152 : report mrc-script publié, CI verte ; n° 153 : instruction de D-i6 ; n° 154 : D-i6 exécutée ; n° 155 : report publié le 10/12, CI verte ; n° 156 : instruction de D-p ; n° 157 : décision D-p, ontologie v0.10 ; n° 158 : cas d'épreuve figés ; n° 159 : épreuve, condition remplie, à valider par le porteur). La v5.7 n'est pas stabilisée : elle reste modifiable sans autre numéro de version. Ce manifeste est **régénéré après chaque modification** d'un des fichiers listés ; un fichier dont l'empreinte diffère de celle-ci a été modifié depuis.*

Licence du texte : CC BY-NC-SA 4.0 (`_LICENCE_v5.7.md`). Licence de ProfReg : AGPL-3.0-only.

## 1. Set v5.7 — 17 fichiers

Hors manifeste : `_ETAT_INSCRIPTION_v5.7.md` (journal), `_LICENCE_v5.7.md` et le présent fichier.

```
0b6a2ee3a01f41b340e888216c28c3ce55cb54b90b9f48fe6d86a7be86798231  MRC_v5.7_Annexe_H_Dataroom_augmentee.md
1af6072993cda478cf17025d204e5922c6e3b7739606ec27da7f990d0418295a  MRC_v5.7_Annexe_K_Cas_Chiffres.md
87a9599eda73faa8881729201c095c90d42fb47a07dec3bb9238f08d0ad18295  MRC_v5.7_Annexe_Methodologique.md
b635836a5d166f3f0f6787429487516ce9967930da0a675bff44e36214a13df3  MRC_v5.7_NT-ARCH_Architecture_Couches0-3.md
69f20ad45c91a6aa38185e8ae753e83e4647095de16c664fa80546870dd72016  MRC_v5.7_NT-G10_DemocratieEpistemique.md
3fe67a62784d7c62b058e4a5b26d3e2e5444deb0cb55e03fa1a4fc3cbd8dcdc8  MRC_v5.7_NT-G11_Travail.md
cb5323587a9df0fd22d1858e9e1c1545cbc0d08ca1b892f794b6292c5caaa78a  MRC_v5.7_NT-G12_Valuation.md
aa46da573cc4956e8865804ffc401b09aa2575c61b5ec95ab366e17402363a04  MRC_v5.7_NT-G1_Evolutivite.md
ffc6c1502f24419e8fac8d24d0e8bd1bc7c9864d6c2f8bb8f083c998cb2eb37a  MRC_v5.7_NT-G2_Responsabilite.md
02027786ea06236ee0a5190d20ca1dd4faa5ba24f60923f03c33c22010f9e326  MRC_v5.7_NT-G3_Soin.md
a7d6283e5928070ff3aea17843782b715594d2454bd414dd5af1d23eb6e8b725  MRC_v5.7_NT-G4_Performativite.md
25d5cbb523883680aae8a4cb27671fd195e12e108705247cf68509f3fd38b5ec  MRC_v5.7_NT-G5_Mesologie.md
eacf37c1b11f258a0b45c81650f5b88d85435f7a4dab4284ef60cb3f73128cff  MRC_v5.7_NT-G6_Communalite.md
aec3eaf64fd4d9e0a953e3e33f82ad38a5c18e5c3bb9dc289f2f95f4a73fdcb0  MRC_v5.7_NT-G7_Justice.md
ecafa3c5097f50f0677388b04f3bfa103c75b162a87831e852ab9000327f5862  MRC_v5.7_NT-G8_Mimetique.md
268eef66a6f4681bed01ed7f045385e87ef86af90bcb0c0d62a52df694d6e343  MRC_v5.7_NT-G9_Affectif.md
802add4f0e817e598454f57c9616c46e12f0bad89e44172435e7fcbd92faedfb  MRC_v5.7_ProfReg_Consolide.md
```

Empreinte globale du set (sha256 de la liste ci-dessus) : `ea01d7596379bc651542d0ff6ddd64d6b60b68f847e88500af968570f8201fc5`

## 2. ProfReg

> **État du 11/12/2026 (décisions n° 160 et n° 162 ; fichiers d'état n° 160 et n° 162)** : PR-29 §8-§9 et PR-65 — lectures du capital, branches `P+ ↔ d`, `P+ ↔ E+`, `e ↔ D+`, `C− ↔ C+`, `C− ↔ P+` (14 théorèmes) ; 751 théorèmes ; **publié sur GitHub** (commit unique `f5fa61ee`, arbre `804972a5`), instantané déposé.
>
> **États précédents** : D-i5 — commit publié `fba5c12d`, arbre `82beb82f`, 737 théorèmes, instantané `ProfReg_Lean_2026-12-10_737thm-Di5` ; PR-64 (décision sur X21) — commit publié `3c82e3dc`, arbre `d56fa1f2`, 728 théorèmes, instantané `ProfReg_Lean_2026-12-10_728thm-PR64` ; PR-63 (décision P-b) — commit publié `d8621d63`, arbre `240a48e1`, 712 théorèmes, instantané `ProfReg_Lean_2026-12-09_712thm-PR63` ; renommage de « teneur » (décisions V-a, E-6a à E-6c) — commit publié `41dac049`, arbre `358a9a78`, 699 théorèmes, instantané `ProfReg_Lean_2026-12-09_699thm-titulaire` ; étape 2 du programme mrc-pced (décisions n° 102 à 104) — commit publié `e0157d68`, arbre `64c2d0ae`, 699 théorèmes, instantané `ProfReg_Lean_2026-12-08_699thm` ; décision n° 100 — commit publié `a600d4fb`, arbre `db4f04a9`, 681 théorèmes, instantané `ProfReg_Lean_2026-12-08_681thm` ; décision n° 99 — commit publié `7cc99d64`, arbre `30b7a6c0`, 662 théorèmes, instantané `ProfReg_Lean_2026-12-08_662thm` ; décision n° 93 — commit publié `6100ccf1`, arbre `6a33612f`, 666 théorèmes, instantané `ProfReg_Lean_2026-12-08_666thm` ; décision n° 90 — commit publié `a1918188`, arbre `6df35b69`, 665 théorèmes, instantané déposé ; décision n° 89 — commit publié `1ad5023c`, arbre `4a3d3ec9`, 670 théorèmes, instantané `ProfReg_Lean_2026-12-07_670thm` ; décision n° 88 — commit publié `e6c1e150`, arbre `d12d8b99`, 668 théorèmes, instantané `ProfReg_Lean_2026-12-07_668thm` ; décision n° 87 — commit publié `8ad85a46`, arbre `2c867897`, 667 théorèmes, instantané `ProfReg_Lean_2026-12-07_667thm` ; décision n° 86 — commit publié `88ff1e73`, arbre `2d0a9d73`, 664 théorèmes, instantané `ProfReg_Lean_2026-12-07_664thm` ; décision n° 85 — commit publié `6042a5b1`, arbre `e4b1e873`, 662 théorèmes, instantané `ProfReg_Lean_2026-12-07_662thm` ; décision n° 84 — commit publié `7b3fd3cb`, arbre `8607b742`, 651 théorèmes, instantané `ProfReg_Lean_2026-12-07_651thm` ; décision n° 83 (B) — commit publié `ef08ac94`, arbre `573ababa`, 644 théorèmes, instantané `ProfReg_Lean_2026-12-07_644thm-n83` ; décisions n° 73 et 74 — commit publié `8b98c3aa`, arbre `e64f5e06`, 644 théorèmes, instantané `ProfReg_Lean_2026-12-07_644thm` ; décision n° 70 — commit publié `d262557f`, arbre `e82d1a49`, 636 théorèmes (`audit_2026-11-17_PR61-n70.log`), sans instantané ; décision n° 69 — commit publié `b6d585b6`, arbre `d5738585`, 625 théorèmes, instantané `ProfReg_Lean_2026-11-17_625thm`.

Sur GitHub, **seul l'état courant est publié**, en un commit unique sans historique ; les versions antérieures et leurs tags sont conservés localement. L'identifiant commun à l'état local et à l'état publié est l'**arbre git**.

| | |
| --- | --- |
| Arbre git (local = publié) | `804972a55d3b20f6abacd8b69b95754b579bdd05` |
| Commit local | `eecaf080de28b466d2f78c20d4b7319dfdb33085` ; commit publié `f5fa61ee359ed032a10be503a04be093618d5d8a` (sortie transmise le 11/12/2026 ; précédent : `fba5c12d43d76001d85228d941b440b2b438de5d`, arbre `82beb82f`) |
| Licence | AGPL-3.0-only |
| Chaîne | `leanprover/lean4:v4.31.0-rc1` |
| `lake-manifest.json` (sha256) | `e913e2caed2b815520c44aab02119e55ee1fe8b2a735ea899c70b66267e55b6c` |
| Mathlib | `1a59aa5b8603fd850ee2dc6ef9e35a44fe351599` |
| Audit | 751 théorèmes (709 d'architecture + 42 de texte) · 0 `sorryAx` · 10 `Classical.choice` · 0 `axiom` (`audit/audit_2026-12-11_n160_n162.log`, sha256 `194707a2e5f86757a3cd32ac4043bfc5c4ea6c7e2f91cb1331173bca24e65d46`) ; écart avec D-i5 : 14 théorèmes ajoutés (PR-29 §8 6, §9 5, PR-65 3), aucun retiré |
| Instantané Lean | `ProfReg/Instantanes_Lean/ProfReg_Lean_2026-12-11_751thm-n160-n162/` — empreinte globale `0ab6eb57fae136ccb1768d259625b26e5f0a622f4ba956288c8ce0ce754d9c2c` ; archive sha256 `b6eecb2f6804d581bffc9fd7b444f3ecd745fd53a935498bb8b773e3b41d6ecc` ; 88 fichiers, contenu commité de l'arbre `804972a5` |

## 3. Vérifier

```bash
cd MRC_v5.7 && sed -n "/^\`\`\`$/,/^\`\`\`$/p" _MANIFESTE_v5.7.md | sed "1d;\$d" | head -n 17 | shasum -a 256 -c
git -C ~/Developer/ProfReg rev-parse 'HEAD^{tree}'                  # attendu : arbre ci-dessus
git ls-remote https://github.com/pierre2M/ProfReg main | cut -f1 | xargs -I{} git -C ~/Developer/ProfReg cat-file -p {} | head -1   # « tree » attendu identique (après git fetch)
```

## 4. Régénérer

Procédure complète après toute modification d'un fichier du set (texte tenu par `../_outils_set/regenerer_manifeste_v5.7.py`, réécrit à chaque régénération : ne pas l'éditer ici).

1. **Avant** : sauvegarde des fichiers touchés dans `_sauvegardes_v5.7/<objet>_<date>/` ; ligne du fichier d'état (§2 de `_ETAT_INSCRIPTION_v5.7.md`) ; en-tête daté de ce manifeste (plage des décisions) mis à jour à la main.
2. **Manifeste** : `python3 ../_outils_set/regenerer_manifeste_v5.7.py`, puis contrôle seul : `--verifier` (attendu : « fichiers changés depuis le manifeste : aucun »). Si ProfReg a changé, compléter d'abord la section 2 à la main (arbre, commits, audit, instantané).
3. **Ontologie** (si §8.5.2, §8.5.5 ou les champs de §8.5 changent) : `cd ../Ontologie_PCEDed && ./rejouer.sh` — l'étape 0 (concordance de la table §8.5.2 avec NT-ARCH et ProfReg PR-29 §6) doit donner « 0 écart(s) ».
4. **mrc-script** — report du set (toujours, dès que NT-ARCH, le Consolidé ou ce manifeste changent : les en-têtes de `rules/`, les fiches `rules/pilote_C/C-*.yaml` et la `reference` de chaque dossier portent l'empreinte de NT-ARCH, que la CI compare à `corpus/_MANIFESTE_v5.7.md`). Le bloc exact, empreintes comprises, est imprimé par :
   `python3 ../_outils_set/regenerer_manifeste_v5.7.py --report-mrc-script`
   Il enchaîne : (a) copie du set dans `corpus/` ; (b) `tools/gen_rules.py` avec ses **cinq** arguments (`--noyau docs/NT-ARCH_v5.7_Noyau_demontre_ProfReg_2026-10-02.md --ntarch corpus/<NT-ARCH> --profreg <ProfReg> --audit <ProfReg>/audit/<journal d'audit de la section 2> --out rules`) ; (c) remplacement de l'ancienne empreinte de NT-ARCH dans `rules/pilote_C/C-*.yaml` et, par `tools/reference.py`, dans chaque `dossier.json` ; (d) contrôles de la CI : `check_rules.py` (0 écart), `check_vectors.py` sans différence sur `tests/lean/PiloteC_Vecteurs.lean`, `test_recus.py` (tout passe) ; (e) `git add -A` et `git commit` (arbre propre exigé), puis `tools/publier.sh "<message>"`.
5. **Après** : ligne d'état avec commit local, commit publié et arbre de mrc-script ; CI GitHub verte sur le commit publié (`gh run list -L 1`), puis levée de la mention `[À CONTRÔLER]`.
