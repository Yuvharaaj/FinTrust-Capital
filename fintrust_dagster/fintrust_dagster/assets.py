
from pathlib import Path
from dagster_dbt import dbt_assets, DbtCliResource

DBT_PROJECT_DIR = Path(__file__).resolve().parents[1]
DBT_MANIFEST_PATH = DBT_PROJECT_DIR / "target" / "manifest.json"

@dbt_assets(manifest=DBT_MANIFEST_PATH)
def fintrust_dbt_assets(context, dbt: DbtCliResource):
    yield from dbt.cli(["build"], context=context).stream()