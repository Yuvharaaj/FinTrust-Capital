from dagster import Definitions, define_asset_job, ScheduleDefinition
from dagster_dbt import DbtCliResource
from pathlib import Path

from .assets import fintrust_dbt_assets

DBT_PROJECT_DIR = Path(__file__).resolve().parents[1]

dbt_resource = DbtCliResource(
    project_dir=str(DBT_PROJECT_DIR),
)

fintrust_job = define_asset_job(name="fintrust_dbt_job")

daily_schedule = ScheduleDefinition(
    job=fintrust_job,
    cron_schedule="20 12 * * *",
    execution_timezone="Asia/Kolkata",
)

defs = Definitions(
    assets=[fintrust_dbt_assets],
    resources={"dbt": dbt_resource},
    schedules=[daily_schedule],
)