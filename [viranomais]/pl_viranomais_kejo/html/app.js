const app = document.getElementById('app');
const taskList = document.getElementById('taskList');
const dutyToggle = document.getElementById('dutyToggle');
const closeBtn = document.getElementById('closeBtn');
const unitMeta = document.getElementById('unitMeta');
const playerName = document.getElementById('playerName');
const jobLabel = document.getElementById('jobLabel');
const dutyState = document.getElementById('dutyState');
const maakuntaSelect = document.getElementById('maakunta');

let state = {
  data: {},
  tasks: []
};

function post(action, payload = {}) {
  fetch(`https://${GetParentResourceName()}/${action}` , {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8'
    },
    body: JSON.stringify(payload)
  });
}

function render() {
  const info = state.data || {};
  app.classList.toggle('hidden', !info || !info.job);

  unitMeta.textContent = `${info.jobLabel || info.job || ''} | ${info.maakunta || ''}`;
  playerName.textContent = info.playerName || '-';
  jobLabel.textContent = info.jobLabel || info.job || '-';
  dutyState.textContent = info.duty ? 'Työssä' : 'Vapaalla';
  dutyToggle.textContent = info.duty ? 'Lopeta työvuoro' : 'Aloita työvuoro';

  maakuntaSelect.innerHTML = '';
  (info.maakunnat || []).forEach(entry => {
    const opt = document.createElement('option');
    opt.value = entry.key;
    opt.textContent = entry.label;
    if (entry.key === info.maakunta) {
      opt.selected = true;
    }
    maakuntaSelect.appendChild(opt);
  });

  taskList.innerHTML = '';
  if (!state.tasks || state.tasks.length === 0) {
    const empty = document.createElement('div');
    empty.className = 'task';
    empty.textContent = 'Ei aktiivisia tehtäviä.';
    taskList.appendChild(empty);
    return;
  }

  state.tasks.forEach(task => {
    const card = document.createElement('div');
    card.className = 'task';

    const header = document.createElement('div');
    header.className = 'task-header';

    const title = document.createElement('div');
    title.className = 'task-title';
    title.textContent = task.title;

    const status = document.createElement('span');
    status.className = `tag ${task.status}`;
    status.textContent = task.status;

    header.appendChild(title);
    header.appendChild(status);

    const meta = document.createElement('div');
    meta.className = 'task-meta';
    meta.textContent = `${task.agencyLabel || task.agency} • ${task.maakuntaLabel || task.maakunta} • Prioriteetti ${task.priority}`;

    const desc = document.createElement('div');
    desc.textContent = task.description;

    const actions = document.createElement('div');
    actions.className = 'task-actions';

    const playerId = info.playerId;
    if (task.status === 'open') {
      const claim = document.createElement('button');
      claim.className = 'btn btn-small btn-warning';
      claim.textContent = 'Ota tehtävä';
      claim.onclick = () => post('claimTask', { taskId: task.id });
      actions.appendChild(claim);
    }

    if (task.status === 'claimed' && task.claimedBy === playerId) {
      const complete = document.createElement('button');
      complete.className = 'btn btn-small btn-success';
      complete.textContent = 'Merkitse valmiiksi';
      complete.onclick = () => post('completeTask', { taskId: task.id });
      actions.appendChild(complete);

      const cancel = document.createElement('button');
      cancel.className = 'btn btn-small btn-danger';
      cancel.textContent = 'Peruuta';
      cancel.onclick = () => post('cancelTask', { taskId: task.id });
      actions.appendChild(cancel);
    }

    card.appendChild(header);
    card.appendChild(meta);
    card.appendChild(desc);
    card.appendChild(actions);

    taskList.appendChild(card);
  });
}

window.addEventListener('message', (event) => {
  const data = event.data;
  if (!data) return;

  if (data.type === 'open') {
    state = { data: data.data, tasks: data.tasks };
    app.classList.remove('hidden');
    render();
  }

  if (data.type === 'close') {
    app.classList.add('hidden');
  }

  if (data.type === 'update') {
    state = { data: data.data, tasks: data.tasks };
    render();
  }
});

closeBtn.addEventListener('click', () => post('close'));

dutyToggle.addEventListener('click', () => post('toggleDuty'));

maakuntaSelect.addEventListener('change', (event) => {
  post('setMaakunta', { maakunta: event.target.value });
});

render();
