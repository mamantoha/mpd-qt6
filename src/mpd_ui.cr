require "qt6"
require "crystal_mpd"
require "digest/sha1"
require "./mpd_ui/version"
require "./mpd_ui/settings"
require "./mpd_ui/decorators/song"
require "./mpd_ui/decorators/playlist_entry"
require "./mpd_ui/playback_state"
require "./mpd_ui/cover_art_service"
require "./mpd_ui/background_runner"
require "./mpd_ui/background_task"
require "./mpd_ui/dsp/spectrum_analyzer"
require "./mpd_ui/visualizer_service"
require "./mpd_ui/event_bridge"
require "./mpd_ui/format_helpers"
require "./mpd_ui/i18n"
require "./mpd_ui/item_roles"
require "./mpd_ui/lyrics"
require "./mpd_ui/lyrics_cache"
require "./mpd_ui/lyrics_service"
require "./mpd_ui/cache_info"
require "./mpd_ui/two_line_item_delegate"
require "./mpd_ui/drag_context"
require "./mpd_ui/library_index"
require "./mpd_ui/queue_command_service"
require "./mpd_ui/stored_playlist_service"
require "./mpd_ui/app_actions"
require "./ext/lrclib/src/lrclib"
require "./ext/mimemagic/src/mime_magic"
require "./mpd_ui/views/application_menu"
require "./mpd_ui/views/visualizer_widget"
require "./mpd_ui/views/player_header_view"
require "./mpd_ui/controllers/player_controller"
require "./mpd_ui/models/library_model"
require "./mpd_ui/models/lyrics_model"
require "./mpd_ui/models/playlists_model"
require "./mpd_ui/models/queue_model"
require "./mpd_ui/views/queue_selection"
require "./mpd_ui/views/queue_drag_drop"
require "./mpd_ui/views/queue_view"
require "./mpd_ui/views/lyrics_view"
require "./mpd_ui/controllers/queue_controller"
require "./mpd_ui/controllers/playlist_controller"
require "./mpd_ui/views/playlist_tree_selection"
require "./mpd_ui/views/playlist_tree_drag_drop"
require "./mpd_ui/views/library_view"
require "./mpd_ui/views/playlists_view"
require "./mpd_ui/views/app_layout_view"
require "./ext/lastfm/src/lastfm"
require "./ext/mpris/src/mpris"
require "./mpd_ui/adapters/mpris_adapter"
require "./mpd_ui/adapters/lastfm_adapter"
require "./mpd_ui/mpd_connection"
require "./mpd_ui/app/mpris"
require "./mpd_ui/app/lastfm"
require "./mpd_ui/app/settings_dialog"
require "./mpd_ui/app/outputs"
require "./mpd_ui/app/window_events"
require "./mpd_ui/app/tray"
require "./mpd_ui/app/queue"
require "./mpd_ui/app/database"
require "./mpd_ui/app/playlists"
require "./mpd_ui/app/lyrics"
require "./mpd_ui/app/cache_dialog"
require "./mpd_ui/app/about_dialog"
require "./mpd_ui/app/player"
require "./mpd_ui/app"

{% unless flag?(:preview_mt) && flag?(:execution_context) %}
  {% raise "Garnetune must be built with -Dpreview_mt -Dexecution_context" %}
{% end %}

module MPDUI
  def self.run : Nil
    Log.setup_from_env(backend: Log::IOBackend.new(STDERR, dispatcher: Log::DispatchMode::Sync))

    {% if flag?(:darwin) %}
      # AppKit requires the process main thread for the native menu.
      App.new.run
    {% else %}
      # Keep Qt on one OS thread when callbacks yield.
      Fiber::ExecutionContext::Isolated.new("mpd-ui") do
        App.new.run
      end.wait
    {% end %}
  end
end
