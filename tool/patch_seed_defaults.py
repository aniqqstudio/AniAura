#!/usr/bin/env python3
"""Hook seedDefaultProvidersIfNeeded into injector after provider registries."""
from pathlib import Path

p = Path(__file__).resolve().parents[1] / "lib/core/di/injector.dart"
t = p.read_text()
if "seedDefaultProvidersIfNeeded" in t:
    print("already hooked")
    raise SystemExit(0)
if "import '../provider/default_providers.dart';" not in t:
    t = t.replace(
        "import '../provider/provider_repo_registry.dart';\n",
        "import '../provider/provider_repo_registry.dart';\n"
        "import '../provider/default_providers.dart';\n",
        1,
    )
# After ProviderReposRegistry.init();
needle = "  await ProviderReposRegistry.init();\n"
insert = (
    "  await ProviderReposRegistry.init();\n"
    "  // First-run: install default streaming sources so Sources is not empty.\n"
    "  unawaited(seedDefaultProvidersIfNeeded());\n"
)
if needle not in t:
    raise SystemExit("ProviderReposRegistry.init marker not found")
if "seedDefaultProvidersIfNeeded" not in t:
    t = t.replace(needle, insert, 1)
p.write_text(t)
print("injector hooked")
