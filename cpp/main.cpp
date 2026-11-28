#include <vector>
#include <cstdio>
int main() {
      std::vector<int> v{1,2,3};
  int x = "nope";
  for (int i = 0; i < v.size(); i++) std::printf("%d\n", v[i]);
  return 0;
}
