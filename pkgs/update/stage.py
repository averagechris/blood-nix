import json
import os

import bump


if __name__ == "__main__":
    pins = json.loads(bump.PIN.read_text(encoding="utf-8"))
    updated = bump.stage(pins, os.environ["VERSION"], json.loads(os.environ["RECORD"]))
    bump.write_atomically(bump.PIN, bump.render(updated))
