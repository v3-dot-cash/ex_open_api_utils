defmodule ExOpenApiUtils.Changeset do
  @moduledoc """
  Module to be called inside ecto schemas changeset function for seamless mapping to ecto
  """
  @spec cast(
          d | Ecto.Changeset.t(d) | {d, Ecto.Changeset.types()},
          %{binary() => term()} | %{atom() => term()} | struct() | :invalid,
          [atom()],
          Keyword.t()
        ) :: Ecto.Changeset.t(d)
        when d: var
  def cast(data, params, permitted, opts \\ [])

  # A request, as its struct: its fields take our names.
  def cast(data, params, permitted, opts) when is_struct(params) do
    Ecto.Changeset.cast(data, ExOpenApiUtils.Mapper.to_map(params), permitted, opts)
  end

  # A form's params have our names already.
  def cast(data, params, permitted, opts), do: Ecto.Changeset.cast(data, params, permitted, opts)
end
