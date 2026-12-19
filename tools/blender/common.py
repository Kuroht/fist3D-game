"""Shared bits for the Blender scripts: reading the arguments tools/blender.js
passes, logging to its log file, and writing the "done" marker it waits for
(Blender started through the Store launcher prints nothing to the terminal)."""
import sys
import traceback


def script_args():
    """The arguments after "--" as a dict of --name value pairs plus a list of the rest."""
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    named = {}
    rest = []
    index = 0
    while index < len(args):
        if args[index] in ("--project", "--log", "--done"):
            named[args[index][2:]] = args[index + 1]
            index += 2
        else:
            rest.append(args[index])
            index += 1
    return named, rest


class Log:
    """Writes lines to the log file as they happen, so a crash still leaves them."""

    def __init__(self, path):
        self.path = path
        open(path, "w", encoding="utf-8").close()

    def __call__(self, *parts):
        with open(self.path, "a", encoding="utf-8") as file:
            file.write(" ".join(str(part) for part in parts) + "\n")


def run(main):
    """Runs main(project_dir, log, rest_args), then writes "ok" or "failed" to
    the done marker and quits Blender."""
    import bpy
    named, rest = script_args()
    log = Log(named["log"])
    result = "failed"
    try:
        main(named["project"], log, rest)
        result = "ok"
    except Exception:
        log(traceback.format_exc())
    with open(named["done"], "w", encoding="utf-8") as file:
        file.write(result)
    bpy.ops.wm.quit_blender()
