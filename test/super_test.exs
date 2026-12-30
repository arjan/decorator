defmodule DecoratorSuperTest.Fixture.Decorator do
  use Decorator.Define, record: 0

  def record(body, _context) do
    quote do
      send(self(), :decorator)
      unquote(body)
    end
  end
end

defmodule DecoratorSuperTest.Fixture.Base do
  defmacro __using__(_) do
    quote do
      def add(x, y) do
        send(self(), :base)
        x + y
      end

      def kind(_), do: :base
      def with_default(x, y), do: {x, y}

      defoverridable add: 2, kind: 1, with_default: 2
    end
  end
end

defmodule DecoratorSuperTest.Fixture.Child do
  use DecoratorSuperTest.Fixture.Base
  use DecoratorSuperTest.Fixture.Decorator

  @decorate record()
  def add(x, y) do
    send(self(), :child)
    super(x, y)
  end

  @decorate record()
  def kind(n) when is_integer(n), do: {:integer, n, super(n)}
  def kind(%{a: a} = map), do: {:map, a, super(map)}
  def kind(_), do: :other

  @decorate record()
  def with_default(x, y \\ 2), do: super(x * 10, y)
end

defmodule DecoratorSuperTest do
  use ExUnit.Case
  alias DecoratorSuperTest.Fixture.Child

  defp messages do
    receive do
      m -> [m | messages()]
    after
      0 -> []
    end
  end

  test "a decorated function calling super runs its body once" do
    assert Child.add(1, 2) == 3
    assert messages() == [:decorator, :child, :base]
  end

  test "guards, patterns and clauses without super keep working" do
    assert Child.kind(1) == {:integer, 1, :base}
    assert Child.kind(%{a: 2}) == {:map, 2, :base}
    assert Child.kind("x") == :other
    assert messages() == [:decorator, :decorator, :decorator]
  end

  test "default arguments keep working" do
    assert Child.with_default(1) == {10, 2}
    assert Child.with_default(1, 3) == {10, 3}
  end
end

defmodule DecoratorSuperTest.Fixture.Rescuing do
  use DecoratorSuperTest.Fixture.Base
  use DecoratorSuperTest.Fixture.Decorator

  @decorate record()
  def add(x, y) do
    super(x, y)
  rescue
    ArithmeticError -> :rescued
  end
end

defmodule DecoratorSuperRescueTest do
  use ExUnit.Case

  test "a rescue clause next to super keeps working" do
    assert DecoratorSuperTest.Fixture.Rescuing.add(1, 2) == 3
    assert DecoratorSuperTest.Fixture.Rescuing.add(:a, 2) == :rescued
  end
end
