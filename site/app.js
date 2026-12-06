(() => {
  'use strict';
  // Apparition douce des feuilles. Sans JavaScript, tout reste visible.
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches || !('IntersectionObserver' in window)) return;
  const sheets = document.querySelectorAll('.sheet');
  document.documentElement.classList.add('motion-ready');
  const observer = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (entry.isIntersecting) {
        entry.target.classList.add('is-visible');
        observer.unobserve(entry.target);
      }
    }
  }, { rootMargin: '0px 0px -8% 0px', threshold: 0.08 });
  sheets.forEach(sheet => observer.observe(sheet));
})();
