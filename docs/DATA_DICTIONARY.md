# Dictionnaire de données — sources Olist — phase 1

Version documentaire du 2026-10-24. Couvre les **neuf CSV sources et leurs 52 colonnes** ; aucune table SQL n'est créée. Voir [le modèle source](SOURCE_DATA_MODEL.md), [la provenance](DATA_PROVENANCE.md) et [le bilan qualité](PHASE1_QUALITY_SUMMARY.md).

## Conventions et niveau de certitude

- Types observés par pd.read_csv sans dtype forcé, sur tout le fichier par blocs de 100 000 lignes, dans Python 3.11.0/Pandas 3.1.0. Ce sont des types inférés en mémoire, pas des types intrinsèques du CSV ni des propositions DDL.
- str = texte ; int64 = entier inféré ; float64 = flottant, notamment lorsqu'un compteur entier comporte des nulls. Les dates sources sont textuelles avant conversion.
- Tous les préfixes postaux doivent être lus en string dans les traitements : int64 inféré perd les zéros initiaux. Geolocation utilise aussi category pour ses libellés et string pour ses coordonnées à l'exécution CLI.
- La colonne « Nuls observés » compte isna() après lecture standard. Les espaces seuls sont précisés dans les particularités et les explorations, pas ajoutés silencieusement aux nulls du parseur.
- « Absence / contrôle actuel » décrit le contrat Python existant, pas une nullabilité SQL décidée ni une autorisation commerciale universelle. Tous les noms de colonnes restent obligatoires.
- Clés et cardinalités sont observées et validées localement ; aucune contrainte universelle Olist n'est revendiquée.
- Le rôle des champs est une lecture prudente des noms et des règles du projet, sauf confirmation source explicitée. Protocole de mesure, événement exact, qualité linguistique, devise et fuseau ne sont pas inventés.
- Les montants sont traités en **BRL par convention du projet** (AGENTS.md) ; aucun champ currency du CSV ne prouve cette devise ligne par ligne. Ne pas assimiler paiement, prix, frais ou revenu comptable.
- Les dates n'ont pas de fuseau explicite ; ne pas les déclarer UTC ni ajouter un décalage. Les contrôles de conversion n'établissent pas la précision métier.

## Orders — commandes

Source : data/olist_orders_dataset.csv. **99 441 lignes**.
Rôle : État et jalons temporels d'une commande.

Clé et grain : order_id, unique sur 99 441 lignes ; customer_id référence Customers. Clé candidate observée, pas contrainte Olist attestée.

| Champ | Type observé | Nuls observés | Signification prudente | Absence / contrôle actuel |
|---|---|---|---|---|
| `order_id` | str | 0 | Identifiant de commande. | Non. |
| `customer_id` | str | 0 | Référence à l'enregistrement client rattaché à cette commande. | Non ; doit exister dans Customers. |
| `order_status` | str | 0 | Statut de commande au moment de l'extraction ; pas un historique complet. | Non ; created, approved, invoiced, processing, shipped, delivered, canceled ou unavailable. |
| `order_purchase_timestamp` | str | 0 | Horodatage déclaré de l'achat. | Non souhaitée ; limite actuelle : un null préexistant n'a pas de règle de présence dédiée. |
| `order_approved_at` | str | 160 | Horodatage déclaré d'approbation. | Tolérée hors statut delivered ; signalée si delivered. |
| `order_delivered_carrier_date` | str | 1783 | Horodatage déclaré de remise au transporteur, distinct de la livraison client. | Tolérée hors delivered ; signalée si delivered. |
| `order_delivered_customer_date` | str | 2965 | Horodatage déclaré de livraison au client. | Tolérée hors delivered ; signalée si delivered. |
| `order_estimated_delivery_date` | str | 0 | Date/horodatage de livraison estimée, distincte de la livraison effective. | Non souhaitée ; limite actuelle : un null préexistant n'a pas de règle de présence dédiée. |

Règles : IDs renseignés, order_id unique, customer_id connu, statut autorisé, dates non nulles convertibles ; pour delivered, approbation/transporteur/livraison requis. Cinq comparaisons chronologiques font déjà partie de quality_status. Le helper convertit les dates dans la sortie Orders ; format et fuseau ne sont pas un contrat SQL.

Particularités : 99 168 valid / 273 review. Les absences d'approbation (160), transporteur (1 783) et livraison (2 965) concernent tous les statuts ; leurs compteurs delivered sont respectivement 14, 2 et 8. Une commande peut avoir plusieurs Items, paiements et avis. Ne pas appeler les paiements chiffre d'affaires comptable.

Validateur : [orders_validator.py](../src/validation/orders_validator.py).

## Customers — enregistrements clients

Source : data/olist_customers_dataset.csv. **99 441 lignes**.
Rôle : Identifiants client et localisation déclarée associée à une commande.

Clé et grain : customer_id unique sur 99 441 lignes ; customer_unique_id non unique : 96 096 valeurs distinctes. Relation Orders/Customers observée 1:1 au niveau customer_id.

| Champ | Type observé | Nuls observés | Signification prudente | Absence / contrôle actuel |
|---|---|---|---|---|
| `customer_id` | str | 0 | Identifiant de l'enregistrement client par commande. | Non ; unique. |
| `customer_unique_id` | str | 0 | Identifiant de rapprochement des achats répétés d'un client ; ne pas le confondre avec customer_id. | Non ; répétitions autorisées. |
| `customer_zip_code_prefix` | int64 | 0 | Cinq premiers chiffres du code postal déclaré, pas le code postal complet ni une mesure. | Non ; texte de cinq chiffres. |
| `customer_city` | str | 0 | Libellé de ville déclaré. | Non ; pas de correction automatique de l'écriture. |
| `customer_state` | str | 0 | Code d'État ou du District fédéral déclaré. | Non ; dans les 27 codes du projet. |

Règles : Sept règles : deux IDs renseignés, customer_id unique, ville/État présents, préfixe de cinq chiffres, État autorisé. Le validateur actuel utilise le motif Unicode \\d{5} ; Sellers/Geolocation utilisent les chiffres ASCII. Écart documenté sans changement de règle.

Particularités : 2 997 customer_unique_id sont récurrents. Une absence de préfixe dans Geolocation reste un indicateur de couverture, sans modifier quality_status. Le sens des deux identifiants est confirmé par la fiche Customers de Kaggle, référencée dans DATA_PROVENANCE.md.

Validateur : [customers_validator.py](../src/validation/customers_validator.py).

## Order Items — lignes de commande

Source : data/olist_order_items_dataset.csv. **112 650 lignes**.
Rôle : Association commande/article/produit/vendeur, prix et frais attribués à la ligne.

Clé et grain : (order_id, order_item_id), unique sur 112 650 lignes ; order_item_id seul n'est pas globalement unique.

| Champ | Type observé | Nuls observés | Signification prudente | Absence / contrôle actuel |
|---|---|---|---|---|
| `order_id` | str | 0 | Commande à laquelle appartient la ligne. | Non ; référence Orders. |
| `order_item_id` | int64 | 0 | Numéro de ligne d'article dans la commande ; pas un product_id ni une quantité. | Non ; entier >0. |
| `product_id` | str | 0 | Produit référencé par la ligne. | Non ; relation à Products vérifiée au bilan, pas règle de référence dans ce validateur. |
| `seller_id` | str | 0 | Vendeur référencé par la ligne. | Non ; référence vérifiée séparément dans Sellers et au bilan. |
| `shipping_limit_date` | str | 0 | Échéance déclarée d'expédition/remise ; interprétation logistique exacte à confirmer. | Non ; convertible en datetime. |
| `price` | float64 | 0 | Prix déclaré pour la ligne, pas le total de la commande. | Non ; nombre fini >0. |
| `freight_value` | float64 | 0 | Frais de transport attribués à la ligne ; formule d'allocation non confirmée. | Non ; nombre fini >=0, zéro accepté. |

Règles : Sept colonnes, trois IDs présents, paire unique après conversion numérique du numéro, numéro entier positif, commande existante, prix et transport finis avec bornes ci-dessus, date limite présente et convertible. Conversion de shipping_limit_date dans la sortie.

Particularités : 383 frais de transport zéro acceptés. 127 échéances avant approbation, 10 423 remises après échéance et quatre échéances en 2020 restent des indicateurs. Pas de colonne quantity : ne pas inventer de quantité ni sommer price après jointure aux paiements.

Validateur : [order_items_validator.py](../src/validation/order_items_validator.py).

## Payments — paiements déclarés

Source : data/olist_order_payments_dataset.csv. **103 886 lignes**.
Rôle : Enregistrements des modalités et montants de paiement par commande.

Clé et grain : (order_id, payment_sequential), unique sur 103 886 lignes ; order_id seul peut se répéter.

| Champ | Type observé | Nuls observés | Signification prudente | Absence / contrôle actuel |
|---|---|---|---|---|
| `order_id` | str | 0 | Commande associée au paiement. | Non ; référence Orders. |
| `payment_sequential` | int64 | 0 | Numéro de séquence de paiement pour la commande. | Non ; entier >0 ; ne pas exiger un début à 1 comme erreur structurelle. |
| `payment_type` | str | 0 | Type/modalité de paiement déclaré. | Non ; pas de liste fermée imposée ; not_defined accepté. |
| `payment_installments` | int64 | 0 | Nombre d'échéances déclaré ; pas un multiplicateur de payment_value. | Non ; entier >=0 ; signification opérationnelle du zéro non confirmée. |
| `payment_value` | float64 | 0 | Montant déclaré sur l'enregistrement de paiement, pas preuve de revenu comptable net. | Non ; fini >=0, zéro accepté. |

Règles : IDs et type renseignés, paire unique sur séquence convertie, référence Orders, séquence entière positive, échéanciers entiers non négatifs, montant fini non négatif ; booléens refusés comme nombres.

Particularités : 2 961 commandes multi-paiements ; 9 montants zéro, 2 échéanciers zéro, 3 not_defined, 80 commandes dont la séquence ne commence pas à 1. Une commande delivered sans paiement : contrôle de couverture inverse, pas erreur attribuée à un paiement existant.

Validateur : [payments_validator.py](../src/validation/payments_validator.py).

## Products — produits

Source : data/olist_products_dataset.csv. **32 951 lignes**.
Rôle : Catégorie, compteurs descriptifs et mesures physiques déclarés.

Clé et grain : product_id unique sur 32 951 lignes ; product_category_name référence facultativement Translation.

| Champ | Type observé | Nuls observés | Signification prudente | Absence / contrôle actuel |
|---|---|---|---|---|
| `product_id` | str | 0 | Identifiant produit. | Non ; unique. |
| `product_category_name` | str | 610 | Libellé de catégorie portugaise. | Oui ; absence et absence de traduction sont deux indicateurs distincts. |
| `product_name_lenght` | float64 | 610 | Longueur déclarée du nom ; texte non fourni, convention de comptage non confirmée. | Oui ; si présent, entier fini >=0. |
| `product_description_lenght` | float64 | 610 | Longueur déclarée de description ; texte non fourni, convention de comptage non confirmée. | Oui ; si présent, entier fini >=0. |
| `product_photos_qty` | float64 | 610 | Nombre déclaré de photos ; pas les images elles-mêmes. | Oui ; si présent, entier fini >=0. |
| `product_weight_g` | float64 | 2 | Poids déclaré en grammes selon le nom du champ ; périmètre produit/emballage non confirmé. | Oui ; si présent, fini >=0 ; zéro accepté. |
| `product_length_cm` | float64 | 2 | Longueur déclarée en centimètres ; protocole de mesure non confirmé. | Oui ; si présent, fini >=0 ; décimales acceptées. |
| `product_height_cm` | float64 | 2 | Hauteur déclarée en centimètres ; protocole de mesure non confirmé. | Oui ; si présent, fini >=0 ; décimales acceptées. |
| `product_width_cm` | float64 | 2 | Largeur déclarée en centimètres ; protocole de mesure non confirmé. | Oui ; si présent, fini >=0 ; décimales acceptées. |

Règles : Neuf colonnes obligatoires même si leurs valeurs sont facultatives ; ID présent/unique ; sept colonnes numériques convertibles/finies/non négatives lorsqu'elles sont renseignées ; les trois compteurs sont entiers. Pas de seuil maximal. Ne jamais renommer lenght dans la source.

Particularités : 610 produits sans catégorie et compteurs descriptifs, 2 sans mesures physiques ; chevauchement : 611 produits avec au moins un manque. 4 poids zéro. 13 produits de deux catégories sans traduction : pc_gamer (3), portateis_cozinha_e_preparadores_de_alimentos (10).

Validateur : [products_validator.py](../src/validation/products_validator.py).

## Sellers — vendeurs

Source : data/olist_sellers_dataset.csv. **3 095 lignes**.
Rôle : Identifiant vendeur et localisation déclarée.

Clé et grain : seller_id unique sur 3 095 lignes ; préfixe postal non unique.

| Champ | Type observé | Nuls observés | Signification prudente | Absence / contrôle actuel |
|---|---|---|---|---|
| `seller_id` | str | 0 | Identifiant vendeur référencé dans Order Items. | Non ; unique. |
| `seller_zip_code_prefix` | int64 | 0 | Cinq premiers chiffres du code postal déclaré. | Non ; texte de cinq chiffres ASCII, zéros initiaux préservés. |
| `seller_city` | str | 0 | Libellé de ville déclaré. | Non ; accents/variantes non rejetés par défaut. |
| `seller_state` | str | 0 | Code d'État/DF déclaré. | Non ; dans les 27 codes autorisés. |

Règles : ID présent/unique, préfixe présent et valide, ville présente, État présent/reconnu. Absence et format invalide sont exclusifs. Contrôle Item→Seller séparé du statut des vendeurs existants.

Particularités : Les 112 650 lignes Item référencent des vendeurs connus ; tous les vendeurs sont utilisés. Variantes, écarts à Customers et préfixes multi-États restent des indicateurs, sans référentiel géographique officiel.

Validateur : [sellers_validator.py](../src/validation/sellers_validator.py).

## Reviews — associations avis/commande

Source : data/olist_order_reviews_dataset.csv. **99 224 lignes**.
Rôle : Note, commentaire optionnel et dates déclarées d'un avis rattaché à une commande.

Clé et grain : (review_id, order_id), unique sur 99 224 lignes. Ni review_id (98 410 distincts) ni order_id (98 673 distincts) n'est unique.

| Champ | Type observé | Nuls observés | Signification prudente | Absence / contrôle actuel |
|---|---|---|---|---|
| `review_id` | str | 0 | Identifiant d'avis ; peut être réutilisé pour plusieurs commandes. | Non ; pas d'unicité seule. |
| `order_id` | str | 0 | Commande associée à l'avis. | Non ; référence Orders. |
| `review_score` | int64 | 0 | Note déclarée sur une échelle de 1 à 5. | Non ; entier fini dans [1,5]. |
| `review_comment_title` | str | 87656 | Titre de commentaire libre. | Oui ; vide/null/espaces acceptés. |
| `review_comment_message` | str | 58247 | Message de commentaire libre. | Oui ; vide/null/espaces acceptés. |
| `review_creation_date` | str | 0 | Date de création associée à l'avis/questionnaire ; événement exact non confirmé au niveau du champ. | Non ; présente et convertible ; souvent à minuit. |
| `review_answer_timestamp` | str | 0 | Horodatage de réponse associé à l'avis ; pas une réponse du vendeur présumée. | Non ; présent et convertible. |

Règles : Sept colonnes, IDs présents, paire unique, note valide, deux dates présentes/convertibles, commande existante ; booléens refusés comme notes. Commentaires facultatifs ; dates converties pour contrôle, valeurs sources conservées dans la sortie.

Particularités : 789 review_id partagés entre commandes ; 547 commandes multi-avis dont 202 à notes différentes. 87 658 titres et 58 274 messages absents fonctionnellement. Chronologie anormale et délais restent indicateurs, avec distinction jour/horodatage et exclusions des dates absentes.

Validateur : [reviews_validator.py](../src/validation/reviews_validator.py).

## Geolocation — observations géographiques

Source : data/olist_geolocation_dataset.csv. **1 000 163 lignes**.
Rôle : Points et libellés associés à des préfixes postaux, sans garantie de référence officielle.

Clé et grain : Aucune clé unique fournie démontrée ; préfixe non unique et 261 831 lignes complètes excédentaires. Ne pas créer implicitement unique(prefix).

| Champ | Type observé | Nuls observés | Signification prudente | Absence / contrôle actuel |
|---|---|---|---|---|
| `geolocation_zip_code_prefix` | int64 | 0 | Préfixe de cinq chiffres du code postal, pas une adresse individuelle. | Non ; texte de cinq chiffres ASCII. |
| `geolocation_lat` | float64 | 0 | Latitude déclarée en degrés ; système géodésique/CRS exact non confirmé. | Non ; convertible, finie dans [-90,90]. |
| `geolocation_lng` | float64 | 0 | Longitude déclarée en degrés ; système géodésique/CRS exact non confirmé. | Non ; convertible, finie dans [-180,180]. |
| `geolocation_city` | str | 0 | Libellé de ville associé au point/préfixe. | Non ; variantes conservées. |
| `geolocation_state` | str | 0 | Code d'État/DF associé au point/préfixe. | Non ; dans les 27 codes autorisés. |

Règles : Cinq colonnes, préfixe présent/valide, coordonnées présentes/finies/dans les bornes mondiales inclusives, ville/État présents et État reconnu. Plusieurs lignes et coordonnées par préfixe sont autorisées. Les doublons complets ne déclenchent pas review.

Particularités : 1 000 163 lignes, 19 015 préfixes, 17 781 multipoints ; 8 préfixes multi-États. Dispersion max 77,025708° en latitude et 72,552315° en longitude, sans seuil arbitraire ni assimilation à des kilomètres. Correspondance postale facultative avec Sellers/Customers.

Validateur : [geolocation_validator.py](../src/validation/geolocation_validator.py).

## Category Translation — correspondances de catégories

Source : data/product_category_name_translation.csv. **71 lignes**.
Rôle : Association d'une catégorie portugaise à un libellé anglais.

Clé et grain : product_category_name unique sur 71 lignes ; unicité anglaise observée mais non exigée par le contrat.

| Champ | Type observé | Nuls observés | Signification prudente | Absence / contrôle actuel |
|---|---|---|---|---|
| `product_category_name` | str | 0 | Catégorie portugaise utilisée comme clé exacte de correspondance. | Non ; unique hors anomalie. |
| `product_category_name_english` | str | 0 | Libellé anglais déclaré ; exactitude linguistique non prouvée par les tests. | Non ; peut être partagé entre plusieurs catégories. |

Règles : Deux colonnes et champs renseignés ; répétition de clé et traduction contradictoire sont deux motifs exclusifs. Plus d'un anglais renseigné distinct pour une clé : toutes ses lignes déclenchent contradiction seulement ; autres répétitions : doublon seulement. Absence de champ indépendante.

Particularités : Aucune catégorie traduite inutilisée. pc_gamer et portateis_cozinha_e_preparadores_de_alimentos restent absentes ; ne pas inventer leurs traductions. Variantes et couverture Products n'affectent pas le statut.

Validateur : [category_translation_validator.py](../src/validation/category_translation_validator.py).

## Métadonnées des CSV validés et rapports

Les neuf sorties ajoutent :
- quality_issue_count : nombre de règles structurelles/contractuelles déclenchées sur la ligne ;
- quality_status : valid si zéro motif, review sinon ;
- quality_issues : texte JSON contenant la liste des noms de règles.

Ces trois colonnes ne sont pas dans Olist. Orders inclut déjà des règles de chronologie et complétude conditionnelle dans ce compteur ; ailleurs, les indicateurs métier sont séparés. Category Translation rend doublon et contradiction exclusifs. Pour Geolocation, un calcul compact réutilise le moteur sans changer la sémantique.

Les rapports génériques exposent total_rows/valid_rows/review_rows/anomalies_by_rule ; Orders conserve total_orders/valid_orders/review_orders. Les indicateurs additionnels et leurs unités sont documentés dans les rapports et dans le bilan global.

## Limites à décider avant ingestion

La validation n'est pas une correction. Garder les sources, les review et leurs motifs sans déduction silencieuse de valeurs. Les règles ne prouvent ni complétude comptable, ni localisation officielle, ni traduction correcte. Le choix de nullabilité, des types SQL exacts et des métadonnées d'ingestion appartient à une tâche ultérieure expressément autorisée.
