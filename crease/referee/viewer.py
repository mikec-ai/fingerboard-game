"""Generate a completely offline viewer from the independently swept phases."""
import json
from pathlib import Path
import sys
from test_compiler import witness
render = Path(__file__).with_name("viewer.html").read_text()
Path(sys.argv[1]).write_text(render.replace('__DATA__',json.dumps(witness(), separators=(',',':'))))
