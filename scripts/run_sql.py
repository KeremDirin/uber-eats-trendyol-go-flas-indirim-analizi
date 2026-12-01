"""sql/ klasöründeki sorguları sırayla çalıştırır, sonuçları results/ klasörüne CSV olarak yazar.

Kullanım (proje kök klasöründen):
    python scripts/run_sql.py
"""
import sys
from pathlib import Path

import duckdb

KOK = Path(__file__).resolve().parent.parent
SQL_KLASORU = KOK / "sql"
SONUC_KLASORU = KOK / "results"


def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")
    SONUC_KLASORU.mkdir(exist_ok=True)
    con = duckdb.connect()
    con.execute(f"SET file_search_path = '{KOK.as_posix()}'")

    dosyalar = sorted(SQL_KLASORU.glob("*.sql"))
    # 00 tabloları (view) oluşturur, sonuç döndürmez
    con.execute(dosyalar[0].read_text(encoding="utf-8"))

    for dosya in dosyalar[1:]:
        df = con.sql(dosya.read_text(encoding="utf-8")).df()
        df.to_csv(SONUC_KLASORU / f"{dosya.stem}.csv", index=False, encoding="utf-8-sig")
        print(f"\n=== {dosya.name} ===")
        print(df.to_string(index=False))


if __name__ == "__main__":
    main()
