# Provenance, licence et traçabilité — données Olist

Vérification documentaire le **2026-10-24**. Les données et les services n'ont pas été téléchargés/réinstallés pendant cette intervention.

## Référence et éditeur

Dataset : **Brazilian E-Commerce Public Dataset by Olist**. Référence canonique : [fiche Kaggle olistbr/brazilian-ecommerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). La [Data Card Olist consultée](https://www.kaggle.com/olistbr/brazilian-ecommerce/home/) indique **Olist**, avec trois collaborateurs dont les identités n'ont pas été confirmées ici.

La fiche décrit des commandes commerciales anonymisées de **2016 à 2018**, sur plusieurs marketplaces brésiliennes, et un jeu de géolocalisation par préfixe postal. Elle décrit aussi un questionnaire client après réception ou échéance estimée. Ces éléments ne prouvent pas la signification exacte de chaque timestamp.

Méthode de vérification : la page canonique est accessible mais son contenu dynamique n'a pas été extrait directement par l'outil ; les informations ont été confirmées dans les extraits indexés de la Data Card Kaggle appartenant au compte olistbr. Aucun dépôt tiers n'a été utilisé pour confirmer la licence.

## Période observée localement

Calcul sur les 99 441 lignes Orders, champ order_purchase_timestamp :
- minimum : **2016-09-04 21:15:19** ;
- maximum : **2018-10-17 17:30:18**.

Cette borne locale d'achats est cohérente avec les années annoncées, mais ne définit pas l'étendue de tous les événements. Les réponses Reviews vont jusqu'au 2018-10-29 et quatre échéances Item sont en 2020 selon les explorations déjà vérifiées. Ne pas annoncer que tous les champs temporels sont limités à une même fenêtre ni remplacer ces observations par septembre 2016–août 2018.

Aucun fuseau n'est fourni dans les timestamps des fichiers. Le moment d'extraction et la signification de certaines valeurs aberrantes ne sont pas prouvés.

## Licence vérifiée et conditions

La rubrique License de la [Data Card Kaggle Olist](https://www.kaggle.com/olistbr/brazilian-ecommerce/home/) affiche **CC BY-NC-SA 4.0**. Cette licence est donc vérifiée pour la publication consultée, sans prétendre disposer du manifeste d'origine de notre copie locale.

Selon le [résumé officiel Creative Commons](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.fr), le partage et l'adaptation sont permis sous conditions : attribution, lien vers la licence, indication des modifications, usage non commercial et partage des adaptations sous la même licence ou une licence compatible. Ne pas ajouter de restrictions empêchant les permissions accordées.

Ce résumé n'est pas le texte juridique intégral et n'établit pas tous les droits possibles, notamment ceux pouvant concerner des personnes. La qualification d'un usage commercial ou d'un artefact particulier doit être examinée avant publication.

## Redistribution : ce qui reste à vérifier

- La date, le compte, l'archive, la version Kaggle exacte et la méthode du téléchargement initial ne sont pas consignés dans le dépôt inspecté.
- Les hashes ci-dessous identifient les fichiers locaux actuels ; ils ne démontrent pas, seuls, leur égalité avec une archive officielle donnée.
- L'auteur individuel de chaque contribution, les éventuelles notices incluses dans l'archive et la chaîne de redistribution locale ne sont pas confirmés.
- La licence affichée constitue une autorisation conditionnelle, pas une permission sans limite de republier tous les fichiers ou de les exploiter commercialement. Vérifier la version, les notices, l'attribution et l'usage concret avant redistribution.
- Une licence choisie pour le code du projet ne remplace pas celle des données. Ne pas appliquer automatiquement une licence du code aux CSV ou aux artefacts dérivés.
- Les datasets et data/processed/ restent ignorés par Git selon les règles existantes ; aucune donnée n'a été publiée pendant cette mission.

Attribution proposée pour une future publication autorisée : titre du dataset, Olist, lien vers la source, CC BY-NC-SA 4.0 et son lien, description exacte des modifications. Les CSV validés ajoutent trois colonnes de qualité ; Orders et Item convertissent des dates, certains préfixes sont lus en texte. Ne pas décrire tous les artefacts dérivés comme strictement bruts.

## Inventaire de la copie locale actuelle

Ces mesures ont été recalculées pendant cette documentation, sans modifier les sources. SHA256 calculé en blocs de 1 Mio ; volumes/types/nulls observés par lectures Pandas de 100 000 lignes.

| Fichier dans data/ | Lignes | Octets | SHA256 local |
|---|---:|---:|---|
| olist_customers_dataset.csv | 99441 | 9033957 | 983a422239e1712ded753b3bf9ecf47dc73f144d306029dcfa99e70a226883d2 |
| olist_geolocation_dataset.csv | 1000163 | 61273883 | b514f6fc991b9566aeba02aa5d67e2c3630f034b60a0e05aa0d082a3b66d88d6 |
| olist_orders_dataset.csv | 99441 | 17654914 | 8df58ef3d2d7e9944010f7beecd9b75367f5588ec6e3c91cec19ae3345ef9ecf |
| olist_order_items_dataset.csv | 112650 | 15438671 | 0bc4d068c4fe38cbb01bd90e8746e3c613fe7b4baef75fab7b0e329701c3e279 |
| olist_order_payments_dataset.csv | 103886 | 5777138 | 4f713964f2815dbbaa40b9488268c55aac3627bfce5aa96cf58d1f3616de3cc0 |
| olist_order_reviews_dataset.csv | 99224 | 14451670 | 012b61c7593e34f51fa614efdf802b9c7056ce6aae5307ddb93236e7cfc797d7 |
| olist_products_dataset.csv | 32951 | 2379446 | 3e6569628a17fbc75fd206ee357b59e20364b9afa90f5b6cd5b4d624c58aa9cc |
| olist_sellers_dataset.csv | 3095 | 174703 | 1f643d2b950373b85735e7794b20986f528d7a000432e7c6f9bcbb44d0846a0e |
| product_category_name_translation.csv | 71 | 2613 | a81f0d1f27b27e7293f761bc79e3ce8f348ee39c4b3ed3e49bde38f478586278 |

La liste couvre neuf fichiers et 52 colonnes, distincts des sorties de validation. Voir [le dictionnaire](DATA_DICTIONARY.md), [le modèle source](SOURCE_DATA_MODEL.md) et [le bilan qualité](PHASE1_QUALITY_SUMMARY.md).

## Engagements et limites du projet

Le projet distingue les données historiques Olist des futurs événements synthétiques de streaming. Aucun événement synthétique n'est présenté comme une observation Olist. Aucun changement des CSV, remplacement de traduction, correction géographique ou transformation SQL n'est réalisé dans cette documentation.

À compléter ultérieurement si l'information devient disponible : date et version du téléchargement initial, manifeste officiel de l'archive, notices d'attribution, confirmation de la devise et des conventions temporelles/géodésiques. Aucune de ces informations n'est inventée pour clôturer la documentation.
