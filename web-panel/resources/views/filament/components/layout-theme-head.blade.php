{{-- Native Sidebar & Headbar (Topbar) Theme Engine - Anti-Flash + CSS Custom Properties --}}
<script>
(function () {
    var ALLOWED = ['default', 'navy', 'indigo', 'slate', 'emerald', 'sky'];
    var SB_KEY = 'musakarta_sidebar_theme';
    var TB_KEY = 'musakarta_topbar_theme';

    function safeRead(key) {
        try {
            var val = localStorage.getItem(key);
            return ALLOWED.indexOf(val) !== -1 ? val : 'default';
        } catch (e) {
            return 'default';
        }
    }

    function applyThemes() {
        var root = document.documentElement;
        root.setAttribute('data-sidebar-theme', safeRead(SB_KEY));
        root.setAttribute('data-topbar-theme', safeRead(TB_KEY));
    }

    window.musakartaApplyLayoutTheme = function (target, theme) {
        if (ALLOWED.indexOf(theme) === -1) {
            theme = 'default';
        }
        var key = target === 'sidebar' ? SB_KEY : TB_KEY;
        var attr = target === 'sidebar' ? 'data-sidebar-theme' : 'data-topbar-theme';
        try {
            localStorage.setItem(key, theme);
        } catch (e) {}
        document.documentElement.setAttribute(attr, theme);
    };

    applyThemes();

    if (!window.__musakartaLayoutThemeBound) {
        window.__musakartaLayoutThemeBound = true;
        document.addEventListener('livewire:navigated', applyThemes);
    }
})();
</script>

<style>
/* ==========================================================================
   SIDEBAR COLOR TOKENS (CSS Custom Properties)
   Default theme ("default") intentionally has NO overrides (100% native Filament)
   ========================================================================== */
html[data-sidebar-theme="navy"] {
    --sb-bg: #0f172a;
    --sb-border: rgba(148, 163, 184, 0.16);
    --sb-brand: #ffffff;
    --sb-brand-sub: #94a3b8;
    --sb-group-label: #94a3b8;
    --sb-text: #e2e8f0;
    --sb-icon: #94a3b8;
    --sb-hover-bg: rgba(255, 255, 255, 0.08);
    --sb-hover-text: #ffffff;
    --sb-active-bg: rgba(56, 189, 248, 0.18);
    --sb-active-text: #ffffff;
    --sb-active-icon: #38bdf8;
    --sb-ring: rgba(56, 189, 248, 0.35);
}

html[data-sidebar-theme="indigo"] {
    --sb-bg: #1e1b4b;
    --sb-border: rgba(165, 180, 252, 0.18);
    --sb-brand: #ffffff;
    --sb-brand-sub: #c7d2fe;
    --sb-group-label: #a5b4fc;
    --sb-text: #e0e7ff;
    --sb-icon: #a5b4fc;
    --sb-hover-bg: rgba(255, 255, 255, 0.09);
    --sb-hover-text: #ffffff;
    --sb-active-bg: rgba(129, 140, 248, 0.25);
    --sb-active-text: #ffffff;
    --sb-active-icon: #c7d2fe;
    --sb-ring: rgba(165, 180, 252, 0.35);
}

html[data-sidebar-theme="slate"] {
    --sb-bg: #1e293b;
    --sb-border: rgba(148, 163, 184, 0.18);
    --sb-brand: #f8fafc;
    --sb-brand-sub: #cbd5e1;
    --sb-group-label: #94a3b8;
    --sb-text: #e2e8f0;
    --sb-icon: #94a3b8;
    --sb-hover-bg: rgba(255, 255, 255, 0.08);
    --sb-hover-text: #ffffff;
    --sb-active-bg: rgba(20, 184, 166, 0.22);
    --sb-active-text: #ffffff;
    --sb-active-icon: #5eead4;
    --sb-ring: rgba(94, 234, 212, 0.32);
}

html[data-sidebar-theme="emerald"] {
    --sb-bg: #064e3b;
    --sb-border: rgba(110, 231, 183, 0.18);
    --sb-brand: #ffffff;
    --sb-brand-sub: #a7f3d0;
    --sb-group-label: #6ee7b7;
    --sb-text: #ecfdf5;
    --sb-icon: #6ee7b7;
    --sb-hover-bg: rgba(255, 255, 255, 0.10);
    --sb-hover-text: #ffffff;
    --sb-active-bg: rgba(52, 211, 153, 0.24);
    --sb-active-text: #ffffff;
    --sb-active-icon: #a7f3d0;
    --sb-ring: rgba(110, 231, 183, 0.35);
}

html[data-sidebar-theme="sky"] {
    --sb-bg: #e0f2fe;
    --sb-border: rgba(2, 132, 199, 0.18);
    --sb-brand: #0c4a6e;
    --sb-brand-sub: #0369a1;
    --sb-group-label: #0369a1;
    --sb-text: #0c4a6e;
    --sb-icon: #0284c7;
    --sb-hover-bg: rgba(2, 132, 199, 0.10);
    --sb-hover-text: #082f49;
    --sb-active-bg: rgba(2, 132, 199, 0.18);
    --sb-active-text: #082f49;
    --sb-active-icon: #0369a1;
    --sb-ring: rgba(2, 132, 199, 0.28);
}

/* ==========================================================================
   TOPBAR (HEADBAR) COLOR TOKENS (CSS Custom Properties)
   ========================================================================== */
html[data-topbar-theme="navy"] {
    --tb-bg: #0f172a;
    --tb-border: rgba(148, 163, 184, 0.20);
    --tb-brand: #ffffff;
    --tb-brand-sub: #94a3b8;
    --tb-text: #f1f5f9;
    --tb-icon: #cbd5e1;
    --tb-hover-bg: rgba(255, 255, 255, 0.10);
    --tb-active-bg: rgba(56, 189, 248, 0.20);
    --tb-active-text: #ffffff;
}

html[data-topbar-theme="indigo"] {
    --tb-bg: #1e1b4b;
    --tb-border: rgba(165, 180, 252, 0.22);
    --tb-brand: #ffffff;
    --tb-brand-sub: #c7d2fe;
    --tb-text: #eef2ff;
    --tb-icon: #c7d2fe;
    --tb-hover-bg: rgba(255, 255, 255, 0.11);
    --tb-active-bg: rgba(129, 140, 248, 0.26);
    --tb-active-text: #ffffff;
}

html[data-topbar-theme="slate"] {
    --tb-bg: #1e293b;
    --tb-border: rgba(148, 163, 184, 0.22);
    --tb-brand: #f8fafc;
    --tb-brand-sub: #cbd5e1;
    --tb-text: #f1f5f9;
    --tb-icon: #cbd5e1;
    --tb-hover-bg: rgba(255, 255, 255, 0.10);
    --tb-active-bg: rgba(20, 184, 166, 0.22);
    --tb-active-text: #ffffff;
}

html[data-topbar-theme="emerald"] {
    --tb-bg: #064e3b;
    --tb-border: rgba(110, 231, 183, 0.22);
    --tb-brand: #ffffff;
    --tb-brand-sub: #a7f3d0;
    --tb-text: #ecfdf5;
    --tb-icon: #a7f3d0;
    --tb-hover-bg: rgba(255, 255, 255, 0.12);
    --tb-active-bg: rgba(52, 211, 153, 0.26);
    --tb-active-text: #ffffff;
}

html[data-topbar-theme="sky"] {
    --tb-bg: #e0f2fe;
    --tb-border: rgba(2, 132, 199, 0.20);
    --tb-brand: #0c4a6e;
    --tb-brand-sub: #0369a1;
    --tb-text: #0c4a6e;
    --tb-icon: #0369a1;
    --tb-hover-bg: rgba(2, 132, 199, 0.12);
    --tb-active-bg: rgba(2, 132, 199, 0.18);
    --tb-active-text: #082f49;
}

/* ==========================================================================
   SINGLE SHARED SIDEBAR RULESET (Higher specificity than .dark .fi-sidebar)
   ========================================================================== */
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar {
    background-color: var(--sb-bg) !important;
    border-inline-end: 1px solid var(--sb-border) !important;
    box-shadow: none !important;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar-header,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar-header {
    background-color: var(--sb-bg) !important;
    border-bottom: 1px solid var(--sb-border) !important;
    --tw-ring-color: transparent !important;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-logo,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-brand-title,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-logo,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-brand-title {
    color: var(--sb-brand) !important;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-brand-subtitle,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-brand-subtitle {
    color: var(--sb-brand-sub) !important;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-group-label,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-group-label {
    color: var(--sb-group-label) !important;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-group-btn .fi-icon,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-group-collapse-btn,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-group-dropdown-trigger-btn .fi-icon,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-group-btn .fi-icon,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-group-collapse-btn,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-group-dropdown-trigger-btn .fi-icon {
    color: var(--sb-icon) !important;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-btn,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-btn {
    color: var(--sb-text) !important;
    transition: background-color 120ms ease, color 120ms ease;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-label,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-database-notifications-btn-label,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-label,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-database-notifications-btn-label {
    color: var(--sb-text) !important;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-icon,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-btn > .fi-icon,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-database-notifications-btn .fi-icon,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar > .fi-sidebar-header .fi-icon-btn,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-icon,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-btn > .fi-icon,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-database-notifications-btn .fi-icon,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar > .fi-sidebar-header .fi-icon-btn {
    color: var(--sb-icon) !important;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-btn:hover,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-btn:focus-visible,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-database-notifications-btn:hover,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-group-dropdown-trigger-btn:hover,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-btn:hover,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-btn:focus-visible,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-database-notifications-btn:hover,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-group-dropdown-trigger-btn:hover {
    background-color: var(--sb-hover-bg) !important;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-btn:hover .fi-sidebar-item-label,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item-btn:hover .fi-sidebar-item-label {
    color: var(--sb-hover-text) !important;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item.fi-active > .fi-sidebar-item-btn,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item.fi-active > .fi-sidebar-item-btn {
    background-color: var(--sb-active-bg) !important;
    box-shadow: inset 0 0 0 1px var(--sb-ring);
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item.fi-active > .fi-sidebar-item-btn .fi-sidebar-item-label,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item.fi-active > .fi-sidebar-item-btn .fi-sidebar-item-label {
    color: var(--sb-active-text) !important;
    font-weight: 600;
}

html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item.fi-active > .fi-sidebar-item-btn .fi-sidebar-item-icon,
html[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item.fi-active > .fi-sidebar-item-btn > .fi-icon,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item.fi-active > .fi-sidebar-item-btn .fi-sidebar-item-icon,
html.dark[data-sidebar-theme]:not([data-sidebar-theme="default"]) .fi-sidebar .fi-sidebar-item.fi-active > .fi-sidebar-item-btn > .fi-icon {
    color: var(--sb-active-icon) !important;
}

/* ==========================================================================
   SINGLE SHARED TOPBAR (HEADBAR) RULESET
   Higher specificity than .dark .fi-topbar; strictly preserves .fi-dropdown-panel
   ========================================================================== */
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar {
    background-color: var(--tb-bg) !important;
    border-bottom: 1px solid var(--tb-border) !important;
    --tw-ring-color: transparent !important;
}

html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-logo,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-brand-title,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-logo,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-brand-title {
    color: var(--tb-brand) !important;
}

html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-brand-subtitle,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-brand-subtitle {
    color: var(--tb-brand-sub) !important;
}

/* Topbar buttons & icons (strictly excluding popup dropdown panels!) */
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-sidebar-btn,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-sidebar-btn,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-collapse-sidebar-btn,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-collapse-sidebar-btn,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-database-notifications-btn,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-sidebar-btn .fi-icon,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-sidebar-btn .fi-icon,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-collapse-sidebar-btn .fi-icon,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-collapse-sidebar-btn .fi-icon,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-database-notifications-btn .fi-icon,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item-btn > .fi-icon,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-user-menu-trigger,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-user-menu-trigger-text,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-sidebar-btn,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-sidebar-btn,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-collapse-sidebar-btn,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-collapse-sidebar-btn,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-database-notifications-btn,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-sidebar-btn .fi-icon,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-sidebar-btn .fi-icon,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-collapse-sidebar-btn .fi-icon,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-collapse-sidebar-btn .fi-icon,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-database-notifications-btn .fi-icon,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item-btn > .fi-icon,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-user-menu-trigger,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-user-menu-trigger-text {
    color: var(--tb-icon) !important;
}

html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item-label,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item-label {
    color: var(--tb-text) !important;
}

html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item-btn:hover,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-sidebar-btn:hover,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-sidebar-btn:hover,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-collapse-sidebar-btn:hover,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-collapse-sidebar-btn:hover,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-database-notifications-btn:hover,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item-btn:hover,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-sidebar-btn:hover,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-sidebar-btn:hover,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-open-collapse-sidebar-btn:hover,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-close-collapse-sidebar-btn:hover,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-database-notifications-btn:hover {
    background-color: var(--tb-hover-bg) !important;
}

html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item.fi-active .fi-topbar-item-btn,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item.fi-active .fi-topbar-item-btn {
    background-color: var(--tb-active-bg) !important;
}

html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item.fi-active .fi-topbar-item-label,
html[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item.fi-active .fi-topbar-item-btn > .fi-icon,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item.fi-active .fi-topbar-item-label,
html.dark[data-topbar-theme]:not([data-topbar-theme="default"]) .fi-topbar .fi-topbar-item.fi-active .fi-topbar-item-btn > .fi-icon {
    color: var(--tb-active-text) !important;
}

/* Explicitly keep dropdown popups inside topbar/sidebar on native Filament theme */
html[data-topbar-theme] .fi-topbar .fi-dropdown-panel,
html[data-sidebar-theme] .fi-sidebar .fi-dropdown-panel {
    color: initial;
}

/* Compact Switcher UI inside User Menu dropdown */
.mk-theme-switcher-wrap {
    padding: 0.625rem 0.75rem;
    border-bottom: 1px solid rgba(15, 23, 42, 0.08);
}
html.dark .mk-theme-switcher-wrap {
    border-bottom-color: rgba(255, 255, 255, 0.10);
}
.mk-theme-row + .mk-theme-row {
    margin-top: 0.55rem;
}
.mk-theme-row-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 0.35rem;
}
.mk-theme-row-label {
    font-size: 0.72rem;
    font-weight: 600;
    letter-spacing: 0.01em;
    color: #475569;
}
html.dark .mk-theme-row-label {
    color: #94a3b8;
}
.mk-theme-row-current {
    font-size: 0.68rem;
    font-weight: 500;
    color: #0d9488;
}
html.dark .mk-theme-row-current {
    color: #2dd4bf;
}
.mk-swatch-list {
    display: flex;
    align-items: center;
    gap: 0.45rem;
    flex-wrap: nowrap;
}
.mk-swatch-btn {
    position: relative;
    width: 1.45rem;
    height: 1.45rem;
    border-radius: 9999px;
    border: 1.5px solid rgba(15, 23, 42, 0.22);
    cursor: pointer;
    padding: 0;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    transition: transform 120ms ease, box-shadow 120ms ease;
    outline: none;
}
html.dark .mk-swatch-btn {
    border-color: rgba(255, 255, 255, 0.28);
}
.mk-swatch-btn:hover {
    transform: scale(1.12);
}
.mk-swatch-btn.is-active {
    box-shadow: 0 0 0 2px #ffffff, 0 0 0 4px #0d9488;
}
html.dark .mk-swatch-btn.is-active {
    box-shadow: 0 0 0 2px #111827, 0 0 0 4px #2dd4bf;
}
.mk-swatch-check {
    width: 0.75rem;
    height: 0.75rem;
    stroke-width: 3;
}
</style>
