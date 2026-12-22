# Audit préalable Analytics — 2026-10-30

## Constat réel avant développement

AGENTS.md, PROGRESS.md, README, ingestion, SQL, tests et catalogue PostgreSQL
examinés. Connexion existante fonctionnelle, shopflow_db, PostgreSQL 17.11.
Audit en lecture seule, aucune relance d'ingestion, Docker ou WSL.
C: 1,806 Gio libres au début ; 8 Go RAM annoncés. Le venv existant contient
psycopg 3.3.6 et python-dotenv 1.2.4, absents du requirements initial.

| Source Raw | Lignes | Vue Staging |
|---|---:|---|
| orders | 99 441 | stg_orders |
| customers | 99 441 | stg_customers |
| products | 32 951 | stg_products |
| sellers | 3 095 | stg_sellers |
| order_items | 112 650 | stg_order_items |
| payments | 103 886 | stg_payments |
| reviews | 99 224 | stg_reviews |
| category_translation | 71 | stg_category_translation |
| geolocation | 1 000 163 | stg_geolocation |

Total Raw : 1 550 922. Chacune des neuf vues garde le volume Raw.
geo_zip_reference : 19 015 lignes, une moyenne par préfixe ; pas un
référentiel officiel. Orders : 99 168 valid et 273 review ; autres sources valid.

| Marts déjà présent et alimenté | Lignes | Clé primaire et références observées |
|---|---:|---|
| dim_customers | 99 441 | customer_id |
| dim_products | 32 951 | product_id |
| dim_sellers | 3 095 | seller_id |
| dim_date | 1 827 | date_id ; 2016-01-01 à 2020-12-31 |
| fact_orders | 99 441 | order_id ; FK customer_id et purchase_date |
| fact_order_items | 112 650 | (order_id, order_item_id) ; FK commande, produit, vendeur |
| fact_payments | 103 886 | (order_id, payment_sequential) ; FK commande |

Colonnes et types lus dans information_schema et pg_catalog : IDs varchar,
montants NUMERIC, purchase_date DATE, compteurs/délais INTEGER, statuts TEXT.
PK et FK confirmées dans pg_constraint. Les scripts ajoutés capturent les
types et contraintes observés ; ils ne sont pas des contraintes officielles Olist.

Les faits conservent quality_status ; le détail quality_issue_count/issues reste
dans Raw et Staging. Le contrôle Analytics ne supprime ni ne modifie cette qualité.
Les préfixes postaux SQL sont déjà entiers, contrairement aux CSV texte ; aucune
migration de type effectuée. Les coordonnées vendeurs ne sont pas individuelles.

## Dépôt et manques identifiés

- src/ingestion/config.py décrit neuf sources et les CSV validés. Le loader
  générique charge par lots de 5 000 lignes ; son chemin Geolocation effectue
  un remplacement de table. Il n'est pas exécuté pendant cette mission.
- sql/create_remaining_tables.sql définit six Raw, sans les trois autres ni
  la création complète du schéma. Il est conservé.
- sql/create_staging_views.sql capturait déjà dix vues ; présent au démarrage,
  conservé sans modification. Son état non suivi initial n'est pas écrasé.
- Aucun SQL Marts ni couche Analytics dans le dépôt au démarrage ; les sept
  tables Marts existaient cependant dans PostgreSQL, créées précédemment.
- README et suivi contenaient des constats anciens « Marts absent » ou
  « PostgreSQL non implémenté ». Le bilan courant est actualisé ; l'historique
  du suivi est conservé.
- Le test historique test_orders_ingestion.py écrit sur raw.orders permanent :
  il ne doit pas être relancé dans un audit qui préserve les données.

## Réponse implémentée et limites

Ajouts : DDL complet Raw, bootstrap Marts pour tables absentes seulement,
20 SELECT Analytics, exécuteur en lecture seule, CSV/JSON, tests et documentation.
Les scripts permanents de bootstrap ne sont pas appliqués à la base courante.
Leur double application a été testée sur des objets pg_temp et trois commandes.
Ce test ne prouve pas un rechargement complet de 1,55 million de lignes dans
une nouvelle base. Le refresh des faits après ingestion reste une tâche distincte.

Premier essai Analytics : erreur DiskFull 53100 sur un segment /PostgreSQL
de mémoire partagée pendant les contrôles parallèles. Désactivation du
parallélisme dans la seule session Analytics, pas de modification Docker/WSL
ou de réglage global. Nouvelle exécution réussie, 51 contrôles techniques.
Les 576 écarts financiers et autres absences source restent visibles.

Les fichiers antérieurs de code, tests, SQL et données sont protégés par
comparaison SHA256 avant/après ; résultat final consigné dans PROGRESS.md.
Aucune suppression, correction de données, réinitialisation Git ou publication.
Voir ANALYTICS.md pour formules, résultats et commandes.
