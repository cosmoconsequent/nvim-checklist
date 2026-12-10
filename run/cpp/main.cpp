#include "stack.hpp"

#include <print>

int main() {
  Stack<int> stack;
  for (int i = 1; i <= 3; i++) {
    stack.push(i * 10);
  }
  while (auto top = stack.pop()) {
    std::println("popped {}, {} left", *top, stack.size());
  }
  return 0;
}
