defmodule ExOpenApiUtils.ChangesetTest do
  use ExUnit.Case, async: true

  alias ExOpenApiUtils.Changeset
  alias ExOpenApiUtilsTest.FileDigest
  alias ExOpenApiUtilsTest.OpenApiSchema.FileDigestRequest

  describe "cast/4 (GH-58)" do
    test "a request struct has its fields renamed to the schema's" do
      request = %FileDigestRequest{name: "report.pdf", checksum: "cafe"}

      changeset = Changeset.cast(%FileDigest{}, request, [:name, :checksum_bytes], [])

      assert changeset.valid?
      assert changeset.changes == %{name: "report.pdf", checksum_bytes: <<0xCA, 0xFE>>}
    end

    test "a plain map is cast as it is, and a struct inside it is not converted" do
      params = %{"name" => "report.pdf", "file" => %FileDigestRequest{checksum: "cafe"}}

      changeset = Changeset.cast(%FileDigest{}, params, [:name], [])

      assert changeset.valid?
      assert changeset.changes == %{name: "report.pdf"}
      assert changeset.params == params
    end
  end
end
