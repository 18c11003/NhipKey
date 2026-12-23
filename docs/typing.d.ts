// SPDX-License-Identifier: GPL-3.0-only
/** Convert a complete string of raw keystrokes without retaining history. */
declare function compose(text: string, options?: compose.Options): compose.Result;

declare namespace compose {
  interface Options {
    /** Use VNI instead of Telex. Defaults to false. */
    vni?: boolean;
    /** Respect common English words and identifiers. Defaults to true. */
    smart?: boolean;
    /** Place the tone on the second vowel of final oa, oe and uy. */
    modern?: boolean;
  }
  interface Result {
    result: string;
    /** Number of words changed, not characters. */
    count: number;
  }
  function compose(text: string, options?: Options): Result;
  function bindPreview(input: HTMLInputElement | HTMLTextAreaElement, output: HTMLElement,
                       options?: Options): () => void;
}

export = compose;
export as namespace NhipKey;
