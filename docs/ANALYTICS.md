# Analytics batch ShopFlow

## Architecture et périmètre

Implémentation du 2026-10-30 : SQL PostgreSQL versionné, Python, exports locaux.
Aucun dashboard, dbt, orchestration ou streaming ajouté. Olist est historique.
La roadmap entière n'est pas déclarée terminée : dbt et la démonstration complète
de reprise/rollback du pipeline d'ingestion restent notamment à réaliser.

```mermaid
flowchart LR
    CSV[CSV validés] --> RAW[9 tables Raw]
    RAW --> STG[9 vues Staging]
    STG --> M[4 dimensions et 3 faits Marts]
    STG --> GEO[geo_zip_reference]
    GEO --> M
    M --> SQL[SELECT versionnés]
    RAW --> Q[Contrôles et couverture]
    STG --> Q
    M --> Q
    SQL --> PY[Python : snapshot en lecture seule]
    Q --> PY
    PY --> OUT[CSV et JSON par exécution]
    OUT --> FUTURE[Dashboard futur]
```

Analytics réutilise les tables déjà alimentées et ne les rafraîchit pas.
Grains distincts : commande, article de commande, enregistrement de paiement.
Articles et paiements sont agrégés séparément avant toute jointure financière.
Les SELECT plutôt que de nouvelles tables évitent de dupliquer les données ;
en contrepartie, les calculs sont refaits à chaque exécution. Python charge les
résultats agrégés et détails d'exceptions, jamais toutes les sources dans Pandas.

## Prérequis et commande

PostgreSQL doit déjà fonctionner et les tables/vues être alimentées. Ne pas
lancer Docker automatiquement. Utiliser Python 3.11 du venv du projet.
psycopg 3.3.6 et python-dotenv 1.2.4 étaient déjà installés et sont désormais
déclarés dans requirements.txt, sans installation. Une reconstruction complète
du venv neuf n'a pas été testée ; les transitives ne sont pas toutes verrouillées.

La connexion existante charge .env à la racine sans remplacer les variables
d'environnement déjà présentes. Variables : SHOPFLOW_DB_HOST, SHOPFLOW_DB_PORT,
SHOPFLOW_DB_NAME, SHOPFLOW_DB_USER, SHOPFLOW_DB_PASSWORD. .env.example fournit
un modèle sans secret réel. Ne pas copier ses valeurs sur un .env existant.

Depuis la racine :

```powershell
.\.venv\Scripts\python.exe -B -m src.analytics.run_analytics
$LASTEXITCODE
```

Options : --output-dir data/analytics, --statement-timeout-ms 60000 (positif).
Code 0 : calculs et contrôles réussis ; 1 : dépendances absentes ou contrôle
critique échoué ; 2 : erreur de configuration, connexion, SQL ou export.
Connexion fermée même en cas d'erreur, identifiants non imprimés.

## Contrat commun

- BRL ; valeurs brutes, jamais assimilées au chiffre d'affaires net comptable.
  Remboursements non documentés. Aucun montant multiplié par les mensualités.
- Tous les statuts et lignes review inclus, sauf filtre delivered pour livraison.
  Les 273 commandes review ne sont pas supprimées.
- Date commerciale : purchase_date, issue du jour d'achat source, sans conversion
  de fuseau inventée. Les timestamps Olist sont sans fuseau explicite.
- SUM/AVG ignorent NULL. Sans montant connu : NULL, pas un faux zéro.
  COUNT compte les lignes au grain indiqué. Division par zéro : NULLIF, donc NULL.
- Aucun arrondi SQL ; les décimaux NUMERIC restent exacts. Arrondi à l'affichage.

| Résultat / SQL | Formule, source | Grain, filtre, NULL et unité |
|---|---|---|
| kpi_summary : total_orders | COUNT(*) de fact_orders | Commandes, tous statuts, entier |
| gross_order_value_brl | SUM(order_total) | Articles + livraison ; montants NULL ignorés, BRL |
| average_basket_brl | AVG(order_total) | Dénominateur COUNT(order_total), BRL/commande à montant connu |
| distinct_customers | COUNT(DISTINCT customer_unique_id), dim_customers JOIN fact_orders | Clients ayant commandé ; NULL ignoré ; customer_id ne désigne pas un client récurrent |
| ordered_items | COUNT(*) de fact_order_items | Lignes d'article, pas somme de order_item_id |
| recorded_payments_brl | SUM(payment_value) de fact_payments | Paiements enregistrés, BRL |
| late_rate_pct | 100 × delivered avec delay>0 / delivered avec delay connu | Jours calendaires, pourcentage, dates inexploitables exclues |
| multiple_payment_orders | COUNT des groupes order_id avec COUNT(*)>1, fact_payments | Commandes, pas mensualités |
| orders_by_status | COUNT et SUM(order_total) par statut | Tous statuts observés, somme NULL conservée |
| payments_by_type | COUNT, COUNT(DISTINCT order_id), SUM(payment_value) par type | Une commande peut avoir plusieurs méthodes : ne pas sommer ces comptes distincts |
| multiple_payments | Comptes de commandes et somme payée par nombre de paiements | Distribution complémentaire |
| monthly | COUNT, COUNT(order_total), SUM, AVG par mois d'achat | Calendrier dim_date ; commandes et BRL |
| yearly / quarterly | Mêmes agrégats par année / trimestre | dim_date délimite les périodes, indicateur intérieur explicite |
| top_products | Top 10 SUM(price) par produit, JOIN dim_products | Hors livraison, tous statuts, tri stable par ID à égalité |
| categories / top_categories | COUNT(*) et SUM(price) par catégorie PT/EN | Articles et BRL hors livraison ; catégories/traductions NULL conservées ; top 10 séparé |
| sellers / top_sellers | COUNT articles, COUNT commandes distinctes, SUM(price) par vendeur | Tous vendeurs avec articles ; hors livraison ; top 10 séparé |
| seller_states | Vendeurs enregistrés, articles et SUM(price) par État | LEFT JOIN dim_sellers ; vendeurs sans articles conservés, montant NULL si aucun connu |
| delivery | AVG(delivery_days), retards, taux, AVG(delay) FILTER delay>0 | delivered ; dénominateurs connus explicites, jours calendaires |
| financial_summary | Articles et paiements agrégés séparément par commande | Tolérance exacte 0 BRL, détails ci-dessous |
| financial_exceptions | Détails dont statut différent de equal | Inconnus et écarts conservés |
| coverage | Anti-jointures Raw | Couverture, pas rejet automatique |
| source_quality | COUNT par table Raw et quality_status | Qualité existante conservée |
| source_volumes | COUNT Raw et attendu de l'extraction | Contrat spécifique au snapshot local |
| quality_checks | Volumes, clés, références, calculs, qualité | Nombre d'échecs attendu zéro |

### Calendrier et croissance

26 mois entre septembre 2016 et octobre 2018, issus de dim_date entre le
premier et le dernier mois d'achat. Sans commandes : orders=0, montant=0,
panier=NULL. Avec commandes mais montants tous inconnus : montant et panier=NULL.

previous_value_brl utilise LAG. growth_pct = 100 × (valeur − précédente) /
précédente, seulement si les deux mois sont intérieurs à l'extraction et si
la valeur précédente est positive. Premier et dernier mois sont considérés
potentiellement incomplets ; aucune croissance publiée les impliquant.
interior_month et interior_period ne garantissent pas une source exhaustive :
les périodes intérieures peuvent aussi être sous-observées. Aucune projection
ni annualisation ; montants annuels/trimestriels aux bornes descriptifs.

### Livraison

Les délais hérités de Marts sont des différences de dates : livraison moins
achat, livraison moins estimation. Une livraison le même jour que l'estimation
n'est pas tardive, même avec une heure plus tardive. Ne pas mélanger les
6 534 retards calendaires avec les 7 826 par timestamp de l'audit Staging.
Huit commandes delivered sans délai exploitable sont exclues du dénominateur
96 470, sans remplissage.

### Réconciliation financière

Attendu = SUM(total_item_value), transport inclus ; enregistré = SUM(payment_value).
Différence = payé − articles. Positif signifie paiement supérieur, sans déduire
un remboursement, une perte ou un profit.

Statuts exclusifs des détails : no_items, sinon no_payments, sinon unknown_amount,
sinon equal/overpaid/underpaid. Les compteurs « sans articles » et « sans paiements »
du résumé sont indépendants et peuvent se chevaucher : ne pas les additionner
pour déduire un nombre distinct de commandes.

comparable_difference_brl somme seulement les différences des deux montants connus.
global_difference_brl = tous paiements − tous articles, incluant notamment les
paiements des commandes sans articles. Aucun écart réel corrigé ou masqué.

## Contrôles et publication

51 contrôles techniques :
9 volumes Raw/Staging ; 6 volumes Staging/Marts ; 14 unicité/présence des clés
des sept Marts ; 6 références (client, commandes, produit, vendeur, calendrier) ;
3 contrôles des montants article/commande/paiement ; 3 conservations de statuts
qualité des faits ; 1 contrôle des délais dérivés ; 9 volumes attendus du snapshot.

Les attendus sont explicites dans source_volumes.sql : ils correspondent aux
fichiers locaux, pas à une contrainte universelle Olist. Une future extraction
nécessite une mise à jour délibérée de ce contrat.

Erreurs techniques bloquantes ; écarts financiers réels et absences
d'articles/paiements/avis/traductions/préfixes restent des observations métier.
Ces contrôles ne prouvent pas l'exactitude complète des valeurs, la fraîcheur
de l'historique ou l'absence de toute corruption. Les volumes seuls ne prouvent
pas l'identité de toutes les valeurs des dimensions.

Transaction REPEATABLE READ READ ONLY : un snapshot cohérent pour toute
l'exécution. Timeout 60 s par requête, connexion 5 s par défaut.
max_parallel_workers_per_gather=0 et jit=off uniquement dans la transaction.
Le premier essai avait saturé la mémoire partagée Docker (/PostgreSQL,
DiskFull 53100) lors des contrôles parallèles ; aucun réglage global changé.
C: reste limité en espace. Aucun gros export de source.

```text
data/analytics/                 # ignoré par Git
  latest.json                  # dernier succès et SHA256 des fichiers
  runs/<run_id>/
    report.json                # KPI, contrôles, observations, métadonnées
    kpi_summary.csv
    monthly.csv
    ...                        # un CSV pour chacun des 20 SELECT
```

Une réexécution crée un nouveau snapshot, sans supprimer les anciens.
latest.json est remplacé atomiquement après écriture complète réussie.
Contrôle critique échoué : report.json de statut failed, aucun CSV publié,
latest.json inchangé. Erreur SQL/connexion : arrêt avant publication ; ancien
succès historique conservé, horodatage à vérifier. Une écriture partielle
échouée ne change pas le pointeur.

Le dashboard devra ouvrir latest.json, vérifier les empreintes et charger
le rapport référencé ; ne pas choisir un dossier arbitraire. Afficher run_id,
snapshot_at et les filtres. JSON : décimaux exacts sous forme de chaînes, dates
ISO, inconnus null. CSV UTF-8 : NULL et chaîne vide sont tous deux vides ;
le JSON reste la référence pour les distinguer. Pas de publication publique
automatique ; des IDs figurent dans les détails. Rétention manuelle à prévoir.

## Reconstruction SQL

Scripts versionnés pour une base cible choisie explicitement :
1. create_raw_tables.sql : capture des types, identités, PK et CHECK du
   catalogue ; neuf tables absentes créées, aucun CSV chargé.
2. Ingestion existante des CSV validés (src/ingestion), pas relancée ici.
   Le loader Geolocation existant remplace les lignes : risque non modifié.
3. create_staging_views.sql : dix vues capturées, prérequis Raw ;
   CREATE OR REPLACE VIEW à appliquer délibérément.
4. create_marts.sql : DDL et SELECT, crée/alimente seulement les tables
   absentes, dimensions avant faits. Table existante même vide laissée intacte.

Exemple si psql est installé et les variables de connexion PostgreSQL définies
par l'opérateur, sur une base cible vide explicitement sélectionnée :

```powershell
psql -X -v ON_ERROR_STOP=1 -f sql/create_raw_tables.sql
# Puis ingestion des CSV validés dans cette base cible.
psql -X -v ON_ERROR_STOP=1 -f sql/create_staging_views.sql
psql -X -v ON_ERROR_STOP=1 -f sql/create_marts.sql
```

Ces commandes d'écriture ne sont pas lancées par run_analytics. Le bootstrap
reproduit le calendrier observé 2016–2020 (1 827 dates), à étendre pour de nouvelles
sources. Les codes postaux entiers hérités de Raw/Marts ne représentent plus
les zéros initiaux pourtant conservés dans les CSV : aucun changement de type
silencieux. Coordonnées vendeur moyennes par préfixe, pas positions individuelles.

Reconstruction testée sur trois commandes dans pg_temp, dépendances liées,
dix vues et sept Marts, double application et contrôles réussis.
Aucun bootstrap appliqué aux schémas permanents, aucune base vierge complète
chargée. Idempotence du bootstrap = tables existantes intactes ; ni migration
automatique de schéma ni rafraîchissement après ingestion. Le refresh Marts
reste à concevoir : les contrôles le surveillent mais ne le réalisent pas.

## Résultats réels du 2026-10-30

Les tableaux temporels, classements et distributions détaillés sont dans
[ANALYTICS_RESULTS.md](ANALYTICS_RESULTS.md). Les résultats suivants sont une
capture datée ; les nouveaux calculs se consultent via latest.json.

Base shopflow_db, PostgreSQL 17.11 :

| Indicateur | Résultat |
|---|---:|
| Commandes / montant connu | 99 441 / 98 666 |
| Valeur brute commandes, livraison incluse | 15 843 553,24 BRL |
| Panier moyen, arrondi pour lecture | 160,58 BRL |
| Clients distincts | 96 096 |
| Articles | 112 650 |
| Paiements enregistrés | 16 008 872,12 BRL |
| Commandes multi-paiements | 2 961 |
| Livrées / délai connu | 96 478 / 96 470 |
| Retards / taux | 6 534 / 6,77309 % |
| Livraison moyenne / retard moyen des tardives | 12,49685 / 10,62014 jours |
| Comparables financières | 98 665 |
| Égales / paiement supérieur / inférieur | 98 089 / 367 / 209 |
| Sans articles / sans paiement | 775 / 1 |
| Différence des comparables | +2 870,39 BRL |
| Différence globale paiements − articles | +165 318,88 BRL |
| Produits sans catégorie / sans traduction | 610 / 13 |
| Commandes sans avis | 768 |
| Sellers / Customers sans préfixe Geolocation | 7 / 278 lignes |

Deux catégories non traduites conservées : pc_gamer (3 produits) et
portateis_cozinha_e_preparadores_de_alimentos (10). Aucun ajout automatique.
Qualité Raw Orders : 99 168 valid / 273 review, huit autres tables toutes valid
selon les contrats existants. Les 51 contrôles techniques passent.
Un passage a mesuré 8,438 s de collecte, dont 2,000 s pour quality_checks :
mesure ponctuelle, pas benchmark garanti ni mesure du pic mémoire.

## Tests PowerShell et suite

```powershell
# Sans PostgreSQL : tests historiques et unitaires, intégration Analytics ignorée.
.\.venv\Scripts\python.exe -B -m pytest -q -p no:cacheprovider --ignore=tests/test_orders_ingestion.py --ignore=tests/test_database_connection.py

# Intégration explicite : petites fixtures PostgreSQL temporaires et contrôles réels.
$env:SHOPFLOW_RUN_ANALYTICS_INTEGRATION='1'
$env:PGCONNECT_TIMEOUT='5'
.\.venv\Scripts\python.exe -B -m pytest -q -p no:cacheprovider --ignore=tests/test_orders_ingestion.py
Remove-Item Env:SHOPFLOW_RUN_ANALYTICS_INTEGRATION
.\.venv\Scripts\python.exe -B -m pip check
git diff --check
```

Le test historique test_orders_ingestion.py appelle le loader sur raw.orders
permanent : exclu pour préserver les données, non déclaré réussi.
Aucun test préexistant modifié. Résultats finaux et intégrité : PROGRESS.md.
Choisir le prochain incrément avec l'étudiant ; aucun dashboard ou nouvelle
phase automatiquement commencé.

