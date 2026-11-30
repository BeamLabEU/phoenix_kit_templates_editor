defmodule PhoenixKitTemplatesEditor.Web.CSP do
  @moduledoc """
  The module's one door to core's Content-Security-Policy support
  (`PhoenixKitWeb.CSP`).

  A host may run a policy that allows inline code by nonce only
  (`script-src 'self' 'nonce-…'`). The policy is the host's; the module only
  has to work under it. Three rules do that:

  1. **An inline `<style>` or `<script>` carries the page's nonce.** The
     module writes none of its own; the Leaf editor of a letter's body
     (`Web.Letter`) renders one of each and takes the nonces as attributes:

         script_nonce={PhoenixKitTemplatesEditor.Web.CSP.nonce(:script) || ""}
         style_nonce={PhoenixKitTemplatesEditor.Web.CSP.nonce(:style)}

     (`script_nonce` is a string to Leaf, `""` for none; `style_nonce` is
     `nil` for none. Leaf before 0.13.5 has no `style_nonce`: it ignores it
     and puts `script_nonce` on the `<style>` too.)

  2. **No inline event handlers** (`onclick="…"`, `onerror="…"`): no nonce can
     cover an attribute. Use a `phx-` binding or `Phoenix.LiveView.JS`, or a
     hook in the module's own bundle.

  3. **A LiveView another page embeds with `live_render/3` restores the
     nonces itself** with `on_mount PhoenixKitTemplatesEditor.Web.CSP`. The
     module has no such view: its page is routed by core, and gets core's own
     `on_mount` from the live session.

  ## Why a wrapper and not a direct call

  `PhoenixKitWeb.CSP` (core 3.10) is newer than this module's core floor. A
  direct `PhoenixKitWeb.CSP.nonce(:style)` would not compile against the
  floor, and raising the floor for it would lock out every host on an older
  core. So the call is **feature-detected**: on a core without the module
  `nonce/1` answers `nil` and the `on_mount` does nothing. It goes through
  `apply/3`, which both the compiler (`--warnings-as-errors`) and dialyzer
  accept on either core. Once the floor in `mix.exs` reaches a core that has
  `PhoenixKitWeb.CSP`, this file can be deleted and its callers can name core
  directly.

  `test/csp_inline_tags_test.exs` fails on an inline tag without the nonce,
  on a Leaf render without both attributes, and on any inline handler.
  """

  @core PhoenixKitWeb.CSP

  @type kind :: :script | :style

  @doc """
  The page's nonce for `kind`, or `nil`: the host set none, or the installed
  core has no nonce support.
  """
  @spec nonce(kind) :: String.t() | nil
  def nonce(kind) when kind in [:script, :style] do
    case core(:nonce, [kind], nil) do
      value when is_binary(value) and value != "" -> value
      _ -> nil
    end
  end

  @doc false
  # `on_mount PhoenixKitTemplatesEditor.Web.CSP` in a view embedded with
  # `live_render/3`: restores the nonces the embedding page put in the session.
  def on_mount(_arg, params, session, socket) do
    core(:on_mount, [:default, params, session, socket], {:cont, socket})
  end

  # The one call into core. `apply/3`, because the core floor has no such
  # module: a direct call would fail the compiler and dialyzer there.
  defp core(function, args, default) do
    if Code.ensure_loaded?(@core) and function_exported?(@core, function, length(args)) do
      apply(@core, function, args)
    else
      default
    end
  end
end
