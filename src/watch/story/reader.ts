import { Reading, type Book } from './book.ts';

interface Stage {
  show: (shot: string) => void;
  apply: (facts: ReadonlySet<string>) => void;
  leave: () => void;
}

// Storage is optional. Only the ordered choices survive a reload. A new
// edition can change the book ID to avoid interpreting an old path.
export function reader(book: Book, stage: Stage) {
  const key = 'hourvale/' + book.id;
  let saved: number[] = [];
  try {
    const data = JSON.parse(localStorage.getItem(key) ?? '[]');
    if (Array.isArray(data)) saved = data;
  } catch {
    /* Private browsing may block storage. */
  }
  let reading = new Reading(book, saved);
  const panel = document.getElementById('reading')!;
  const button = document.getElementById('begin')!;
  const options = document.getElementById('choices')!;
  function apply() {
    button.textContent = (reading.history.length ? '✦  ' : '✧  ') + book.title;
    stage.apply(reading.facts);
  }
  function close() {
    panel.hidden = true;
    document.body.removeAttribute('data-reading');
    stage.leave();
    button.focus({ preventScroll: true });
  }
  function render() {
    const { page } = reading;
    panel.hidden = false;
    document.body.dataset.reading = '';
    stage.show(page.shot);
    document.getElementById('edition')!.textContent = book.title;
    document.getElementById('headline')!.textContent = page.title;
    document.getElementById('passage')!.textContent = page.text;
    options.replaceChildren();
    function link(title: string, action: () => void) {
      const b = document.createElement('button');
      b.textContent = title;
      b.onclick = action;
      options.append(b);
    }
    function save() {
      try {
        localStorage.setItem(key, JSON.stringify(reading.history));
      } catch {}
      apply();
      render();
    }
    page.choices.forEach(([title], i) =>
      link(title, () => {
        reading.choose(i);
        save();
      }),
    );
    if (!page.choices.length) {
      link('Return to the watch', close);
      link('Read again', () => {
        reading = new Reading(book);
        save();
      });
    }
    panel.scrollTop = 0;
    panel.focus({ preventScroll: true });
  }
  button.onclick = render;
  document.getElementById('bookmark')!.onclick = close;
  apply();
  return {
    render,
    close,
    get active() {
      return !panel.hidden;
    },
  };
}
