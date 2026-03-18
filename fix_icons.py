#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Replace all emojis with Font Awesome icons across all Admin and User ASPX files.
Also reverts any previously inserted inline SVG icons.
"""
import os
import re

BASE = r"c:\Users\Acer\OneDrive - islingtoncollege.edu.np\Documents\Y3\Y3 Coursework\Data and Web Development\KumariCinema"

FA_CDN = '<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>'

# ------------------------------------------------------------------
# NAV ICON MAP  –  exact strings that appear inside <span class="icon">...</span>
# We need to handle both the original emoji AND the SVG we may have already inserted.
# ------------------------------------------------------------------

# All old emoji → FA icon class
NAV_EMOJI_MAP = {
    # Dashboard
    '\U0001f4ca':  'fa-solid fa-chart-line',      # 📊
    # Movies
    '\U0001f3a5':  'fa-solid fa-film',             # 🎥
    # Theaters (may appear as 🏛️ = U+1F3DB + U+FE0F)
    '\U0001f3db\ufe0f': 'fa-solid fa-building',   # 🏛️
    '\U0001f3db':       'fa-solid fa-building',   # 🏛 (without variation selector)
    # Halls
    '\U0001fa91':  'fa-solid fa-couch',            # 🪑
    # Shows
    '\U0001f4c5':  'fa-solid fa-calendar',         # 📅
    # Pricing
    '\U0001f4b0':  'fa-solid fa-dollar-sign',      # 💰
    # Tickets
    '\U0001f3ab':  'fa-solid fa-ticket',           # 🎫
    # Bookings
    '\U0001f39f\ufe0f': 'fa-solid fa-receipt',    # 🎟️
    '\U0001f39f':       'fa-solid fa-receipt',    # 🎟
    # Users
    '\U0001f465':  'fa-solid fa-users',            # 👥
    # User (single)
    '\U0001f464':  'fa-solid fa-user',             # 👤
}

# ------------------------------------------------------------------
# Sidebar nav icon replacement
# Pattern: <span class="icon">ANYTHING</span>  (may already have SVG or emoji)
# We replace the whole inner content based on the HREF of the surrounding anchor.
# ------------------------------------------------------------------

HREF_TO_FA = {
    'Dashboard.aspx':             'fa-solid fa-chart-line',
    'Movies.aspx':                'fa-solid fa-film',
    'Theater.aspx':               'fa-solid fa-building',
    'Halls.aspx':                 'fa-solid fa-couch',
    'Shows.aspx':                 'fa-solid fa-calendar',
    'Pricing.aspx':               'fa-solid fa-dollar-sign',
    'Tickets.aspx':               'fa-solid fa-ticket',
    'Bookings.aspx':              'fa-solid fa-receipt',
    'Users.aspx':                 'fa-solid fa-users',
    'ComplexUserTicket.aspx':     'fa-solid fa-user',
    'ComplexTheaterMovies.aspx':  'fa-solid fa-building',
    'ComplexOccupancy.aspx':      'fa-solid fa-chart-pie',
}

# ------------------------------------------------------------------
# Panel-title emoji replacements
# ------------------------------------------------------------------
PANEL_TITLE_MAP = {
    # Dashboard panels
    '\U0001f4c8 Bookings by Status': '<i class="fa-solid fa-chart-line" style="margin-right:6px;"></i> Bookings by Status',
    '\U0001f3ac Upcoming Shows':     '<i class="fa-solid fa-clapperboard" style="margin-right:6px;"></i> Upcoming Shows',
    '\U0001f550 Recent Bookings':    '<i class="fa-solid fa-clock" style="margin-right:6px;"></i> Recent Bookings',
    # Movies panels
    '\U0001f3a5 Add New Movie':      '<i class="fa-solid fa-film" style="margin-right:6px;"></i> Add New Movie',
    '\U0001f4cb All Movies':         '<i class="fa-solid fa-list" style="margin-right:6px;"></i> All Movies',
    # Theater panels
    '\U0001f3db\ufe0f Add New Theater': '<i class="fa-solid fa-building" style="margin-right:6px;"></i> Add New Theater',
    '\U0001f3db Add New Theater':    '<i class="fa-solid fa-building" style="margin-right:6px;"></i> Add New Theater',
    '\U0001f4cb All Theaters':       '<i class="fa-solid fa-list" style="margin-right:6px;"></i> All Theaters',
    # Halls panels
    '\U0001fa91 Add New Hall':       '<i class="fa-solid fa-couch" style="margin-right:6px;"></i> Add New Hall',
    '\U0001f4cb All Halls':          '<i class="fa-solid fa-list" style="margin-right:6px;"></i> All Halls',
    # Shows panels
    '\U0001f4c5 Schedule New Show':  '<i class="fa-solid fa-calendar" style="margin-right:6px;"></i> Schedule New Show',
    '\U0001f4cb All Scheduled Shows':'<i class="fa-solid fa-list" style="margin-right:6px;"></i> All Scheduled Shows',
    # Pricing panels
    '\U0001f4b0 Add Pricing Tier':   '<i class="fa-solid fa-dollar-sign" style="margin-right:6px;"></i> Add Pricing Tier',
    '\U0001f4cb All Pricing Tiers':  '<i class="fa-solid fa-list" style="margin-right:6px;"></i> All Pricing Tiers',
    # Tickets panels
    '\U0001f3ab Add New Ticket Type':'<i class="fa-solid fa-ticket" style="margin-right:6px;"></i> Add New Ticket Type',
    '\U0001f4cb All Tickets':        '<i class="fa-solid fa-list" style="margin-right:6px;"></i> All Tickets',
    # Bookings panels
    '\U0001f4cb All Bookings':       '<i class="fa-solid fa-list" style="margin-right:6px;"></i> All Bookings',
    '\U0001f4cb Bookings':           '<i class="fa-solid fa-receipt" style="margin-right:6px;"></i> Bookings',
    # Users panels
    '\U0001f465 All Users':          '<i class="fa-solid fa-users" style="margin-right:6px;"></i> All Users',
    '\U0001f465 Users':              '<i class="fa-solid fa-users" style="margin-right:6px;"></i> Users',
    # Complex panels
    '\U0001f4ca Occupancy Report':   '<i class="fa-solid fa-chart-pie" style="margin-right:6px;"></i> Occupancy Report',
    '\U0001f4ca':                     '<i class="fa-solid fa-chart-pie" style="margin-right:6px;"></i>',
}

# ------------------------------------------------------------------
# Misc inline emoji replacements
# ------------------------------------------------------------------
MISC_MAP = {
    # Welcome wave — just remove it
    ' \U0001f44b': '',
    '\U0001f44b':  '',
    # Upload icon placeholder  
    '<span class="upload-icon">\U0001f5bc\ufe0f</span>': '<span class="upload-icon"><i class="fa-regular fa-image fa-2x"></i></span>',
    '<span class="upload-icon">\U0001f5bc</span>':       '<span class="upload-icon"><i class="fa-regular fa-image fa-2x"></i></span>',
    # stat icons
    '<span class="stat-icon">\U0001f3a5</span>': '<span class="stat-icon"><i class="fa-solid fa-film fa-xl"></i></span>',
    '<span class="stat-icon">\U0001f3db\ufe0f</span>': '<span class="stat-icon"><i class="fa-solid fa-building fa-xl"></i></span>',
    '<span class="stat-icon">\U0001f3db</span>': '<span class="stat-icon"><i class="fa-solid fa-building fa-xl"></i></span>',
    '<span class="stat-icon">\U0001f39f\ufe0f</span>': '<span class="stat-icon"><i class="fa-solid fa-receipt fa-xl"></i></span>',
    '<span class="stat-icon">\U0001f39f</span>': '<span class="stat-icon"><i class="fa-solid fa-receipt fa-xl"></i></span>',
    '<span class="stat-icon">\U0001f465</span>': '<span class="stat-icon"><i class="fa-solid fa-users fa-xl"></i></span>',
    # Edit button
    '\u270f\ufe0f Edit': '<i class="fa-solid fa-pen" style="margin-right:4px;"></i> Edit',
    '\u270f Edit':       '<i class="fa-solid fa-pen" style="margin-right:4px;"></i> Edit',
    # Save button
    '\u2714 Save': '<i class="fa-solid fa-check" style="margin-right:4px;"></i> Save',
    # Poster placeholder emoji
    '>\U0001f3ac<': '><i class="fa-solid fa-film"></i><',
    # Hall theater badge icon
    '\U0001f3db\ufe0f </': '</',
    '\U0001f3db </':       '</',
}

# CSS fix: revert SVG icon CSS, set clean FA-compatible icon style
OLD_ICON_CSS_SVG = '.nav-item .icon { width: 18px; text-align: center; display:flex; align-items:center; justify-content:center; }'
OLD_ICON_CSS_EMO = '.nav-item .icon { font-size: 1rem; width: 18px; text-align: center; }'
NEW_ICON_CSS     = '.nav-item .icon { width: 18px; text-align: center; display:flex; align-items:center; justify-content:center; font-size:0.95rem; }'

# Regex to find nav-item anchor with icon span (handles both SVG and emoji content)
NAV_ITEM_PATTERN = re.compile(
    r'(<a\s[^>]*href="([^"]+)"[^>]*>)\s*<span class="icon">.*?</span>',
    re.DOTALL
)

def fix_nav_items(content):
    """Replace any <span class="icon">...</span> inside nav-item anchors with FA icon."""
    def replacer(m):
        full_anchor_open = m.group(1)
        href_val = m.group(2)
        # Get just the filename part
        fname = href_val.split('/')[-1].split('?')[0]
        fa_class = HREF_TO_FA.get(fname)
        if fa_class:
            return f'{full_anchor_open}<span class="icon"><i class="{fa_class}"></i></span>'
        return m.group(0)  # no change if not found
    return NAV_ITEM_PATTERN.sub(replacer, content)

def fix_panel_titles(content):
    """Replace emoji at start of panel-title divs."""
    # Pattern: <div class="panel-title">EMOJI ...
    panel_pattern = re.compile(r'(<div class="panel-title">)(.*?)(</div>)', re.DOTALL)
    def replacer(m):
        inner = m.group(2)
        for emoji, replacement in PANEL_TITLE_MAP.items():
            if inner.startswith(emoji):
                inner = replacement + inner[len(emoji):]
                break
        return m.group(1) + inner + m.group(3)
    return panel_pattern.sub(replacer, content)

def ensure_fa_cdn(content):
    """Add FA CDN link if not already present."""
    if 'font-awesome' in content:
        return content
    # Insert after the first <link href="https://fonts.googleapis...
    gf_pattern = re.compile(r'(<link[^>]+fonts\.googleapis[^>]+/>)', re.IGNORECASE)
    m = gf_pattern.search(content)
    if m:
        return content[:m.end()] + '\n    ' + FA_CDN + content[m.end():]
    # fallback: insert before </head>
    return content.replace('</head>', f'    {FA_CDN}\n</head>', 1)

def fix_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    original = content

    # 1. Add FA CDN
    content = ensure_fa_cdn(content)

    # 2. Fix CSS icon rule
    content = content.replace(OLD_ICON_CSS_SVG, NEW_ICON_CSS)
    content = content.replace(OLD_ICON_CSS_EMO, NEW_ICON_CSS)

    # 3. Fix nav items (handles both SVG and emoji)
    content = fix_nav_items(content)

    # 4. Fix panel titles
    content = fix_panel_titles(content)

    # 5. Misc replacements
    for old, new in MISC_MAP.items():
        content = content.replace(old, new)

    if content != original:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        return True
    return False

def main():
    folders = [
        os.path.join(BASE, 'Admin'),
        os.path.join(BASE, 'User'),
        BASE,  # for Login.aspx, Register.aspx
    ]
    total = 0
    for folder in folders:
        for fname in os.listdir(folder):
            if fname.lower().endswith('.aspx'):
                fpath = os.path.join(folder, fname)
                changed = fix_file(fpath)
                if changed:
                    total += 1
                    print(f'  Updated: {fname}')
    print(f'\nDone! {total} files updated.')

if __name__ == '__main__':
    main()
