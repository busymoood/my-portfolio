# AGENTS.md — Conventions du projet « myPortfolio » (ex-my-cv)

Site personnel : **CV + portfolio de projets + blog**, en anglais uniquement
(racine `/`). Public cible : recruteurs ET pairs. Style : « terminal propre »
inspiré des thèmes NeoVim (fond sombre, mono pour les accents, sobre).

Spécifications complètes : **`docs/spec.md`** (versionnée avec le repo, tenue à
jour au fil des phases — la table « État du projet » en tête fait foi).
**Agent qui démarre ici : lire d'abord `.opencode/HANDOFF.md`.**

## Environnement de dev

Utilise le conteneur devbox : suivre `devbox-install-agents.md` (ne pas
configurer l'environnement à la main). Image
`ghcr.io/busymoood/docker-ide:2.2.0` (surchargeable via `DEVBOX_BASE_IMAGE`
dans `.env.devbox`, lancé par `./scripts/devbox-up.sh`) · utilisateur `dev` ·
workspace `/workspace` · configs zsh/tmux/NeoVim **intégrées à l'image** (aucun
clone ni repo de dotfiles au démarrage) · état persistant dans le volume
`devbox-home` (`/home/dev/.local`) · git via l'agent SSH de l'hôte (aucune clé
privée dans le conteneur). Mettre à jour lazygit/NeoVim = pull une nouvelle
image devbox puis recréer le conteneur. L'agent SSH est géré par
`devbox-agent-relay` (image) ; Node 22,
Playwright/Chromium et le reste du surplus projet sont posés par
`scripts/devbox-bootstrap.sh` (appelé par le devcontainer) ; `gh` vient de la
feature du devcontainer, la CLI Docker et le socket hôte de l'image. Pas de
toolchain LaTeX dans le conteneur : le PDF du CV reste compilé en CI.

## Structure du repo

```text
latex/                      # CV en LaTeX (source de vérité du PDF)
  my_cv.tex                 #   template Harshibar (MIT), adapté — EN
.github/workflows/
  deploy-pdf.yml            # CI existante : build PDF → GitHub Release (tag cv-<n>)
  site.yml                  # CI du site (Phase 4) : image → GHCR → deploy VPS
content/
  about/index.md            # page About
  projects/<slug>/index.md  # une fiche par projet + captures
  blog/<slug>.md            # un fichier par billet
src/
  pages/ components/ styles/
public/pdf/                 # PDF du CV (téléchargé de la Release en CI, jamais commité)
.opencode/                  # config OpenCode, skills (skill-creator…), commands
.devcontainer/
  devcontainer.json        # image publiée (ne plus y construire de Dockerfile)
scripts/
  devbox-bootstrap.sh      # playwright/chromium/node (devcontainer)
  cover/                   # générateur de couvertures 16:9 (Playwright)
latex/Makefile             # build/watch/clean latexmk
Dockerfile nginx.conf                      # site : build + runtime
deploy/docker-compose.vps.yml              # déploiement VPS (image GHCR, réseau du tunnel existant)
```

## Règles de contenu (non négociables)

1. **Un billet de blog = `content/blog/<slug>.md`**, frontmatter obligatoire :
   `title`, `date` (ISO `YYYY-MM-DD`), `tags`, `summary`, `draft`.
   - **Un billet = une URL** : `/blog/<slug>`.
   - Nouveau billet = `draft: true` par défaut ; ne jamais passer à `draft: false`
     sans l'accord explicite de Julien.
   - Les brouillons sont visibles en `astro dev` (badge) et **exclus du build de
     production** (ni index, ni page).
   - Le slug est en kebab-case, stable après publication (ne pas renommer un slug
     publié — les URLs sont maintenues).
2. **Une fiche projet = `content/projects/<slug>/index.md`**, frontmatter
   obligatoire : `title`, `summary` (une ligne), `status` (`active`|`archived`),
   `period`, `languages` (tableau), `repo` (URL GitHub), `demo` (URL ou null),
   `cover` (image locale 16:9, dark mode).
   - Page = description détaillée libre : contexte, ce que ça fait, choix
     techniques, captures insérées au fil du texte.
3. **Le CV est en LaTeX** (`latex/my_cv.tex`). Ne jamais produire une version HTML du
   CV complet (double maintenance interdite) ; la page `/cv` du site est un résumé
   court + bouton de téléchargement du PDF.
4. **Langue** : le site est **100 % anglais** — pas de contenu ni d'interface
   français, pas de sélecteur de langue. Les anciennes URLs `/fr/*` sont
   redirigées en 301 vers leur équivalent anglais par `nginx.conf`.
5. **LaTeX** : le PDF du CV est compilé uniquement dans la CI (workflow
   `deploy-pdf.yml`, action texlive). Ne jamais commiter un `.pdf` généré.
   Le site télécharge le PDF de la dernière GitHub Release — pas de recompilation
   dans la CI du site.

## Règles de build

- Étapes, dans l'ordre : `npm ci` → compilation LaTeX via la CI → `npm run build`.
- Scripts spécifiques (lint/check) : voir `package.json`.
- Le build DOIT rester vert : un frontmatter invalide doit échouer au build avec
  un message clair (validation zod), c'est voulu.

## Ce qu'un agent ne touche pas sans validation

- `.github/workflows/` (CI : PDF du CV, image du site, déploiement),
- `deploy/docker-compose.vps.yml` (déploiement), `Dockerfile`, `nginx.conf`
  — jeton de tunnel, secrets, configuration réseau.
- Tout `.env` (jamais commité par ailleurs : `.gitignore`).
- Les conventions de ce fichier — proposer les changements dans la conversation.

## Style visuel — rappel

- **Thème clair disponible** : par défaut le site suit `prefers-color-scheme` (dark en repli) ; en-tête dark par défaut + bascule light/dark persistée (`localStorage`). Palette claire dérivée de kanagawa Lotus, définie dans `src/styles/tokens.css` (toutes les couleurs via variables — aucune couleur codée en dur dans les composants).
- Une seule couleur d'accent (cyan/bleu ou vert doux) ; mono pour titres/tags/
  métadonnées/prompt décoratif, sans-serif lisible pour le corps de texte.
- Interdits : effets CRT/scanlines, animations « machine à écrire », faux shell
  interactif, surcharge technique.
