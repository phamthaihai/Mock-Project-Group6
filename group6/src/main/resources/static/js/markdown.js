/* Small, safe Markdown renderer for lesson text (used by learn.html).

     renderMarkdown('## Title\n\n- one\n- two')  ->  '<h4 class="md-h">Title</h4><ul><li>one</li><li>two</li></ul>'

   Safety: every piece of text is HTML-escaped BEFORE any markdown is applied, and only the tags this file writes itself can appear in the
   output, so lesson text can never inject HTML or script. Links and images only accept http(s), mailto and same-site addresses.

   Supported: # headings, paragraphs (a single line break stays a line break), - * + and 1. lists (nested, with [ ] / [x] task items),
   **bold**, *italic* / _italic_, ~~strike~~, `code`, ``` fenced code ```, > quotes, --- rules, | pipe | tables |, [links](url), ![images](url), bare URLs. */
const renderMarkdown = (() => {
  const escHtml = s => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#39;');
  const safeUrl = u => (/^(https?:\/\/|mailto:|#|\/|\.\.?\/|[\w.-]+\.html)/i.test(u) ? u : null); // u is already escaped; javascript: and data: never match

  const emph = s => s
    .replace(/\*\*([^\s*](?:[^*]*?[^\s*])?)\*\*/g, '<strong>$1</strong>')
    .replace(/__([^\s_](?:[^_]*?[^\s_])?)__/g, '<strong>$1</strong>')
    .replace(/(^|[^*\w])\*([^\s*](?:[^*]*?[^\s*])?)\*(?![*\w])/g, '$1<em>$2</em>')
    .replace(/(^|[\s(])_([^\s_](?:[^_]*?[^\s_])?)_(?=$|[\s).,;:!?])/g, '$1<em>$2</em>')
    .replace(/~~([^\s~](?:[^~]*?[^\s~])?)~~/g, '<del>$1</del>');

  /** one run of text: escape first, then links/emphasis; finished tags are parked in `st` so later rules cannot touch them */
  function inline(raw) {
    const st = [];
    const keep = html => '\u0001' + (st.push(html) - 1) + '\u0001';
    let s = String(raw).replace(/`([^`\n]+)`/g, (_, c) => keep('<code>' + escHtml(c) + '</code>'));
    s = escHtml(s);
    s = s.replace(/!\[([^\]]*)\]\(([^)\s]+)\)/g, (m, alt, url) => {
      const u = safeUrl(url);
      return u && /^(https?:|\/|\.)/i.test(u) ? keep('<img class="md-img" src="' + u + '" alt="' + alt + '" loading="lazy" referrerpolicy="no-referrer">') : m;
    });
    s = s.replace(/\[([^\]]+)\]\(([^)\s]+)(?:\s+&quot;[^&]*?&quot;)?\)/g, (m, text, url) => {
      const u = safeUrl(url);
      return u ? keep('<a href="' + u + '" target="_blank" rel="noopener noreferrer">' + emph(text) + '</a>') : m;
    });
    s = s.replace(/(^|[\s(])(https?:\/\/[^\s<]*[^\s<.,;:!?)\]])/g, (m, pre, url) => pre + keep('<a href="' + url + '" target="_blank" rel="noopener noreferrer">' + url + '</a>'));
    s = emph(s).replace(/\n/g, '<br>');
    return s.replace(/\u0001(\d+)\u0001/g, (_, i) => st[+i]);
  }

  const FENCE = /^\s*(```|~~~)\s*([\w+#.-]*)\s*$/;
  const HEAD = /^\s{0,3}(#{1,6})\s+(.*?)\s*#*\s*$/;
  const HR = /^\s{0,3}([-*_])(\s*\1){2,}\s*$/;
  const LI = /^(\s*)([-*+]|\d+[.)])\s+(.*)$/;
  const QUOTE = /^\s{0,3}>\s?(.*)$/;
  const isSep = l => l != null && l.includes('|') && l.includes('-') && /^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*$/.test(l);
  const cells = l => l.trim().replace(/^\|/, '').replace(/\|$/, '').split('|').map(c => c.trim());

  /** Lesson text that lost its line breaks somewhere on the way (e.g. "## Objectives - one - two ## Key notes - three ## Practice Do this")
   *  gets them back before rendering. Text that still has its line breaks is returned untouched. */
  const HEADINGS = 'Objectives|Key notes|Key takeaways|Takeaways|Practice|Example|Examples|Summary|Recap|Overview|Exercise|Resources|Common mistakes|Best practices';
  function restore(text) {
    let s = String(text == null ? '' : text).replace(/\r\n?/g, '\n');
    if (s.includes('\n') || !/(^|\s)#{1,6}\s+\S/.test(s)) return s;
    return s
      .replace(new RegExp('\\s*(#{1,6})\\s+(' + HEADINGS + ')(?![\\w])\\s*', 'gi'), '\n\n$1 $2\n\n')
      .replace(/\s+-\s+(?=\S)/g, '\n- ')
      .trim();
  }

  function render(src, repaired) {
    if (!repaired) src = restore(src);
    const lines = String(src == null ? '' : src).replace(/\r\n?/g, '\n').replace(/\t/g, '    ').split('\n');
    const n = lines.length, out = [];
    const blockStart = (j) => FENCE.test(lines[j]) || HEAD.test(lines[j]) || HR.test(lines[j]) || QUOTE.test(lines[j]) || LI.test(lines[j]) || (lines[j].includes('|') && isSep(lines[j + 1]));
    let i = 0;
    while (i < n) {
      const line = lines[i];
      if (!line.trim()) { i++; continue; }

      let m = FENCE.exec(line);
      if (m) { // fenced code block: everything up to the closing fence, untouched
        const body = [];
        for (i++; i < n && !new RegExp('^\\s*' + m[1] + '\\s*$').test(lines[i]); i++) body.push(lines[i]);
        i++;
        out.push('<div class="code-wrap md-code">' + (m[2] ? '<span class="code-lang">' + escHtml(m[2]) + '</span>' : '') + '<pre class="code-block"><code>' + escHtml(body.join('\n')) + '</code></pre></div>');
        continue;
      }

      m = HEAD.exec(line);
      if (m) {
        const level = m[1].length <= 2 ? 4 : m[1].length === 3 ? 5 : 6;
        out.push('<h' + level + ' class="md-h">' + inline(m[2]) + '</h' + level + '>');
        i++;
        continue;
      }

      if (HR.test(line)) { out.push('<hr class="md-hr">'); i++; continue; }

      if (line.includes('|') && isSep(lines[i + 1])) { // pipe table
        const head = cells(line), al = cells(lines[i + 1]).map(c => (/^:-+:$/.test(c) ? 'ta-c' : /-:$/.test(c) ? 'ta-r' : ''));
        const rows = [];
        for (i += 2; i < n && lines[i].trim() && lines[i].includes('|'); i++) rows.push(cells(lines[i]));
        const td = (tag, c, k) => '<' + tag + (al[k] ? ' class="' + al[k] + '"' : '') + '>' + inline(c) + '</' + tag + '>';
        out.push('<div class="md-table"><table><thead><tr>' + head.map((c, k) => td('th', c, k)).join('') + '</tr></thead><tbody>'
          + rows.map(r => '<tr>' + head.map((_, k) => td('td', r[k] || '', k)).join('') + '</tr>').join('') + '</tbody></table></div>');
        continue;
      }

      if (QUOTE.test(line)) {
        const inner = [];
        for (; i < n && QUOTE.test(lines[i]); i++) inner.push(QUOTE.exec(lines[i])[1]);
        out.push('<blockquote>' + render(inner.join('\n'), true) + '</blockquote>');
        continue;
      }

      if (LI.test(line)) { // list, with nesting by indentation
        const items = [];
        while (i < n) {
          const li = LI.exec(lines[i]);
          if (li) { items.push({ indent: li[1].length, ordered: /\d/.test(li[2]), text: li[3] }); i++; continue; }
          if (!lines[i].trim() && i + 1 < n && LI.test(lines[i + 1])) { i++; continue; } // a blank line between items does not end the list
          if (/^\s+\S/.test(lines[i]) && !blockStart(i)) { items[items.length - 1].text += '\n' + lines[i].trim(); i++; continue; } // wrapped continuation of the item
          break;
        }
        let html = '';
        const stack = [];
        const text = t => inline(t.replace(/^\[ \]\s+/, '\u2610 ').replace(/^\[[xX]\]\s+/, '\u2611 '));
        for (const it of items) {
          const tag = it.ordered ? 'ol' : 'ul';
          if (!stack.length) { html += '<' + tag + '><li>' + text(it.text); stack.push({ indent: it.indent, tag }); continue; }
          if (it.indent > stack[stack.length - 1].indent) { html += '<' + tag + '><li>' + text(it.text); stack.push({ indent: it.indent, tag }); continue; }
          while (stack.length > 1 && it.indent < stack[stack.length - 1].indent) html += '</li></' + stack.pop().tag + '>';
          const top = stack[stack.length - 1];
          if (top.tag !== tag) { html += '</li></' + top.tag + '><' + tag + '><li>'; top.tag = tag; } else html += '</li><li>';
          html += text(it.text);
        }
        while (stack.length) html += '</li></' + stack.pop().tag + '>';
        out.push(html);
        continue;
      }

      const para = [line.trim()]; // paragraph: runs until a blank line or the start of another block
      for (i++; i < n && lines[i].trim() && !blockStart(i); i++) para.push(lines[i].trim());
      out.push('<p>' + inline(para.join('\n')) + '</p>');
    }
    return out.join('');
  }
  return render;
})();
