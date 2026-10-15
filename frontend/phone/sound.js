// The phone's sound, which noVNC does not carry (audio-stream.py), added to
// noVNC's own vnc.html (frontend/Dockerfile) so it is there whatever URL
// opened the screen. On by default: it starts at once if the browser allows
// it, otherwise on the first click or key anywhere on the page (browsers do
// not start audio before the user has interacted). The button mutes it.
//
// The stream is 10 ports above the screen: 6080 -> 6090, 6081 -> 6091
// (docker-compose.yaml, phone and phone-2).
(() => {
  const url = `${location.protocol}//${location.hostname}:${Number(location.port) + 10}/stream.mp3`;
  const audio = new Audio();
  const button = document.createElement('button');
  button.style.cssText = 'position:fixed;top:8px;right:8px;z-index:10000;padding:6px 12px;'
    + 'border:0;border-radius:16px;font:14px sans-serif;cursor:pointer';
  let muted = false;

  const start = () => {
    if (muted || !audio.paused) return;
    // A fresh request each time: a resumed stream would replay the delay.
    audio.src = `${url}?${Date.now()}`;
    audio.play().catch(() => {}); // refused until the first interaction
  };
  const stop = () => {
    audio.pause();
    audio.removeAttribute('src');
    audio.load();
  };
  const render = () => { button.textContent = muted ? '🔊 Sound' : '🔇 Mute'; };

  button.onclick = (event) => {
    event.stopPropagation();
    muted = !muted;
    muted ? stop() : start();
    render();
  };
  // Capture phase: noVNC's canvas would otherwise keep the clicks to itself.
  for (const type of ['pointerdown', 'keydown']) {
    document.addEventListener(type, start, { capture: true });
  }

  render();
  document.body.appendChild(button);
  start();
})();
