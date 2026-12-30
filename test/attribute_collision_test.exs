defmodule DecoratorAttributeCollisionTest.Fixture do
  use Decorator.Define, noop: 0

  def noop(body, _context), do: body
end

defmodule DecoratorAttributeCollisionTest.OtherLibrary do
  use DecoratorAttributeCollisionTest.Fixture

  # other libraries (Oban.Pro.Decorator) use this attribute name too
  Module.register_attribute(__MODULE__, :decorated, accumulate: true)
  @decorated {:other, [], [], []}

  @decorate noop()
  def one, do: 1
end

defmodule DecoratorAttributeCollisionTest do
  use ExUnit.Case

  test "another library's @decorated attribute does not interfere" do
    assert DecoratorAttributeCollisionTest.OtherLibrary.one() == 1
  end
end
