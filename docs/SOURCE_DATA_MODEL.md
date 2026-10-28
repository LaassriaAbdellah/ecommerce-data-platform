# Modèle relationnel source — phase 1

État local observé le 2026-10-24. Ce document décrit les neuf CSV, pas des tables PostgreSQL créées ni un schéma dimensionnel futur. Les clés candidates et cardinalités ci-dessous sont **observées localement**, sans garantie officielle générale d'Olist.

Voir [le dictionnaire](DATA_DICTIONARY.md), [le bilan qualité](PHASE1_QUALITY_SUMMARY.md) et [la provenance](DATA_PROVENANCE.md). Les bornes par commande ont été recalculées pendant cette documentation.

## Grain et clés candidates

| Table logique | Fichier CSV | Grain observé | Clé candidate / limite |
|---|---|---|---|
| Orders | olist_orders_dataset.csv | Commande | order_id |
| Customers | olist_customers_dataset.csv | Enregistrement client lié à une commande | customer_id ; customer_unique_id rapproche les récurrents, sans unicité |
| Order Items | olist_order_items_dataset.csv | Ligne/article dans une commande | (order_id, order_item_id) |
| Payments | olist_order_payments_dataset.csv | Paiement déclaré d'une commande | (order_id, payment_sequential) |
| Products | olist_products_dataset.csv | Produit déclaré | product_id |
| Sellers | olist_sellers_dataset.csv | Vendeur déclaré | seller_id |
| Reviews | olist_order_reviews_dataset.csv | Association avis/commande | (review_id, order_id), ni l'un ni l'autre seul |
| Geolocation | olist_geolocation_dataset.csv | Observation géographique | Aucune clé unique démontrée ; préfixe et ligne complète peuvent se répéter |
| Category Translation | product_category_name_translation.csv | Correspondance portugaise/anglaise | product_category_name ; unicité anglaise non imposée |

Les identifiants opaques ne sont pas présumés UUID ni convertis en entiers. Les relations par préfixe utilisent un texte de cinq chiffres, sans perdre de zéro initial.

## Diagramme Mermaid

Les entités montrent les principaux champs de liaison seulement ; les 52 colonnes sont décrites dans le dictionnaire. Aucun marqueur PK/FK ne prétend créer ou garantir une contrainte SQL. Légende : || = un ; |o = zéro ou un à gauche ; o{ = zéro ou plusieurs ; |{ = un ou plusieurs ; }o = zéro ou plusieurs à gauche. Les traits pointillés n'ont pas valeur de contrainte physique ; les deux liens postaux sont des couvertures plusieurs-à-plusieurs.

```mermaid
erDiagram
    CUSTOMERS ||..|| ORDERS : "customer_id - observe 1 a 1"
    ORDERS ||..o{ ORDER_ITEMS : "order_id"
    PRODUCTS ||..|{ ORDER_ITEMS : "product_id"
    SELLERS ||..|{ ORDER_ITEMS : "seller_id"
    ORDERS ||..o{ PAYMENTS : "order_id"
    ORDERS ||..o{ REVIEWS : "order_id"
    CATEGORY_TRANSLATION |o..|{ PRODUCTS : "categorie - couverture"
    GEOLOCATION }o..o{ CUSTOMERS : "prefixe - couverture"
    GEOLOCATION }o..o{ SELLERS : "prefixe - couverture"

    CUSTOMERS {
        string customer_id
        string customer_unique_id
        string customer_zip_code_prefix
    }
    ORDERS {
        string order_id
        string customer_id
    }
    ORDER_ITEMS {
        string order_id
        integer order_item_id
        string product_id
        string seller_id
    }
    PAYMENTS {
        string order_id
        integer payment_sequential
    }
    PRODUCTS {
        string product_id
        string product_category_name
    }
    SELLERS {
        string seller_id
        string seller_zip_code_prefix
    }
    REVIEWS {
        string review_id
        string order_id
    }
    GEOLOCATION {
        string geolocation_zip_code_prefix
        number geolocation_lat
        number geolocation_lng
    }
    CATEGORY_TRANSLATION {
        string product_category_name
        string product_category_name_english
    }
```

Les types du diagramme sont des représentations logiques pour la lecture, pas des DDL. Le diagramme illustre le fichier inspecté ; un changement de données peut modifier ces cardinalités et impose de réévaluer le contrat.

## Cardinalités observées et caractère des relations

| Relation | Cardinalité observée | Contrat actuel / couverture |
|---|---|---|
| Customer ID ↔ Order | Un enregistrement client par commande et une commande par customer_id ; 99 441 de chaque | Référence obligatoire côté Orders ; aucun ID inconnu. Ne pas confondre avec une personne, qui peut acheter plusieurs fois. |
| Order → Items | 0 à 21 lignes par commande ; 9 803 commandes à plusieurs lignes | Chaque Item a une commande connue ; inverse facultatif selon statut : 775 commandes sans Item. |
| Product → Items | 1 à 527 lignes par produit dans ce fichier ; 32 951 produits utilisés | product_id obligatoire dans Item ; existence vérifiée au bilan inter-tables, pas par une règle de référence dans order_items_validator. |
| Seller → Items | 1 à 2 033 lignes par vendeur ; 3 095 vendeurs utilisés | seller_id obligatoire dans Item ; existence contrôlée séparément par Sellers et au bilan. |
| Order → Payments | 0 à 29 paiements ; 2 961 commandes multi-paiements | Chaque paiement référence Orders ; une commande delivered sans paiement, à investiguer. |
| Order → Reviews | 0 à 3 associations ; 547 commandes multi-avis | Chaque association référence Orders ; 768 commandes sans avis, dont 646 delivered. |
| Translation → Products | 0 ou 1 traduction exacte par produit ; 71 clés traduites toutes utilisées | Facultative : 610 catégories absentes et 13 produits à catégorie présente non traduite. |
| Geolocation ↔ Customers | Plusieurs observations par préfixe et plusieurs clients par préfixe | Couverture facultative, pas FK stricte : 278 clients / 157 préfixes absents. |
| Geolocation ↔ Sellers | Plusieurs observations et vendeurs par préfixe | Couverture facultative : sept vendeurs / sept préfixes absents. |

Pour Products/Sellers, « au moins un Item » est un constat de l'extrait actuel, pas une obligation de vente pour tout futur produit/vendeur. Aucune unicité n'est supposée pour une ville, un préfixe, un libellé anglais ou customer_unique_id.

Les six relations d'identifiants obligatoires n'ont aucune référence inconnue renseignée : Orders→Customers ; Items→Orders/Products/Sellers ; Payments→Orders ; Reviews→Orders.

## Avis multiples et identifiant d'avis partagé

- 99 224 associations, 98 410 review_id et 98 673 order_id distincts.
- 789 review_id sont partagés entre plusieurs commandes avec le même contenu hors IDs dans le fichier exploré.
- 547 commandes ont plusieurs review_id ; 202 ont des notes différentes.
- Aucun doublon de (review_id, order_id).
- Une entité d'avis séparée et un lien avis/commande pourraient être discutés plus tard ; ce document n'en crée pas et ne déduit pas la cause des répétitions.
- Ni unique(review_id), ni unique(order_id), ni choix arbitraire du premier/dernier avis. Un calcul par ligne, avis distinct ou commande n'a pas le même grain.

## Paiements et articles multiples : multiplication des lignes

275 commandes cumulent plusieurs Items et plusieurs paiements. Exemple **pédagogique, non statistique réelle** : deux Items et trois paiements joints sur order_id donnent six lignes ; les montants Items sont répétés trois fois et les paiements deux fois. Ajouter plusieurs avis multiplie encore le résultat.

Décisions à prendre plus tard : faits séparés par grain ou agrégation indépendante de chaque table au grain order_id avant combinaison. Aucun modèle ou agrégat de transformation n'est implémenté ici. Ne pas multiplier payment_value par payment_installments ; ne pas nommer les paiements revenu comptable sans définition.

## Enrichissements géographiques et catégories

Geolocation contient 1 000 163 lignes pour 19 015 préfixes ; 17 781 préfixes ont plusieurs coordonnées, huit plusieurs États. Une jointure brute peut multiplier un client/vendeur en de nombreuses lignes. Choisir plus tard une stratégie explicite et traçable de représentation ; aucune moyenne/médiane ou déduplication automatique n'est décidée.

La traduction doit être jointe dans le sens Products.catégorie → Translation.catégorie portugaise avec cardinalité many_to_one contrôlée. Une même traduction anglaise pour plusieurs clés portugaises serait autorisée et n'empêche pas cette jointure. Une clé portugaise dupliquée/contradictoire doit être détectée, sans sélection arbitraire.

## Ce qui reste hors de ce modèle

Pas de FK ou contrainte SQL exécutée, pas de tables raw/staging/marts, pas de modèle de remboursements ou d'historisation des statuts. Les périodes, règles de nullabilité et clés SQL sont à décider avant ingestion, avec les données brutes conservées. Les liens postaux ne prouvent pas une localisation officielle et la couverture actuelle ne garantit pas celle d'une future extraction.
