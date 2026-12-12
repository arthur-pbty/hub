# Hub

[arthurp.fr](https://arthurp.fr) : le point de départ vers tout le reste. Le hub présente les projets d'Arthur Puechberty (Rust, web, Linux, iOS, bots Discord), les sites hébergés sur son homelab et la façon de le contacter.

## Fonctionnalités

- Présentation, projets, sites hébergés et contact sur une page.
- Bloc « Mes sites » commun à tous les sites.
- Pages Mentions légales et Confidentialité, pages d'erreur 403, 404, 405, 500 et 503 assorties.
- Aucun cookie, aucun outil de statistiques, aucune ressource tierce : les polices sont servies par le site.

## Langues

Le français est à la racine, l'anglais sous `/en/` (`/en/`, `/en/legal-notice`, `/en/privacy`). Chaque page indique ses deux versions (`hreflang` fr, en et x-default), envoie l'en-tête `Content-Language` et propose un bouton FR/EN. Un bandeau suggère l'autre langue selon la langue du navigateur, sans redirection automatique ; sa fermeture est gardée dans le stockage local (`lang-hint-dismissed`). Les pages anglaises pointent vers la version anglaise des autres sites.

## Organisation

- `site/` : les sources éditables (HTML, CSS, JavaScript, photos, logos). `site/en/` contient la version anglaise, `site/errors/` les pages d'erreur (et `site/errors/en/` leur traduction).
- `site-settings.json` : adresse publique et textes de l'image de partage (français et anglais).
- `scripts/build_site.py` : génère `dist/` (pages minifiées, assets versionnés par empreinte, image de partage 1200×630, sitemap bilingue, précompression gzip et Brotli). Il lance aussi deux contrôles : `check_mes_sites.py` (bloc « Mes sites » identique sur tous les sites) et `check_langues.py` (mêmes liens et mêmes sections dans les deux langues).
- `src/main.rs` : serveur Axum qui embarque `dist/` dans le binaire, choisit la variante compressée acceptée par le navigateur et ajoute les en-têtes de sécurité (CSP stricte, `nosniff`, `Referrer-Policy`…).
- `dist/` : généré, ignoré par git. Ne pas le modifier à la main.

## Développer

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements-build.txt
.venv/bin/python scripts/build_site.py
BIND_ADDR=127.0.0.1:8080 cargo run   # http://127.0.0.1:8080
```

Le contenu est embarqué à la compilation : après une modification dans `site/`, relancer `build_site.py` puis le serveur.

## Tests

```bash
cargo test   # routes, redirections, en-têtes, pages d'erreur, langues
```

## Déployer

```bash
docker compose up -d --build   # image distroless, conteneur en lecture seule, port 8080
```

En production, le conteneur tourne dans le LXC Docker du homelab, derrière Caddy qui gère le HTTPS. `MAINTENANCE_MODE=1` fait répondre toutes les pages en 503 (page de maintenance dans les deux langues) ; `/healthz` reste disponible.
