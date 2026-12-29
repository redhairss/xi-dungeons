"""Puts Dungeons in the server's modules/dungeons folder, and one small script per dungeon in scripts/zones (the server wants it there,
and does not start without it). No database, no program files. Your settings file is kept on updates."""
import os

HERE = os.path.dirname(os.path.abspath(__file__))


def install(ctx):
    settings = os.path.join(ctx.server_dir, "modules", "dungeons", "lua", "dungeons_settings.lua")
    root = os.path.join(HERE, "files")
    # the scripts go first: an entry in the module without its script is what stops the world
    for top, place in (("scripts", ("scripts",)), ("dungeons", ("modules", "dungeons"))):
        for folder, _, names in os.walk(os.path.join(root, top)):
            for name in sorted(names):
                source = os.path.join(folder, name)
                target = os.path.join(ctx.server_dir, *place, os.path.relpath(source, os.path.join(root, top)))
                if target == settings and os.path.exists(settings):
                    ctx.log("Your dungeons_settings.lua was kept.")
                    continue
                ctx.install_file(os.path.relpath(source, HERE).replace(os.sep, "/"), target)
