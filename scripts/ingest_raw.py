import csv
import os
from pathlib import Path
import psycopg

SOURCE_DSN = os.getenv(
    "VELOCITE_SRC_DSN",
    "host=localhost port=5432 dbname=velocite_prod user=velocite_ro password=velocite_ro_pwd",
)
DWH_DSN = os.getenv(
    "VELOCITE_DWH_DSN",
    "host=localhost port=5432 dbname=velocite_dwh user=velocite_etl password=velocite_etl_pwd",
)
BASE_DIR = Path(__file__).resolve().parent.parent
WEATHER_CSV = BASE_DIR / "LIVRABLE_E5" / "data" / "meteo_quotidienne.csv"

FULL_REFRESH_TABLES = {
    "stations": (
        "SELECT station_id, nom, quartier, latitude, longitude, capacite_bornes, date_mise_en_service FROM public.stations",
        "TRUNCATE TABLE raw.stations",
        "INSERT INTO raw.stations (station_id, nom, quartier, latitude, longitude, capacite_bornes, date_mise_en_service) VALUES (%s, %s, %s, %s, %s, %s, %s)",
    ),
    "velos": (
        "SELECT velo_id, numero_serie, type_velo, date_acquisition, etat FROM public.velos",
        "TRUNCATE TABLE raw.velos",
        "INSERT INTO raw.velos (velo_id, numero_serie, type_velo, date_acquisition, etat) VALUES (%s, %s, %s, %s, %s)",
    ),
    "abonnes": (
        "SELECT abonne_id, nom, prenom, email, date_naissance, ville, formule, date_inscription FROM public.abonnes",
        "TRUNCATE TABLE raw.abonnes",
        "INSERT INTO raw.abonnes (abonne_id, nom, prenom, email, date_naissance, ville, formule, date_inscription) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)",
    ),
    "paiements": (
        "SELECT paiement_id, abonne_id, date_paiement, montant, formule FROM public.paiements",
        "TRUNCATE TABLE raw.paiements",
        "INSERT INTO raw.paiements (paiement_id, abonne_id, date_paiement, montant, formule) VALUES (%s, %s, %s, %s, %s)",
    ),
    "interventions_maintenance": (
        "SELECT intervention_id, velo_id, date_intervention, type_intervention, duree_immobilisation_h, cout_eur FROM public.interventions_maintenance",
        "TRUNCATE TABLE raw.interventions_maintenance",
        "INSERT INTO raw.interventions_maintenance (intervention_id, velo_id, date_intervention, type_intervention, duree_immobilisation_h, cout_eur) VALUES (%s, %s, %s, %s, %s, %s)",
    ),
}


def log_audit(dwh_conn, source_name: str, load_mode: str, rows_read: int, rows_loaded: int, status: str) -> None:
    with dwh_conn.cursor() as cur:
        cur.execute(
            """
            INSERT INTO raw.etl_run_audit (source_name, load_mode, rows_read, rows_loaded, status)
            VALUES (%s, %s, %s, %s, %s)
            """,
            (source_name, load_mode, rows_read, rows_loaded, status),
        )


def load_full_tables(src_conn, dwh_conn) -> None:
    for tbl, (select_sql, trunc_sql, insert_sql) in FULL_REFRESH_TABLES.items():
        try:
            with src_conn.cursor() as src_cur:
                src_cur.execute(select_sql)
                rows = src_cur.fetchall()
            with dwh_conn.cursor() as dwh_cur:
                dwh_cur.execute(trunc_sql)
                if rows:
                    dwh_cur.executemany(insert_sql, rows)
            log_audit(dwh_conn, tbl, "full_refresh", len(rows), len(rows), "SUCCESS")
            dwh_conn.commit()
            print(f"[OK] {tbl}: read={len(rows)}, loaded={len(rows)} (full_refresh)")
        except Exception as exc:
            dwh_conn.rollback()
            log_audit(dwh_conn, tbl, "full_refresh", 0, 0, f"ERROR: {exc}")
            dwh_conn.commit()
            raise


def load_trajets_incremental(src_conn, dwh_conn) -> None:
    try:
        with dwh_conn.cursor() as dwh_cur:
            dwh_cur.execute("SELECT COALESCE(MAX(trajet_id), 0) FROM raw.trajets")
            last_id = dwh_cur.fetchone()[0]

        with src_conn.cursor() as src_cur:
            src_cur.execute(
                """
                SELECT trajet_id, velo_id, abonne_id, station_depart_id, ts_depart, station_arrivee_id, ts_arrivee, distance
                FROM public.trajets
                WHERE trajet_id > %s
                ORDER BY trajet_id
                """,
                (last_id,),
            )
            rows = src_cur.fetchall()

        with dwh_conn.cursor() as dwh_cur:
            if rows:
                dwh_cur.executemany(
                    """
                    INSERT INTO raw.trajets (
                        trajet_id, velo_id, abonne_id, station_depart_id, ts_depart, station_arrivee_id, ts_arrivee, distance
                    ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                    """,
                    rows,
                )
        log_audit(dwh_conn, "trajets", f"incremental(trajet_id>{last_id})", len(rows), len(rows), "SUCCESS")
        dwh_conn.commit()
        print(f"[OK] trajets: read={len(rows)}, loaded={len(rows)} (incremental after trajet_id={last_id})")
    except Exception as exc:
        dwh_conn.rollback()
        log_audit(dwh_conn, "trajets", "incremental", 0, 0, f"ERROR: {exc}")
        dwh_conn.commit()
        raise


def load_weather_csv(dwh_conn) -> None:
    try:
        with WEATHER_CSV.open("r", encoding="utf-8", newline="") as f:
            reader = csv.DictReader(f, delimiter=";")
            rows = [
                (
                    r["date_releve"],
                    r["temperature_moy"],
                    r["precipitations"],
                    r["vent_kmh"],
                    r["condition"],
                )
                for r in reader
            ]
        with dwh_conn.cursor() as dwh_cur:
            dwh_cur.execute("TRUNCATE TABLE raw.meteo_quotidienne")
            if rows:
                dwh_cur.executemany(
                    """
                    INSERT INTO raw.meteo_quotidienne (date_releve, temperature_moy, precipitations, vent_kmh, condition)
                    VALUES (%s, %s, %s, %s, %s)
                    """,
                    rows,
                )
        log_audit(dwh_conn, "meteo_quotidienne.csv", "full_refresh_csv", len(rows), len(rows), "SUCCESS")
        dwh_conn.commit()
        print(f"[OK] meteo_quotidienne.csv: read={len(rows)}, loaded={len(rows)} (csv ;)")
    except Exception as exc:
        dwh_conn.rollback()
        log_audit(dwh_conn, "meteo_quotidienne.csv", "full_refresh_csv", 0, 0, f"ERROR: {exc}")
        dwh_conn.commit()
        raise


def main() -> None:
    with psycopg.connect(SOURCE_DSN) as src_conn, psycopg.connect(DWH_DSN) as dwh_conn:
        load_full_tables(src_conn, dwh_conn)
        load_trajets_incremental(src_conn, dwh_conn)
        load_weather_csv(dwh_conn)


if __name__ == "__main__":
    main()