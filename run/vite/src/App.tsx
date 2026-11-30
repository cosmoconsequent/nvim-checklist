// Debug fixture: Chrome launch/attach. Breakpoint inside increment, then click the button.
import { useState } from "react";

export function App() {
  const [count, setCount] = useState(0);

  function increment() {
    const next = count + 1;
    setCount(next);
  }

  return (
    <main>
      <h1>run-vite</h1>
      <button type="button" onClick={increment}>
        count is {count}
      </button>
    </main>
  );
}
