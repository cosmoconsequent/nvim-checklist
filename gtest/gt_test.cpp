#include <gtest/gtest.h>

static int add(int a, int b) { return a + b; }

TEST(Add, Works) { EXPECT_EQ(add(2, 2), 4); }
TEST(Add, Fails) { EXPECT_EQ(add(2, 2), 5); }
