defmodule ExOpenApiUtilsTest.FileDigest do
  @moduledoc """
  GH-55 fixture: binary fields kept as raw bytes and answered as text.

      ┌──────────────┬───────────────────┬──────────────┬──────────────────────────┐
      │ key          │ Ecto field        │ encoding     │ notes                    │
      ├──────────────┼───────────────────┼──────────────┼──────────────────────────┤
      │ :sha256      │ :sha256 :binary   │ :base16      │ 64 lower-case hex chars  │
      │ :signature   │ :signature :binary│ :base64      │                          │
      │ :token       │ :token :binary    │ :base64url   │ nullable                 │
      │ :checksum    │ :checksum_bytes   │ :base16      │ source: :checksum_bytes  │
      │ :payload     │ :payload :binary  │ :base64      │ format: :byte            │
      │ :raw         │ :raw :binary      │ none         │ written unchanged        │
      │ :name        │ :name :string     │ none         │ written unchanged        │
      └──────────────┴───────────────────┴──────────────┴──────────────────────────┘
  """
  use ExOpenApiUtils

  open_api_property(
    key: :sha256,
    encoding: :base16,
    schema: %Schema{type: :string, pattern: "^[0-9a-f]{64}$"}
  )

  open_api_property(
    key: :signature,
    encoding: :base64,
    schema: %Schema{type: :string}
  )

  open_api_property(
    key: :token,
    encoding: :base64url,
    schema: %Schema{type: :string, nullable: true}
  )

  open_api_property(
    key: :checksum,
    source: :checksum_bytes,
    encoding: :base16,
    schema: %Schema{type: :string}
  )

  open_api_property(
    key: :payload,
    encoding: :base64,
    schema: %Schema{type: :string, format: :byte}
  )

  open_api_property(
    key: :raw,
    schema: %Schema{type: :string}
  )

  open_api_property(
    key: :name,
    schema: %Schema{type: :string}
  )

  @primary_key false
  embedded_schema do
    field(:sha256, :binary)
    field(:signature, :binary)
    field(:token, :binary)
    field(:checksum_bytes, :binary)
    field(:payload, :binary)
    field(:raw, :binary)
    field(:name, :string)
  end

  open_api_schema(
    title: "FileDigest",
    description: "A stored file and its digests",
    required: [:sha256],
    properties: [:sha256, :signature, :token, :checksum, :payload, :raw, :name]
  )

  def changeset(file_digest, attrs) do
    cast(file_digest, attrs, [
      :sha256,
      :signature,
      :token,
      :checksum_bytes,
      :payload,
      :raw,
      :name
    ])
  end
end
