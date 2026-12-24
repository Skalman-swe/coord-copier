const app = document.getElementById('app');
const toast = document.getElementById('toast');
let toastTimer;

const formatNames = {
    vec3: 'vec3',
    vec4: 'vec4',
    table: 'Lua table',
    json: 'JSON',
    raw3: 'Raw vec3',
    raw4: 'Raw vec4',
    heading: 'Heading'
};

function number(value) {
    return Number(value).toFixed(2);
}

function updateCoordinates(coords) {
    if (!coords) return;

    document.getElementById('coord-x').textContent = number(coords.x);
    document.getElementById('coord-y').textContent = number(coords.y);
    document.getElementById('coord-z').textContent = number(coords.z);
    document.getElementById('coord-h').textContent = `${number(coords.h)}°`;

    const x = number(coords.x);
    const y = number(coords.y);
    const z = number(coords.z);
    const h = number(coords.h);
    const previews = {
        vec3: `vec3(${x}, ${y}, ${z})`,
        vec4: `vec4(${x}, ${y}, ${z}, ${h})`,
        table: `{ x = ${x}, y = ${y}, z = ${z}, h = ${h} }`,
        json: JSON.stringify({ x: Number(x), y: Number(y), z: Number(z), h: Number(h) }, null, 2),
        raw3: `${x}, ${y}, ${z}`,
        raw4: `${x}, ${y}, ${z}, ${h}`,
        heading: `${h}°`
    };

    Object.entries(previews).forEach(([format, preview]) => {
        document.querySelector(`[data-preview="${format}"]`).textContent = preview;
    });
}

function showToast(message, failed = false) {
    window.clearTimeout(toastTimer);
    toast.textContent = message;
    toast.style.color = failed ? '#ff9a8d' : '';
    toast.classList.add('is-visible');
    toastTimer = window.setTimeout(() => toast.classList.remove('is-visible'), 1600);
}

async function post(endpoint, data = {}) {
    const response = await fetch(`https://${GetParentResourceName()}/${endpoint}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data)
    });
    return response.json();
}

async function closeMenu() {
    try {
        const result = await post('close');
        if (!result.ok) throw new Error('Close request was rejected');
        app.hidden = true;
    } catch (error) {
        app.hidden = false;
        showToast('Could not close menu', true);
        console.error('Coord Copier close failed:', error);
    }
}

document.querySelectorAll('[data-copy]').forEach((button) => {
    button.addEventListener('click', async () => {
        const format = button.dataset.copy;
        try {
            const result = await post('copy', { format });
            if (!result.ok) throw new Error('Copy request was rejected');
            showToast(`${formatNames[format]} copied`);
        } catch (error) {
            showToast('Could not copy coordinates', true);
            console.error('Coord Copier copy failed:', error);
        }
    });
});

document.querySelector('[data-action="close"]').addEventListener('click', closeMenu);

document.querySelector('[data-action="createZone"]').addEventListener('click', async () => {
    try {
        const result = await post('createZone');
        if (!result.ok) showToast('Could not create target zone', true);
    } catch (error) {
        showToast('Could not create target zone', true);
        console.error('Coord Copier zone creation failed:', error);
    }
});

document.querySelector('[data-action="stop"]').addEventListener('click', async () => {
    try {
        const result = await post('stop');
        if (!result.ok) throw new Error('Stop request was rejected');
        app.hidden = true;
    } catch (error) {
        app.hidden = false;
        showToast('Could not stop tracking', true);
        console.error('Coord Copier stop failed:', error);
    }
});

window.addEventListener('keydown', (event) => {
    if (event.key === 'Escape' && !app.hidden) {
        closeMenu();
    }
});

window.addEventListener('message', (event) => {
    const message = event.data;
    if (message.action === 'close') {
        app.hidden = true;
        return;
    }

    if (message.action === 'open') {
        app.hidden = false;
        updateCoordinates(message.coords);
    } else if (message.action === 'update') {
        updateCoordinates(message.coords);
    }
});
