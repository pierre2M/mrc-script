-- SPDX-License-Identifier: AGPL-3.0-only
import Lean.Data.Json

/-! # Décodage d'un dossier du pilote C (`schema/ecriture_duale.schema.json`)

Lecture seule des champs nécessaires au contrôle. Un champ requis absent ou
mal typé produit `DONNEE_MANQUANTE` (le motif nomme le champ). La conformité
complète au schéma est vérifiée séparément (`tools/check_vectors.py`, CI). -/

namespace MrcCheck
open Lean (Json)

structure AncrageJ where
  traduction  : Option String
  communalite : Option String   -- objet `inscription_communalite_uri_ref`, compressé
  tripletComplet : Bool          -- sans objet si `communalite = none`
  /-- v0.3 (décision X1) : régime financier de la traduction pointée ; exigé avec `traduction`. -/
  regime : Option String := none
  deriving Repr

/-- v0.3 : régimes financiers (en partie double, NT-ARCH §8.4) et référentiels de durabilité (§8.4ter). -/
def regimesFinanciers : List String := ["IFRS", "PCG", "M57", "CARE", "GESTION"]
def referentielsDurabilite : List String := ["ESRS_SET1", "ESRS_REVISES", "VS", "VSME", "IFRS_S1", "IFRS_S2"]

/-- v0.2 (E-2a) ; v0.3 (X2, X20) : statut de traduction d'une ligne dans un régime. -/
structure TradJ where
  regime : String
  statut : String
  /-- Traduction pointée (`traduction_uri_ref` en régime financier, `point_de_donnee` en durabilité). -/
  pointee : Bool
  /-- v0.3 (X20) : point de donnée du registre qui traduit la ligne (référentiel de durabilité). -/
  point : Option String
  mouvement : Option String
  deriving Repr

/-- v0.3 (décision X20 ; ontologie `mrc:PointDeDonnee`, F-2, F-3, F-4, F-7) : point de donnée d'un registre. -/
structure PointJ where
  id : String
  referentiel : String
  sorte : String
  perimetre : Option String
  valorimetre : Option String
  lignes : Array String
  deriving Repr

structure LigneJ where
  id : String
  contrepartie : String
  typage : String
  montant : Nat
  /-- Second côté de l'écriture dans le même livre (étape 3 : contrôle à quatre couples, PR-62). -/
  typageInterne : Option String := none
  /-- Ligne miroir chez l'autre titulaire (étape 3). -/
  miroir : Option String := none
  /-- v0.2 (décision D-1) : ancrage propre du côté ; `none` = celui du registre. -/
  ancrage : Option AncrageJ := none
  /-- v0.2 (E-2a) ; v0.3 : statuts de traduction. -/
  traductions : Array TradJ := #[]
  /-- v0.2 : arité déclarée. -/
  arite : Option String := none
  /-- v0.2 (PR-63) : validateur de l'écriture, pour un registre associé. -/
  validePar : Option String := none
  /-- v0.3 (F-7) : unités des mesures de la ligne (`mesures`). -/
  mesures : Array String := #[]
  /-- Décision n° 192 (JE-3) : la ligne se déclare reprise d'un produit constaté d'avance (couple `D− ↔ d`). -/
  repriseProduitDiffere : Bool := false
  /-- Décision n° 198 (CP-10) : l'aléa qui éteint la dette est nommé (couple `D− ↔ d`). -/
  aleaNomme : Bool := false
  /-- Décision n° 198 (CP-10) : la clause qui prévoit cet aléa est citée ; elle est déclarée, non lue. -/
  clauseCitee : Bool := false
  deriving Repr

structure DeclJ where
  titulaire : String
  nature : String
  inclusion : Option String
  concernes : Array String
  ecrivant : String
  interprete : Option String
  mode : String
  reexamen : Option Nat
  deriving Repr

structure MaintienJ where
  porteur : String
  contrepartie : String
  registre : String
  du : Nat
  paye : Nat
  horizon : Nat
  critere : String
  deriving Repr

/-- v0.2 : source d'une ligne reprise d'un dépôt ESEF (F-1). -/
structure RepriseJ where
  ligne : String
  concept : String
  ancrageIfrs : Option String
  estTotal : Bool
  deriving Repr

/-- v0.2 (E-3a, F-5 ; PR-63) : registre d'un collectif associé à une organisation. -/
structure AssociationJ where
  organisation : String
  statut : Option String
  organes : Array String
  deriving Repr

structure RegistreJ where
  titulaire : String
  /-- v0.2 : `organisation`, `milieu` ou `collectifHumain`. -/
  nature : String
  /-- v0.2 (D-2/V-a) : l'agent qui écrit le registre. -/
  ecrivant : String
  ancrage : AncrageJ
  lignes : Array LigneJ
  communication : Option String
  milieu : Option (DeclJ × Option MaintienJ)
  /-- v0.2 : régimes choisis (code, famille). -/
  regimes : Array (String × String) := #[]
  reprises : Array RepriseJ := #[]
  association : Option AssociationJ := none
  /-- v0.3 : périmètre déclaré (F-2) et points de donnée (X20). -/
  perimetre : Option String := none
  points : Array PointJ := #[]
  deriving Repr

/-- Un membre de la composition déclarée d'une instance (CONV-16 ; PR-60 `Membre`). -/
structure MembreJ where
  personne : String
  lie : Bool
  deriving Repr

structure DesigJ where
  registre : String
  inst : String
  mode : String
  composition : Option (Array MembreJ)   -- décision n° 92 : déclarée par le registre qui désigne
  deriving Repr

structure DossierJ where
  schemaVersion : String
  dossierId : String
  ntarch : String
  arbre : String
  date : Nat
  A : RegistreJ
  B : RegistreJ
  designations : Option (Array DesigJ)
  equivalences : Array (Array String)    -- décision n° 96 : classes d'identifiants d'une même entité
  lien : Option String                   -- décision n° 96 : lien déclaré entre les titulaires
  deriving Repr

abbrev D := Except String

def champ (j : Json) (k : String) (ctx : String) : D Json :=
  match j.getObjVal? k with
  | .ok v => .ok v
  | .error _ => .error s!"{ctx}.{k} absent"

def chaine (j : Json) (k ctx : String) : D String := do
  match (← champ j k ctx).getStr? with
  | .ok s => pure s
  | .error _ => throw s!"{ctx}.{k} : chaîne attendue"

def naturel (j : Json) (k ctx : String) : D Nat := do
  match (← champ j k ctx).getNat? with
  | .ok n => pure n
  | .error _ => throw s!"{ctx}.{k} : entier naturel attendu"

/-- Champ optionnel : absent ou `null` donnent `none`. -/
def optionnel (j : Json) (k : String) : Option Json :=
  match j.getObjVal? k with
  | .ok .null => none
  | .ok v => some v
  | .error _ => none

def booleen (j : Json) (k ctx : String) : D Bool := do
  match (← champ j k ctx).getBool? with
  | .ok b => pure b
  | .error _ => throw s!"{ctx}.{k} : booléen attendu"

def tableau (j : Json) (k ctx : String) : D (Array Json) := do
  match (← champ j k ctx).getArr? with
  | .ok a => pure a
  | .error _ => throw s!"{ctx}.{k} : tableau attendu"

def optChaine (j : Json) (k ctx : String) : D (Option String) :=
  match optionnel j k with
  | none => pure none
  | some v => match v.getStr? with
    | .ok s => pure (some s)
    | .error _ => throw s!"{ctx}.{k} : chaîne ou null attendu"


def optNaturel (j : Json) (k ctx : String) : D (Option Nat) :=
  match optionnel j k with
  | none => pure none
  | some v => match v.getNat? with
    | .ok n => pure (some n)
    | .error _ => throw s!"{ctx}.{k} : entier ou null attendu"

def decAncrage (j : Json) (ctx : String) : D AncrageJ := do
  let tr ← optChaine j "traduction_uri_ref" ctx
  let rg ← optChaine j "regime" ctx
  -- v0.3 (X1) : contrôlé par le schéma, rappelé ici.
  if tr.isSome && rg.isNone then throw s!"{ctx} : traduction_uri_ref sans regime (v0.3)"
  if tr.isNone && rg.isSome then throw s!"{ctx} : regime sans traduction_uri_ref"
  match optionnel j "inscription_communalite_uri_ref" with
  | none => pure { traduction := tr, communalite := none, tripletComplet := true, regime := rg }
  | some ic =>
    let tp := optionnel ic "triplet_porteur"
    let present (k : String) : Bool :=
      match tp.bind (fun t => optionnel t k) with
      | some (.str s) => !s.isEmpty
      | _ => false
    pure { traduction := tr, communalite := some ic.compress,
           tripletComplet := present "entite" && present "personne" && present "role", regime := rg }

def chaines (j : Json) (k ctx : String) : D (Array String) := do
  match optionnel j k with
  | none => pure #[]
  | some _ => (← tableau j k ctx).mapM fun c => match c.getStr? with
    | .ok s => pure s
    | .error _ => throw s!"{ctx}.{k} : chaînes attendues"

def decTraduction (j : Json) (ctx : String) : D TradJ := do
  let rg ← chaine j "regime" ctx
  let st ← chaine j "statut" ctx
  let uri ← optChaine j "traduction_uri_ref" ctx
  let pt ← optChaine j "point_de_donnee" ctx
  let mv ← optChaine j "mouvement" ctx
  -- E-2a, statut cohérent (ontologie `StatutCoherentShape`) ; v0.3 (X20) : en durabilité, le pointeur est un
  -- point de donnée, sans mouvement. Contrôlé par le schéma, rappelé ici.
  if referentielsDurabilite.contains rg then
    if uri.isSome || mv.isSome then throw s!"{ctx} : {rg} (durabilité) avec traduction_uri_ref ou mouvement"
    if st == "TRADUITE" && pt.isNone then throw s!"{ctx} : TRADUITE dans {rg} sans point_de_donnee"
    if st != "TRADUITE" && pt.isSome then throw s!"{ctx} : {st} avec un point de donnée"
  else
    if pt.isSome then throw s!"{ctx} : point_de_donnee hors d'un référentiel de durabilité"
    if st == "TRADUITE" && uri.isNone then throw s!"{ctx} : TRADUITE sans traduction_uri_ref"
    if st != "TRADUITE" && uri.isSome then throw s!"{ctx} : {st} avec une traduction pointée"
  pure ⟨rg, st, uri.isSome || pt.isSome, pt, mv⟩

def decLigne (j : Json) (ctx : String) : D LigneJ := do
  let m ← champ j "montant" ctx
  let anc ← match optionnel j "ancrage" with
    | none => pure none
    | some a => some <$> decAncrage a (ctx ++ ".ancrage")
  let trs ← match optionnel j "traductions" with
    | none => pure #[]
    | some _ => (← tableau j "traductions" ctx).mapM (decTraduction · (ctx ++ ".traductions"))
  let mes ← match optionnel j "mesures" with
    | none => pure #[]
    | some _ => (← tableau j "mesures" ctx).mapM (chaine · "unite" (ctx ++ ".mesures"))
  let rep ← match optionnel j "reprise_produit_differe" with
    | none => pure false
    | some _ => booleen j "reprise_produit_differe" ctx
  pure ⟨← chaine j "id" ctx, ← chaine j "contrepartie" ctx, ← chaine j "typage" ctx,
        ← naturel m "valeur" (ctx ++ ".montant"), ← optChaine j "typage_interne" ctx, ← optChaine j "miroir" ctx,
        anc, trs, ← optChaine j "arite" ctx, ← optChaine j "valide_par" ctx, mes, rep,
        (← optChaine j "extinction_par_alea" ctx).any (! ·.isEmpty), (← optChaine j "clause_alea" ctx).any (! ·.isEmpty)⟩

def decDecl (j : Json) (ctx : String) : D DeclJ := do
  let cs ← (← tableau j "concernes" ctx).mapM fun c => match c.getStr? with
    | .ok s => pure s
    | .error _ => throw s!"{ctx}.concernes : chaînes attendues"
  pure ⟨← chaine j "titulaire" ctx, ← chaine j "nature" ctx, ← optChaine j "inclusion" ctx, cs,
        ← chaine j "ecrivant" ctx, ← optChaine j "interprete" ctx, ← chaine j "mode" ctx,
        ← optNaturel j "reexamen" ctx⟩

def decMaintien (j : Json) (ctx : String) : D MaintienJ := do
  let s ← champ j "situation" ctx
  pure ⟨← chaine j "porteur" ctx, ← chaine j "contrepartie" ctx, ← chaine j "registre" ctx,
        ← naturel s "du" (ctx ++ ".situation"), ← naturel s "paye" (ctx ++ ".situation"),
        ← naturel j "horizon" ctx, ← chaine j "critere" ctx⟩

def decRegistre (j : Json) (ctx : String) : D RegistreJ := do
  let lignes ← (← tableau j "lignes" ctx).mapM (decLigne · (ctx ++ ".lignes"))
  let milieu ← match optionnel j "registre_du_milieu" with
    | none => pure none
    | some m => do
      let d ← decDecl (← champ m "declaration" (ctx ++ ".registre_du_milieu")) (ctx ++ ".registre_du_milieu.declaration")
      let mt ← match optionnel m "maintien" with
        | none => pure none
        | some x => some <$> decMaintien x (ctx ++ ".registre_du_milieu.maintien")
      pure (some (d, mt))
  let regimes ← match optionnel j "regimes_choisis" with
    | none => pure #[]
    | some _ => (← tableau j "regimes_choisis" ctx).mapM fun x =>
        return (← chaine x "code" (ctx ++ ".regimes_choisis"), ← chaine x "famille" (ctx ++ ".regimes_choisis"))
  let reprises ← match optionnel j "reprises" with
    | none => pure #[]
    | some _ => (← tableau j "reprises" ctx).mapM fun x => do
        let src ← champ x "source" (ctx ++ ".reprises")
        let tot ← match optionnel src "est_total" with
          | none => pure false
          | some _ => booleen src "est_total" (ctx ++ ".reprises.source")
        return (⟨← chaine x "ligne" (ctx ++ ".reprises"), ← chaine src "concept" (ctx ++ ".reprises.source"),
                 ← optChaine src "ancrage_ifrs" (ctx ++ ".reprises.source"), tot⟩ : RepriseJ)
  let asso ← match optionnel j "association" with
    | none => pure none
    | some a => pure (some ⟨← chaine a "organisation" (ctx ++ ".association"), ← optChaine a "statut_organisation" (ctx ++ ".association"),
                            ← chaines a "organes" (ctx ++ ".association")⟩)
  let points ← match optionnel j "points_de_donnee" with
    | none => pure #[]
    | some _ => (← tableau j "points_de_donnee" ctx).mapM fun x => do
        let c := ctx ++ ".points_de_donnee"
        return (⟨← chaine x "id" c, ← chaine x "referentiel" c, ← chaine x "sorte" c, ← optChaine x "perimetre" c,
                 ← optChaine x "valorimetre" c, ← chaines x "lignes" c⟩ : PointJ)
  pure ⟨← chaine j "titulaire" ctx, ← chaine j "nature" ctx, ← chaine j "ecrivant" ctx,
        ← decAncrage (← champ j "ancrage" ctx) (ctx ++ ".ancrage"), lignes,
        ← optChaine j "communication" ctx, milieu, regimes, reprises, asso, ← optChaine j "perimetre" ctx, points⟩

def decDossier (j : Json) : D DossierJ := do
  let r ← champ j "reference" "dossier"
  let regs ← champ j "registres" "dossier"
  let eqs ← match optionnel j "equivalences_identifiants" with
    | none => pure #[]
    | some _ => (← tableau j "equivalences_identifiants" "dossier").mapM fun c => do
        match c.getArr? with
        | .ok a => a.mapM fun x => match x.getStr? with
            | .ok s => pure s
            | .error _ => throw "dossier.equivalences_identifiants : chaîne attendue"
        | .error _ => throw "dossier.equivalences_identifiants : tableau attendu"
  let ds ← match optionnel j "designations_controle" with
    | none => pure none
    | some _ => some <$> (← tableau j "designations_controle" "dossier").mapM fun x => do
        let comp ← match optionnel x "composition" with
          | none => pure none
          | some _ => some <$> (← tableau x "composition" "designation").mapM fun m =>
              return (⟨← chaine m "personne" "membre", ← booleen m "lie" "membre"⟩ : MembreJ)
        return ⟨← chaine x "registre" "designation", ← chaine x "instance" "designation",
                ← chaine x "mode" "designation", comp⟩
  pure ⟨← chaine j "schema_version" "dossier", ← chaine j "dossier_id" "dossier",
        ← chaine r "ntarch_sha256" "reference", ← chaine r "profreg_arbre" "reference",
        ← naturel j "date_controle" "dossier",
        ← decRegistre (← champ regs "A" "registres") "registres.A",
        ← decRegistre (← champ regs "B" "registres") "registres.B", ds, eqs,
        ← optChaine j "lien_entre_titulaires" "dossier"⟩

/-- **Décision n° 96 — identité des entités.** Un identifiant déclaré équivalent à d'autres est
    ramené au premier de sa classe, avant tout contrôle : C-02, PR-37, PR-39 et PR-60 comparent
    alors des entités déclarées, non des identifiants. -/
def canonId (eqs : Array (Array String)) (s : String) : String :=
  match eqs.find? (·.contains s) with
  | some c => c.getD 0 s
  | none => s

def canonDossier (d : DossierJ) : DossierJ :=
  let c := canonId d.equivalences
  let lig (l : LigneJ) : LigneJ := { l with contrepartie := c l.contrepartie, validePar := l.validePar.map c }
  let decl (x : DeclJ) : DeclJ :=
    { x with titulaire := c x.titulaire, concernes := x.concernes.map c, ecrivant := c x.ecrivant,
             interprete := x.interprete.map c }
  let mt (m : MaintienJ) : MaintienJ :=
    { m with porteur := c m.porteur, contrepartie := c m.contrepartie, registre := c m.registre }
  let reg (r : RegistreJ) : RegistreJ :=
    { r with titulaire := c r.titulaire, ecrivant := c r.ecrivant, lignes := r.lignes.map lig,
             milieu := r.milieu.map fun p => (decl p.1, p.2.map mt),
             association := r.association.map fun a => { a with organisation := c a.organisation, organes := a.organes.map c } }
  let des (x : DesigJ) : DesigJ :=
    { x with registre := c x.registre, inst := c x.inst,
             composition := x.composition.map (·.map fun m => { m with personne := c m.personne }) }
  { d with A := reg d.A, B := reg d.B, designations := d.designations.map (·.map des) }

end MrcCheck
