"""Linux/macOS structural checks only; no claim of Swift compilation."""
from pathlib import Path
import re
import xml.etree.ElementTree as ET
root=Path(__file__).resolve().parents[1]
proj=(root/'CloudPlay.xcodeproj/project.pbxproj').read_text()
assert 'SDKROOT = appletvos;' in proj and 'TVOS_DEPLOYMENT_TARGET = 17.0;' in proj
assert 'TARGETED_DEVICE_FAMILY = 3;' in proj
ids=re.findall(r'^\s*([A-F0-9]{24}) = \{',proj,re.M)
assert len(ids)==len(set(ids)) and set(re.findall(r'\b[A-F0-9]{24}\b',proj))==set(ids)
for n in ('CloudPlayApp.swift','ContentView.swift','StreamURL.swift'):
    assert (root/'CloudPlay'/n).is_file()
    assert n in proj
scheme=ET.parse(root/'CloudPlay.xcodeproj/xcshareddata/xcschemes/CloudPlay.xcscheme')
assert all(r.attrib['BlueprintIdentifier'] in ids for r in scheme.iter('BuildableReference'))
assert 'import GameController' in (root/'CloudPlay/ContentView.swift').read_text()
assert 'import AVKit' in (root/'CloudPlay/ContentView.swift').read_text()
assert 'WKWebView' not in ''.join(p.read_text() for p in (root/'CloudPlay').glob('*.swift'))
assert 'workflow_dispatch:' in (root/'.github/workflows/tvos-unsigned.yml').read_text()
print("Project structure: PASS (Swift compilation, device runtime NOT TESTED)")
