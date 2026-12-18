defmodule ExOpenApiUtils.Property do
  @enforce_keys [:key, :schema]
  defstruct schema: nil, key: nil, source: nil, encoding: nil

  @encodings [:base16, :base64, :base64url]

  @typedoc "How a binary value is written as text. Names follow RFC 4648."
  @type encoding :: :base16 | :base64 | :base64url

  @type t :: %__MODULE__{
          schema: OpenApiSpex.Schema.t() | module(),
          key: atom(),
          source: atom() | [atom()],
          encoding: encoding() | nil
        }

  # GH-55 — runs while the module that declares the property compiles, so a
  # wrong `encoding:` fails the build rather than the first request.
  @doc false
  def validate!(%__MODULE__{encoding: nil} = property), do: property

  def validate!(%__MODULE__{key: key, encoding: encoding}) when encoding not in @encodings do
    raise ArgumentError,
          "open_api_property #{inspect(key)}: encoding: #{inspect(encoding)} is not supported; " <>
            "use one of :base16, :base64, :base64url"
  end

  # OpenApiSpex's cast already decodes base64 for `format: :byte`, so any
  # other encoding on such a property contradicts the schema.
  def validate!(%__MODULE__{
        key: key,
        encoding: encoding,
        schema: %OpenApiSpex.Schema{format: :byte}
      })
      when encoding != :base64 do
    raise ArgumentError,
          "open_api_property #{inspect(key)}: format: :byte means base64, " <>
            "so encoding: #{inspect(encoding)} contradicts it; use encoding: :base64 or drop format: :byte"
  end

  def validate!(%__MODULE__{} = property), do: property
end
