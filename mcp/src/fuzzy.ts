/** Rank `needle` against a primary name and a secondary text. 0 means no match. A query of several words matches only where every word does. */
export function scoreMatch(hayName: string, hayDesc: string, needle: string): number {
    const words = needle.trim().split(/\s+/).filter(Boolean);
    if (words.length <= 1) return scoreWord(hayName, hayDesc, needle.trim());
    let total = 0;
    for (const word of words) {
        const s = scoreWord(hayName, hayDesc, word);
        if (s === 0) return 0;
        total += s;
    }
    return total;
}

function scoreWord(hayName: string, hayDesc: string, needle: string): number {
    const n = needle.toLowerCase();
    const nm = hayName.toLowerCase();
    const dd = hayDesc.toLowerCase();
    let s = 0;
    if (nm === n) s += 1000;
    if (nm.startsWith(n)) s += 200;
    const idxName = nm.indexOf(n);
    if (idxName >= 0) s += 100 - Math.min(idxName, 99);
    const idxDesc = dd.indexOf(n);
    if (idxDesc >= 0) s += 20 - Math.min(Math.floor(idxDesc / 10), 19);
    // Subsequence fallback for truly fuzzy hits.
    if (s === 0) {
        let i = 0;
        for (const ch of nm) { if (ch === n[i]) i++; if (i === n.length) break; }
        if (i === n.length) s = 5;
    }
    return s;
}
