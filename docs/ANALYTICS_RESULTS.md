# Résultats Analytics — 2026-10-30

Résultats réels PostgreSQL, pas des données simulées. Snapshot : `2026-10-30T22:12:30.321270+00:00`, exécution `20261030T221247_63fff692ea53`.
Définitions, unités et limites : [ANALYTICS.md](ANALYTICS.md).
Montants en BRL, valeurs non arrondies ; NULL = inconnu. Les classements produits/vendeurs sont hors livraison.

## KPI principaux

| Indicateur | Valeur |
|---|---:|
| total_orders | 99441 |
| basket_denominator | 98666 |
| gross_order_value_brl | 15843553.24 |
| average_basket_brl | 160.5776380921492713 |
| distinct_customers | 96096 |
| ordered_items | 112650 |
| recorded_payments_brl | 16008872.12 |
| late_rate_denominator | 96470 |
| late_orders | 6534 |
| late_rate_pct | 6.7730900798175599 |
| multiple_payment_orders | 2961 |
| first_purchase_date | 2016-09-04 |
| last_purchase_date | 2018-10-17 |

## Commandes par statut

| order_status | orders | gross_order_value_brl |
|---|---|---|
| delivered | 96478 | 15419773.75 |
| shipped | 1107 | 177129.34 |
| canceled | 625 | 105885.72 |
| unavailable | 609 | 2140.49 |
| invoiced | 314 | 68988.75 |
| processing | 301 | 69394.11 |
| created | 5 | NULL |
| approved | 2 | 241.08 |

## Méthodes de paiement

| payment_type | payments | orders | recorded_payments_brl |
|---|---|---|---|
| credit_card | 76795 | 76505 | 12542084.19 |
| boleto | 19784 | 19784 | 2869361.27 |
| voucher | 5775 | 3866 | 379436.87 |
| debit_card | 1529 | 1528 | 217989.79 |
| not_defined | 3 | 3 | 0.00 |

## Évolution mensuelle

| month | orders | basket_denominator | gross_order_value_brl | average_basket_brl | interior_month | previous_value_brl | previous_interior_month | growth_pct |
|---|---|---|---|---|---|---|---|---|
| 2016-09-01 | 4 | 3 | 354.75 | 118.2500000000000000 | False | NULL | NULL | NULL |
| 2016-10-01 | 324 | 308 | 56808.84 | 184.4442857142857143 | True | 354.75 | False | NULL |
| 2016-11-01 | 0 | 0 | 0 | NULL | True | 56808.84 | True | -100.0000000000000000 |
| 2016-12-01 | 1 | 1 | 19.62 | 19.6200000000000000 | True | 0 | True | NULL |
| 2017-01-01 | 800 | 789 | 137188.49 | 173.8764131812420786 | True | 19.62 | True | 699127.777777777778 |
| 2017-02-01 | 1780 | 1733 | 286280.62 | 165.1936641661858050 | True | 137188.49 | True | 108.6768503684237650 |
| 2017-03-01 | 2682 | 2641 | 432048.59 | 163.5928019689511549 | True | 286280.62 | True | 50.9178616421887028 |
| 2017-04-01 | 2404 | 2391 | 412422.24 | 172.4894353826850690 | True | 432048.59 | True | -4.5426256338436378 |
| 2017-05-01 | 3700 | 3660 | 586190.95 | 160.1614617486338798 | True | 412422.24 | True | 42.1336904624736047 |
| 2017-06-01 | 3245 | 3217 | 502963.04 | 156.3453652471246503 | True | 586190.95 | True | -14.1980885238845806 |
| 2017-07-01 | 4026 | 3969 | 584971.62 | 147.3851398337112623 | True | 502963.04 | True | 16.3050907279389754 |
| 2017-08-01 | 4331 | 4293 | 668204.60 | 155.6498020032611228 | True | 584971.62 | True | 14.2285500961568016 |
| 2017-09-01 | 4285 | 4243 | 720398.91 | 169.7852722130567994 | True | 668204.60 | True | 7.8111270110980978 |
| 2017-10-01 | 4631 | 4568 | 769312.37 | 168.4133909807355517 | True | 720398.91 | True | 6.7897742932453909 |
| 2017-11-01 | 7544 | 7451 | 1179143.77 | 158.2530895181854785 | True | 769312.37 | True | 53.2724308072675343 |
| 2017-12-01 | 5673 | 5624 | 863547.23 | 153.5468047652916074 | True | 1179143.77 | True | -26.7648905951476977 |
| 2018-01-01 | 7269 | 7220 | 1107301.89 | 153.3659127423822715 | True | 863547.23 | True | 28.2271370380054372 |
| 2018-02-01 | 6728 | 6694 | 986908.96 | 147.4318733193904990 | True | 1107301.89 | True | -10.8726383552004955 |
| 2018-03-01 | 7211 | 7188 | 1155126.82 | 160.7021174179187535 | True | 986908.96 | True | 17.0449217524583017 |
| 2018-04-01 | 6939 | 6934 | 1159698.04 | 167.2480588404961061 | True | 1155126.82 | True | 0.39573317153176306650 |
| 2018-05-01 | 6873 | 6853 | 1149781.82 | 167.7778812199036918 | True | 1159698.04 | True | -0.85506913506553826719 |
| 2018-06-01 | 6167 | 6160 | 1022677.11 | 166.0190113636363636 | True | 1149781.82 | True | -11.0546807915261697 |
| 2018-07-01 | 6292 | 6273 | 1058728.03 | 168.7753913597959509 | True | 1022677.11 | True | 3.5251517460872865 |
| 2018-08-01 | 6512 | 6452 | 1003308.47 | 155.5034826410415375 | True | 1058728.03 | True | -5.2345416792261559 |
| 2018-09-01 | 16 | 1 | 166.46 | 166.4600000000000000 | True | 1003308.47 | True | -99.9834088911857786 |
| 2018-10-01 | 4 | 0 | NULL | NULL | False | 166.46 | True | NULL |

## Années

| period_start | orders | basket_denominator | gross_order_value_brl | average_basket_brl | interior_period |
|---|---|---|---|---|---|
| 2016-01-01 | 329 | 312 | 57183.21 | 183.2795192307692308 | False |
| 2017-01-01 | 45101 | 44579 | 7142672.43 | 160.2250483411471769 | True |
| 2018-01-01 | 54011 | 53775 | 8643697.60 | 160.7382166434216643 | False |

## Trimestres

| period_start | orders | basket_denominator | gross_order_value_brl | average_basket_brl | interior_period |
|---|---|---|---|---|---|
| 2016-07-01 | 4 | 3 | 354.75 | 118.2500000000000000 | False |
| 2016-10-01 | 325 | 309 | 56828.46 | 183.9108737864077670 | True |
| 2017-01-01 | 5262 | 5163 | 855517.70 | 165.7016656982374588 | True |
| 2017-04-01 | 9349 | 9268 | 1501576.23 | 162.0172885196374622 | True |
| 2017-07-01 | 12642 | 12505 | 1973575.13 | 157.8228812475009996 | True |
| 2017-10-01 | 17848 | 17643 | 2812003.37 | 159.3835158419769880 | True |
| 2018-01-01 | 21208 | 21102 | 3249337.67 | 153.9824504786276182 | True |
| 2018-04-01 | 19979 | 19947 | 3332156.97 | 167.0505324108888555 | True |
| 2018-07-01 | 12820 | 12726 | 2062202.96 | 162.0464372151500864 | True |
| 2018-10-01 | 4 | 0 | NULL | NULL | False |

## Top produits

| product_id | product_category_name | category_name_english | items | item_amount_brl |
|---|---|---|---|---|
| bb50f2e236e5eea0100680137654686c | beleza_saude | health_beauty | 195 | 63885.00 |
| 6cdd53843498f92890544667809f1595 | beleza_saude | health_beauty | 156 | 54730.20 |
| d6160fb7873f184099d9bc95e30376af | pcs | computers | 35 | 48899.34 |
| d1c427060a0f73f6b889a5c7c61f2ac4 | informatica_acessorios | computers_accessories | 343 | 47214.51 |
| 99a4788cb24856965c36a24e339b6058 | cama_mesa_banho | bed_bath_table | 488 | 43025.56 |
| 3dd2a17168ec895c781a9191c1e95ad7 | informatica_acessorios | computers_accessories | 274 | 41082.60 |
| 25c38557cf793876c5abdd5931f922db | bebes | baby | 38 | 38907.32 |
| 5f504b3a1c75b73d6151be81eb05bdc9 | cool_stuff | cool_stuff | 63 | 37733.90 |
| 53b36df67ebb7c41585e8d54d6772e08 | relogios_presentes | watches_gifts | 323 | 37683.42 |
| aca2eb7d00ea1a7b8ebd4e68314663af | moveis_decoracao | furniture_decor | 527 | 37608.90 |

## Top catégories

| product_category_name | category_name_english | items | item_amount_brl |
|---|---|---|---|
| beleza_saude | health_beauty | 9670 | 1258681.34 |
| relogios_presentes | watches_gifts | 5991 | 1205005.68 |
| cama_mesa_banho | bed_bath_table | 11115 | 1036988.68 |
| esporte_lazer | sports_leisure | 8641 | 988048.97 |
| informatica_acessorios | computers_accessories | 7827 | 911954.32 |
| moveis_decoracao | furniture_decor | 8334 | 729762.49 |
| cool_stuff | cool_stuff | 3796 | 635290.85 |
| utilidades_domesticas | housewares | 6964 | 632248.66 |
| automotivo | auto | 4235 | 592720.11 |
| ferramentas_jardim | garden_tools | 4347 | 485256.46 |

## Top vendeurs

| seller_id | seller_state | items | orders | item_amount_brl |
|---|---|---|---|---|
| 4869f7a5dfa277a7dca6462dcf3b52b2 | SP | 1156 | 1132 | 229472.63 |
| 53243585a1d6dc2643021fd1853d8905 | BA | 410 | 358 | 222776.05 |
| 4a3ca9315b744ce9f8e9374361493884 | SP | 1987 | 1806 | 200472.92 |
| fa1c13f2614d7b5c4749cbc52fecda94 | SP | 586 | 585 | 194042.03 |
| 7c67e1448b00f6e969d365cea6b010ab | SP | 1364 | 982 | 187923.89 |
| 7e93a43ef30c4f03f38b393420bc753a | SP | 340 | 336 | 176431.87 |
| da8622b14eb17ae2831f4ac5b9dab84a | SP | 1551 | 1314 | 160236.57 |
| 7a67c85e85bb2ce8582c35f2203ad736 | SP | 1171 | 1160 | 141745.53 |
| 1025f0e2d44d7041d6cf58b6550e0bfa | SP | 1428 | 915 | 138968.55 |
| 955fee9216a65b617aa5c0531780ce60 | SP | 1499 | 1287 | 135171.70 |

## États des vendeurs

| seller_state | registered_sellers | items | item_amount_brl |
|---|---|---|---|
| SP | 1849 | 80342 | 8753396.21 |
| PR | 349 | 8671 | 1261887.21 |
| MG | 244 | 8827 | 1011564.74 |
| RJ | 171 | 4818 | 843984.22 |
| SC | 190 | 4075 | 632426.07 |
| RS | 129 | 2199 | 378559.54 |
| BA | 19 | 643 | 285561.56 |
| DF | 30 | 899 | 97749.48 |
| PE | 9 | 448 | 91493.85 |
| GO | 40 | 520 | 66399.21 |
| ES | 23 | 372 | 47689.61 |
| MA | 1 | 405 | 36408.95 |
| CE | 13 | 94 | 20240.64 |
| PB | 6 | 38 | 17095.00 |
| MT | 4 | 145 | 17070.72 |
| RN | 5 | 56 | 9992.60 |
| MS | 5 | 50 | 8551.69 |
| RO | 2 | 14 | 4762.20 |
| PI | 1 | 12 | 2522.00 |
| SE | 2 | 10 | 1606.20 |
| PA | 1 | 8 | 1238.00 |
| AM | 1 | 3 | 1177.00 |
| AC | 1 | 1 | 267.00 |

## Livraisons

| Indicateur | Valeur |
|---|---:|
| delivered_orders | 96478 |
| delivery_days_denominator | 96470 |
| average_delivery_days | 12.4968487612729346 |
| late_rate_denominator | 96470 |
| late_orders | 6534 |
| late_rate_pct | 6.7730900798175599 |
| average_positive_delay_days | 10.6201408019589838 |

## Rapprochement financier

| Indicateur | Valeur |
|---|---:|
| orders | 99441 |
| comparable_orders | 98665 |
| equal_orders | 98089 |
| overpaid_orders | 367 |
| underpaid_orders | 209 |
| orders_without_items | 775 |
| orders_without_payments | 1 |
| unknown_amount_orders | 0 |
| comparable_difference_brl | 2870.39 |
| global_difference_brl | 165318.88 |

## Couverture entre tables

| indicator | affected_rows |
|---|---|
| customers_without_geolocation_prefix | 278 |
| orders_without_items | 775 |
| orders_without_payments | 1 |
| orders_without_reviews | 768 |
| products_without_category | 610 |
| products_without_translation | 13 |
| reviews_unknown_order | 0 |
| sellers_without_geolocation_prefix | 7 |
| unused_translations | 0 |

## Qualité source conservée

| dataset | quality_status | rows |
|---|---|---|
| category_translation | valid | 71 |
| customers | valid | 99441 |
| geolocation | valid | 1000163 |
| order_items | valid | 112650 |
| orders | review | 273 |
| orders | valid | 99168 |
| payments | valid | 103886 |
| products | valid | 32951 |
| reviews | valid | 99224 |
| sellers | valid | 3095 |

## Volumes source attendus et observés

| dataset | expected_rows | actual_rows |
|---|---|---|
| category_translation | 71 | 71 |
| customers | 99441 | 99441 |
| geolocation | 1000163 | 1000163 |
| order_items | 112650 | 112650 |
| orders | 99441 | 99441 |
| payments | 103886 | 103886 |
| products | 32951 | 32951 |
| reviews | 99224 | 99224 |
| sellers | 3095 | 3095 |

## Contrôles techniques

51 contrôles, 0 échec critique.
Les 576 écarts financiers sont des observations métier distinctes.
Ce document est une capture datée. Les exécutions suivantes sont consultables par data/analytics/latest.json, pas actualisées automatiquement ici.
