# Shared agent skills, linked into both Claude Code (~/.claude/skills) and
# Codex (~/.codex/skills). Imported by the laptop's home-manager user and by
# the Atlas agent user (via agent-infra), so every machine gets the same set.
# Each skill is linked individually, so hand-installed skills in those
# directories are left alone.
{ lib, pkgs, ... }:
let
  # https://github.com/t3dotgg/tstack — bump rev + hash to update.
  tstack = pkgs.fetchFromGitHub {
    owner = "t3dotgg";
    repo = "tstack";
    rev = "b4260d887cf22bd26617cdf86847138577d46414";
    hash = "sha256-blRWDuVEZqPaUfKtJ8UyccS62Sg5TQK5dg1cA+7g3GA=";
  };

  # Listed explicitly (not readDir) to avoid import-from-derivation. Some call
  # each other, so keep the set together.
  tstackSkills = [
    "babysit-pr"
    "catch-up"
    "council"
    "file-pr"
    "full-send"
    "full-stop"
    "leaving-pr-comments"
    "modernize"
    "sol-loop"
    "takeover"
  ];

  linkSkills =
    dir:
    lib.listToAttrs (
      map (name: lib.nameValuePair "${dir}/${name}" { source = "${tstack}/skills/${name}"; }) tstackSkills
    );
in
{
  home.file = linkSkills ".claude/skills" // linkSkills ".codex/skills";
}
