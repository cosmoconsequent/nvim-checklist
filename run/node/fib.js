// Debug fixture: Node "Launch file".
function fib(n) {
  let [a, b] = [0, 1];
  for (let i = 0; i < n; i++) {
    [a, b] = [b, a + b];
  }
  return a;
}

for (let n = 0; n <= 10; n++) {
  console.log(`fib(${n}) = ${fib(n)}`);
}
