#pragma once

#include <cstddef>
#include <optional>
#include <utility>
#include <vector>

template <typename T> class Stack {
public:
  void push(T value) { items_.push_back(std::move(value)); }

  std::optional<T> pop() {
    if (items_.empty()) {
      return std::nullopt;
    }
    T top = std::move(items_.back());
    items_.pop_back();
    return top;
  }

  [[nodiscard]] std::size_t size() const { return items_.size(); }

private:
  std::vector<T> items_;
};
