(() => {
  function initSite() {
    const menu = document.querySelector('.menu-toggle');
    const nav = document.querySelector('.nav');
    const header = document.querySelector('.site-header');

    if (menu && nav && header) {
      const closeMenu = () => {
        nav.classList.remove('open');
        nav.style.setProperty('display', 'none', 'important');
        menu.setAttribute('aria-expanded', 'false');
        menu.setAttribute('aria-label', 'Open navigation menu');
        menu.innerHTML = '<span aria-hidden="true">☰</span>';
      };

      const openMenu = () => {
        const headerRect = header.getBoundingClientRect();
        nav.classList.add('open');
        nav.style.setProperty('position', 'fixed', 'important');
        nav.style.setProperty('top', headerRect.bottom + 'px', 'important');
        nav.style.setProperty('left', '0', 'important');
        nav.style.setProperty('right', '0', 'important');
        nav.style.setProperty('width', '100%', 'important');
        nav.style.setProperty('max-height', 'calc(100dvh - ' + headerRect.bottom + 'px)', 'important');
        nav.style.setProperty('overflow-y', 'auto', 'important');
        nav.style.setProperty('z-index', '2147483000', 'important');
        nav.style.setProperty('display', 'flex', 'important');
        nav.style.setProperty('flex-direction', 'column', 'important');
        nav.style.setProperty('align-items', 'stretch', 'important');
        nav.style.setProperty('background', '#ffffff', 'important');
        nav.style.setProperty('padding', '20px 6% 26px', 'important');
        nav.style.setProperty('box-shadow', '0 18px 28px rgba(20,33,58,.16)', 'important');
        nav.style.setProperty('gap', '0', 'important');
        nav.style.setProperty('visibility', 'visible', 'important');
        nav.style.setProperty('opacity', '1', 'important');
        menu.setAttribute('aria-expanded', 'true');
        menu.setAttribute('aria-label', 'Close navigation menu');
        menu.innerHTML = '<span aria-hidden="true">✕</span>';
      };

      menu.addEventListener('click', (event) => {
        event.preventDefault();
        if (nav.classList.contains('open')) closeMenu();
        else openMenu();
      });

      nav.querySelectorAll('a').forEach((link) => link.addEventListener('click', closeMenu));
      document.addEventListener('keydown', (event) => { if (event.key === 'Escape') closeMenu(); });
      window.addEventListener('resize', closeMenu);
      window.addEventListener('scroll', () => { if (nav.classList.contains('open')) closeMenu(); }, {passive:true});
      closeMenu();
    }

    document.querySelectorAll('[data-plan]').forEach((link) => {
      link.addEventListener('click', () => {
        const project = document.querySelector('#project');
        if (!project) return;
        const plan = link.dataset.plan;
        project.value = plan === 'Store' ? 'E-commerce store'
          : plan === 'Business' ? 'Business website' : 'Portfolio website';
      });
    });

    const year = document.querySelector('#year');
    if (year) year.textContent = new Date().getFullYear();

    document.querySelector('#projectForm')?.addEventListener('submit', async (event) => {
      event.preventDefault();
      const form = new FormData(event.currentTarget);
      const brief = 'WEBSITE PROJECT ENQUIRY\n\nName: ' + form.get('name')
        + '\nWebsite type: ' + form.get('project')
        + '\nBudget: ' + form.get('budget')
        + '\nProject details: ' + (form.get('details') || 'Not specified')
        + '\n\nHello Aadi, I would like to discuss this website project. Please let me know the next steps.';
      const note = document.querySelector('#formNote');
      try {
        await navigator.clipboard.writeText(brief);
        if (note) note.textContent = 'Enquiry copied. Paste it into your WhatsApp or email message to send it.';
      } catch (error) {
        if (note) note.textContent = 'Please copy your details manually and send them through your preferred contact method.';
      }
    });

    const typeSearch = document.querySelector('#typeSearch');
    const typeGrid = document.querySelector('#typeGrid');
    const typeCount = document.querySelector('#typeCount');
    if (typeSearch && typeGrid) {
      const items = [...typeGrid.querySelectorAll('.type-item')];
      typeSearch.addEventListener('input', () => {
        const query = typeSearch.value.trim().toLowerCase();
        let shown = 0;
        items.forEach((item) => {
          const matches = item.textContent.toLowerCase().includes(query);
          item.hidden = !matches;
          if (matches) shown++;
        });
        if (typeCount) typeCount.textContent = query
          ? 'Showing ' + shown + ' of ' + items.length + ' website types'
          : 'Showing all ' + items.length + ' website types';
      });
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initSite, { once: true });
  } else {
    initSite();
  }
})();