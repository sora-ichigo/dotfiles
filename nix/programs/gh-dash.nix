{ ... }:

{
  programs.gh-dash = {
    enable = true;
    settings = {
      prSections = [
        {
          title = "Mine";
          filters = "is:open author:@me archived:false updated:>={{ nowModify \"-1mo\" }}";
        }
        {
          title = "Review";
          filters = "is:open review-requested:@me archived:false updated:>={{ nowModify \"-1mo\" }}";
        }
      ];
      issuesSections = [
        {
          title = "Assigned";
          filters = "is:open assignee:@me archived:false";
        }
      ];
      defaults = {
        view = "prs";
        prsLimit = 20;
        refetchIntervalMinutes = 5;
        preview = {
          open = false;
          width = 0.5;
        };
        layout.prs = {
          author.hidden = true;
          authorIcon.hidden = true;
          assignees.hidden = true;
          base.hidden = true;
          labels.hidden = true;
          lines.hidden = true;
          numComments.hidden = true;
          createdAt.hidden = true;
        };
      };
      smartFilteringAtLaunch = false;
      confirmQuit = false;
      theme = {
        ui.table = {
          showSeparator = false;
          compact = true;
        };
        colors = {
          text = {
            primary = "#b8cdd9";
            secondary = "#64d5df";
            inverted = "#06101a";
            faint = "#6b8594";
            warning = "#e6ca7f";
            success = "#4fe3c1";
            error = "#f18787";
          };
          background.selected = "#0e1c29";
          border = {
            primary = "#1d4a6b";
            secondary = "#1d3141";
            faint = "#0e1c29";
          };
        };
      };
    };
  };
}
