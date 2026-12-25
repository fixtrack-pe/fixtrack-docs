// Paged.js does not repeat the header row when a table continues on the next page.
// This handler copies <colgroup> and <thead> into each continuation, before Paged.js
// measures the page, so the extra row is counted in the page height.
class RepeatTableHeaders extends Paged.Handler {
  constructor(chunker, polisher, caller) {
    super(chunker, polisher, caller);
    this.split = [];
  }

  afterPageLayout(pageElement, page, breakToken, chunker) {
    this.source = chunker.source;
    this.split = [];
    let node = breakToken && breakToken.node;
    while (node) {
      if (node.nodeName === 'TABLE') this.split.push(node.dataset.ref);
      node = node.parentNode;
    }
  }

  layout(rendered) {
    for (const ref of this.split) {
      const table = rendered.querySelector(`table[data-ref="${ref}"]`);
      if (!table || table.dataset.repeated) continue;
      const original = this.source.querySelector(`table[data-ref="${ref}"]`);
      const head = original && original.querySelector('thead');
      if (!head || table.querySelector('thead')) continue;
      table.prepend(head.cloneNode(true));
      const cols = original.querySelector('colgroup');
      if (cols) table.prepend(cols.cloneNode(true));
      table.dataset.repeated = 'true';
    }
  }
}
Paged.registerHandlers(RepeatTableHeaders);
