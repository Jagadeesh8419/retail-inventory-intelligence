import subprocess
import sys
import logging
import argparse
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent

(BASE_DIR / "logs").mkdir(exist_ok=True)

logging.basicConfig(
    filename=BASE_DIR / "logs/pipeline.log",
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)

parser = argparse.ArgumentParser()
parser.add_argument("--skip-load", action="store_true")
args = parser.parse_args()

scripts = [
    "01_explore_data.py",
    "02_validate_data.py",
    "03_transform_data.py"
]

if not args.skip_load:
    scripts.append("04_load_to_mysql.py")

try:

    logging.info("Pipeline started")

    for script in scripts:

        print(f"\nRunning {script}...")
        logging.info(f"Started: {script}")

        subprocess.run(
            [sys.executable, str(BASE_DIR / "src" / script)],
            cwd=BASE_DIR,
            check=True
        )

        logging.info(f"Completed: {script}")

    if args.skip_load:
        logging.info("Database loading explicitly skipped")

    logging.info("Pipeline completed successfully")
    print("\nPipeline completed successfully!")

except Exception:

    logging.exception("Pipeline failed")
    print("\nPipeline failed. Check logs/pipeline.log")
    sys.exit(1)