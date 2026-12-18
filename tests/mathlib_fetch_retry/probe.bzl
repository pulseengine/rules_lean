"""Calls shallow_fetch_mathlib with short pauses; run.sh puts a fake git on PATH."""

load("@rules_lean//lean/private:mathlib_fetch.bzl", "shallow_fetch_mathlib")

def _fetch_probe_impl(rctx):
    shallow_fetch_mathlib(rctx, "v0.0.0-probe", pauses = [0, 0, 0])
    rctx.file("BUILD.bazel", "")

fetch_probe = repository_rule(
    implementation = _fetch_probe_impl,
    # run.sh uses a new state directory per case, so each case fetches again.
    environ = ["FAKE_GIT_STATE"],
)
