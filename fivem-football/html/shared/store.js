window.SoccerStore = (() => {
  const subscribers = new Set();
  let state = {
    organizerVisible: false,
    playerVisible: false,
    match: {
      id: null,
      state: 'IDLE',
      stadiumName: '—',
      score: { A: 0, B: 0 },
      timeline: [],
      ready: {}
    },
    players: []
  };

  const getState = () => state;

  const setState = (partial) => {
    state = { ...state, ...partial };
    subscribers.forEach((fn) => fn(state));
  };

  const updateMatch = (partial) => {
    state = {
      ...state,
      match: {
        ...state.match,
        ...partial
      }
    };
    subscribers.forEach((fn) => fn(state));
  };

  const subscribe = (fn) => {
    subscribers.add(fn);
    return () => subscribers.delete(fn);
  };

  return {
    getState,
    setState,
    updateMatch,
    subscribe
  };
})();
