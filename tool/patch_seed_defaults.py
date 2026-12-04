#!/usr/bin/env python3
from pathlib import Path

p = Path(__file__).resolve().parents[1] / "lib/core/di/injector.dart"
t = p.read_text()
if "seedDefaultProvidersIfNeeded" in t and "import '../provider/default_providers.dart';" in t:
    # Ensure call is AFTER registerSingleton ProviderRegistry
    if "unawaited(seedDefaultProvidersIfNeeded());" in t:
        print("already fully hooked")
        raise SystemExit(0)

if "import '../provider/default_providers.dart';" not in t:
    if "import '../provider/provider_repo_registry.dart';\n" in t:
        t = t.replace(
            "import '../provider/provider_repo_registry.dart';\n",
            "import '../provider/provider_repo_registry.dart';\n"
            "import '../provider/default_providers.dart';\n",
            1,
        )
    else:
        raise SystemExit("import marker missing")

# Remove any wrongly placed early call after init()
wrong = (
    "  await ProviderReposRegistry.init();\n"
    "  // First-run: install default streaming sources so Sources is not empty.\n"
    "  unawaited(seedDefaultProvidersIfNeeded());\n"
)
if wrong in t:
    t = t.replace(wrong, "  await ProviderReposRegistry.init();\n", 1)
    print("removed early seed call")

marker = "  sl.registerSingleton<ProviderRegistry>(registry);\n"
insert = (
    "  sl.registerSingleton<ProviderRegistry>(registry);\n"
    "  // First-run: install default streaming sources when the device has none.\n"
    "  unawaited(seedDefaultProvidersIfNeeded());\n"
)
if "unawaited(seedDefaultProvidersIfNeeded());" not in t:
    if marker not in t:
        raise SystemExit("registerSingleton ProviderRegistry marker not found")
    t = t.replace(marker, insert, 1)
    print("seed call inserted after registration")
else:
    print("seed call already present")

p.write_text(t)
print("done")
