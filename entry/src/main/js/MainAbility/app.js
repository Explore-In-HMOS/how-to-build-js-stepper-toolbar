/*
 * FA-model application entry (legacy JS UI / "ace" / arkui-js).
 * Kept intentionally thin: page-level lifecycle + persistence live in
 * pages/index/index.js. onCreate/onDestroy are the only app lifecycle
 * hooks in the FA model.
 */
export default {
  onCreate() {
    // App process created. Nothing global to warm up for this wizard;
    // @system.storage is opened lazily inside the page.
    console.info('WatchFaceWizard app onCreate');
  },
  onDestroy() {
    console.info('WatchFaceWizard app onDestroy');
  }
};
