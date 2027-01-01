defmodule PhoenixKitTemplatesEditor.UkLocaleTest do
  @moduledoc """
  Pins the Ukrainian (`uk`) catalogue: the msgid set of `default.pot`, no
  empty or fuzzy entry, placeholders kept, the three plural forms declared,
  and live lookups through the module's backend.
  """

  use ExUnit.Case, async: true

  alias Expo.Message
  alias PhoenixKitTemplatesEditor.Gettext, as: Backend

  @gettext_dir Path.expand("../priv/gettext", __DIR__)
  @pot_path Path.join(@gettext_dir, "default.pot")
  @uk_path Path.join([@gettext_dir, "uk", "LC_MESSAGES", "default.po"])

  defp messages(path), do: Expo.PO.parse_file!(path).messages

  defp key(message) do
    {message.msgctxt && IO.iodata_to_binary(message.msgctxt), IO.iodata_to_binary(message.msgid)}
  end

  defp translations(%Message.Singular{msgstr: msgstr}), do: [IO.iodata_to_binary(msgstr)]

  defp translations(%Message.Plural{msgstr: forms}),
    do: Enum.map(forms, fn {_index, msgstr} -> IO.iodata_to_binary(msgstr) end)

  defp placeholders(iodata) do
    ~r/%\{\w+\}/ |> Regex.scan(IO.iodata_to_binary(iodata)) |> List.flatten() |> Enum.sort()
  end

  test "has exactly the msgids of default.pot" do
    pot = MapSet.new(messages(@pot_path), &key/1)

    assert MapSet.size(pot) > 0
    assert MapSet.new(messages(@uk_path), &key/1) == pot
  end

  test "has no empty or fuzzy entry" do
    for message <- messages(@uk_path) do
      refute Message.has_flag?(message, "fuzzy"), "fuzzy: #{inspect(key(message))}"
      refute "" in translations(message), "empty: #{inspect(key(message))}"
    end
  end

  test "keeps the placeholders of every msgid" do
    for message <- messages(@uk_path) do
      expected =
        case message do
          %Message.Plural{msgid_plural: plural} -> placeholders(plural)
          %Message.Singular{msgid: msgid} -> placeholders(msgid)
        end

      for translation <- translations(message) do
        assert placeholders(translation) == expected,
               "#{inspect(key(message))} -> #{inspect(translation)}"
      end
    end
  end

  test "declares the three Ukrainian plural forms" do
    po = Expo.PO.parse_file!(@uk_path)

    assert [header] = Expo.Messages.get_header(po, "Plural-Forms")
    assert {:ok, plural_forms} = Expo.PluralForms.parse(header)
    assert plural_forms.nplurals == 3

    for {count, form} <- [{1, 0}, {21, 0}, {2, 1}, {24, 1}, {0, 2}, {5, 2}, {11, 2}, {14, 2}] do
      assert Expo.PluralForms.index(plural_forms, count) == form, "count=#{count}"
    end
  end

  test "translates the editor's strings through the module's backend" do
    for {msgid, text} <- [
          {"Template Editor", "Редактор шаблонів"},
          {"Shared parts", "Спільні частини"},
          {"Send to me", "Надіслати собі"},
          {"Unsaved changes", "Незбережені зміни"}
        ] do
      assert Gettext.with_locale(Backend, "uk", fn ->
               Gettext.dgettext(Backend, "default", msgid)
             end) == text
    end
  end
end
