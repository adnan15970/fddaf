const store = window.SoccerStore;

const getRoot = () => document.querySelector('[data-view="player"]');

const post = (endpoint, payload = {}) =>
  fetch(`https://${GetParentResourceName()}/${endpoint}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload)
  });

const setActiveScreen = (screen) => {
  const root = getRoot();
  if (!root) return;
  root.querySelectorAll('[data-screen]').forEach((panel) => {
    panel.classList.toggle('active', panel.dataset.screen === screen);
  });
};

const render = (state) => {
  const root = getRoot();
  if (!root) return;
  root.classList.toggle('hidden', !state.playerVisible);

  const matchInfo = root.querySelector('[data-bind="matchInfo"]');
  const readyTimer = root.querySelector('[data-bind="readyTimer"]');
  const hudScore = root.querySelector('[data-bind="hudScore"]');
  const hudTime = root.querySelector('[data-bind="hudTime"]');
  const hudStadium = root.querySelector('[data-bind="hudStadium"]');
  const hudEvent = root.querySelector('[data-bind="hudEvent"]');
  const postScore = root.querySelector('[data-bind="postScore"]');
  const postTimeline = root.querySelector('[data-bind="postTimeline"]');

  if (matchInfo) matchInfo.textContent = state.match.summary || 'Match setup';
  if (readyTimer) readyTimer.textContent = state.match.readyTimer || '00:00';

  if (hudScore) hudScore.textContent = `${state.match.score.A} - ${state.match.score.B}`;
  if (hudTime) hudTime.textContent = state.match.remaining || '00:00';
  if (hudStadium) hudStadium.textContent = state.match.stadiumName || 'Stadium';
  if (hudEvent) hudEvent.textContent = state.match.lastEvent || 'No events';

  if (postScore) postScore.textContent = state.match.postScore || 'Final Score';
  if (postTimeline) {
    postTimeline.innerHTML = '';
    (state.match.timeline || []).forEach((item) => {
      const row = document.createElement('div');
      row.textContent = `${item.minute}' ${item.player} (${item.team})`;
      postTimeline.appendChild(row);
    });
  }

  if (state.match.screen) setActiveScreen(state.match.screen);
};

store.subscribe(render);

const setupSelections = () => {
  const root = getRoot();
  if (!root) return;

  root.querySelectorAll('[data-field="role"] button').forEach((btn) => {
    btn.addEventListener('click', () => {
      root.querySelectorAll('[data-field="role"] button').forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');
      post('player/updateSelection', { role: btn.dataset.value });
    });
  });

  root.querySelectorAll('[data-field="kit"] button').forEach((btn) => {
    btn.addEventListener('click', () => {
      root.querySelectorAll('[data-field="kit"] button').forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');
      post('player/updateSelection', { kit: btn.dataset.value });
    });
  });

  const numberInput = root.querySelector('[data-field="number"]');
  numberInput?.addEventListener('change', () => {
    post('player/updateSelection', { number: Number(numberInput.value || 0) });
  });
};

const setupActions = () => {
  const root = getRoot();
  root?.addEventListener('click', (event) => {
    const action = event.target?.dataset?.action;
    if (!action) return;

    if (action === 'player-ready') post('player/ready');
    if (action === 'leave-match') post('player/leave');
    if (action === 'request-sub') post('player/requestSub');
    if (action === 'close-player') post('player/close');
  });
};

const bindMessage = () => {
  window.addEventListener('message', (event) => {
    const data = event.data;
    if (!data || !data.type) return;

    if (data.type === 'player:visible') {
      store.setState({ playerVisible: data.visible });
    }

    if (data.type === 'player:state') {
      store.updateMatch(data.payload);
    }

    if (data.type === 'toast') {
      window.SoccerToast?.show(data.message, data.tone);
    }
  });
};

const waitForRoot = setInterval(() => {
  if (!getRoot()) return;
  clearInterval(waitForRoot);
  setupSelections();
  setupActions();
  bindMessage();
}, 50);
