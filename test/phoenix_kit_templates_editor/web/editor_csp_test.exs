defmodule PhoenixKitTemplatesEditor.Web.EditorCSPTest do
  # The letter's editor on a host with a nonce Content-Security-Policy: the
  # inline <style> and <script> Leaf renders carry the page's nonces. The
  # editor opens a letter only once the socket connects, so the nonces reach
  # it through the connected process: the live session and its `on_mount`.
  # Two different nonces, so each is seen to reach its own tag. Not async:
  # `csp_nonce_assign_key` is the application environment.
  use PhoenixKitTemplatesEditor.EditorCase, async: false

  import Phoenix.ConnTest, only: [build_conn: 0]

  alias PhoenixKitTemplatesEditor.Web.Editor.PreviewPane
  alias PhoenixKitTemplatesEditor.Web.SettingsLive

  setup %{tmp_dir: root} do
    previous = Application.fetch_env(:phoenix_kit, :csp_nonce_assign_key)

    Application.put_env(:phoenix_kit, :csp_nonce_assign_key, %{
      script: :script_nonce,
      style: :style_nonce
    })

    on_exit(fn ->
      case previous do
        {:ok, value} -> Application.put_env(:phoenix_kit, :csp_nonce_assign_key, value)
        :error -> Application.delete_env(:phoenix_kit, :csp_nonce_assign_key)
      end
    end)

    seed(root)
  end

  # What the host's own plug does.
  defp conn_with_nonces do
    build_conn()
    |> Plug.Conn.assign(:script_nonce, "script-n0nce")
    |> Plug.Conn.assign(:style_nonce, "style-n0nce")
  end

  defp leaf(html) do
    html |> LazyHTML.from_fragment() |> LazyHTML.query("#editor-body [phx-hook='Leaf']")
  end

  # The nonces of Leaf's own inline tags, one tag of each.
  defp leaf_nonces(html) do
    for tag <- ["style", "script"], into: %{} do
      tags = html |> leaf() |> LazyHTML.query(tag)
      assert Enum.count(tags) == 1
      {tag, LazyHTML.attribute(tags, "nonce")}
    end
  end

  describe "with the host's nonces" do
    @nonces %{"style" => ["style-n0nce"], "script" => ["script-n0nce"]}

    test "the open letter and a Leaf mounted later carry them", %{tmp_dir: root} do
      # The session of core's live session; the host restores it `on_mount`.
      session = PhoenixKitWeb.CSP.live_session(conn_with_nonces())
      view = mount_editor(root, %{open: "order_offer", session: session})

      assert leaf_nonces(render(view)) == @nonces
      # Leaf's `style="…"` attributes, which such a policy blocks, moved aside.
      assert view |> render() |> leaf() |> LazyHTML.attribute("data-leaf-style") != []
      assert view |> render() |> leaf() |> LazyHTML.attribute("style") == []

      first = leaf_id(view)
      tab(view, "ru")

      refute leaf_id(view) == first
      assert leaf_nonces(render(view)) == @nonces

      # Every inline tag of the editor, as the policy reads them.
      PhoenixKit.Test.CSP.assert_nonced(render(view), %{
        script: "script-n0nce",
        style: "style-n0nce"
      })
    end
  end

  # The page itself, not the test's host: its live session hands the nonces
  # over, and this is what restores them in the connected process.
  test "the page restores the nonces with core's on_mount" do
    ids = Enum.map(SettingsLive.__live__().lifecycle.mount, & &1.id)
    assert {PhoenixKitWeb.CSP, :default} in ids
  end

  describe "the e-mail preview's srcdoc" do
    @email "<style>p{color:red}</style><p>x</p>"

    defp srcdoc do
      (&PreviewPane.preview_pane/1)
      |> render_component(
        id: "editor",
        result: {:ok, "Subject", @email, :none},
        csp: PreviewPane.preview_csp([]),
        myself: nil
      )
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("iframe")
      |> LazyHTML.attribute("srcdoc")
      |> hd()
    end

    test "carries the page's style nonce on the e-mail's <style>" do
      PhoenixKitWeb.CSP.put_nonces(conn_with_nonces())
      assert srcdoc() =~ ~s(<style nonce="style-n0nce">p{color:red}</style>)
    end

    test "is the e-mail as it is without a nonce" do
      assert srcdoc() =~ @email
    end
  end

  test "without a nonce the editor renders as before", %{tmp_dir: root} do
    Application.delete_env(:phoenix_kit, :csp_nonce_assign_key)
    view = mount_editor(root, %{open: "order_offer"})
    html = render(view)

    assert leaf_nonces(html) == %{"style" => [""], "script" => [""]}
    assert html |> leaf() |> LazyHTML.attribute("data-leaf-style") == []
    assert html |> leaf() |> LazyHTML.attribute("style") != []
  end
end
