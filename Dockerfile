FROM apache/airflow:2.10.5-python3.12

USER root
RUN install -d -o airflow -g 0 /opt/horizon /opt/horizon/demo-data /opt/horizon/work
USER airflow

WORKDIR /opt/horizon
COPY --chown=airflow:root requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY --chown=airflow:root dags/ dags/
COPY --chown=airflow:root dbt/ dbt/
COPY --chown=airflow:root sql/ sql/
COPY --chown=airflow:root tools/ tools/
COPY --chown=airflow:root bi/*.py bi/*.sql bi/
RUN dbt deps --project-dir dbt --profiles-dir dbt
