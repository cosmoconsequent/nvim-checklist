// Debug fixture: Node "Attach to process". Start with: node --inspect server.js
let ticks = 0;

function tick() {
  ticks += 1;
  console.log(`tick ${ticks} (pid ${process.pid})`);
}

setInterval(tick, 1000);
