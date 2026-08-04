/*
 * ScreenMetrics.ets
 * Reads the real watch display via @ohos.display and derives vp-based layout
 * values so UI stays INSIDE a circular face. The largest square that fits in a
 * circle of diameter D has side D / sqrt(2) (~0.707 D); content is inset to
 * that inscribed square and the preview is sized as a fraction of the screen.
 */
import { display } from '@kit.ArkUI';

export interface ScreenMetrics {
  isRound: boolean;
  widthVp: number;      // display width in vp
  heightVp: number;     // display height in vp
  diameterVp: number;   // min(w, h) — the circle diameter on a round face
  safeInset: number;    // horizontal content padding (vp) to stay in the chord
  previewSize: number;  // preview-face diameter (vp)
}

/** Conservative rectangular default used before the display is read. */
export function defaultMetrics(): ScreenMetrics {
  return {
    isRound: false,
    widthVp: 233,
    heightVp: 233,
    diameterVp: 233,
    safeInset: 16,
    previewSize: 116
  };
}

/** Read the current display and compute layout metrics in vp. */
export function readScreenMetrics(): ScreenMetrics {
  let widthVp = 233;
  let heightVp = 233;
  let isRound = false;

  try {
    const d: display.Display = display.getDefaultDisplaySync();
    const density: number = d.densityPixels > 0 ? d.densityPixels : 1;
    widthVp = d.width / density;
    heightVp = d.height / density;
    if (d.screenShape !== undefined) {
      isRound = d.screenShape === display.ScreenShape.ROUND;
    } else {
      // screenShape unsupported: square bounds almost always means a round face.
      isRound = Math.abs(d.width - d.height) < 2;
    }
  } catch (e) {
    // Keep defaults if the display cannot be read.
  }

  const diameterVp = Math.min(widthVp, heightVp);
  const inscribed = diameterVp / Math.sqrt(2); // side of the inscribed square

  const safeInset = isRound ? Math.round((diameterVp - inscribed) / 2) : 16;
  const previewSize = isRound
    ? Math.round(diameterVp * 0.46)
    : Math.round(diameterVp * 0.5);

  return { isRound, widthVp, heightVp, diameterVp, safeInset, previewSize };
}
