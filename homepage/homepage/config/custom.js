// macOS 17 Liquid Glass: give the background photo a slow Ken Burns drift so
// the frosted cards blur a moving scene. Tags the background DIV (it has no
// class) once Homepage has rendered it, then CSS animates it.
function tagBackground() {
  const el = [...document.querySelectorAll('div')].find(
    (d) => getComputedStyle(d).backgroundImage.includes('unsplash'),
  );
  if (el && !el.classList.contains('liquid-glass-bg')) {
    el.classList.add('liquid-glass-bg');
  }
}

tagBackground();

let attempts = 0;
const iv = setInterval(() => {
  tagBackground();
  if (++attempts > 20) clearInterval(iv);
}, 500);
