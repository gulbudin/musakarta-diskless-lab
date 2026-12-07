{{-- Native Alpine.js Sidebar & Headbar (Topbar) Color Switcher inside User Menu --}}
<div
    class="mk-theme-switcher-wrap"
    x-data="{
        sidebar: document.documentElement.getAttribute('data-sidebar-theme') || 'default',
        topbar: document.documentElement.getAttribute('data-topbar-theme') || 'default',
        swatches: [
            { id: 'default', label: 'Default',     bg: 'linear-gradient(135deg, #ffffff 50%, #1e293b 50%)', check: '#0d9488' },
            { id: 'navy',    label: 'Navy',        bg: '#0f172a', check: '#ffffff' },
            { id: 'indigo',  label: 'Indigo',      bg: '#1e1b4b', check: '#ffffff' },
            { id: 'slate',   label: 'Slate Gelap', bg: '#1e293b', check: '#ffffff' },
            { id: 'emerald', label: 'Emerald',     bg: '#064e3b', check: '#ffffff' },
            { id: 'sky',     label: 'Soft Sky',    bg: '#bae6fd', check: '#0c4a6e' },
        ],
        labelOf(id) {
            const found = this.swatches.find(s => s.id === id);
            return found ? found.label : 'Default';
        },
        setSidebar(id) {
            this.sidebar = id;
            if (window.musakartaApplyLayoutTheme) {
                window.musakartaApplyLayoutTheme('sidebar', id);
            }
        },
        setTopbar(id) {
            this.topbar = id;
            if (window.musakartaApplyLayoutTheme) {
                window.musakartaApplyLayoutTheme('topbar', id);
            }
        },
        syncFromDom() {
            this.sidebar = document.documentElement.getAttribute('data-sidebar-theme') || 'default';
            this.topbar = document.documentElement.getAttribute('data-topbar-theme') || 'default';
        }
    }"
    x-on:livewire:navigated.window="syncFromDom()"
    @click.stop
>
    {{-- Baris 1: Warna Sidebar --}}
    <div class="mk-theme-row">
        <div class="mk-theme-row-header">
            <span class="mk-theme-row-label">Warna Sidebar</span>
            <span class="mk-theme-row-current" x-text="labelOf(sidebar)"></span>
        </div>
        <div class="mk-swatch-list" role="radiogroup" aria-label="Pilih warna sidebar">
            <template x-for="item in swatches" :key="'sb-' + item.id">
                <button
                    type="button"
                    class="mk-swatch-btn"
                    :class="{ 'is-active': sidebar === item.id }"
                    :style="'background: ' + item.bg"
                    :title="'Sidebar: ' + item.label"
                    :aria-label="'Sidebar ' + item.label"
                    :aria-checked="sidebar === item.id ? 'true' : 'false'"
                    role="radio"
                    @click.stop.prevent="setSidebar(item.id)"
                >
                    <svg x-show="sidebar === item.id" class="mk-swatch-check" viewBox="0 0 24 24" fill="none" :stroke="item.check" stroke-linecap="round" stroke-linejoin="round">
                        <polyline points="20 6 9 17 4 12"></polyline>
                    </svg>
                </button>
            </template>
        </div>
    </div>

    {{-- Baris 2: Warna Headbar --}}
    <div class="mk-theme-row">
        <div class="mk-theme-row-header">
            <span class="mk-theme-row-label">Warna Headbar</span>
            <span class="mk-theme-row-current" x-text="labelOf(topbar)"></span>
        </div>
        <div class="mk-swatch-list" role="radiogroup" aria-label="Pilih warna headbar">
            <template x-for="item in swatches" :key="'tb-' + item.id">
                <button
                    type="button"
                    class="mk-swatch-btn"
                    :class="{ 'is-active': topbar === item.id }"
                    :style="'background: ' + item.bg"
                    :title="'Headbar: ' + item.label"
                    :aria-label="'Headbar ' + item.label"
                    :aria-checked="topbar === item.id ? 'true' : 'false'"
                    role="radio"
                    @click.stop.prevent="setTopbar(item.id)"
                >
                    <svg x-show="topbar === item.id" class="mk-swatch-check" viewBox="0 0 24 24" fill="none" :stroke="item.check" stroke-linecap="round" stroke-linejoin="round">
                        <polyline points="20 6 9 17 4 12"></polyline>
                    </svg>
                </button>
            </template>
        </div>
    </div>
</div>
