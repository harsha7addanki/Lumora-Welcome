#!/bin/sh
set -eu
python3 -m py_compile ./lumora-welcome
python3 -m json.tool ./software.json >/dev/null
python3 -m json.tool ./config.json >/dev/null
sh -n ./install.sh
sh -n ./lumora-layout
python3 - <<'PY'
import json
from pathlib import Path
with open('software.json', encoding='utf-8') as f:
    data = json.load(f)
apps = [item for cat in data['categories'] for item in cat['items']]
wine = [item for item in apps if item['name'] == 'Wine (Stable)']
assert len(wine) == 1 and wine[0]['type'] == 'apt'
assert wine[0]['packages'] == ['winehq-stable']
source = Path('./lumora-welcome').read_text(encoding='utf-8')
assert 'class PackageInstallManager:' in source
assert 'def build_plan(self, to_install, to_remove)' in source
assert 'class PackageProvider:' in source
assert 'class AptPackageProvider(PackageProvider):' in source
assert 'class FlatpakPackageProvider(PackageProvider):' in source
assert 'class SnapPackageProvider(PackageProvider):' in source
assert 'register_provider' in source
assert 'CONFIG["packages"]["wine"]' in source
assert 'apt-install' in source and 'apt-remove' in source
assert 'wine-remove' in source
assert '("Software", "software")' in source
assert 'self.autostart_check' not in source
assert 'if first_run and os.path.exists(DONE_FILE)' in source
assert 'is_live_session' not in source
layout = Path('./lumora-layout').read_text()
assert 'Lumora|Cupertino|Redmond' in layout
assert 'LUMORA_LAYOUT_PROVIDER' in layout
assert 'LAYOUT_SCRIPT' in source
assert 'session_logout_commands' in source
assert 'def session_key' in source and 'LAYOUT_PENDING_FILE' in source and 'refresh_layout_buttons' in source
logo = Path('./lumora-icon.png')
icon = Path('./app-icon.png')
assert logo.exists() and icon.exists()
autostart = Path('./lumora-welcome-autostart.desktop').read_text()
assert 'Exec=/usr/bin/lumora-welcome --first-run' in autostart
print(f"Catalog OK: {len(data['categories'])} categories, {len(apps)} apps; Wine install/remove and first-run autostart configured")
PY
