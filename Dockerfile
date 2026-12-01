FROM apache/airflow:2.10.5-python3.12

USER root
RUN install -d -o airflow -g 0 /opt/horizon /opt/horizon/demo-data /opt/horizon/work
USER airflow

WORKDIR /opt/horizon
COPY --chown=airflow:root requirements.txt .
# Airflow и dbt требуют разные версии protobuf.
RUN python -m venv /opt/horizon/dbt-venv \
    && sed -n '/^dbt-/p' requirements.txt > /tmp/dbt-requirements.txt \
    && /opt/horizon/dbt-venv/bin/pip install --no-cache-dir -r /tmp/dbt-requirements.txt \
    && ln -s /opt/horizon/dbt-venv/bin/dbt /home/airflow/.local/bin/dbt
COPY --chown=airflow:root dags/ dags/
COPY --chown=airflow:root dbt/ dbt/
COPY --chown=airflow:root sql/ sql/
COPY --chown=airflow:root tools/ tools/
COPY --chown=airflow:root bi/*.py bi/*.sql bi/
RUN dbt deps --project-dir dbt --profiles-dir dbt
