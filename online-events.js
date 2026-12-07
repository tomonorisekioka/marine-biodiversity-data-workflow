/* Online-only, consent-gated usage metrics. No prompt contents, entered data, URLs from the lesson, or identifiers. */
(function () {
  "use strict";
  const frame = document.getElementById("lesson-frame");
  const key = "ts-analytics-consent-v1";
  let opened = false, observer = null, view = null, attachedDoc = null;
  function allowed() {
    try { return localStorage.getItem(key) === "yes" && typeof window.siteAnalyticsEvent === "function"; }
    catch (_) { return false; }
  }
  function emit(name, parameters) {
    if (!allowed()) return false;
    window.siteAnalyticsEvent(name, parameters || {});
    return true;
  }
  function attach() {
    let doc;
    try { doc = frame.contentDocument; } catch (_) { doc = null; }
    if (doc && doc === attachedDoc) return;
    if (observer) observer.disconnect();
    view = null;
    attachedDoc = doc;
    if (!doc) return;
    const drawer = doc.getElementById("lesson-drawer");
    if (!drawer) return;
    const nav = drawer.querySelector(".lesson-nav");
    const lang = doc.documentElement.lang === "ja" ? "ja" : "en";
    let lastStage = null, languageReported = false;
    function stage() {
      if (drawer.hidden || !nav) return null;
      const buttons = Array.from(nav.querySelectorAll("button"));
      const index = buttons.findIndex(b => b.getAttribute("aria-current") === "true");
      return index >= 0 && index < 6 ? index + 1 : null;
    }
    function report() {
      if (!allowed()) return;
      if (!opened) opened = emit("lesson_open", {lesson_language: lang});
      if (!languageReported) languageReported = emit("lesson_language_view", {lesson_language: lang});
      const current = stage();
      if (current !== lastStage) {
        if (current !== null) emit("lesson_stage_view", {lesson_language: lang, lesson_stage: current});
        lastStage = current;
      }
    }
    function stepNumber(el) {
      const item = el.closest(".main-step");
      if (!item || !item.parentElement) return null;
      const steps = Array.from(item.parentElement.querySelectorAll(".main-step"));
      const index = steps.indexOf(item);
      return index >= 0 ? index + 1 : null;
    }
    doc.addEventListener("click", function (e) {
      const button = e.target.closest("button");
      const current = stage();
      if (!button || !current) return;
      if (button.closest(".main-prompt")) {
        const step = stepNumber(button);
        if (step !== null) emit("lesson_prompt_copy_click", {lesson_language: lang, lesson_stage: current, lesson_step: step});
      } else if (current === 6 && button.closest("#lesson-content") &&
                 ["Finish lesson", "教材を終える"].includes(button.textContent.trim())) {
        emit("lesson_finish_click", {lesson_language: lang, lesson_stage: current});
      }
    }, true);
    doc.addEventListener("change", function (e) {
      const input = e.target;
      if (!input.matches(".main-complete input[type=checkbox]") || !input.checked) return;
      const current = stage(), step = stepNumber(input);
      if (current !== null && step !== null) emit("lesson_step_checked", {lesson_language: lang, lesson_stage: current, lesson_step: step});
    });
    observer = new MutationObserver(report);
    observer.observe(drawer, {attributes:true, attributeFilter:["hidden","aria-current"], subtree:true, childList:true});
    view = report;
    report();
  }
  frame.addEventListener("load", attach);
  if (frame.contentDocument && frame.contentDocument.readyState === "complete") attach();
  document.addEventListener("click", function (e) {
    if (e.target.closest(".analytics-consent button")) setTimeout(function(){ if (view) view(); }, 0);
    if (e.target.closest('header a[href^="https://doi.org/"]')) emit("lesson_online_zenodo_click");
  }, true);
})();