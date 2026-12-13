export const el = (id: string) => document.getElementById(id)!;
export const click = (id: string, fn: () => void) => {
  el(id).onclick = fn;
};

function button(action?: () => void) {
  const item = document.createElement('button');
  if (action) item.onclick = action;
  else item.disabled = true;
  return item;
}

export function entry(label: string, detail: string, action: () => void) {
  const item = button(action);
  for (const text of [label, detail]) {
    const span = document.createElement('span');
    span.textContent = text;
    item.append(span);
  }
  return item;
}

export function logRow(label: string, detail: string, action?: () => void) {
  const item = button(action);
  const title = document.createElement('b');
  title.textContent = label;
  item.append(title, detail);
  return item;
}
