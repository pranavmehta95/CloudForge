# CloudForge

Single-page static site for the INT-333 college project — *Automated Cloud
Infrastructure Provisioning, Configuration Management and Monitoring on AWS
Using Terraform, Ansible and Nagios*. Dark node-canvas aesthetic, pure
HTML/CSS/vanilla JS, no build step, fully offline.

## Preview locally

Open `index.html` directly in a browser, or serve the folder:

```sh
python3 -m http.server 8000
# then visit http://localhost:8000
```

The "Live Server Details" card falls back to sample values when
`server-info.js` is missing, so the page works out of the box.

## Ansible templating

`assets/js/server-info.js.j2` is the Jinja2 template Ansible should render
to `assets/js/server-info.js` on the target host (e.g. via the `template`
module). Only this file contains Jinja2 syntax — `index.html`, `style.css`
and `main.js` must stay template-free.

```yaml
- name: Render server info for the CloudForge page
  ansible.builtin.template:
    src: server-info.js.j2
    dest: /var/www/cloudforge/assets/js/server-info.js
```

## Files

| Path | Purpose |
| --- | --- |
| `index.html` | Page markup (toolbar, node canvas, sections, footer) |
| `assets/css/style.css` | Dark glass theme, nodes, wires, responsive rules |
| `assets/js/main.js` | Dragging, wire drawing, scrollspy, reveals, parallax |
| `assets/js/server-info.js.j2` | Ansible template → `server-info.js` |
