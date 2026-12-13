// A path is a list of choices, not a mutable copy of the script. Replaying
// that path reconstructs exactly which facts should exist in the world.
export interface Passage {
  readonly title: string;
  readonly text: string;
  readonly shot: string;
  readonly reveal?: string;
  readonly choices: readonly (readonly [caption: string, next: string])[];
}
export interface Book {
  readonly id: string;
  readonly title: string;
  readonly start: string;
  readonly notices?: Readonly<Record<string, string>>;
  readonly pages: Readonly<Record<string, Passage>>;
}
export class Reading {
  readonly book: Book;
  private readonly path: number[] = [];
  private current: string;
  readonly facts = new Set<string>();
  constructor(book: Book, history: readonly number[] = []) {
    this.book = book;
    this.current = book.start;
    this.visit(book.start);
    for (const index of history) if (!this.choose(index)) break;
  }
  get page() {
    return this.book.pages[this.current];
  }
  get history(): readonly number[] {
    return this.path;
  }
  private visit(key: string) {
    this.current = key;
    if (this.page.reveal) this.facts.add(this.page.reveal);
  }
  choose(index: number) {
    if (!Number.isInteger(index)) return false;
    const option = this.page.choices[index];
    if (!option || !this.book.pages[option[1]]) return false;
    this.path.push(index);
    this.visit(option[1]);
    return true;
  }
}
