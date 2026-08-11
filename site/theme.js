(() => {
  const decorativeLabels = document.querySelectorAll(
    ".metadata-pill, .timer-badge, h2.text-orange-600, h2.text-green-600, " +
      "span.text-2xl, span.text-blue-600, #more-dropdown a > span:first-child",
  );
  decorativeLabels.forEach((label) => {
    const text = label.firstChild;
    if (text?.nodeType === Node.TEXT_NODE) {
      text.nodeValue = text.nodeValue.replace(
        /^[🍳🍽🥘👥⏱🔥🥗📝📖📊🌍👤🔗]\uFE0F?\s*/u,
        "",
      );
    }
  });
})();
