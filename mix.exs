defmodule ExOpenApiUtils.MixProject do
  use Mix.Project

  def project do
    [
      app: :ex_open_api_utils,
      version: "0.17.2",
      elixir: "~> 1.18",
      description: "Elixir utilities for OpenAPI 3.1 schema generation from Ecto schemas",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      elixirc_paths: elixirc_paths(Mix.env()),
      consolidate_protocols: Mix.env() != :test,
      dialyzer: [
        plt_core_path: "_build/plts",
        plt_local_path: "_build/plts",
        plt_add_apps: [:mix]
      ],
      test_coverage: [
        # Exclude modules that are genuinely not unit-testable:
        #   * The yaml-dump mix task is a CLI entrypoint exercised via
        #     `mix ex_open_api_utils.spec.yaml` not unit calls.
        #   * The Mapper protocol has fallback impls for List, plain maps,
        #     Ecto.Association.NotLoaded, and a helper Utils module. The
        #     fallbacks exist to route edge-case runtime types and are
        #     integration-tested indirectly via consumer code rather than
        #     in the library's own test suite.
        ignore_modules: [
          Mix.Tasks.ExOpenApiUtils.Spec.Yaml,
          ExOpenApiUtils.Mapper.List,
          ExOpenApiUtils.Mapper.Utils,
          ExOpenApiUtils.Mapper.Ecto.Association.NotLoaded
        ]
      ],
      package: [
        links: %{"GitHub" => "https://github.com/v3-dot-cash/ex_open_api_utils"},
        licenses: ["MIT"]
      ]
    ]
  end

  # Dialyzer always runs in the test environment, because that is the build
  # that holds the test support schemas (see `elixirc_paths/1`).
  def cli do
    [preferred_envs: [dialyzer: :test]]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # The test support schemas are compiled into the test build so that
  # `mix compile --warnings-as-errors` and `mix dialyzer` both check the code
  # the library generates into a module that uses it.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_env), do: ["lib"]

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:ex_doc, "~> 0.39.3", only: :dev, runtime: false},
      {:open_api_spex, "~> 3.22"},
      {:ecto, "~> 3.13"},
      {:inflex, "~> 2.1"},
      {:ymlr, "~> 5.1"},
      {:polymorphic_embed, "~> 5.0", only: :test},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false}
    ]
  end
end
