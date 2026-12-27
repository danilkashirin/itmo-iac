"""Update only ansible_host for the two known nodes. Run on the personal Mac."""
import ipaddress
import json
from pathlib import Path
import re
import subprocess

inventory = Path(__file__).with_name("inventory.ini")
text = original = inventory.read_text()
for name, private in [("control-plane", "10.10.0.10"), ("worker-test", "10.10.2.5")]:
    vm = json.loads(subprocess.check_output(
        ["yc", "compute", "instance", "get", name, "--format", "json"]))
    nic = vm["network_interfaces"][0]
    if vm["status"] != "RUNNING" or nic["primary_v4_address"]["address"] != private:
        raise SystemExit(f"Проверь статус и внутренний IP {name}. Файл не изменён.")
    nat = nic["primary_v4_address"].get("one_to_one_nat", {})
    if not nat.get("address"):
        raise SystemExit(f"Публичный адрес {name} ещё не получен. Повтори позже.")
    public = str(ipaddress.IPv4Address(nat["address"]))
    pattern = rf"(?m)^({re.escape(name)}[ \t]+[^\n]*?\bansible_host=)[^\s#]+"
    text, count = re.subn(pattern, lambda m: m[1]+public, text)
    if count != 1:
        raise SystemExit(f"Проверь строку {name} в inventory.ini. Файл не изменён.")
    print(name, public)
if text != original:
    inventory.write_text(text)
    print("Обновлены публичные IP в inventory.ini")
else:
    print("Адреса уже актуальны")
