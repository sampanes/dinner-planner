// Tap a dinner's photo to see it as large as the screen can show it.
//
// Any element carrying data-photo="<the photo's url>" opens it, on every page
// of the site: the vault, the shuffler, kitchen mode and the recipe pages. A
// page needs nothing but this file and the attribute; the styles come with it.
// First tap: the whole photo, filling the screen. A tap on the photo: its real
// pixels, to scroll around in. A tap beside it, the X, Esc or Back: closed.
//
// Without this script a recipe page's photo is still a plain link to the big
// one (scripts/build_runtime_data.py), so nothing depends on it running.
const Photo = (function () {
    'use strict';

    // Every photo url on the site is one fixed crop (scripts/hellofresh.py),
    // but the host keeps the original, about 3200 wide. full() asks for that
    // uncropped, no wider than `width`. Mirrors image_full() there.
    const CROP = /^(https:\/\/img\.hellofresh\.com\/)c_fill,w_\d+,h_\d+,f_auto,q_auto\//;
    const WIDEST = 3200;

    function full(url, width) {
        if (!url) return url;
        if (CROP.test(url)) return url.replace(CROP, `$1c_limit,w_${width},f_auto,q_auto/`);
        if (url.startsWith('https://images.unsplash.com/')) return url.replace('w=1200&h=800', `w=${width}`);
        return url;
    }

    // Half again more than this screen's own pixels, so there is something to
    // zoom into, in steps of 400 so the host serves the same few files.
    function widthForScreen() {
        const pixels = Math.max(screen.width, screen.height) * (window.devicePixelRatio || 1);
        return Math.min(WIDEST, Math.max(1600, Math.ceil(pixels * 1.5 / 400) * 400));
    }

    const STYLES = `
[data-photo] { cursor: zoom-in; }
dialog.photo-box {
    position: fixed; inset: 0; margin: 0; padding: 0; border: 0;
    width: 100vw; max-width: none; height: 100vh; height: 100dvh; max-height: none;
    background: #000 center / contain no-repeat; overflow: auto;
}
dialog.photo-box[open] { display: flex; }
dialog.photo-box::backdrop { background: #000; }
.photo-box img { display: block; margin: auto; max-width: 100%; max-height: 100%; cursor: zoom-in; }
.photo-box.zoomed img { max-width: none; max-height: none; cursor: zoom-out; }
.photo-box .photo-close {
    position: fixed; top: 12px; right: 12px; width: 56px; height: 56px; padding: 0;
    border: 0; border-radius: 50%; background: rgba(0, 0, 0, 0.6); color: #fff;
    font: 400 34px/56px system-ui, sans-serif; cursor: pointer;
}
`;

    let box = null;
    let img = null;

    function build() {
        const style = document.createElement('style');
        style.textContent = STYLES;
        document.head.append(style);

        box = document.createElement('dialog');
        box.className = 'photo-box';
        box.innerHTML = '<img alt=""><button type="button" class="photo-close" aria-label="Close">\u00d7</button>';
        img = box.querySelector('img');
        document.body.append(box);

        box.addEventListener('click', tapped);
        // The page's own keys (next step, close the recipe) stay out of it while it is open.
        box.addEventListener('keydown', (e) => e.stopPropagation());
        box.addEventListener('close', () => {
            setZoom(false);
            img.removeAttribute('src');
            box.style.backgroundImage = '';
        });
        img.addEventListener('load', () => { box.style.backgroundImage = ''; });
        // A photo that will not load leaves the smaller copy up, or nothing to look at.
        img.addEventListener('error', () => { if (box.open && !box.style.backgroundImage) box.close(); });
    }

    // `shown` is the smaller copy already on the page. It fills the screen at
    // once, behind the big one, until the big one has arrived.
    function open(url, shown) {
        if (!url || !box) return;
        const big = full(url, widthForScreen());
        // A browser too old for <dialog> gets the photo itself.
        if (!box.showModal) { location.href = big; return; }
        setZoom(false);
        box.style.backgroundImage = shown ? `url("${shown.replace(/"/g, '%22')}")` : '';
        img.src = big;
        if (!box.open) box.showModal();
    }

    // Zoomed, one pixel of the photo is one pixel of the screen.
    function realWidth() { return img.naturalWidth / (window.devicePixelRatio || 1); }

    function setZoom(on) {
        box.classList.toggle('zoomed', on);
        img.style.width = on ? `${realWidth()}px` : '';
    }

    function tapped(e) {
        if (e.target !== img) { box.close(); return; }
        const zoomed = box.classList.contains('zoomed');
        // Nothing more to see when it is already close to its real size.
        if (!zoomed && realWidth() < img.clientWidth * 1.3) { box.close(); return; }
        const before = img.getBoundingClientRect();
        const x = (e.clientX - before.left) / before.width;
        const y = (e.clientY - before.top) / before.height;
        setZoom(!zoomed);
        // Keep the spot that was tapped under the finger.
        const after = img.getBoundingClientRect();
        box.scrollLeft += after.left + x * after.width - e.clientX;
        box.scrollTop += after.top + y * after.height - e.clientY;
    }

    function shownCopy(el) {
        const picture = el.tagName === 'IMG' ? el : el.querySelector('img');
        return picture && picture.complete && picture.naturalWidth ? (picture.currentSrc || picture.src) : '';
    }

    function wire() {
        build();
        document.addEventListener('click', (e) => {
            const el = e.target.closest ? e.target.closest('[data-photo]') : null;
            // A click meant for a new tab or window stays the browser's.
            if (!el || e.defaultPrevented || e.button || e.ctrlKey || e.metaKey || e.shiftKey) return;
            e.preventDefault();
            open(el.dataset.photo, shownCopy(el));
        });
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Enter' && e.target.matches && e.target.matches('img[data-photo]')) e.target.click();
        });
        // Back on a phone closes the photo with the page that showed it.
        const leave = () => { if (box.open) box.close(); };
        window.addEventListener('popstate', leave);
        window.addEventListener('hashchange', leave);
    }

    if (typeof document !== 'undefined') {
        if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', wire);
        else wire();
    }

    return { full, open };
})();
