(() => {
  function initSite() {
    const menu = document.querySelector('.menu-toggle');
    const nav = document.querySelector('.nav');
    const mobileMenu = document.querySelector('#mobile-menu-toggle');

    if (menu && nav) {
      const closeMenu = () => {
        if (mobileMenu) mobileMenu.checked = false;
        nav.classList.remove('open');
        menu.setAttribute('aria-expanded', 'false');
        menu.setAttribute('aria-label', 'Open menu');
        menu.innerHTML = '<span aria-hidden="true">☰</span>';
      };

      menu.addEventListener('click', (event) => {
        event.preventDefault();
        const isOpen = nav.classList.toggle('open');
        menu.setAttribute('aria-expanded', String(isOpen));
        menu.setAttribute('aria-label', isOpen ? 'Close menu' : 'Open menu');
        menu.innerHTML = isOpen
          ? '<span aria-hidden="true">✕</span>'
          : '<span aria-hidden="true">☰</span>';
      });

      nav.querySelectorAll('a').forEach((link) => {
        link.addEventListener('click', closeMenu);
      });

      document.addEventListener('keydown', (event) => {
        if (event.key === 'Escape') closeMenu();
      });

      window.addEventListener('resize', () => {
        if (window.innerWidth > 680) closeMenu();
      });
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