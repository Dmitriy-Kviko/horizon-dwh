#!/usr/bin/env bash
set -euo pipefail

# Запускать из корня проекта после запуска контейнеров.
compose=(docker compose --env-file .env.docker)

echo '=== Контейнеры и образы ==='
"${compose[@]}" ps

echo '=== Загрузка учебных данных ==='
"${compose[@]}" exec -T airflow python tools/demo_data.py

echo '=== Первый запуск DAG за 2026-11-09 ==='
"${compose[@]}" exec -T airflow python tools/run_batch.py 2026-11-09
first=$("${compose[@]}" exec -T airflow python tools/verify_batch.py 2026-11-09)
printf '%s\n' "$first"

echo '=== Повторный запуск DAG за ту же дату ==='
"${compose[@]}" exec -T airflow python tools/run_batch.py 2026-11-09
second=$("${compose[@]}" exec -T airflow python tools/verify_batch.py 2026-11-09)
diff -u <(printf '%s\n' "$first") <(printf '%s\n' "$second")
echo 'Повторный запуск не изменил строки и контрольную сумму витрины.'

echo '=== Следующие даты и день без CSV ==='
"${compose[@]}" exec -T airflow python tools/run_batch.py 2026-11-{10..17}
"${compose[@]}" exec -T airflow python tools/verify_batch.py 2026-11-16
"${compose[@]}" exec -T airflow python tools/verify_batch.py 2026-11-17 --allow-missing

"${compose[@]}" exec -T airflow bash -c 'psql "$DWH_DSN" -v ON_ERROR_STOP=1 -f bi/grants.sql'
