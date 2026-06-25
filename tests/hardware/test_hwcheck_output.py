import json
import subprocess
from pathlib import Path


def test_hwcheck_emits_required_schema(tmp_path):
    repo = Path(__file__).resolve().parents[2]
    hwcheck = repo / "armbian/userpatches/overlay/usr/local/sbin/atomicpi-hwcheck"
    json_path = tmp_path / "report.json"
    human_path = tmp_path / "report.txt"
    subprocess.run([str(hwcheck), "--quick", "--json", str(json_path), "--human", str(human_path)], check=True)
    data = json.loads(json_path.read_text())
    assert data["schema_version"] == "1.0"
    assert data["overall_status"] in {"pass", "warn", "fail"}
    assert isinstance(data["board_identity"], dict)
    assert isinstance(data["features"], list)
    assert isinstance(data["checks"], list)
    assert human_path.read_text().startswith("Atomic Pi hardware check")
