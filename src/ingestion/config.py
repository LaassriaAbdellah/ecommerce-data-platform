
from dataclasses import dataclass
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[2]


@dataclass(frozen=True)
class DatasetConfig:
    name: str
    csv_path: Path
    table_name: str
    columns: tuple[str, ...]
    conflict_columns: tuple[str, ...]


ORDERS_CONFIG = DatasetConfig(
    name="orders",

    csv_path=(
        PROJECT_ROOT
        / "data"
        / "processed"
        / "orders_validated.csv"
    ),

    table_name="raw.orders",

    columns=(
        "order_id",
        "customer_id",
        "order_status",
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
        "quality_issue_count",
        "quality_status",
        "quality_issues",
    ),

    conflict_columns=("order_id",),
)


CUSTOMERS_CONFIG = DatasetConfig(
    name="customers",

    csv_path=(
        PROJECT_ROOT
        / "data"
        / "processed"
        / "customers_validated.csv"
    ),

    table_name="raw.customers",

    columns=(
        "customer_id",
        "customer_unique_id",
        "customer_zip_code_prefix",
        "customer_city",
        "customer_state",
        "quality_issue_count",
        "quality_status",
        "quality_issues",
    ),

    conflict_columns=("customer_id",),
)



PRODUCTS_CONFIG = DatasetConfig(
    name="products",

    csv_path=(
        PROJECT_ROOT
        / "data"
        / "processed"
        / "products_validated.csv"
    ),

    table_name="raw.products",

    columns=(
        "product_id",
        "product_category_name",
        "product_name_lenght",
        "product_description_lenght",
        "product_photos_qty",
        "product_weight_g",
        "product_length_cm",
        "product_height_cm",
        "product_width_cm",
        "quality_issue_count",
        "quality_status",
        "quality_issues",
    ),

    conflict_columns=("product_id",),
)



SELLERS_CONFIG = DatasetConfig(
    name="sellers",
    csv_path=PROJECT_ROOT / "data" / "processed" / "sellers_validated.csv",
    table_name="raw.sellers",
    columns=(
        "seller_id",
        "seller_zip_code_prefix",
        "seller_city",
        "seller_state",
        "quality_issue_count",
        "quality_status",
        "quality_issues",
    ),
    conflict_columns=("seller_id",),
)

ORDER_ITEMS_CONFIG = DatasetConfig(
    name="order_items",
    csv_path=PROJECT_ROOT / "data" / "processed" / "order_items_validated.csv",
    table_name="raw.order_items",
    columns=(
        "order_id",
        "order_item_id",
        "product_id",
        "seller_id",
        "shipping_limit_date",
        "price",
        "freight_value",
        "quality_issue_count",
        "quality_status",
        "quality_issues",
    ),
    conflict_columns=("order_id", "order_item_id"),
)

PAYMENTS_CONFIG = DatasetConfig(
    name="payments",
    csv_path=PROJECT_ROOT / "data" / "processed" / "payments_validated.csv",
    table_name="raw.payments",
    columns=(
        "order_id",
        "payment_sequential",
        "payment_type",
        "payment_installments",
        "payment_value",
        "quality_issue_count",
        "quality_status",
        "quality_issues",
    ),
    conflict_columns=("order_id", "payment_sequential"),
)

REVIEWS_CONFIG = DatasetConfig(
    name="reviews",
    csv_path=PROJECT_ROOT / "data" / "processed" / "reviews_validated.csv",
    table_name="raw.reviews",
    columns=(
        "review_id",
        "order_id",
        "review_score",
        "review_comment_title",
        "review_comment_message",
        "review_creation_date",
        "review_answer_timestamp",
        "quality_issue_count",
        "quality_status",
        "quality_issues",
    ),
    conflict_columns=("review_id", "order_id"),
)

CATEGORY_TRANSLATION_CONFIG = DatasetConfig(
    name="category_translation",
    csv_path=PROJECT_ROOT / "data" / "processed" / "category_translation_validated.csv",
    table_name="raw.category_translation",
    columns=(
        "product_category_name",
        "product_category_name_english",
        "quality_issue_count",
        "quality_status",
        "quality_issues",
    ),
    conflict_columns=("product_category_name",),
)

GEOLOCATION_CONFIG = DatasetConfig(
    name="geolocation",
    csv_path=PROJECT_ROOT / "data" / "processed" / "geolocation_validated.csv",
    table_name="raw.geolocation",
    columns=(
        "geolocation_zip_code_prefix",
        "geolocation_lat",
        "geolocation_lng",
        "geolocation_city",
        "geolocation_state",
        "quality_issue_count",
        "quality_status",
        "quality_issues",
    ),
    conflict_columns=(),
)

