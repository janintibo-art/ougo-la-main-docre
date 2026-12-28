#!/bin/bash
# Publie la version de jeu/project.godot si son numero est nouveau. Lance par GitHub Actions (GH_TOKEN, GITHUB_SHA, GITHUB_REPOSITORY).
set -euo pipefail
cd "$(dirname "$0")/.."
FICHIERS="OUGO-PC.exe OUGO-VR.exe LICENCES.txt"; NOTES=docs/notes_de_version.md
[ -s livraison/OUGO-Quest.apk ] && FICHIERS="$FICHIERS OUGO-Quest.apk"   # present seulement quand il est signe avec la cle d'OUGO
stop() { echo "::error::$1"; exit 1; }
V=$(sed -n 's/^config\/version="\([0-9.]*\)".*/\1/p' jeu/project.godot)
[ -n "$V" ] || stop "config/version absente ou refusee dans jeu/project.godot (chiffres et points seulement, comme 0.2.0)"
for f in $FICHIERS; do [ -s "livraison/$f" ] || stop "il manque livraison/$f"; done
TETE=$(gh api "repos/$GITHUB_REPOSITORY/commits/main" --jq .sha)
ETAT=$(gh release list --limit 200 --json tagName,isDraft --jq ".[] | select(.tagName == \"v$V\") | .isDraft")

if [ "$ETAT" = false ]; then # deja publiee : on complete les fichiers manquants et on corrige le texte, sans toucher aux .exe en place
	POSES=$(gh release view "v$V" --json assets --jq '.assets[].name')
	ORIGINE=$(gh api "repos/$GITHUB_REPOSITORY/commits/v$V" --jq .sha)
	for f in $FICHIERS; do
		grep -qxF "$f" <<< "$POSES" && continue
		if [ "$ORIGINE" = "$GITHUB_SHA" ]; then gh release upload "v$V" "livraison/$f"   # jamais un fichier fabrique avec un autre code que ses voisins
		else echo "::warning::il manque $f dans la version $V, faite avec un autre commit : changer config/version pour en publier une nouvelle"; fi
	done
	if [ "$TETE" = "$GITHUB_SHA" ] && grep -qF "Version $V" $NOTES; then
		gh release edit "v$V" --notes-file $NOTES || echo "::warning::le texte de la version $V n'a pas pu etre mis a jour"
	fi
	echo "::notice::La version $V est deja publiee. Les .exe de cette fabrication sont en bas de cette page."
	exit 0
fi

# une version plus ancienne ne doit jamais redevenir la derniere : les liens de telechargement la suivraient
HAUT=$(gh release list --exclude-drafts --exclude-pre-releases --limit 200 --json tagName --jq '.[].tagName' | sort -V | tail -1)
[ "$(printf '%s\n' "$HAUT" "v$V" | sort -V | tail -1)" = "v$V" ] || stop "la version $V est plus ancienne que $HAUT, deja publiee"
if S=$(gh api "repos/$GITHUB_REPOSITORY/commits/tags/v$V" --jq .sha 2> /dev/null) && [ "$S" != "$GITHUB_SHA" ]; then
	stop "le numero $V a deja servi pour un autre commit : changer config/version, ou supprimer l'etiquette v$V"
fi
grep -qF "Version $V" $NOTES || stop "$NOTES ne contient pas la ligne Version $V"
if grep -qF OUGO-Quest.apk $NOTES && [ ! -s livraison/OUGO-Quest.apk ]; then stop "les notes annoncent OUGO-Quest.apk, mais il n'est pas la : verifier les secrets OUGO_CLE_BASE64 et OUGO_CLE_MDP"; fi
if [ "$TETE" != "$GITHUB_SHA" ]; then # GitHub refuse de publier si ce fichier a change entre-temps, et la fabrication suivante s'en charge
	git fetch -q --depth=1 origin main
	if ! git diff --quiet HEAD FETCH_HEAD -- .github/workflows/fabrication.yml; then
		echo "::warning::la fabrication a change pendant celle-ci : la suivante publiera la version $V"; exit 0
	fi
fi
if [ "$ETAT" = true ]; then # un brouillon : on n'efface que celui d'un envoi interrompu
	[ "$(gh release view "v$V" --json author --jq .author.login)" = "github-actions[bot]" ] || stop "un brouillon v$V ecrit a la main existe : le publier ou le supprimer"
	gh release delete "v$V" --yes
fi
(cd livraison && gh release create "v$V" $FICHIERS --repo "$GITHUB_REPOSITORY" --target "$GITHUB_SHA" --title "OUGO, la Main d'Ocre $V" --notes-file "../$NOTES" --latest)
echo "::notice::Version $V publiee"
