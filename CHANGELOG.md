# Changelog

## 1.5.0

- A decorated function that calls `super` no longer runs its body twice (#55).
  For such a clause the decorator now receives a `super(...)` call as the body
  instead of the clause's code, and its `rescue`/`catch` blocks are no longer
  decorated separately.
- No more collision with other libraries that use the `@decorated` module
  attribute, such as `Oban.Pro.Decorator` (#57).
- The decorator context has a `kind` field, `:def` or `:defp` (#50).
