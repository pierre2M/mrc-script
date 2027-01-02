#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only
"""Pilote C, phase 1.4 — contrôle des vecteurs de test.

Ce script NE CALCULE AUCUNE RÈGLE DU MRC. Il fait trois choses :
  1. valide chaque `dossier.json` contre `schema/ecriture_duale.schema.json` ;
  2. vérifie que chaque `attendu.json` est cohérent avec la table des règles
     (`rules/pilote_C/*.yaml`) : un effet n'est attendu que si le calcul
     attendu correspondant est en défaut, et l'issue suit l'ordre des effets ;
  3. traduit chaque dossier en termes Lean (couture JSON → Lean) et écrit
     `tests/lean/PiloteC_Vecteurs.lean`, où chaque valeur attendue est une
     proposition fermée prouvée par `decide` contre les définitions de
     ProfReg. C'est Lean, non ce script, qui établit les valeurs attendues.

Cas déclaré (décision n° 88) : un vecteur `hors_perimetre` (typage de la grammaire
hors de C±/D±) attend CONTROLE_NON_APPLICABLE sans effet ; il n'est pas traduit en Lean.

Étape 3 du programme mrc-pced : une ligne qui porte `typage_interne` et `miroir` relève du
contrôle à quatre couples (PR-62) ; elle n'entre pas dans le codage `TypageIA` de PR-35. Les
couples manquants attendus sont prouvés en Lean (`couplesManquants`, `admisAvecLieu`,
`bienFormeeDmoinsD`) ; le classement hors domaine (décision n° 104) est une règle du pilote,
calculée ici et par le validateur, comme la règle P2 de C-10.

Exception déclarée : la règle C-09 (triplet porteur) n'a aucun prédicat Lean ;
sa présence de champs est vérifiée ici, et seulement ici.

Schéma v0.2 (décision E-7, 9/12/2026) : règles C-14 (écrivants) et C-15 (régimes, traductions, reprises),
procédures du pilote calculées ici et par le validateur ; règle C-16 (journal étendu, collectif associé), dont
l'admissibilité et l'issue de validation sont prouvées en Lean (`ProfRegPR63.admissible`, `issueValidation`).
Une règle peut porter plusieurs effets (`defect_effect.effets_autres`). Un vecteur `version_retiree` (dossier
pilote-C/0.1) attend CONTROLE_NON_APPLICABLE sans effet (décision E-7.3 (ii)).

Schéma v0.3 (décisions X1, X2, X20 du porteur, 9/12/2026 ; fichier d'état du set n° 131) : régime de l'ancrage
(C-15), mouvement M de toute traduction financière TRADUITE (C-15), procédures du pilote calculées ici et par le
validateur ; règle C-17 (points de donnée, statut de durabilité), au noyau depuis la décision du porteur sur X21
(n° 132) : bonne formation et adossement des points prouvés en Lean (`ProfRegPR64.bienForme`, `adosse`). Seule la
v0.3 est contrôlée : un dossier pilote-C/0.2 est un vecteur `version_retiree`.

Usage : python3 tools/check_vectors.py [--lean-out tests/lean/PiloteC_Vecteurs.lean]
"""
import argparse, glob, json, os, sys
import jsonschema, yaml

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORDRE = {"E1": 0, "E2": 1, "E0": 1, "E3": 2, "E4": 2, "E5": 3, "E6": 3}
ISSUE = {0: "refuse", 1: "en_attente", 2: "mal_forme", 3: "conforme_marque", None: "conforme"}
TYP = {"C+": ".Cplus", "D+": ".Dplus", "C-": ".Cmoins", "D-": ".Dmoins"}

class Enc:
    """Encodage des identités par `Nat` (règle des deux portes de PR-31)."""
    def __init__(self): self.t = {}
    def __call__(self, s):
        if s not in self.t: self.t[s] = len(self.t)
        return self.t[s]

def lb(b): return "true" if b else "false"

def ligne(enc, l): return f"⟨{enc(l['contrepartie'])}, {TYP[l['typage']]}, {l['montant']['valeur']}⟩"

def ia(r): return [l for l in r["lignes"] if "typage_interne" not in l]

def registre(enc, r): return f"⟨{enc(r['titulaire'])}, [{', '.join(ligne(enc, l) for l in ia(r))}]⟩"

TY6 = {"P+": ("P", "plus"), "P-": ("P", "moins"), "C+": ("C", "plus"), "C-": ("C", "moins"),
       "E+": ("E", "plus"), "E-": ("E", "moins"), "D+": ("D", "plus"), "D-": ("D", "moins"),
       "e": ("e", "neutre"), "d": ("d", "neutre")}

def t6(s):
    p, g = TY6[s]
    return f"(⟨SondePCEDed.Prim.{p}, SondePCEDed.Signe.{g}⟩ : SondePCEDed.Typage)"

def couple6(c): return f"({t6(c[0])}, {t6(c[1])}, ProfRegPR29.Lieu.{c[2]})"

def paire(x, y, a, b): return {x, y} == {a, b}

def alea(l):
    """Décision n° 198 (CP-10) — l'aléa qui éteint la dette est nommé et la clause qui le prévoit est citée."""
    return bool(l.get("extinction_par_alea")) and bool(l.get("clause_alea"))

def quatre(d):
    """Étape 3 — la même règle que `quatreCouples` du validateur, pour la cohérence des attendus."""
    A, B = d["registres"]["A"], d["registres"]["B"]
    qa = [l for l in A["lignes"] if "typage_interne" in l]; qb = [l for l in B["lignes"] if "typage_interne" in l]
    def miroir(l, dans):
        for x in dans:
            if x["id"] == l.get("miroir") and x.get("miroir") in (None, l["id"]): return x
        return None
    def remise(l, autre_titulaire, autre):
        if not paire(l["typage"], l["typage_interne"], "d", "D-"): return False
        mc = autre is not None and paire(autre["typage"], autre["typage_interne"], "e", "C-")
        # décision n° 192 (PR-29 §10) : la reprise déclarée d'un produit constaté d'avance dispense du livre du client
        # décision n° 198 (PR-29 §11, CP-10) : l'aléa nommé avec sa clause aussi
        return not (l["contrepartie"] == autre_titulaire and (mc or l.get("reprise_produit_differe", False) or alea(l)))
    out = []
    for la in qa:
        lb = miroir(la, qb)
        out.append((la, lb, remise(la, B["titulaire"], lb) or (lb is not None and remise(lb, A["titulaire"], la))))
    apparies = {lb["id"] for la, lb, _ in out if lb is not None}
    out += [(None, lb, remise(lb, A["titulaire"], None)) for lb in qb if lb["id"] not in apparies]
    return out

def livre_absent(d, la, lb):
    """Décision n° 192 — couple `D− ↔ d` admis comme reprise déclarée, sans le livre du client (PR-29 `livreDuClientAbsent`)."""
    for l, t, autre in ((la, d["registres"]["B"]["titulaire"], lb), (lb, d["registres"]["A"]["titulaire"], la)):
        if l is not None and paire(l["typage"], l["typage_interne"], "d", "D-") and l.get("reprise_produit_differe", False) \
                and l["contrepartie"] == t and not (autre is not None and paire(autre["typage"], autre["typage_interne"], "e", "C-")): return True
    return False

def par_alea(d, la, lb):
    """Décision n° 198 — couple `D− ↔ d` admis par le seul aléa (bien formé au sens de PR-29 §11, non du §10)."""
    for l, t, autre in ((la, d["registres"]["B"]["titulaire"], lb), (lb, d["registres"]["A"]["titulaire"], la)):
        if l is not None and paire(l["typage"], l["typage_interne"], "d", "D-") and l["contrepartie"] == t and alea(l) \
                and not l.get("reprise_produit_differe", False) \
                and not (autre is not None and paire(autre["typage"], autre["typage_interne"], "e", "C-")): return True
    return False

def opt(x): return "none" if x is None else f"some {x}"

def ancre(an): return "traduction_uri_ref" in an or "inscription_communalite_uri_ref" in an

def journal(r): return r["nature"] == "organisation" and "inscription_communalite_uri_ref" in r["ancrage"]

def admissible(r):
    """PR-63 `admissible` (même règle que le validateur ; la valeur est prouvée en Lean)."""
    fams = {x["famille"] for x in r.get("regimes_choisis", [])}
    return r["ecrivant"] == r["titulaire"] and "financier" in fams and "extraFinancier" in fams

def issue_validation(B, v):
    """PR-63 `issueValidation` (même règle que le validateur ; la valeur est prouvée en Lean)."""
    dc = B["registre_du_milieu"]["declaration"]; a = B["association"]
    if dc["nature"] != "collectifHumain" or v in a["organes"]: return "refusee"
    if v == dc["ecrivant"] or v in dc["concernes"]: return "admise"
    return "enAttente"

FIN = {"IFRS", "PCG", "M57", "CARE", "GESTION"}
DUR = {"ESRS_SET1", "ESRS_REVISES", "VS", "VSME", "IFRS_S1", "IFRS_S2"}

def point_pr64(r, p):
    """PR-64 `bienForme` et `adosse` (même règle que le validateur ; la valeur est prouvée en Lean)."""
    li = p.get("lignes", []); ids = {l["id"] for l in r["lignes"]}
    totaux = {x["ligne"] for x in r.get("reprises", []) if x["source"].get("est_total")}
    mes = {l["id"]: {m["unite"] for m in l.get("mesures", [])} for l in r["lignes"]}
    bf = (p["referentiel"] in {x["code"] for x in r.get("regimes_choisis", [])}
          and not (p["sorte"] == "DECLARATION" and li) and all(i in ids for i in li) and not any(i in totaux for i in li)
          and not (p.get("perimetre") and r.get("perimetre") and p["perimetre"] != r["perimetre"])
          and not (p.get("valorimetre") and any(i in ids and p["valorimetre"] not in mes[i] for i in li)))
    return bool(bf), (p["sorte"] == "DECLARATION" or bool(li))

def lean_points(codes, r, g):
    """C-17 : propositions Lean des points de donnée d'un registre (PR-64)."""
    tot = {x["ligne"] for x in r.get("reprises", []) if x["source"].get("est_total")}
    o = lambda x: "none" if x is None else f"some {x}"
    lig = ", ".join(f"⟨{codes('l:' + l['id'])}, {lb(l['id'] in tot)}, [{', '.join(str(codes('u:' + m['unite'])) for m in l.get('mesures', []))}]⟩" for l in r["lignes"])
    refs = ", ".join(str(codes("r:" + x["code"])) for x in r.get("regimes_choisis", []))
    per = o(codes("p:" + r["perimetre"]) if r.get("perimetre") else None)
    out = ["", f"-- C-17 : points de donnée du registre {g} (PR-64)", f"def RP{g} : ProfRegPR64.RegistreP := ⟨0, {per}, [{refs}], [{lig}]⟩"]
    for k, p in enumerate(r.get("points_de_donnee", [])):
        q = (f"⟨{codes('q:' + p['id'])}, {codes('r:' + p['referentiel'])}, .{ {'FLUX': 'flux', 'SOLDE': 'solde', 'DECLARATION': 'declaration'}[p['sorte']] }, "
             f"{o(codes('p:' + p['perimetre']) if p.get('perimetre') else None)}, {o(codes('u:' + p['valorimetre']) if p.get('valorimetre') else None)}, "
             f"[{', '.join(str(codes('l:' + i)) for i in p.get('lignes', []))}]⟩")
        bf, ad = point_pr64(r, p)
        out += [f"def P{g}{k} : ProfRegPR64.Point := {q}",
                f"example : ProfRegPR64.bienForme RP{g} P{g}{k} = {lb(bf)} := by decide",
                f"example : ProfRegPR64.adosse P{g}{k} = {lb(ad)} := by decide"]
    return out

def v02(d):
    """Effets des règles v0.2 et v0.3 (C-01 par côté, C-03 arité, C-07 sans déclaration, C-14, C-15, C-16, C-17) et calculs."""
    A, B = d["registres"]["A"], d["registres"]["B"]
    exp, calc = set(), {}
    lignes = A["lignes"] + B["lignes"]
    if any("ancrage" in l and not ancre(l["ancrage"]) for l in lignes): exp.add(("C-01", "E1"))
    for l in lignes:
        ar = l.get("arite")
        if (ar == "interActeurs" and "typage_interne" in l) or (ar == "intraEtInterActeurs" and "typage_interne" not in l):
            exp.add(("C-03", "E4"))
    m = B.get("registre_du_milieu")
    if m is None and B["nature"] != "organisation": exp.add(("C-07", "E6"))
    if m is not None and m["declaration"]["nature"] != B["nature"]: exp.add(("C-16", "E1"))
    if m is not None and m["declaration"]["ecrivant"] != B["ecrivant"]: exp.add(("C-14", "E3"))
    calc["meme_ecrivant"] = A["ecrivant"] == B["ecrivant"]
    if calc["meme_ecrivant"]: exp.add(("C-14", "E5"))
    nd, pdd = [], []
    for g, r in (("A", A), ("B", B)):
        choisis = {x["code"] for x in r.get("regimes_choisis", [])}
        pts = r.get("points_de_donnee", [])
        agregee = lambda c, i: any(p["referentiel"] == c and i in p.get("lignes", []) for p in pts)
        # v0.3 (X1) : le régime d'un ancrage de comptabilité tenue est un régime choisi
        ancs = [r["ancrage"]] + [l["ancrage"] for l in r["lignes"] if "ancrage" in l]
        if any("traduction_uri_ref" in an and an.get("regime") not in choisis for an in ancs): exp.add(("C-15", "E4"))
        for l in r["lignes"]:
            for x in r.get("regimes_choisis", []):
                if not any(t["regime"] == x["code"] for t in l.get("traductions", [])) and not agregee(x["code"], l["id"]):
                    nd.append({"registre": g, "ligne": l["id"], "regime": x["code"]})
            # v0.3 (X2) : toute traduction TRADUITE dans un régime financier porte son mouvement M
            if any(t["statut"] == "TRADUITE" and t["regime"] in FIN and "mouvement" not in t for t in l.get("traductions", [])): exp.add(("C-15", "E4"))
            # v0.3 (X20) ; PR-64 : statut de durabilité contredit par les points de donnée → C-17, refus
            for t in l.get("traductions", []):
                if t["regime"] in DUR:
                    pointe = any(p["id"] == t.get("point_de_donnee") and p["referentiel"] == t["regime"] and l["id"] in p.get("lignes", []) for p in pts)
                    if (t["statut"] == "TRADUITE" and not pointe) or (t["statut"] != "TRADUITE" and agregee(t["regime"], l["id"])):
                        exp.add(("C-17", "E1"))
        ids = {l["id"] for l in r["lignes"]}
        # C-17 (v0.3, X20 ; noyau depuis la décision du porteur sur X21, n° 132) : points de donnée, PR-64 — six défauts
        # refusés (`bienForme`), le point non adossé marqué (E4). Même règle que le validateur ; valeurs prouvées en Lean.
        for p in pts:
            bf, ad = point_pr64(r, p)
            pdd.append({"registre": g, "point": p["id"], "bien_forme": bf, "adosse": ad})
            if not bf: exp.add(("C-17", "E1"))
            if not ad: exp.add(("C-17", "E4"))
        for x in r.get("reprises", []):
            s = x["source"]
            if s.get("est_total"): exp.add(("C-15", "E4"))
            if not s["concept"].startswith("ifrs-full:") and "ancrage_ifrs" not in s: exp.add(("C-15", "E2"))
            if not journal(r) or x["ligne"] not in ids: exp.add(("C-15", "E4"))
    calc["traductions_non_declarees"] = nd
    if pdd: calc["points_de_donnee"] = pdd
    if nd: exp.add(("C-15", "E5"))
    calc["journal_etendu"] = {g: (admissible(r) if journal(r) else None) for g, r in (("A", A), ("B", B))}
    if False in calc["journal_etendu"].values(): exp.add(("C-16", "E1"))
    a = B.get("association")
    if a is not None and m is not None:
        vs = [{"ligne": l["id"], "issue": issue_validation(B, l["valide_par"])} for l in B["lignes"] if "valide_par" in l]
        calc["validations"] = vs
        coll = m["declaration"]["nature"] == "collectifHumain"
        if not coll or any(v["issue"] == "refusee" for v in vs): exp.add(("C-16", "E1"))
        if coll and any(v["issue"] == "enAttente" for v in vs): exp.add(("C-16", "E3"))
        if "statut_organisation" not in a: exp.add(("C-16", "E5"))
        if A["titulaire"] == a["organisation"] and d.get("lien_entre_titulaires") not in ("SUBORDINATION", "CONTROLE", "MEME_GROUPE", "AUTRE"):
            exp.add(("C-16", "E5"))
    return exp, calc

def canon_dossier(d):
    """Décision n° 96 : identifiants déclarés équivalents ramenés au premier de leur classe,
    avant tout contrôle — même règle que `canonDossier` du validateur."""
    m = {}
    for cl in d.get("equivalences_identifiants", []):
        for x in cl: m.setdefault(x, cl[0])
    def f(v, k=None):
        if k == "equivalences_identifiants": return v
        if isinstance(v, dict): return {kk: f(vv, kk) for kk, vv in v.items()}
        if isinstance(v, list): return [f(x) for x in v]
        if isinstance(v, str): return m.get(v, v)
        return v
    return f(d)

def c10(d):
    """C-10 (décision n° 92) : instances désignées par les deux registres (désignation arrêtée),
    compositions concordantes (P2), formation non vide (P3) — même règle que le validateur."""
    A, B = d["registres"]["A"]["titulaire"], d["registres"]["B"]["titulaire"]
    ds = d.get("designations_controle", [])
    def compo(r, t):
        for x in ds:
            if x["registre"] == r and x["instance"] == t and x["mode"] == "arretee":
                return None if x.get("composition") is None else [(m["personne"], m["lie"]) for m in x["composition"]]
        return None
    def designe(r, t): return any(x["registre"] == r and x["instance"] == t and x["mode"] == "arretee" for x in ds)
    insts = list(dict.fromkeys(x["instance"] for x in ds))
    designees = [t for t in insts if designe(A, t) and designe(B, t)]
    communes, formations = [], []
    for t in designees:
        ca, cb = compo(A, t), compo(B, t)
        if ca is not None and cb is not None and set(ca) != set(cb): continue
        communes.append(t)
        if ca is not None and cb is not None:
            comp = [x for x in ds if x["registre"] == A and x["instance"] == t and x["mode"] == "arretee"][0]["composition"]
            nonvide = any(p not in (A, B) and not lie for p, lie in ca)
            formations.append((t, comp, nonvide))
    return {"designee": bool(designees), "commune": bool(communes),
            "formation": any(f[2] for f in formations) if communes else None, "formations": formations}

def lean_vecteur(name, d, a):
    """Propositions Lean pour un vecteur recevable dont `calculs` est complet."""
    enc = Enc(); codes = Enc()
    A, B = d["registres"]["A"], d["registres"]["B"]
    c = a["calculs"]; t = d["date_controle"]
    out = [f"namespace {name}", "", f"def RA : ProfRegPR35.Registre Nat := {registre(enc, A)}",
           f"def RB : ProfRegPR35.Registre Nat := {registre(enc, B)}"]
    def anc(r):
        an = r.get("ancrage", {})
        tr = opt(codes("tr:" + an["traduction_uri_ref"]) if "traduction_uri_ref" in an else None)
        co = opt(codes("co:" + json.dumps(an["inscription_communalite_uri_ref"], sort_keys=True)) if "inscription_communalite_uri_ref" in an else None)
        return f"⟨{tr}, {co}⟩"
    cA = f"⟨{enc(A['titulaire'])}, {anc(A)}⟩"; cB = f"⟨{enc(B['titulaire'])}, {anc(B)}⟩"
    ok_anc = c["ancrage"]["A"] and c["ancrage"]["B"] and c["titulaires_distincts"]
    out += ["", "-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)",
            f"example : ProfRegPR31.ancree {anc(A)} = {lb(c['ancrage']['A'])} := by decide",
            f"example : ProfRegPR31.ancree {anc(B)} = {lb(c['ancrage']['B'])} := by decide",
            f"example : decide (RA.titulaire ≠ RB.titulaire) = {lb(c['titulaires_distincts'])} := by decide",
            f"example : ProfRegPR31.ancreeDuale {cA} {cB} = {lb(ok_anc)} := by decide"]
    if not ok_anc:
        return out + ["", f"end {name}", ""]
    byid = {l["id"]: l for r in (A, B) for l in r["lignes"]}
    colA = "[" + ", ".join(ligne(enc, byid[i]) for i in c["etat_rapprochement"]["A_vers_B"]) + "]"
    colBids = c["etat_rapprochement"]["B_vers_A"]
    m = B.get("registre_du_milieu")
    if m is None:
        colB = "[" + ", ".join(ligne(enc, byid[i]) for i in colBids) + "]"
        out += ["", "-- C-04 état de rapprochement et écriture duale",
                f"example : ProfRegPR35.etatRapprochement RA RB = ({colA}, {colB}) := by decide",
                f"example : decide (ProfRegPR35.EcritureDuale RA RB) = {lb(not c['etat_rapprochement']['A_vers_B'] and not c['etat_rapprochement']['B_vers_A'])} := by decide"]
    else:
        dc, mt = m["declaration"], m["maintien"]
        assert dc["titulaire"] == B["titulaire"], "phase 1 : le titulaire de B est celui du registre du milieu"
        nat = ".milieu" if dc["nature"] == "milieu" else ".collectifHumain"
        inc = opt(codes("inc:" + dc["inclusion"]) if dc["inclusion"] is not None else None)
        itp = opt(enc(dc["interprete"]) if dc["interprete"] is not None else None)
        conc = "[" + ", ".join(str(enc(x)) for x in dc["concernes"]) + "]"
        out += ["", f"def decl : ProfRegPR37.DeclarationConcernes := ⟨{enc(dc['titulaire'])}, {nat}, {inc}, {conc}, "
                f"{enc(dc['ecrivant'])}, {itp}, .{dc['mode']}, {opt(dc['reexamen'])}⟩"]
        if mt is None:
            out.append("def mt : Option ProfRegPR37.MaintienMilieu := none")
        else:
            out.append(f"def mt : Option ProfRegPR37.MaintienMilieu := some ⟨{enc(mt['porteur'])}, {enc(mt['contrepartie'])}, "
                       f"{enc(mt['registre'])}, ⟨{mt['situation']['du']}, {mt['situation']['paye']}⟩, {mt['horizon']}, {codes('crit:' + mt['critere'])}⟩")
        out += ["def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩",
                "", "-- C-07 déclaration des concernés ; C-08 maintien structuré",
                f"example : ProfRegPR37.declarationValide decl {t} = {lb(c['milieu']['declaration_valide'])} := by decide",
                f"example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = {lb(c['milieu']['maintien_structure'])} := by decide",
                f"example : ProfRegPR37.bienForme RBm {t} = {lb(c['milieu']['bien_forme'])} := by decide",
                f"example : mt.map ProfRegPR23.MaintienCONV11.solde = {opt(c['milieu']['solde_maintien'])} := by decide",
                "", "-- C-04 (via PR-37) : colonne A = écart envers le titulaire",
                f"example : ProfRegPR37.ecartEnversMilieu {t} RA {enc(dc['titulaire'])} (some RBm) = {colA} := by decide"]
        if colBids is not None:
            colB = "[" + ", ".join(ligne(enc, byid[i]) for i in colBids) + "]"
            out.append(f"example : ProfRegPR35.ecart RB RA = {colB} := by decide")
        out.append(f"example : decide (ProfRegPR37.ecartEnversMilieu {t} RA {enc(dc['titulaire'])} (some RBm) = [] ∧ "
                   f"ProfRegPR37.bienForme RBm {t} = true ∧ ProfRegPR35.ecart RB RA = []) = {lb(c['ecriture_duale'])} := by decide")
    out += ["", "-- C-05 garde des deux silences",
            f"example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = "
            f"{lb(not ia(A) and not ia(B))} := by decide",
            "", "-- C-06 concordance (information)",
            f"example : decide (ProfRegPR35.Concordante RA RB) = {lb(c['concordante'])} := by decide"]
    if c.get("instance_commune") is not None:
        ds = d.get("designations_controle", [])
        dsl = "[" + ", ".join(f"⟨{enc(x['registre'])}, {enc(x['instance'])}, .{x['mode']}⟩" for x in ds) + "]"
        out += ["", "-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)",
                f"def ds : List ProfRegPR43.DesignationControle := {dsl}",
                f"example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = "
                f"{lb(c['instance_designee'])} := by decide"]
        # La règle des compositions divergentes (P2) n'a pas de prédicat ProfReg : elle est calculée ici
        # et par le validateur ; la formation de chaque instance retenue est prouvée en Lean.
        for k, (inst, comp, nonvide) in enumerate(c10(d)["formations"]):
            mb = "[" + ", ".join(f"⟨{enc(m['personne'])}, {lb(m['lie'])}⟩" for m in comp) + "]"
            out.append(f"example : (ProfRegPR60.formation ⟨{enc(inst)}, {mb}⟩ RA.titulaire RB.titulaire).isEmpty = "
                       f"{lb(not nonvide)} := by decide")
    if c.get("quatre_couples") is not None:
        out += ["", "-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)"]
        for q, (la, lbx, rem) in zip(c["quatre_couples"], quatre(d)):
            man = "[" + ", ".join(couple6(x) for x in q["couples_manquants"]) + "]"
            if la is not None and lbx is not None:
                w = f"⟨{t6(la['typage'])}, {t6(la['typage_interne'])}, {t6(lbx['typage'])}, {t6(lbx['typage_interne'])}⟩"
                out.append(f"example : ProfRegPR62.couplesManquants ProfRegPR29.branches0812 {w} = {man} := by decide")
            else:
                l = la or lbx
                out.append(f"example : ProfRegPR62.admisAvecLieu ProfRegPR29.branches0812 {t6(l['typage'])} "
                           f"{t6(l['typage_interne'])} ProfRegPR29.Lieu.unLivre = {lb(not q['couples_manquants'])} := by decide")
            for l, autre_t, autre in ((la, B["titulaire"], lbx), (lbx, A["titulaire"], la)):
                if l is not None and paire(l["typage"], l["typage_interne"], "d", "D-"):
                    mc = autre is not None and paire(autre["typage"], autre["typage_interne"], "e", "C-")
                    x3 = f"⟨{lb(l['contrepartie'] == autre_t)}, {lb(mc)}, {lb(l.get('reprise_produit_differe', False))}⟩"
                    x5 = f"⟨{x3}, {lb(bool(l.get('extinction_par_alea')))}, {lb(bool(l.get('clause_alea')))}⟩"
                    out.append(f"example : ProfRegPR29.bienFormeeDmoinsD2312 {x5} = {lb(not q['remise_fusionnee'])} := by decide")
                    out.append(f"example : (ProfRegPR29.bienFormeeDmoinsD2312 {x5} && !ProfRegPR29.bienFormeeDmoinsD2212 {x3}) = "
                               f"{lb(q.get('dette_eteinte_par_alea', False))} := by decide")
                    out.append(f"example : ProfRegPR29.livreDuClientAbsent {x3} = {lb(q.get('livre_du_client_absent', False))} := by decide")
    rj = [(g, r) for g, r in (("A", A), ("B", B)) if journal(r)]
    if rj:
        out += ["", "-- C-16 : journal étendu d'une organisation (PR-63)"]
        for g, r in rj:
            fam = {"financier": ".financier", "extraFinancier": ".extraFinancier"}
            regs = "[" + ", ".join(f"⟨{codes('reg:' + x['code'])}, {fam[x['famille']]}⟩" for x in r.get("regimes_choisis", [])) + "]"
            out.append(f"example : ProfRegPR63.admissible (⟨⟨{enc(r['titulaire'])}, []⟩, {enc(r['ecrivant'])}, {regs}⟩ : "
                       f"ProfRegPR63.JournalEtendu Nat) = {lb(admissible(r))} := by decide")
    if B.get("association") is not None and m is not None:
        asso = B["association"]
        st = {"ACCEPTE": ".accepte", "REFUSE": ".refuse"}.get(asso.get("statut_organisation"), ".nonSollicitee")
        org = "[" + ", ".join(str(enc(x)) for x in asso["organes"]) + "]"
        out += ["", "-- C-16 : registre d'un collectif associé, issue de la validation (PR-63)",
                f"def C : ProfRegPR63.RegistreAssocie Nat := ⟨RBm, {enc(asso['organisation'])}, {st}, {org}⟩"]
        for l in B["lignes"]:
            if "valide_par" in l:
                out.append(f"example : ProfRegPR63.issueValidation C {enc(l['valide_par'])} = .{issue_validation(B, l['valide_par'])} := by decide")
    for g, r in (("A", A), ("B", B)):
        if r.get("points_de_donnee"): out += lean_points(codes, r, g)
    if c.get("statut_ecart"):
        com = B["communication"]
        st = "[" + ", ".join("." + c["statut_ecart"][i] for i in c["etat_rapprochement"]["A_vers_B"]) + "]"
        out += ["", "-- C-11 statut de l'écart (PR-40)",
                f"example : (ProfRegPR40.ecartQualifie .{com} RA RB).map (·.2) = {st} := by decide"]
    return out + ["", f"end {name}", ""]

def coherence(path, d, a, regles):
    """L'effet attendu suit la table de règles ; l'issue suit l'ordre des effets."""
    err = []
    eff = {e["regle"]: e for e in a["effets"]}
    for e in a["effets"]:
        r = e["regle"]; de = regles[r].get("defect_effect", {})
        admis = {(de.get("code"), de.get("marqueur"))} | {(de.get("code"), m) for m in de.get("marqueurs_autres") or []} \
            | {(x.get("code"), x.get("marqueur")) for x in de.get("effets_autres") or []}
        if de.get("marqueur") is None: admis |= {(de.get("code"), None)}
        if (e["code"], e.get("marqueur")) not in admis:
            err.append(f"{r} : effet attendu {e['code']} {e.get('marqueur')}, absent de la table")
    c = a["calculs"]
    if a["schema_valide"] and c and "ancrage" in c:
        A, B = d["registres"]["A"], d["registres"]["B"]
        exp = {}
        e02, calc02 = v02(d)
        if not (c["ancrage"]["A"] and c["ancrage"]["B"]): exp["C-01"] = True
        elif c["titulaires_distincts"] and ("C-01", "E1") in e02: exp["C-01"] = True
        else:
            if not c["titulaires_distincts"]: e02, calc02 = set(), {}   # refus C-02 : le contrôle s'arrête
            for rg, _ in e02: exp[rg] = True
            for k, v in calc02.items():
                if k in c and c[k] != v: err.append(f"calcul {k} attendu {c[k]}, règle {v}")
            V = ("C-14", "C-15", "C-16", "C-17")
            if {(x["regle"], x["code"]) for x in a["effets"] if x["regle"] in V} != {x for x in e02 if x[0] in V}:
                err.append(f"effets v0.2/v0.3 attendus ≠ règle {sorted(e02)}")
            if not c["titulaires_distincts"]: exp["C-02"] = True
            elif d.get("lien_entre_titulaires") != "AUCUN": exp["C-12"] = True
            if not A["lignes"] and not B["lignes"]: exp["C-05"] = True
            if "milieu" in c:
                if not c["milieu"]["declaration_valide"]: exp["C-07"] = True
                if not c["milieu"]["maintien_structure"]: exp["C-08"] = True
            for r in (A, B):
                ic = r["ancrage"].get("inscription_communalite_uri_ref")
                if ic is not None:
                    tp = ic.get("triplet_porteur", {})
                    if not all(tp.get(k) for k in ("entite", "personne", "role")): exp["C-09"] = True
            qs = quatre(d)
            if qs:
                q4 = c.get("quatre_couples") or []
                if [(q.get("A"), q.get("B")) for q in q4] != [((x or {}).get("id"), (y or {}).get("id")) for x, y, _ in qs]:
                    err.append("quatre_couples : appariement attendu ≠ champs `miroir` du dossier")
                tenue = {"A": "traduction_uri_ref" in A["ancrage"], "B": "traduction_uri_ref" in B["ancrage"]}
                for q, (la, lbx, rem) in zip(q4, qs):
                    if q["remise_fusionnee"] != rem: err.append(f"quatre_couples {q.get('A')}/{q.get('B')} : remise_fusionnee")
                    if q.get("livre_du_client_absent", False) != livre_absent(d, la, lbx): err.append(f"quatre_couples {q.get('A')}/{q.get('B')} : livre_du_client_absent")
                    if q.get("dette_eteinte_par_alea", False) != par_alea(d, la, lbx): err.append(f"quatre_couples {q.get('A')}/{q.get('B')} : dette_eteinte_par_alea")
                    hd = []
                    for x, y, lieu in q["couples_manquants"]:
                        for l, g in ((la, "A"), (lbx, "B")):
                            if l is not None and {x, y} == {l["typage"], l["typage_interne"]} and lieu == "unLivre" \
                                    and tenue[g] and ({x, y} in ({"C+", "D+"}, {"C-", "D-"})) and [x, y, lieu] not in hd:
                                hd.append([x, y, lieu])
                    if q["hors_domaine"] != hd: err.append(f"quatre_couples {q.get('A')}/{q.get('B')} : hors_domaine {hd}")
                if any(q["remise_fusionnee"] or q["hors_domaine"] or q.get("livre_du_client_absent") or q.get("dette_eteinte_par_alea") for q in q4): exp["C-03"] = True
                if any(len(q["couples_manquants"]) > len(q["hors_domaine"]) for q in q4): exp["C-13"] = True
                vide = not c["etat_rapprochement"]["A_vers_B"] and not (c["etat_rapprochement"]["B_vers_A"] or [])
                if c["ecriture_duale"] != (vide and all(x is not None and y is not None for x, y, _ in qs)):
                    err.append("ecriture_duale : attendue fausse si une ligne à quatre couples est sans miroir")
            com = any("inscription_communalite_uri_ref" in r["ancrage"] for r in (A, B))
            if com:
                k = c10(d)
                if (k["designee"], k["commune"], k["formation"]) != (c.get("instance_designee"), c.get("instance_commune"), c.get("formation_arbitrage")):
                    err.append(f"C-10 : calculs attendus {c.get('instance_designee'), c.get('instance_commune'), c.get('formation_arbitrage')}, règle {k['designee'], k['commune'], k['formation']}")
                if not k["commune"] or not k["formation"]: exp["C-10"] = True
        if set(exp) != set(eff):
            err.append(f"effets attendus {sorted(eff)} ; la table et les calculs donnent {sorted(exp)}")
    rang = min((ORDRE[e["code"]] for e in a["effets"]), default=None)
    if ISSUE[rang] != a["issue"]:
        err.append(f"issue {a['issue']} ; l'ordre des effets donne {ISSUE[rang]}")
    return err

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lean-out", default=os.path.join(ROOT, "tests/lean/PiloteC_Vecteurs.lean"))
    args = ap.parse_args()
    schema = json.load(open(os.path.join(ROOT, "schema/ecriture_duale.schema.json"), encoding="utf-8"))
    val = jsonschema.Draft202012Validator(schema, format_checker=jsonschema.FormatChecker())
    regles = {}
    for f in sorted(glob.glob(os.path.join(ROOT, "rules/pilote_C/C-*.yaml"))):
        r = yaml.safe_load(open(f, encoding="utf-8")); regles[r["id"]] = r
    lean = ["-- SPDX-License-Identifier: AGPL-3.0-only",
            "-- GÉNÉRÉ par tools/check_vectors.py — NE PAS ÉDITER À LA MAIN.",
            "-- Chaque `example` fixe une valeur attendue d'un vecteur de tests/ ; `decide` l'établit",
            "-- contre les définitions de ProfReg (arbre de référence : corpus/_MANIFESTE_v5.7.md). Identités encodées en `Nat`.", "",
            "import ProfReg.PR31_BonneFormationDeclarative", "import ProfReg.PR35_EcritureDuale",
            "import ProfReg.PR37_RegistreDuMilieu", "import ProfReg.PR40_StatutDeLEcart",
            "import ProfReg.PR43_InstanceDeControle", "import ProfReg.PR60_InstanceInclusiveEtFormationDArbitrage",
            "import ProfReg.PR62_EcritureDualeQuatreCouples", "import ProfReg.PR63_JournalEtenduEtCollectifAssocie",
            "import ProfReg.PR64_PointsDeDonnee", ""]
    ok = True
    for att in sorted(glob.glob(os.path.join(ROOT, "tests/*/*/attendu.json"))):
        rep = os.path.dirname(att); rel = os.path.relpath(rep, os.path.join(ROOT, "tests"))
        d = json.load(open(os.path.join(rep, "dossier.json"), encoding="utf-8"))
        a = json.load(open(att, encoding="utf-8"))
        errs = [e.message for e in val.iter_errors(d)]
        if bool(errs) == a["schema_valide"]:
            print(f"ÉCHEC {rel} : schéma {'invalide' if errs else 'valide'}, attendu {'valide' if a['schema_valide'] else 'invalide'} {errs[:2]}"); ok = False; continue
        if a.get("version_retiree"):
            if not a["schema_valide"] and a["issue"] == "en_attente" and not a["effets"] and a["calculs"] is None \
                    and d.get("schema_version") != schema["properties"]["schema_version"]["const"]:
                print(f"ok    {rel} → en_attente (version du schéma retirée, décision E-7.3 (ii) ; v0.2 : n° 131)"); continue
            print(f"ÉCHEC {rel} : vecteur de version retirée mal formé"); ok = False; continue
        if a.get("cycle"):
            print(f"ok    {rel} → schéma {'valide' if a['schema_valide'] else 'invalide'} (cycle de vie)"); continue
        if a.get("hors_perimetre"):
            typ = [l["typage"] for g in ("A", "B") for l in d["registres"][g]["lignes"]]
            if a["schema_valide"] and a["issue"] == "en_attente" and not a["effets"] and a["calculs"] is None \
                    and any(t not in TYP for t in typ):
                print(f"ok    {rel} → en_attente (typage hors du périmètre inter-acteurs, décision n° 88)"); continue
            print(f"ÉCHEC {rel} : vecteur hors périmètre mal formé"); ok = False; continue
        d = canon_dossier(d)
        ce = coherence(rel, d, a, regles)
        if ce:
            print(f"ÉCHEC {rel} : " + " ; ".join(ce)); ok = False; continue
        if a["schema_valide"] and a["calculs"] and "ancrage" in a["calculs"]:
            lean += lean_vecteur("V_" + rel.replace("/", "_"), d, a)
        print(f"ok    {rel} → {a['issue']}")
    os.makedirs(os.path.dirname(args.lean_out), exist_ok=True)
    open(args.lean_out, "w", encoding="utf-8").write("\n".join(lean))
    print(f"Lean : {os.path.relpath(args.lean_out, ROOT)}")
    sys.exit(0 if ok else 1)

if __name__ == "__main__":
    main()
