# ~/.config/FreeCAD/{user,system}.cfg, rendered to XML by freecad-flake.
# With cfgMode = "merge", every launch writes these values into the existing
# files and keeps everything else (recent files, window layout, anything else
# changed in FreeCAD). Only settings that differ from FreeCAD's defaults;
# FreeCAD fills in the rest.
{ config, lib, ... }:
let
  inherit (config.flake.meta.owner) username;
  list = lib.concatStringsSep ",";
  font = "FiraCode Nerd Font Mono";
in
{
  flake.modules.nixos.design.programs.freecad = {
    cfgMode = "merge";

    userCfg = {
      BaseApp = {
        Preferences = {
          General = {
            FileOpenSavePath = "/home/${username}/Projects/cad";
            AutoloadModule = "PartDesignWorkbench";
            BackgroundAutoloadModules = "PartDesignWorkbench";
            LockToolBars = true;
          };

          Units = {
            UserSchema = 5; # Building US (ft-in)
            Decimals = 3;
            FracInch = 8; # fractions down to 1/8"
          };

          # Workbench tab bar: only these, everything else hidden.
          Workbenches = {
            Ordered = list [
              "AssemblyWorkbench"
              "BIMWorkbench"
              "DraftWorkbench"
              "HistoryWorkbench"
              "MaterialWorkbench"
              "PartDesignWorkbench"
              "SketcherWorkbench"
              "TechDrawWorkbench"
            ];
            Disabled = list [
              "CAMWorkbench"
              "FemWorkbench"
              "InspectionWorkbench"
              "MeshWorkbench"
              "OpenSCADWorkbench"
              "PartWorkbench"
              "PointsWorkbench"
              "ReverseEngineeringWorkbench"
              "RobotWorkbench"
              "SMWorkbench"
              "SpreadsheetWorkbench"
              "SurfaceWorkbench"
              "TestWorkbench"
              "NoneWorkbench"
            ];
            WorkbenchSelectorType = 1; # tab bar
          };

          MainWindow = {
            StyleSheet = "FreeCAD.qss";
            Theme = "FreeCAD Dark";
          };

          # Combo view only (tree + properties in one panel), as overlays.
          DockWindows = {
            ComboView.Enabled = true;
            TreeView.Enabled = false;
            PropertyView.Enabled = false;
            TaskWatcher.Enabled = false;
            ActivateOverlay = true;
          };

          View = {
            NavigationStyle = "Gui::CADNavigationStyle";
            OrbitStyle = 1;
            DisableTouchTilt = true;
          };

          TreeView = {
            PreSelection = false;
            HideColumn = true;
            HideInternalNames = true;
            HideScrollBar = true;
            HideHeaderView = true;
          };

          Document.CountBackupFiles = 2;
          Editor.Font = font;

          Mod = {
            Part.Boolean.RefineModel = true;
            PartDesign = {
              RefineModel = true;
              defaultBaseTypeHole = 1;
            };

            # Draft/BIM at building scale: 6" grid, major line every 16 (8').
            Draft = {
              textfont = font;
              gridSpacing = ''6"'';
              gridEvery = 16;
              grid = true;
              alwaysShowGrid = true;
              textheight = 203.2; # 8" in mm
              arrowsize = 50.8; # 2"
              dimsymbol = 4;
              linewidth = 1;
              defaultCameraHeight = 4500;
            };

            Sketcher.General.GridSize = ''6"'';

            TechDraw = {
              Dimensions = {
                FontSize = 203.2;
                ArrowSize = 8.128;
                dimsymbol = 2;
              };
              Labels.LabelFont = font;
            };
          };
        };

        MainWindow = {
          DockWindows = {
            Std_ReportView = false;
            Std_PythonView = false;
            Std_SelectionView = false;
          };
          # Hidden toolbars; the rest stay visible.
          Toolbars = lib.genAttrs [
            "File"
            "Edit"
            "Clipboard"
            "Macro"
            "View"
            "Individual Views"
            "Help"
          ] (_: false);
        };
      };

      Tux.PersistentToolbars.User.BIMWorkbench = {
        Saved = true;
        Top = list [
          "Structure"
          "Draft Snap"
          "General Tools"
          "2D Tools"
          "3D Tools"
          "Break"
          "3D/BIM Tools"
          "Drafting Tools"
          "Annotation Tools"
        ];
        Left = "";
        Right = list [
          "Object Tools"
          "Manage Tools"
        ];
        Bottom = list [
          "Workbench"
          "Draft tray"
        ];
      };
    };

    # Spreadsheet and CAM are left out; they're hidden in user.cfg too.
    systemCfg.Modules = {
      Assembly = {
        HelpIndex = "Assembly/Help/index.html";
        WorkBenchName = "Assembly";
        WorkBenchModule = "AssemblyWorkbench.py";
      };
      Start = {
        WorkBenchName = "Start";
        WorkBenchModule = "Start.py";
      };
    };
  };
}
