defmodule ExOpenApiUtils.BinaryEncodingTest do
  @moduledoc """
  GH-55: a property's `encoding:` option makes the mapper write a binary
  field as text (`:from_ecto`) and read that text back to bytes
  (`:from_open_api`). The fixture is `ExOpenApiUtilsTest.FileDigest`: a
  SHA-256 kept as 32 bytes and answered as 64 lower-case hex characters.
  """
  use ExUnit.Case, async: true

  alias ExOpenApiUtils.Mapper
  alias ExOpenApiUtils.Mapper.InvalidEncoding
  alias ExOpenApiUtilsTest.FileDigest
  alias ExOpenApiUtilsTest.OpenApiSchema.FileDigestRequest

  @bytes :crypto.hash(:sha256, "hello")
  @hex "2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824"
  @base64 "LPJNul+wow4m6DsqxbninhsWHlwfp0JecwQzYpOLmCQ="
  @base64url "LPJNul-wow4m6DsqxbninhsWHlwfp0JecwQzYpOLmCQ="

  describe ":from_ecto — a binary field is written in its encoding" do
    test ":base16 writes lower-case hex" do
      result = Mapper.to_map(%FileDigest{sha256: @bytes})

      assert result["sha256"] == @hex
    end

    test ":base64 writes standard base64 with padding" do
      result = Mapper.to_map(%FileDigest{signature: @bytes})

      assert result["signature"] == @base64
    end

    test ":base64url writes the URL-safe alphabet" do
      result = Mapper.to_map(%FileDigest{token: @bytes})

      assert result["token"] == @base64url
    end

    test "a property with source: reads the source field and writes under its key" do
      result = Mapper.to_map(%FileDigest{checksum_bytes: @bytes})

      assert result["checksum"] == @hex
      refute Map.has_key?(result, "checksum_bytes")
    end

    test "a format: :byte property with :base64 is written as base64" do
      result = Mapper.to_map(%FileDigest{payload: @bytes})

      assert result["payload"] == @base64
    end

    test "the result encodes as JSON" do
      json = %FileDigest{sha256: @bytes, signature: @bytes} |> Mapper.to_map() |> Jason.encode!()

      assert Jason.decode!(json)["sha256"] == @hex
    end
  end

  describe ":from_ecto — nil stays nil" do
    test "nil on a non-nullable property is left out" do
      result = Mapper.to_map(%FileDigest{sha256: nil, signature: nil})

      refute Map.has_key?(result, "sha256")
      refute Map.has_key?(result, "signature")
    end

    test "nil on a nullable property is written as nil" do
      result = Mapper.to_map(%FileDigest{token: nil})

      assert Map.has_key?(result, "token")
      assert is_nil(result["token"])
    end
  end

  describe ":from_ecto — a property without the option is unchanged" do
    test "a binary field without encoding is copied as it is" do
      result = Mapper.to_map(%FileDigest{raw: @bytes, name: "hello.txt"})

      assert result["raw"] == @bytes
      assert result["name"] == "hello.txt"
    end
  end

  describe ":from_open_api — text is read back to bytes" do
    test "a request round trip ends with the bytes in the changeset" do
      body = %{
        "sha256" => @hex,
        "signature" => @base64,
        "token" => @base64url,
        "checksum" => @hex,
        "payload" => @base64,
        "name" => "hello.txt"
      }

      {:ok, %FileDigestRequest{} = request} =
        OpenApiSpex.Cast.cast(FileDigestRequest.schema(), body)

      changeset = FileDigest.changeset(%FileDigest{}, request)

      assert changeset.valid?
      assert Ecto.Changeset.get_change(changeset, :sha256) == @bytes
      assert Ecto.Changeset.get_change(changeset, :signature) == @bytes
      assert Ecto.Changeset.get_change(changeset, :token) == @bytes
      assert Ecto.Changeset.get_change(changeset, :checksum_bytes) == @bytes
      assert Ecto.Changeset.get_change(changeset, :payload) == @bytes
      assert Ecto.Changeset.get_change(changeset, :name) == "hello.txt"
    end

    test "a format: :byte property is not decoded twice" do
      # OpenApiSpex's cast has already turned base64 into bytes for
      # format: :byte, so the mapper hands the bytes on as they are.
      {:ok, request} =
        OpenApiSpex.Cast.cast(FileDigestRequest.schema(), %{
          "sha256" => @hex,
          "payload" => @base64
        })

      assert request.payload == @bytes
      assert Mapper.to_map(request).payload == @bytes
    end

    test "a property with source: is put under its source" do
      result = Mapper.to_map(%FileDigestRequest{checksum: @hex})

      assert result.checksum_bytes == @bytes
      refute Map.has_key?(result, :checksum)
    end

    test "reading accepts upper-case hex and base64 without padding" do
      result =
        Mapper.to_map(%FileDigestRequest{
          sha256: String.upcase(@hex),
          signature: String.trim_trailing(@base64, "="),
          token: String.trim_trailing(@base64url, "=")
        })

      assert result.sha256 == @bytes
      assert result.signature == @bytes
      assert result.token == @bytes
    end

    test "nil stays nil" do
      result = Mapper.to_map(%FileDigestRequest{token: nil})

      assert Map.has_key?(result, :token)
      assert is_nil(result.token)
    end

    test "a property without the option is unchanged" do
      result = Mapper.to_map(%FileDigestRequest{raw: "as sent", name: "hello.txt"})

      assert result.raw == "as sent"
      assert result.name == "hello.txt"
    end
  end

  describe ":from_open_api — text that is not valid in the encoding" do
    test "the mapper does not raise and marks the value" do
      result =
        Mapper.to_map(%FileDigestRequest{
          sha256: "not hex",
          signature: "!!!",
          checksum: 42
        })

      assert result.sha256 == %InvalidEncoding{encoding: :base16, value: "not hex"}
      assert result.signature == %InvalidEncoding{encoding: :base64, value: "!!!"}
      assert result.checksum_bytes == %InvalidEncoding{encoding: :base16, value: 42}
    end

    test "cast reports each such field as invalid" do
      request = %FileDigestRequest{sha256: "not hex", token: "!!!", checksum: "abc"}

      changeset = FileDigest.changeset(%FileDigest{}, request)

      refute changeset.valid?
      assert {"is invalid", [type: :binary, validation: :cast]} = changeset.errors[:sha256]
      assert {"is invalid", [type: :binary, validation: :cast]} = changeset.errors[:token]

      assert {"is invalid", [type: :binary, validation: :cast]} =
               changeset.errors[:checksum_bytes]
    end
  end

  describe "open_api_property/1 checks the option when the module compiles" do
    test "an unknown encoding raises" do
      assert_raise ArgumentError, ~r/encoding: :hex.*:base16, :base64, :base64url/s, fn ->
        compile_property(:UnknownEncoding, "encoding: :hex, schema: %Schema{type: :string}")
      end
    end

    test "format: :byte with an encoding other than :base64 raises" do
      assert_raise ArgumentError, ~r/format: :byte/, fn ->
        compile_property(
          :ByteWithBase16,
          "encoding: :base16, schema: %Schema{type: :string, format: :byte}"
        )
      end
    end
  end

  defp compile_property(name, opts) do
    Code.compile_string("""
    defmodule ExOpenApiUtilsTest.BinaryEncodingTest.#{name} do
      use ExOpenApiUtils

      open_api_property(key: :digest, #{opts})

      embedded_schema do
        field(:digest, :binary)
      end
    end
    """)
  end
end
