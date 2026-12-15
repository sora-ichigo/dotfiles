{ ... }:

{
  programs.btop = {
    enable = true;
    settings = {
      color_theme = "abyssal-trench";
      theme_background = true;
      truecolor = true;
      rounded_corners = true;
      graph_symbol = "braille";
      shown_boxes = "cpu mem net";
      update_ms = 2000;
      clock_format = "%H:%M";
      show_disks = false;
      save_config_on_exit = false;
    };
    themes.abyssal-trench = ''
      theme[main_bg]="#06101a"
      theme[main_fg]="#b8cdd9"
      theme[title]="#dcebf3"
      theme[hi_fg]="#4fe3c1"
      theme[selected_bg]="#143349"
      theme[selected_fg]="#dcebf3"
      theme[inactive_fg]="#47606f"
      theme[graph_text]="#6b8594"
      theme[meter_bg]="#0e1c29"
      theme[proc_misc]="#64d5df"
      theme[cpu_box]="#1d4a6b"
      theme[mem_box]="#1d4a6b"
      theme[net_box]="#1d4a6b"
      theme[proc_box]="#1d4a6b"
      theme[div_line]="#1d3141"
      theme[temp_start]="#4a90c9"
      theme[temp_mid]="#64d5df"
      theme[temp_end]="#e8a06a"
      theme[cpu_start]="#4a90c9"
      theme[cpu_mid]="#3fbdc9"
      theme[cpu_end]="#4fe3c1"
      theme[free_start]="#1d4a6b"
      theme[free_mid]="#4a90c9"
      theme[free_end]="#6dabdd"
      theme[cached_start]="#1d4a6b"
      theme[cached_mid]="#3fbdc9"
      theme[cached_end]="#64d5df"
      theme[available_start]="#1d4a6b"
      theme[available_mid]="#4a90c9"
      theme[available_end]="#6dabdd"
      theme[used_start]="#3fbdc9"
      theme[used_mid]="#4fe3c1"
      theme[used_end]="#e8a06a"
      theme[download_start]="#1d4a6b"
      theme[download_mid]="#4a90c9"
      theme[download_end]="#64d5df"
      theme[upload_start]="#1d4a6b"
      theme[upload_mid]="#9179c9"
      theme[upload_end]="#c3a6e6"
      theme[process_start]="#4a90c9"
      theme[process_mid]="#64d5df"
      theme[process_end]="#4fe3c1"
    '';
  };
}
