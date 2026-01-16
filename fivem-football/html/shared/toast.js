window.SoccerToast = (() => {
  let container;

  const ensure = () => {
    if (container) return;
    container = document.createElement('div');
    container.className = 'toast-container';
    document.body.appendChild(container);
  };

  const show = (message, tone = 'info') => {
    ensure();
    const toast = document.createElement('div');
    toast.className = `toast toast--${tone}`;
    toast.textContent = message;
    container.appendChild(toast);

    setTimeout(() => {
      toast.classList.add('hide');
      setTimeout(() => toast.remove(), 300);
    }, 2400);
  };

  return { show };
})();
