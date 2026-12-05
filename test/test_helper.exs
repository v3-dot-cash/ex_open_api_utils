# The schemas under `test/support` are compiled by Mix: `mix.exs` puts that
# directory on `elixirc_paths` in the test environment. Mix works out the
# compile order, so a polymorphic parent can reflect on its variants at
# macro-expansion time without the files being listed here.

defmodule ExOpenApiUtilsTest.CompiledFixtures do
  @moduledoc false
  # Returns a compiled test support module's `.beam` binary so that
  # regression tests can read its chunks via `:beam_lib.chunks/2`. Used by
  # the GH-27 discriminator atom persistence test.
  def beam_binary(module) do
    case :code.get_object_code(module) do
      {^module, binary, _path} -> binary
      :error -> nil
    end
  end
end

ExUnit.start()
