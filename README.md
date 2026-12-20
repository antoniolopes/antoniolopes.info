# antoniolopes.info

My homepage at [www.antoniolopes.info](https://www.antoniolopes.info), with a professional introduction and selected talks in English and Portuguese. Built with static HTML and shared SCSS.

## Site structure

- `index.html`: browser-language redirect, with links to both languages as a fallback.
- `en/index.html` and `pt/index.html`: professional introduction, academic profile, LinkedIn and Um Sobre Zero archive links.
- `en/speaking/index.html` and `pt/palestras/index.html`: biography, speaking topics, selected scientific keynotes, other appearances and a LinkedIn contact link.
- `css/index.scss`: shared layout, responsive styles and automatic dark mode.
- `robots.txt` and `sitemap.xml`: crawler access and public page discovery.
- `.htaccess`: canonical-host redirection, HTML cache revalidation and custom error routing.
- Root-level `400.shtml`, `401.shtml`, `403.shtml`, `404.shtml`, `500.shtml`, `502.shtml`, `503.shtml` and `504.shtml`: error pages with English and Portuguese messages.
- `deploy.sh`: stylesheet compilation, CSS versioning and upload.

## Requirements

- Sass CLI, available on your `PATH`. With Node.js and npm installed, run:

  ```sh
  npm install -g sass
  ```

- `lftp` for uploading the site.
- Python 3.8 or later for preparing deployment files and running the local preview server.

## Development

From the repository directory, compile the stylesheet once:

```sh
sass --no-source-map css/index.scss css/index.css
```

To automatically recompile whenever you save changes to the SCSS, leave this command running:

```sh
sass --no-source-map --watch css/index.scss:css/index.css
```

Edit `css/index.scss`, then refresh the page in your browser to see the updated styles. Press `Ctrl+C` to stop watching. The generated `css/index.css` is ignored by Git.

### Testing locally

With Python 3 installed, open a second terminal in the repository directory and start a local web server while the Sass watcher runs:

```sh
python3 -m http.server 8000
```

Open [http://localhost:8000](http://localhost:8000) in your browser. The homepage redirects to the Portuguese or English page based on your browser language. You can also visit either version directly:

- [English](http://localhost:8000/en/)
- [Portuguese](http://localhost:8000/pt/)
- [Talks & workshops (English)](http://localhost:8000/en/speaking/)
- [Palestras e formação (Portuguese)](http://localhost:8000/pt/palestras/)

Save your changes and refresh the browser to see them. Use browser developer tools to check mobile layouts and emulate dark mode. Press `Ctrl+C` in each terminal to stop the server and Sass watcher.

### Content and metadata

Keep the English and Portuguese pages in sync when updating the biography or selected talks. The speaker pages link to the original institutional records, programmes or recordings; retain the original talk titles and distinguish keynotes, talks, masterclasses and guest conversations.

Keep the keynote and other appearance lists ordered by year, newest first. Include the event name, year and location when verified. The current keynote selection covers education, scientific research, research information systems, neuroscience, epilepsy and medicine. Keep separate appearances with similar titles as separate entries when they refer to different events.

Each content page has a title, description, canonical URL, language alternatives, social-sharing metadata and JSON-LD. Update these alongside visible content, keeping the shared `Person` identifier (`https://www.antoniolopes.info/#person`) consistent. Dark mode follows the system preference through CSS and works without JavaScript.

All pages explicitly use the square `images/alopes.png` portrait (263 × 263 pixels) as the favicon and touch icon. The icon URLs include a content-hash version to refresh cached icons. The root-level `favicon.ico` uses the same portrait at 16 × 16, 32 × 32 and 48 × 48 pixels as a fallback and is included in deployments. If replacing the portrait, preserve its square proportions, regenerate `favicon.ico`, and update the icon sizes and version in every `.html` and `.shtml` page.

Scientific profile links use `/alsl/en` or `/alsl/pt` on Ciência_Iscte to match the page language. Links from individual talks should lead to a specific event page, talk record or recording. If no direct source is available, keep the entry as plain text. External links open in a new tab, with a visible indicator and a translated screen-reader warning.

`www.antoniolopes.info` is the canonical domain. The redirecting `www.antoniolopes.com` domain should use a permanent HTTP redirect (301 or 308) to the corresponding `.info` URL, preserving the path. It is not a language alternate and is not included in `hreflang` or the sitemap.

`sitemap.xml` lists the four content pages. Add new public pages there when needed. `robots.txt` allows all crawlers, including search and training crawlers, and points to the sitemap. Hosting-level bot restrictions must also permit access for search discovery.

### Error pages

Error pages use the site's colours and typography, support dark mode and link back to both language homepages. Essential styles are included inline so the pages remain readable if the shared stylesheet cannot load. Keep both language messages in sync when editing them.

The `.htaccess` file maps error codes to local `.shtml` files, preserving the original error status. Error pages are marked `noindex` and are excluded from the sitemap. They contain static HTML and do not require server-side includes.

Preview the design at a URL such as `http://localhost:8000/404.shtml`. The Python preview server does not process `.htaccess`, so testing actual error routing and status codes requires a server that supports `ErrorDocument`. Errors generated by a proxy or CDN may use that service's own error pages.

## Deployment

Create `~/.config/homepage-deploy.conf` with your hosting details:

```sh
FTP_HOST='ftp.example.com'
FTP_PORT='21'
FTP_USER='your-username'
FTP_PASS='your-password'
REMOTE_DIR='/path/to/site'
```

From the repository directory, preview the upload without uploading any files:

```sh
./deploy.sh --dry-run
```

A dry run still compiles the stylesheet locally and connects to the server to determine which files would be uploaded.

To deploy:

```sh
./deploy.sh
```

Both commands compile `css/index.scss` into `css/index.css` before running `lftp`. Deployment stops with an error if Sass is unavailable or compilation fails. Uploads use FTP with TLS and certificate verification.

The script prepares a temporary upload copy and adds a CSS query string to every `.html` and `.shtml` page, such as `/css/index.css?v=20261220145900-a1b2c3d4e5f6`. The version combines a UTC timestamp with a hash of the compiled stylesheet. Source files are not modified, and the temporary copy is removed when the script exits. Dry runs perform this preparation too, without uploading files. The error pages and `.htaccess` are included in the upload.

The versioned URL makes browsers request the current stylesheet when they load the updated HTML. The included `.htaccess` sets `Cache-Control: no-cache` for `.html` and `.shtml` responses on compatible servers, so browsers revalidate pages before reusing them. Any upstream cache must also respect this header.
