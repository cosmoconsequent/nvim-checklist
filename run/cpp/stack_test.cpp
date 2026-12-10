#include "stack.hpp"

#include <gtest/gtest.h>

TEST(Stack, PopsInReverseOrder) {
  Stack<int> stack;
  stack.push(1);
  stack.push(2);
  EXPECT_EQ(stack.pop(), 2);
  EXPECT_EQ(stack.pop(), 1);
}

TEST(Stack, PopOnEmptyIsNullopt) {
  Stack<int> stack;
  EXPECT_FALSE(stack.pop().has_value());
}

TEST(Stack, SizeTracksPushes) {
  Stack<int> stack;
  stack.push(7);
  EXPECT_EQ(stack.size(), 1U);
}
