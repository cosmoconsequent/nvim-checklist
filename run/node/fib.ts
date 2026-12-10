// Debug fixture: Node "Launch file" on erasable TypeScript (node strips the types).
function fib(n: number): number {
  let [a, b] = [0, 1];
  for (let i = 0; i < n; i++) {
    [a, b] = [b, a + b];
  }
  return a;
}

const results: string[] = [];
for (let n = 0; n <= 10; n++) {
  results.push(`fib(${n}) = ${fib(n)}`);
}
console.log(results.join("\n"));
