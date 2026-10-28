# Bilan qualité global — Phase 1 — 2026-10-24

## Périmètre et statut

Bilan des neuf rapports JSON et neuf CSV validés réellement présents dans data/processed/. La validation/exploration des neuf sources est réalisée ; ce bilan est soumis à validation de l'étudiant. Aucune phase 2, transformation, correction, suppression ou modification des règles commencée.

Le mot **valid signifie absence de déclenchement des règles implémentées**, pas exactitude absolue, absence de tout manque ou aptitude automatique à alimenter un KPI.

Les neuf grains sont différents : commande, enregistrement client, ligne Item, paiement, produit, vendeur, association avis/commande, enregistrement géographique et correspondance de catégorie. Les 1550922 lignes cumulées représentent seulement un volume physique ; ce total n'est pas un nombre de commandes ou d'entités métier distinctes.

## Tableau global et rapprochement aux CSV

| Dataset | Total | valid | review | Déclenchements par règle (somme) | Principaux signaux |
|---|---|---|---|---|---|
| Orders | 99441 | 99168 | 273 | 274 | 273 review ; 274 déclenchements de règles, dont chronologie et manques conditionnels |
| Customers | 99441 | 99441 | 0 | 0 | 96 096 customer_unique_id distincts ; 2 997 récurrents (contrôle complémentaire) |
| Order Items | 112650 | 112650 | 0 | 0 | 383 transports nuls ; 127 échéances avant approbation ; 10 423 remises après échéance (complément) |
| Payments | 103886 | 103886 | 0 | 0 | 9 montants nuls ; 2 échéanciers zéro ; 3 not_defined ; 80 commandes sans début de séquence à 1 |
| Products | 32951 | 32951 | 0 | 0 | 610 catégories absentes ; 611 produits avec au moins un manque ; 4 poids zéro ; 13 produits non traduits |
| Sellers | 3095 | 3095 | 0 | 0 | 6 groupes de variantes ; 17 préfixes multi-États ; 34 multivilles ; 91 vendeurs à préfixe non observé dans Customers |
| Reviews | 99224 | 99224 | 0 | 0 | 547 commandes multi-avis ; 202 à notes différentes ; 768 sans avis ; 74 créations avant achat |
| Geolocation | 1000163 | 1000163 | 0 | 0 | 261 831 doublons excédentaires ; 17 781 préfixes multipoints ; 8 multi-États |
| Category Translation | 71 | 71 | 0 | 0 | 2 catégories / 13 produits non traduits ; 610 produits sans catégorie, séparés |

Pour chaque dataset : total = valid + review et nombre de lignes du CSV source = nombre de lignes du CSV validé = total du rapport. Les trois colonnes de qualité des CSV ont été relues par blocs de 100 000 lignes :
- chaque quality_issues est une liste JSON sans motif dupliqué ;
- quality_issue_count correspond à sa longueur ;
- quality_status correspond à zéro motif (valid) ou au moins un motif (review) ;
- les occurrences de chaque motif dans le CSV reproduisent exactement anomalies_by_rule ;
- aucun statut ou motif supplémentaire n'est présent.

**Neuf rapprochements réussis.** Les CSV n'ont pas été réécrits et aucun main() de validateur n'a été relancé pendant ce bilan. Le contrôle confirme la cohérence des artefacts existants, sans prétendre recalculer l'ensemble des règles depuis les sources.

Orders conserve les clés historiques total_orders/valid_orders/review_orders ; les huit autres rapports utilisent total_rows/valid_rows/review_rows. Cette différence a été prise en compte.

## Trois catégories à ne pas confondre

1. **Contrat structurel / intégrité** : schéma, identifiants, clés, types, plages finies et références obligatoires. Aucune règle de ce type ne signale de ligne sur ce jeu dans les rapports actuels.
2. **Règles de cohérence et complétude déjà bloquantes dans Orders** : manques de dates pour delivered et chronologies anormales. Elles produisent les 273 review actuels. Elles ne sont pas reclassées silencieusement en indicateurs par ce bilan.
3. **Indicateurs métier et couverture** : manque autorisé, montant zéro, doublon géographique, retard, répétition légitime, catégorie sans traduction ou couverture postale incomplète. Ils ne déclenchent pas les statuts des autres validateurs.

Les règles Orders totalisent **274 déclenchements sur 273 lignes**, en raison d'un chevauchement de motifs. Ne pas additionner les compteurs par règle pour déduire le nombre de lignes à examiner.

## Inventaire intégral des règles et compteurs

Les tables suivantes reprennent tous les noms et compteurs des neuf rapports. Les règles Orders temporelles sont explicitement qualifiées pour ne pas les présenter comme de simples erreurs de format.

### Orders

| Règle enregistrée | Lignes signalées | Nature |
|---|---|---|
| missing_order_id | 0 | Contrat structurel ou intégrité référentielle |
| missing_customer_id | 0 | Contrat structurel ou intégrité référentielle |
| duplicate_order_id | 0 | Contrat structurel ou intégrité référentielle |
| unknown_customer | 0 | Contrat structurel ou intégrité référentielle |
| invalid_order_status | 0 | Contrat structurel ou intégrité référentielle |
| missing_delivery_date | 8 | Complétude conditionnelle (delivered), incluse dans quality_status |
| missing_approval_date | 14 | Complétude conditionnelle (delivered), incluse dans quality_status |
| missing_carrier_date | 2 | Complétude conditionnelle (delivered), incluse dans quality_status |
| shipping_before_purchase | 166 | Cohérence temporelle, incluse dans quality_status |
| delivery_before_shipping | 23 | Cohérence temporelle, incluse dans quality_status |
| delivery_before_purchase | 0 | Cohérence temporelle, incluse dans quality_status |
| estimated_delivery_before_purchase | 0 | Cohérence temporelle, incluse dans quality_status |
| delivery_before_approval | 61 | Cohérence temporelle, incluse dans quality_status |
| invalid_order_purchase_timestamp | 0 | Contrat structurel ou intégrité référentielle |
| invalid_order_approved_at | 0 | Contrat structurel ou intégrité référentielle |
| invalid_order_delivered_carrier_date | 0 | Contrat structurel ou intégrité référentielle |
| invalid_order_delivered_customer_date | 0 | Contrat structurel ou intégrité référentielle |
| invalid_order_estimated_delivery_date | 0 | Contrat structurel ou intégrité référentielle |

### Customers

| Règle enregistrée | Lignes signalées | Nature |
|---|---|---|
| missing_customer_id | 0 | Contrat structurel ou intégrité référentielle |
| duplicate_customer_id | 0 | Contrat structurel ou intégrité référentielle |
| missing_customer_unique_id | 0 | Contrat structurel ou intégrité référentielle |
| missing_customer_city | 0 | Contrat structurel ou intégrité référentielle |
| missing_customer_state | 0 | Contrat structurel ou intégrité référentielle |
| invalid_zip_code | 0 | Contrat structurel ou intégrité référentielle |
| invalid_customer_state | 0 | Contrat structurel ou intégrité référentielle |

### Order Items

| Règle enregistrée | Lignes signalées | Nature |
|---|---|---|
| missing_order_id | 0 | Contrat structurel ou intégrité référentielle |
| missing_product_id | 0 | Contrat structurel ou intégrité référentielle |
| missing_seller_id | 0 | Contrat structurel ou intégrité référentielle |
| duplicate_order_item | 0 | Contrat structurel ou intégrité référentielle |
| invalid_order_item_id | 0 | Contrat structurel ou intégrité référentielle |
| unknown_order | 0 | Contrat structurel ou intégrité référentielle |
| invalid_price | 0 | Contrat structurel ou intégrité référentielle |
| invalid_freight_value | 0 | Contrat structurel ou intégrité référentielle |
| missing_shipping_limit_date | 0 | Contrat structurel ou intégrité référentielle |
| invalid_shipping_limit_date | 0 | Contrat structurel ou intégrité référentielle |

### Payments

| Règle enregistrée | Lignes signalées | Nature |
|---|---|---|
| missing_order_id | 0 | Contrat structurel ou intégrité référentielle |
| duplicate_order_payment | 0 | Contrat structurel ou intégrité référentielle |
| unknown_order | 0 | Contrat structurel ou intégrité référentielle |
| invalid_payment_sequential | 0 | Contrat structurel ou intégrité référentielle |
| invalid_payment_installments | 0 | Contrat structurel ou intégrité référentielle |
| invalid_payment_value | 0 | Contrat structurel ou intégrité référentielle |
| missing_payment_type | 0 | Contrat structurel ou intégrité référentielle |

### Products

| Règle enregistrée | Lignes signalées | Nature |
|---|---|---|
| missing_product_id | 0 | Contrat structurel ou intégrité référentielle |
| duplicate_product_id | 0 | Contrat structurel ou intégrité référentielle |
| invalid_product_name_lenght | 0 | Contrat structurel ou intégrité référentielle |
| invalid_product_description_lenght | 0 | Contrat structurel ou intégrité référentielle |
| invalid_product_photos_qty | 0 | Contrat structurel ou intégrité référentielle |
| invalid_product_weight_g | 0 | Contrat structurel ou intégrité référentielle |
| invalid_product_length_cm | 0 | Contrat structurel ou intégrité référentielle |
| invalid_product_height_cm | 0 | Contrat structurel ou intégrité référentielle |
| invalid_product_width_cm | 0 | Contrat structurel ou intégrité référentielle |

### Sellers

| Règle enregistrée | Lignes signalées | Nature |
|---|---|---|
| missing_seller_id | 0 | Contrat structurel ou intégrité référentielle |
| duplicate_seller_id | 0 | Contrat structurel ou intégrité référentielle |
| missing_seller_zip_code_prefix | 0 | Contrat structurel ou intégrité référentielle |
| invalid_seller_zip_code_prefix | 0 | Contrat structurel ou intégrité référentielle |
| missing_seller_city | 0 | Contrat structurel ou intégrité référentielle |
| missing_seller_state | 0 | Contrat structurel ou intégrité référentielle |
| invalid_seller_state | 0 | Contrat structurel ou intégrité référentielle |

### Reviews

| Règle enregistrée | Lignes signalées | Nature |
|---|---|---|
| missing_review_id | 0 | Contrat structurel ou intégrité référentielle |
| missing_order_id | 0 | Contrat structurel ou intégrité référentielle |
| duplicate_review_order | 0 | Contrat structurel ou intégrité référentielle |
| invalid_review_score | 0 | Contrat structurel ou intégrité référentielle |
| unknown_order | 0 | Contrat structurel ou intégrité référentielle |
| missing_review_creation_date | 0 | Contrat structurel ou intégrité référentielle |
| invalid_review_creation_date | 0 | Contrat structurel ou intégrité référentielle |
| missing_review_answer_timestamp | 0 | Contrat structurel ou intégrité référentielle |
| invalid_review_answer_timestamp | 0 | Contrat structurel ou intégrité référentielle |

### Geolocation

| Règle enregistrée | Lignes signalées | Nature |
|---|---|---|
| missing_geolocation_zip_code_prefix | 0 | Contrat structurel ou intégrité référentielle |
| invalid_geolocation_zip_code_prefix | 0 | Contrat structurel ou intégrité référentielle |
| missing_geolocation_lat | 0 | Contrat structurel ou intégrité référentielle |
| invalid_geolocation_lat | 0 | Contrat structurel ou intégrité référentielle |
| missing_geolocation_lng | 0 | Contrat structurel ou intégrité référentielle |
| invalid_geolocation_lng | 0 | Contrat structurel ou intégrité référentielle |
| missing_geolocation_city | 0 | Contrat structurel ou intégrité référentielle |
| missing_geolocation_state | 0 | Contrat structurel ou intégrité référentielle |
| invalid_geolocation_state | 0 | Contrat structurel ou intégrité référentielle |

### Category Translation

| Règle enregistrée | Lignes signalées | Nature |
|---|---|---|
| missing_product_category_name | 0 | Contrat structurel ou intégrité référentielle |
| missing_product_category_name_english | 0 | Contrat structurel ou intégrité référentielle |
| duplicate_product_category_name | 0 | Contrat structurel ou intégrité référentielle |
| conflicting_category_translation | 0 | Contrat structurel ou intégrité référentielle |


Pour Category Translation, doublon et contradiction sont exclusifs ; une absence de champ demeure indépendante. Les règles et ce choix de comptage n'ont pas été modifiés.

## Inventaire des indicateurs métier enregistrés

Les nombres ci-dessous proviennent des JSON existants. Une variable contenant rows compte des lignes ; les nombres d'orders, de catégories distinctes, de groupes et de préfixes ont leur unité propre. Les groupes qui se chevauchent ne s'additionnent pas.

### Payments — indicateurs du rapport

| Indicateur | Valeur |
|---|---|
| zero_payment_value_rows | 9 |
| zero_payment_installments_rows | 2 |
| not_defined_payment_type_rows | 3 |
| orders_sequence_not_starting_at_1 | 80 |

### Products — indicateurs du rapport

| Indicateur | Valeur |
|---|---|
| missing_category_rows | 610 |
| missing_descriptive_metadata_rows | 610 |
| missing_physical_data_rows | 2 |
| products_with_any_missing_field_rows | 611 |
| zero_product_weight_rows | 4 |
| untranslated_category_rows | 13 |
| untranslated_distinct_categories | 2 |

### Sellers — indicateurs du rapport

| Indicateur | Valeur |
|---|---|
| city_variant_groups | 6 |
| city_variant_rows | 723 |
| prefixes_multiple_states | 17 |
| multiple_state_prefix_rows | 45 |
| prefixes_multiple_cities | 34 |
| multiple_city_prefix_rows | 112 |
| prefix_not_observed_in_customers_rows | 91 |
| customer_state_comparable_rows | 3004 |
| customer_state_difference_rows | 35 |
| customer_city_comparable_rows | 3004 |
| customer_city_difference_rows | 89 |

### Reviews — indicateurs du rapport

| Indicateur | Valeur |
|---|---|
| missing_title_rows | 87658 |
| missing_message_rows | 58274 |
| both_comments_missing_rows | 56537 |
| orders_with_multiple_reviews | 547 |
| orders_with_different_scores | 202 |
| orders_without_reviews | 768 |
| creation_before_purchase_rows | 74 |
| answer_before_purchase_rows | 63 |
| creation_before_delivery_timestamp_rows | 8320 |
| creation_before_delivery_calendar_date_rows | 5127 |
| answer_before_delivery_rows | 4795 |
| creation_purchase_comparable_rows | 99224 |
| answer_purchase_comparable_rows | 99224 |
| creation_delivery_comparable_rows | 96359 |
| answer_delivery_comparable_rows | 96359 |
| creation_without_usable_delivery_rows | 2865 |
| creation_at_midnight_rows | 99139 |

### Geolocation — indicateurs du rapport

| Indicateur | Valeur |
|---|---|
| exact_duplicate_excess_rows | 261831 |
| prefixes_multiple_coordinates | 17781 |
| distinct_valid_prefix_coordinate_triples | 720154 |
| prefixes_multiple_cities | 8556 |
| prefixes_multiple_states | 8 |
| city_variant_groups_same_state | 2128 |

### Category Translation — indicateurs du rapport

| Indicateur | Valeur |
|---|---|
| untranslated_distinct_categories | 2 |
| untranslated_product_rows | 13 |
| untranslated_products_by_category | {"portateis_cozinha_e_preparadores_de_alimentos":10,"pc_gamer":3} |
| products_without_category_rows | 610 |
| unused_translated_distinct_categories | 0 |
| unused_translated_categories | [] |
| shared_english_distinct_labels | 0 |
| shared_english_categories | {} |
| products_on_conflicting_categories_rows | 0 |


### Statistiques et lectures complémentaires des rapports

- Products : deux produits avec poids/dimensions manquants ; 610 avec métadonnées descriptives manquantes, chevauchement expliquant **611** produits avec au moins un manque. Pas de seuil maximal imposé. Les sept statistiques min/médiane/P99/max sont présentes dans products_quality_report.json ; elles sont descriptives.
- Sellers : six groupes de variantes concernent 723 lignes (écritures usuelles incluses) ; 17 préfixes multi-États concernent 45 vendeurs, 34 multivilles concernent 112. Comparaison à Customers : 3 004 lignes comparables, 35 écarts d'État, 89 de ville ; 91 préfixes de vendeurs non observés, sans en faire des erreurs.
- Reviews : délai réponse moins création, en jours de 24 h, 99224 paires exploitables ; médiane 1.6749, P95 6.9722, P99 22.0708, maximum 518.6992. Aucun délai négatif/nul. Ne pas présumer une réponse du vendeur.
- Reviews : **8 320** créations avant l'horodatage de livraison, **5 127** avant son jour calendaire ; la différence tient à la précision du timestamp. **96 359** paires exploitables pour la livraison, **2 865** créations sur commande connue sans livraison exploitable. Aucun remplissage.
- Geolocation : 19 015 préfixes dans les statistiques de dispersion ; étendue maximale latitude **77,025708°**, longitude **72,552315°** ; médianes 0,014758° et 0,015757°. Unité degré, pas kilomètres ; aucun seuil de rejet.
- Category Translation : pc_gamer = **3** produits et portateis_cozinha_e_preparadores_de_alimentos = **10**, soit **13**, distincts des **610** produits sans catégorie. Zéro traduction inutilisée, libellé anglais partagé, produit sur traduction contradictoire ou groupe de variantes. Aucune traduction inventée.

### Couverture géographique enregistrée

| Mesure | Sellers | Customers |
|---|---|---|
| Lignes couvertes | 3088 | 99163 |
| Lignes avec préfixe absent | 7 | 278 |
| Préfixes distincts absents | 7 | 157 |
| Écarts d'État sur préfixe connu | 35 | 0 |
| Écarts de ville normalisée sur préfixe connu | 89 | 24 |
| Préfixes Geolocation non observés dans la table | 16776 | 4178 |

Geolocation et Customers ne sont pas des référentiels officiels/exhaustifs. Un préfixe peut avoir plusieurs points, villes ou États. L'appartenance à une liste de codes ne prouve pas la cohérence du point géographique. Les écarts ville/État des rapports ont été lus, pas recalculés intégralement lors de ce bilan.

## Relations inter-tables recalculées sur les sources

Contrôles d'appartenance exacts avec les préfixes lus comme du texte. Aucun rattachement ou nettoyage automatique. Une référence absente signifie un champ nul/vide ; inconnue signifie renseignée mais sans correspondance. Un parent non référencé n'est pas nécessairement anormal.

| Relation vérifiée | Lignes côté enfant | Référence absente | Référence renseignée inconnue | Clés inconnues distinctes | Lignes parent non référencées |
|---|---|---|---|---|---|
| Orders.customer_id → Customers.customer_id | 99441 | 0 | 0 | 0 | 0 |
| Order Items.order_id → Orders.order_id | 112650 | 0 | 0 | 0 | 775 |
| Order Items.product_id → Products.product_id | 112650 | 0 | 0 | 0 | 0 |
| Order Items.seller_id → Sellers.seller_id | 112650 | 0 | 0 | 0 | 0 |
| Payments.order_id → Orders.order_id | 103886 | 0 | 0 | 0 | 1 |
| Reviews.order_id → Orders.order_id | 99224 | 0 | 0 | 0 | 768 |
| Products.catégorie → Category Translation.catégorie | 32951 | 610 | 13 | 2 | 0 |
| Sellers.préfixe → Geolocation.préfixe (couverture) | 3095 | 0 | 7 | 7 | 731347 |
| Customers.préfixe → Geolocation.préfixe (couverture) | 99441 | 0 | 278 | 157 | 31864 |

Les deux dernières lignes sont des contrôles de couverture, **pas des clés étrangères strictes**. Leur colonne « lignes parent non référencées » compte les lignes Geolocation, doublons et multiplicité inclus ; les **préfixes distincts** correspondants sont 16 776 et 4 178, à ne pas confondre avec les nombres de lignes.

### Commandes sans enfants

- **775 commandes sans Item** : unavailable=603, canceled=164, created=5, invoiced=2, shipped=1. Aucune commande delivered dans ce groupe. L'absence ne doit pas être traitée uniformément sans tenir compte du statut.
- **Une commande sans paiement, statut delivered** : écart de complétude confirmé. Aucune explication métier déduite ; ne pas inventer un paiement.
- **768 commandes sans avis** : delivered=646, shipped=75, canceled=20, unavailable=14, processing=6, invoiced=5, created=2. Un avis est optionnel ; absence distincte d'une référence inconnue.
- Tous les clients customer_id, produits product_id et vendeurs seller_id sont utilisés par leurs tables enfants respectives ; aucun orphelin renseigné détecté sur les six relations d'identifiants obligatoires.

### Cardinalités et risques de double comptage

- Customers : **96 096 customer_unique_id distincts**, dont **2 997 récurrents**, pour 99 441 customer_id. Ne pas imposer unique(customer_unique_id).
- **9 803 commandes multi-Items**, **2 961 commandes multi-paiements**, dont **275** cumulant les deux. Une jointure brute Items × Payments multiplie les montants ; Reviews peut aussi multiplier les lignes.
- Reviews autorise un review_id partagé entre commandes et plusieurs avis par commande ; la clé candidate validée est (review_id, order_id).
- Geolocation n'a pas de préfixe unique. Définir une stratégie explicite avant tout enrichissement géographique à une seule ligne.
- Category Translation utilise la catégorie portugaise comme clé ; ne pas imposer l'unicité anglaise simplement parce qu'elle existe dans le fichier actuel.

## Contrôles métier complémentaires calculés pendant le bilan

Ces mesures ne figurent pas toutes dans les anciens rapports et n'ont pas été ajoutées à leurs règles :

| Mesure complémentaire | Résultat | Unité |
|---|---|---|
| Frais de transport zéro | 383 | lignes Item |
| Échéance d'expédition avant approbation | 127 | lignes Item comparables |
| Remise transporteur après échéance | 10423 | lignes Item comparables |
| Échéances en 2020 | 4 | lignes Item |
| Livraison après estimation, statut delivered | 7826 | commandes comparables |

Ces comparaisons excluent naturellement les dates absentes/non convertibles, sans les remplir. Les compteurs ci-dessus décrivent leurs masques positifs ; ils ne représentent pas un taux sur l'ensemble des commandes et n'ont pas de seuil de rejet.

Dates Orders absentes toutes catégories de statut confondues : approbation **160**, transporteur **1 783**, livraison **2 965** ; achat et estimation **zéro** manque. Ces nombres sont différents des 14/2/8 signalés uniquement pour delivered. La présence nulle dépend donc du statut et du contrat.

## Décisions à préparer pour la phase 2 — aucune implémentation

| Sujet | Décision requise |
|---|---|
| Conservation et traçabilité | Conserver les sources brutes ; décider comment charger les 273 review, marquer les défauts et tracer source_file/batch_id/ingested_at, sans perte silencieuse. |
| NULL et types SQL | Définir nullabilité selon entité/statut, conserver les préfixes en texte et les noms source lenght ; ne pas remplir dates ou mesures par défaut. |
| Dates et statuts | Décider comment investiguer chronologies Orders/Reviews/Items, fuseau, précision jour/heure, événements et statuts pertinents pour chaque KPI. |
| Produits incomplets | Catégories et métadonnées absentes, mesures absentes et poids zéro restent distingués ; aucun imputage automatique. |
| Traductions | Décider si et comment enrichir les deux catégories absentes, avec provenance et validation linguistique ; conserver les 610 catégories manquantes séparément. |
| Paiements | Investiguer la commande delivered sans paiement, montants zéro, échéanciers zéro et not_defined ; ne pas assimiler paiements au chiffre d'affaires comptable. |
| Avis | Définir le grain analytique et une éventuelle sélection d'avis ; 547 commandes multi-avis dont 202 à notes différentes. Ne pas choisir premier/dernier arbitrairement. |
| Geolocation | Décider d'une stratégie documentée de dédoublonnage/enrichissement et de traitement des points dispersés ; pas de FK stricte ni unique(prefix). |
| Relations et montants | Choisir les contraintes SQL au bon grain, puis réconcilier les agrégats par commande sans Items × Payments × Reviews ; ne pas multiplier payment_value par payment_installments. |
| Réexécution | Concevoir idempotence, transactions, reprises et compteurs d'ingestion ; rien de cela n'est encore démontré par les validateurs CSV. |

## Limites et compléments documentaires

- Les rapports ont des conventions différentes : Orders mélange contrat et cohérence temporelle dans quality_status ; les nouveaux validateurs séparent davantage les indicateurs. Ce bilan documente l'écart sans changer de règles.
- Des vérifications ponctuelles des relations existent, mais pas de suite d'intégration globale d'ingestion PostgreSQL ni de contrat SQL exécuté.
- La réconciliation monétaire Items/Payments, les remboursements, la définition comptable du revenu et les effets de statut ne sont pas démontrés par ce bilan.
- Un score valide ne prouve pas l'authenticité d'un avis ; des coordonnées dans les bornes mondiales ne prouvent pas la localisation ; une traduction renseignée ne prouve pas sa correction linguistique.
- La couverture Products/Translation n'est pas une erreur structurelle dans les statuts actuels ; de même pour les préfixes géographiques absents.
- La conformité des CSV aux rapports ne prouve pas à elle seule leur fraîcheur par rapport à une ancienne exécution des sources. Les sources et artefacts actuels ont été figés par empreintes pour ce bilan ; les indicateurs sauvegardés n'ont pas tous été recalculés.
- Les 569 tests unitaires ne garantissent pas une couverture exhaustive des cas limites. Aucune reconstruction de dépendances dans un environnement neuf, installation de service, test SQL ou CI distante réalisé pendant ce bilan.
- docs/DATA_DICTIONARY.md et docs/ARCHITECTURE.md ne sont pas présents dans l'état inspecté ; des rapports détaillés et ARCHITECTURE_DECISIONS.md existent. Un dictionnaire consolidé, le schéma source explicite et la provenance/licence restent à finaliser avant une clôture documentaire complète de la roadmap.
- Aucun accord de phase 2 n'est déduit du présent bilan : attente de validation utilisateur.

## Vérifications réellement exécutées

```powershell
.\.venv\Scripts\python.exe -B -m pytest -q -p no:cacheprovider
.\.venv\Scripts\python.exe -B -m pip check
git diff --check
```

**569 passed in 19.70s** ; **No broken requirements found**. Les rapprochements volumes/statuts/règles et les neuf relations ci-dessus ont été exécutés avec Python/Pandas en lecture seule, sans appel main() des validateurs. Les fichiers volumineux de qualité ont été lus par blocs ; les calculs n'ont lancé aucun service.

Les sources, rapports, CSV validés, validateurs, helpers, tests et anciens notebooks sont protégés par comparaison SHA256 avant/après intervention. Le nombre final de fichiers contrôlés est consigné dans PROGRESS.md.

Fichiers de cette intervention : création de docs/PHASE1_QUALITY_SUMMARY.md ; mise à jour de docs/PROGRESS.md uniquement parmi les fichiers existants. Aucun commit/push, aucun accès D: ni installation. Prochaine action : faire valider ce bilan et convenir des décisions/documentation restantes ; aucune phase 2 commencée.
