defmodule ExOpenApiUtilsTest.PlainParams do
  @moduledoc """
  GH-58 fixture: casts plain params, as a form's are, where other fixtures
  cast a request struct. `mix dialyzer` checks the call against the spec of
  `ExOpenApiUtils.Changeset.cast/4`.
  """

  alias ExOpenApiUtils.Changeset
  alias ExOpenApiUtilsTest.FileDigest

  def cast_plain_params do
    Changeset.cast(%FileDigest{}, %{"name" => "report.pdf"}, [:name], empty_values: [])
  end
end
