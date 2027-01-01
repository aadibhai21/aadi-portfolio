(() => {
  function initSite() {
    // Mobile navigation uses native <details>/<summary>; no JS toggle needed.
    const mobileNavigation = document.querySelector('.mobile-navigation');
    if (mobileNavigation) {
      const syncNavigationMode = () => {
        mobileNavigation.open = window.innerWidth > 680;
      };
      syncNavigationMode();
      mobileNavigation.querySelectorAll('.nav a').forEach((link) => {
        link.addEventListener('click', () => {
          if (window.innerWidth <= 680) mobileNavigation.open = false;
        });
      });
      window.addEventListener('resize', syncNavigationMode);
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

    document.querySelector('#projectForm')?.addEventListener('submit', (event) => {
      event.preventDefault();
      const formEl = event.currentTarget;
      if (!formEl.reportValidity()) return;
      const form = new FormData(formEl);
      const get = (key) => (form.get(key) || 'Not provided').toString().trim() || 'Not provided';
      const brief = 'NEW WEBSITE PROJECT ENQUIRY — AADI DIGITAL STUDIO\\n\\n'
        + 'CLIENT DETAILS\\n'
        + 'Name: ' + get('name') + '\\n'
        + 'Business / Brand: ' + get('business') + '\\n'
        + 'WhatsApp / Phone: ' + get('phone') + '\\n'
        + 'Email: ' + get('email') + '\\n'
        + 'Location: ' + get('location') + '\\n\\n'
        + 'PROJECT REQUIREMENTS\\n'
        + 'Website type: ' + get('project') + '\\n'
        + 'Budget: ' + get('budget') + '\\n'
        + 'Required timeline: ' + get('timeline') + '\\n\\n'
        + 'PROJECT DETAILS\\n' + get('details') + '\\n\\n'
        + 'Please review my requirements and share the estimated cost, timeline and next steps.';
      const note = document.querySelector('#formNote');
      if (note) note.textContent = 'Opening WhatsApp with your complete enquiry… Review the message and tap Send.';
      window.location.href = 'https://wa.me/919288271042?text=' + encodeURIComponent(brief);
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