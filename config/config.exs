import Config

# PhoenixKit reads this at compile time. Make Gettext's default visible
# before the app loads so Mix sees the same value on a fresh build.
config :gettext, :plural_forms, Gettext.Plural

if config_env() == :test do
  import_config "test.exs"
end
