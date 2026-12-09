import logging
import os
from logging.handlers import RotatingFileHandler
from pathlib import Path

LOG_DIR = Path.home() / ".cache" / "lyricflow" / "logs"
LOG_FILE = LOG_DIR / "lyricflow.log"

def setup_logging():
    LOG_DIR.mkdir(parents=True, exist_ok=True)

    diagnostic_mode = os.getenv("LYRICFLOW_DIAGNOSTIC", "0") == "1"
    diagnostic_marker = LOG_DIR / "diagnostic-mode"
    diagnostic_mode = diagnostic_mode or diagnostic_marker.exists()
    dev_mode = os.getenv("LYRICFLOW_DEV", "0") == "1"

    level_name = os.getenv(
        "LYRICFLOW_LOG_LEVEL",
        "DEBUG" if diagnostic_mode or dev_mode else "WARNING"
    ).upper()

    level = getattr(logging, level_name, logging.WARNING)

    formatter = logging.Formatter(
        "%(asctime)s | %(levelname)-8s | %(name)s:%(funcName)s:%(lineno)d - %(message)s"
    )

    file_handler = RotatingFileHandler(
        LOG_FILE,
        maxBytes=5 * 1024 * 1024,
        backupCount=3,
        encoding="utf-8"
    )
    file_handler.setFormatter(formatter)

    console_handler = logging.StreamHandler()
    console_handler.setFormatter(formatter)

    logging.basicConfig(
        level=level,
        handlers=[file_handler, console_handler],
        force=True
    )

    logging.getLogger("aiohttp.access").setLevel(
        logging.DEBUG if diagnostic_mode else logging.WARNING
    )

    return logging.getLogger("LyricFlow")


def set_diagnostic_mode(enabled: bool):
    marker = LOG_DIR / "diagnostic-mode"

    if enabled:
        marker.touch(exist_ok=True)
        level = logging.DEBUG
    else:
        marker.unlink(missing_ok=True)
        dev_mode = os.getenv("LYRICFLOW_DEV", "0") == "1"
        level_name = os.getenv(
            "LYRICFLOW_LOG_LEVEL",
            "DEBUG" if dev_mode else "WARNING"
        ).upper()
        level = getattr(logging, level_name, logging.WARNING)

    logging.getLogger().setLevel(level)
    logging.getLogger("aiohttp.access").setLevel(
        logging.DEBUG if enabled else logging.WARNING
    )

    logging.getLogger("LyricFlow").info(
        "Diagnostic mode %s",
        "enabled" if enabled else "disabled"
    )
