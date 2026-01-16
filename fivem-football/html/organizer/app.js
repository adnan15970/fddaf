const store = window.SoccerStore;

const getRoot = () => document.querySelector('[data-view="organizer"]');
const stadiumSelect = () => getRoot()?.querySelector('[data-field="stadium"]');
const matchStateEl = () => getRoot()?.querySelector('[data-bind="matchState"]');
const stadiumNameEl = () => getRoot()?.querySelector('[data-bind="stadiumName"]');
const scoreLineEl = () => getRoot()?.querySelector('[data-bind="scoreLine"]');
const readyListEl = () => getRoot()?.querySelector('[data-bind="readyList"]');
const timelineEl = () => getRoot()?.querySelector('[data-bind="timeline"]');
const playerListEl = () => getRoot()?.querySelector('[data-bind="playerList"]');
const teamAEl = () => getRoot()?.querySelector('[data-bind="teamA"]');
const teamBEl = () => getRoot()?.querySelector('[data-bind="teamB"]');

const post = (endpoint, payload = {}) =>
  fetch(`https://${GetParentResourceName()}/${endpoint}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload)
  });

const render = (state) => {
  const root = getRoot();
  if (!root) return;
  root.classList.toggle('hidden', !state.organizerVisible);

  if (matchStateEl()) matchStateEl().textContent = state.match.state;
  if (stadiumNameEl()) stadiumNameEl().textContent = state.match.stadiumName;
  if (scoreLineEl()) scoreLineEl().textContent = `${state.match.score.A} - ${state.match.score.B}`;

  if (readyListEl()) {
    readyListEl().innerHTML = '';
    Object.entries(state.match.ready || {}).forEach(([name, ready]) => {
      const row = document.createElement('div');
      row.className = 'player-chip';
      row.textContent = `${name} - ${ready ? 'Ready' : 'Waiting'}`;
      readyListEl().appendChild(row);
    });
  }

  if (timelineEl()) {
    timelineEl().innerHTML = '';
    state.match.timeline.forEach((item) => {
      const entry = document.createElement('div');
      entry.className = 'player-chip';
      entry.textContent = `${item.minute}' ${item.player} (${item.team})`;
      timelineEl().appendChild(entry);
    });
  }

  if (playerListEl()) {
    playerListEl().innerHTML = '';
    state.players.forEach((player) => {
      const item = document.createElement('div');
      item.className = 'player-chip';
      item.textContent = player.name;
      item.dataset.userId = player.userId;
      item.addEventListener('click', () => {
        item.classList.toggle('selected');
      });
      playerListEl().appendChild(item);
    });
  }
};

store.subscribe(render);

const setupTabs = () => {
  const root = getRoot();
  const tabs = root?.querySelectorAll('.tab');
  if (!tabs) return;
  tabs.forEach((tab) => {
    tab.addEventListener('click', () => {
      const target = tab.dataset.tab;
      root?.querySelectorAll('.tab').forEach((el) => el.classList.remove('active'));
      root?.querySelectorAll('.tab-panel').forEach((panel) => {
        panel.classList.toggle('active', panel.dataset.panel === target);
      });
      tab.classList.add('active');
    });
  });
};

const setupActions = () => {
  const root = getRoot();
  root?.addEventListener('click', (event) => {
    const action = event.target?.dataset?.action;
    if (!action) return;

    if (action === 'close-organizer') {
      post('organizer/close');
    }

    if (action === 'create-match') {
      if (!root) return;
      const payload = {
        stadiumId: stadiumSelect()?.value,
        duration: Number(root.querySelector('[data-field="duration"]').value || 0),
        goalLimit: Number(root.querySelector('[data-field="goalLimit"]').value || 0),
        maxPlayers: Number(root.querySelector('[data-field="maxPlayers"]').value || 0),
        goldenGoal: root.querySelector('[data-field="goldenGoal"]').checked,
        kitLocked: root.querySelector('[data-field="kitLocked"]').checked,
        selectedPlayers: Array.from(root.querySelectorAll('.player-chip.selected')).map(
          (item) => Number(item.dataset.userId)
        )
      };
      post('organizer/createMatch', payload);
    }

    if (action === 'start-ready') post('organizer/startReady');
    if (action === 'start-match') post('organizer/startMatch');
    if (action === 'pause-match') post('organizer/pauseMatch');
    if (action === 'resume-match') post('organizer/resumeMatch');
    if (action === 'reset-ball') post('organizer/resetBall');
    if (action === 'end-match') post('organizer/endMatch');
    if (action === 'shuffle') post('organizer/shuffleTeams');
    if (action === 'swap') post('organizer/swapTeams');
  });
};

const bindMessage = () => {
  window.addEventListener('message', (event) => {
    const data = event.data;
    if (!data || !data.type) return;

    if (data.type === 'organizer:visible') {
      store.setState({ organizerVisible: data.visible });
    }

    if (data.type === 'organizer:state') {
      store.updateMatch(data.payload);
    }

    if (data.type === 'organizer:players') {
      store.setState({ players: data.players || [] });
      const select = stadiumSelect();
      if (select && data.stadiums) {
        select.innerHTML = '<option value="">Select stadium</option>';
        data.stadiums.forEach((stadium) => {
          const option = document.createElement('option');
          option.value = stadium.id;
          option.textContent = stadium.name;
          select.appendChild(option);
        });
      }
    }

    if (data.type === 'toast') {
      window.SoccerToast?.show(data.message, data.tone);
    }
  });
};

const waitForRoot = setInterval(() => {
  if (!getRoot()) return;
  clearInterval(waitForRoot);
  setupTabs();
  setupActions();
  bindMessage();
}, 50);
