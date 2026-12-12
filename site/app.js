(() => {
  const root = document.documentElement;
  const progress = document.querySelector('.reading-progress');
  const menuButton = document.querySelector('.menu-toggle');
  const mobileNav = document.querySelector('.mobile-nav');
  const themeButton = document.querySelector('.theme-toggle');
  const savedTheme = (() => { try { return localStorage.getItem('fastpay-site-theme'); } catch { return null; } })();
  if (savedTheme === 'dark') root.dataset.theme = 'dark';
  const setThemeLabel = () => {
    if (!themeButton) return;
    const dark = root.dataset.theme === 'dark';
    themeButton.setAttribute('aria-label', dark ? 'Switch to light theme' : 'Switch to dark theme');
    themeButton.title = dark ? 'Switch to light theme' : 'Switch to dark theme';
    const glyph = themeButton.querySelector('.theme-glyph');
    if (glyph) glyph.textContent = dark ? '☼' : '◐';
  };
  setThemeLabel();
  themeButton?.addEventListener('click', () => {
    root.dataset.theme = root.dataset.theme === 'dark' ? 'light' : 'dark';
    try { localStorage.setItem('fastpay-site-theme', root.dataset.theme); } catch {}
    setThemeLabel();
  });
  menuButton?.addEventListener('click', () => {
    const open = mobileNav?.classList.toggle('open') ?? false;
    menuButton.setAttribute('aria-expanded', String(open));
    menuButton.setAttribute('aria-label', open ? 'Close navigation' : 'Open navigation');
  });
  mobileNav?.querySelectorAll('a').forEach(link => link.addEventListener('click', () => {
    mobileNav.classList.remove('open');
    menuButton?.setAttribute('aria-expanded', 'false');
  }));
  const updateProgress = () => {
    if (!progress) return;
    const max = document.documentElement.scrollHeight - window.innerHeight;
    progress.style.width = (max > 0 ? (window.scrollY / max) * 100 : 0) + '%';
  };
  window.addEventListener('scroll', updateProgress, { passive: true });
  updateProgress();
  const revealTargets = document.querySelectorAll('.feature-card,.section-intro,.roadmap-item,.cta-section,.statement-section .eyebrow,.statement-section h2');
  revealTargets.forEach(el => el.classList.add('reveal'));
  if ('IntersectionObserver' in window) {
    const observer = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('is-visible');
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.12 });
    revealTargets.forEach(el => observer.observe(el));
  } else revealTargets.forEach(el => el.classList.add('is-visible'));
})();