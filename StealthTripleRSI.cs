// ┌─────────────────────────────────────────────────────────────────────────┐
// │  Stealth Triple RSI — NinjaTrader 8 Port                               │
// │  Equivalent to Stealth_Triple_RSI_V9.mq5 (MetaTrader 5)               │
// │                                                                         │
// │  INSTALLATION:                                                          │
// │  1. In NinjaScript Editor: right-click Indicators → New Indicator       │
// │  2. Name it "StealthTripleRSI", click Next/Finish through the wizard   │
// │  3. Select all generated code (Ctrl+A), delete it, paste this code     │
// │  4. Press F5 to compile — no errors expected                           │
// └─────────────────────────────────────────────────────────────────────────┘

#region Using declarations
using System;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Windows.Media;
using System.Xml.Serialization;
using NinjaTrader.Gui;
using NinjaTrader.Gui.Chart;
using NinjaTrader.NinjaScript;
// SharpDX namespaces intentionally NOT imported to prevent CS0104 ambiguity
// with System.Windows.Media (Color, SolidColorBrush). All SharpDX types
// are fully qualified throughout the code.
#endregion

// ── ENUM DEFINITION OUTSIDE NAMESPACE ─────────────────────────────────────
// Defining the enum in the global scope ensures NinjaTrader's auto-generated
// Strategy and Indicator builder methods (which reside in different namespaces)
// can find it without throwing CS0246 errors.
public enum StealthAppliedPrice
{
    [Display(Name = "Close")]    Close,
    [Display(Name = "Open")]     Open,
    [Display(Name = "High")]     High,
    [Display(Name = "Low")]      Low,
    [Display(Name = "Median")]   Median,
    [Display(Name = "Typical")]  Typical,
    [Display(Name = "Weighted")] Weighted
}

namespace NinjaTrader.NinjaScript.Indicators
{
    public class StealthTripleRSI : Indicator
    {
        // ════════════════════════════════════════════════════════════════════
        #region Private Types

        /// <summary>Compiled level configuration (built once in State.Configure).</summary>
        private struct Level
        {
            public bool            Active;
            public double          Value;
            public Color           LineColor;   // System.Windows.Media.Color (unambiguous)
            public DashStyleHelper LineStyle;
            public int             LineWidth;
            public Color           ZoneColor;
        }

        /// <summary>Per-level Direct2D resources. Rebuilt on every render-target change.</summary>
        private sealed class DxBundle : IDisposable
        {
            public SharpDX.Direct2D1.SolidColorBrush LineBrush;
            public SharpDX.Direct2D1.SolidColorBrush ZoneBrush;
            public SharpDX.Direct2D1.StrokeStyle     Stroke;

            public void Dispose()
            {
                if (LineBrush != null) { LineBrush.Dispose(); LineBrush = null; }
                if (ZoneBrush != null) { ZoneBrush.Dispose(); ZoneBrush = null; }
                if (Stroke    != null) { Stroke.Dispose();    Stroke    = null; }
            }
        }

        #endregion
        // ════════════════════════════════════════════════════════════════════
        #region Private Fields

        private ISeries<double> _rsi1, _rsi2, _rsi3;
        private Level[]         _levels;
        private DxBundle[]      _dx;
        private double          _div;
        private bool            _dxReady;

        #endregion
        // ════════════════════════════════════════════════════════════════════
        #region OnStateChange

        protected override void OnStateChange()
        {
            if (State == State.SetDefaults)
            {
                Description              = "Stealth Triple RSI - Institutional Grade Oscillator";
                Name                     = "Stealth_Triple_RSI";
                IsOverlay                = false;
                IsSuspendedWhileInactive = true;
                Calculate                = Calculate.OnEachTick;

                // ── Privacy & Camouflage ──────────────────────────────────
                ShowName   = false;
                ShowValues = false;
                FalseName  = "CustomOsc";
                CamoScale  = true;

                // ── RSI Lines ─────────────────────────────────────────────
                RSI1_Visible = true; RSI1_Period = 14; RSI1_Price = StealthAppliedPrice.Close;
                RSI2_Visible = true; RSI2_Period = 21; RSI2_Price = StealthAppliedPrice.Close;
                RSI3_Visible = true; RSI3_Period = 50; RSI3_Price = StealthAppliedPrice.Close;

                // ── Levels (exact MT5 defaults) ───────────────────────────
                L1_Active = true;  L1_Value =   0.0; L1_LineColor = Colors.LightGray; L1_LineStyle = DashStyleHelper.Dot;   L1_LineWidth = 1; L1_ZoneColor = Colors.Transparent;
                L2_Active = true;  L2_Value =  12.5; L2_LineColor = Colors.LightGray; L2_LineStyle = DashStyleHelper.Dot;   L2_LineWidth = 1; L2_ZoneColor = Colors.Transparent;
                L3_Active = true;  L3_Value =  25.0; L3_LineColor = Colors.LightGray; L3_LineStyle = DashStyleHelper.Dot;   L3_LineWidth = 1; L3_ZoneColor = Color.FromArgb(120, 30, 45, 40);
                L4_Active = true;  L4_Value =  37.5; L4_LineColor = Colors.LightGray; L4_LineStyle = DashStyleHelper.Dot;   L4_LineWidth = 1; L4_ZoneColor = Colors.Transparent;
                L5_Active = true;  L5_Value =  50.0; L5_LineColor = Colors.LightGray; L5_LineStyle = DashStyleHelper.Solid; L5_LineWidth = 4; L5_ZoneColor = Colors.Transparent;
                L6_Active = true;  L6_Value =  62.5; L6_LineColor = Colors.LightGray; L6_LineStyle = DashStyleHelper.Dot;   L6_LineWidth = 1; L6_ZoneColor = Colors.Transparent;
                L7_Active = true;  L7_Value =  75.0; L7_LineColor = Colors.LightGray; L7_LineStyle = DashStyleHelper.Dot;   L7_LineWidth = 1; L7_ZoneColor = Color.FromArgb(120, 45, 30, 30);
                L8_Active = true;  L8_Value =  87.5; L8_LineColor = Colors.LightGray; L8_LineStyle = DashStyleHelper.Dot;   L8_LineWidth = 1; L8_ZoneColor = Colors.Transparent;
                L9_Active = true;  L9_Value = 100.0; L9_LineColor = Colors.LightGray; L9_LineStyle = DashStyleHelper.Dot;   L9_LineWidth = 1; L9_ZoneColor = Colors.Transparent;

                // ── Plots (RSI lines — also editable via NT8 Plots tab) ───
                AddPlot(new Stroke(Brushes.DodgerBlue, DashStyleHelper.Solid, 2f), PlotStyle.Line, "RSI 1");
                AddPlot(new Stroke(Brushes.Orange,     DashStyleHelper.Solid, 2f), PlotStyle.Line, "RSI 2");
                AddPlot(new Stroke(Brushes.LimeGreen,  DashStyleHelper.Solid, 2f), PlotStyle.Line, "RSI 3");
            }
            else if (State == State.Configure)
            {
                _div = CamoScale ? 12.5 : 1.0;
                BuildLevels();
            }
            else if (State == State.DataLoaded)
            {
                _rsi1 = RSI(ToSeries(RSI1_Price), RSI1_Period, 1).Values[0];
                _rsi2 = RSI(ToSeries(RSI2_Price), RSI2_Period, 1).Values[0];
                _rsi3 = RSI(ToSeries(RSI3_Price), RSI3_Period, 1).Values[0];

                Name = ShowName ? FalseName : " ";
                if (!ShowValues)
                {
                    Plots[0].Name = string.Empty;
                    Plots[1].Name = string.Empty;
                    Plots[2].Name = string.Empty;
                }
            }
            else if (State == State.Terminated)
            {
                ReleaseDx();
            }
        }

        #endregion
        // ════════════════════════════════════════════════════════════════════
        #region OnBarUpdate

        protected override void OnBarUpdate()
        {
            if (CurrentBar < Math.Max(RSI1_Period, Math.Max(RSI2_Period, RSI3_Period)))
                return;

            Values[0][0] = RSI1_Visible ? _rsi1[0] / _div : double.NaN;
            Values[1][0] = RSI2_Visible ? _rsi2[0] / _div : double.NaN;
            Values[2][0] = RSI3_Visible ? _rsi3[0] / _div : double.NaN;
        }

        #endregion
        // ════════════════════════════════════════════════════════════════════
        #region Rendering — Z-Order Control via SharpDX

        protected override void OnRender(ChartControl cc, ChartScale cs)
        {
            // DrawBackground() BEFORE base.OnRender() guarantees zones and
            // level lines land in the strict background layer. RSI plots
            // rendered by base.OnRender() always sit on top.
            if (_dxReady && RenderTarget != null)
                DrawBackground(cs);

            base.OnRender(cc, cs);
        }

        private void DrawBackground(ChartScale cs)
        {
            float x0 = ChartPanel.X;
            float x1 = ChartPanel.X + ChartPanel.W;
            float w  = ChartPanel.W;

            for (int i = 0; i < _levels.Length; i++)
            {
                if (!_levels[i].Active || _dx[i] == null) continue;

                float y = cs.GetYByValue(_levels[i].Value / _div);

                // Zone fill: rectangle between this level and the next active one
                if (_dx[i].ZoneBrush != null && i + 1 < _levels.Length && _levels[i + 1].Active)
                {
                    float yNext  = cs.GetYByValue(_levels[i + 1].Value / _div);
                    float height = Math.Abs(yNext - y);
                    if (height > 0f)
                        RenderTarget.FillRectangle(
                            new SharpDX.RectangleF(x0, Math.Min(y, yNext), w, height),
                            _dx[i].ZoneBrush);
                }

                // Horizontal level line
                if (_dx[i].LineBrush != null)
                    RenderTarget.DrawLine(
                        new SharpDX.Vector2(x0, y),
                        new SharpDX.Vector2(x1, y),
                        _dx[i].LineBrush,
                        _levels[i].LineWidth,
                        _dx[i].Stroke);
            }
        }

        #endregion
        // ════════════════════════════════════════════════════════════════════
        #region Direct2D Resource Lifecycle

        public override void OnRenderTargetChanged()
        {
            ReleaseDx();
            if (RenderTarget == null || _levels == null) return;
            AllocateDx();
        }

        private void AllocateDx()
        {
            SharpDX.Direct2D1.Factory factory = NinjaTrader.Core.Globals.D2DFactory;
            _dx = new DxBundle[_levels.Length];

            for (int i = 0; i < _levels.Length; i++)
            {
                if (!_levels[i].Active) continue;

                _dx[i] = new DxBundle
                {
                    LineBrush = _levels[i].LineColor.A > 0
                        ? new SharpDX.Direct2D1.SolidColorBrush(RenderTarget, ToColor4(_levels[i].LineColor))
                        : null,
                    ZoneBrush = _levels[i].ZoneColor.A > 0
                        ? new SharpDX.Direct2D1.SolidColorBrush(RenderTarget, ToColor4(_levels[i].ZoneColor))
                        : null,
                    Stroke = MakeStroke(factory, _levels[i].LineStyle)
                };
            }
            _dxReady = true;
        }

        private void ReleaseDx()
        {
            _dxReady = false;
            if (_dx == null) return;
            for (int i = 0; i < _dx.Length; i++)
            {
                if (_dx[i] != null) { _dx[i].Dispose(); _dx[i] = null; }
            }
            _dx = null;
        }

        private static SharpDX.Direct2D1.StrokeStyle MakeStroke(
            SharpDX.Direct2D1.Factory factory, DashStyleHelper style)
        {
            SharpDX.Direct2D1.StrokeStyleProperties props =
                new SharpDX.Direct2D1.StrokeStyleProperties();
            props.LineJoin = SharpDX.Direct2D1.LineJoin.Round;

            switch (style)
            {
                case DashStyleHelper.Dot:        props.DashStyle = SharpDX.Direct2D1.DashStyle.Dot;        break;
                case DashStyleHelper.Dash:       props.DashStyle = SharpDX.Direct2D1.DashStyle.Dash;       break;
                case DashStyleHelper.DashDot:    props.DashStyle = SharpDX.Direct2D1.DashStyle.DashDot;    break;
                case DashStyleHelper.DashDotDot: props.DashStyle = SharpDX.Direct2D1.DashStyle.DashDotDot; break;
                default:                         props.DashStyle = SharpDX.Direct2D1.DashStyle.Solid;       break;
            }
            return new SharpDX.Direct2D1.StrokeStyle(factory, props);
        }

        #endregion
        // ════════════════════════════════════════════════════════════════════
        #region Helpers

        private void BuildLevels()
        {
            _levels = new Level[]
            {
                new Level { Active = L1_Active, Value = L1_Value, LineColor = L1_LineColor, LineStyle = L1_LineStyle, LineWidth = L1_LineWidth, ZoneColor = L1_ZoneColor },
                new Level { Active = L2_Active, Value = L2_Value, LineColor = L2_LineColor, LineStyle = L2_LineStyle, LineWidth = L2_LineWidth, ZoneColor = L2_ZoneColor },
                new Level { Active = L3_Active, Value = L3_Value, LineColor = L3_LineColor, LineStyle = L3_LineStyle, LineWidth = L3_LineWidth, ZoneColor = L3_ZoneColor },
                new Level { Active = L4_Active, Value = L4_Value, LineColor = L4_LineColor, LineStyle = L4_LineStyle, LineWidth = L4_LineWidth, ZoneColor = L4_ZoneColor },
                new Level { Active = L5_Active, Value = L5_Value, LineColor = L5_LineColor, LineStyle = L5_LineStyle, LineWidth = L5_LineWidth, ZoneColor = L5_ZoneColor },
                new Level { Active = L6_Active, Value = L6_Value, LineColor = L6_LineColor, LineStyle = L6_LineStyle, LineWidth = L6_LineWidth, ZoneColor = L6_ZoneColor },
                new Level { Active = L7_Active, Value = L7_Value, LineColor = L7_LineColor, LineStyle = L7_LineStyle, LineWidth = L7_LineWidth, ZoneColor = L7_ZoneColor },
                new Level { Active = L8_Active, Value = L8_Value, LineColor = L8_LineColor, LineStyle = L8_LineStyle, LineWidth = L8_LineWidth, ZoneColor = L8_ZoneColor },
                new Level { Active = L9_Active, Value = L9_Value, LineColor = L9_LineColor, LineStyle = L9_LineStyle, LineWidth = L9_LineWidth, ZoneColor = L9_ZoneColor }
            };

            // Bubble sort ascending by Value (mirrors MT5 sort logic exactly)
            for (int i = 0; i < _levels.Length - 1; i++)
                for (int j = 0; j < _levels.Length - i - 1; j++)
                    if (_levels[j].Value > _levels[j + 1].Value)
                    {
                        Level t = _levels[j];
                        _levels[j] = _levels[j + 1];
                        _levels[j + 1] = t;
                    }
        }

        private ISeries<double> ToSeries(StealthAppliedPrice p)
        {
            switch (p)
            {
                case StealthAppliedPrice.Open:     return Opens[0];
                case StealthAppliedPrice.High:     return Highs[0];
                case StealthAppliedPrice.Low:      return Lows[0];
                case StealthAppliedPrice.Median:   return Medians[0];
                case StealthAppliedPrice.Typical:  return Typicals[0];
                case StealthAppliedPrice.Weighted: return Weighteds[0];
                default:                           return Closes[0];
            }
        }

        private static SharpDX.Color4 ToColor4(Color c)
        {
            return new SharpDX.Color4(c.R / 255f, c.G / 255f, c.B / 255f, c.A / 255f);
        }

        #endregion
        // ════════════════════════════════════════════════════════════════════
        #region Properties

        // ── Privacy & Camouflage ─────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Show Indicator Name", GroupName = "1. Privacy", Order = 1)]
        public bool ShowName { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Show Values in Data Box", GroupName = "1. Privacy", Order = 2)]
        public bool ShowValues { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Alias / False Name", GroupName = "1. Privacy", Order = 3)]
        public string FalseName { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Camouflage Scale (0-8)", GroupName = "1. Privacy", Order = 4)]
        public bool CamoScale { get; set; }

        // ── RSI 1 (Fast) ─────────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Visible", GroupName = "2. RSI 1 (Fast)", Order = 1)]
        public bool RSI1_Visible { get; set; }

        [NinjaScriptProperty]
        [Range(2, int.MaxValue)]
        [Display(Name = "Period", GroupName = "2. RSI 1 (Fast)", Order = 2)]
        public int RSI1_Period { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Applied Price", GroupName = "2. RSI 1 (Fast)", Order = 3)]
        public StealthAppliedPrice RSI1_Price { get; set; }

        // ── RSI 2 (Medium) ───────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Visible", GroupName = "3. RSI 2 (Medium)", Order = 1)]
        public bool RSI2_Visible { get; set; }

        [NinjaScriptProperty]
        [Range(2, int.MaxValue)]
        [Display(Name = "Period", GroupName = "3. RSI 2 (Medium)", Order = 2)]
        public int RSI2_Period { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Applied Price", GroupName = "3. RSI 2 (Medium)", Order = 3)]
        public StealthAppliedPrice RSI2_Price { get; set; }

        // ── RSI 3 (Slow) ─────────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Visible", GroupName = "4. RSI 3 (Slow)", Order = 1)]
        public bool RSI3_Visible { get; set; }

        [NinjaScriptProperty]
        [Range(2, int.MaxValue)]
        [Display(Name = "Period", GroupName = "4. RSI 3 (Slow)", Order = 2)]
        public int RSI3_Period { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Applied Price", GroupName = "4. RSI 3 (Slow)", Order = 3)]
        public StealthAppliedPrice RSI3_Price { get; set; }

        // ── Level 1 ──────────────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Active", GroupName = "5. Level 1", Order = 1)]
        public bool L1_Active { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Value", GroupName = "5. Level 1", Order = 2)]
        public double L1_Value { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Line Style", GroupName = "5. Level 1", Order = 3)]
        public DashStyleHelper L1_LineStyle { get; set; }

        [NinjaScriptProperty]
        [Range(1, 10)]
        [Display(Name = "Line Width", GroupName = "5. Level 1", Order = 4)]
        public int L1_LineWidth { get; set; }

        [XmlIgnore]
        [Display(Name = "Line Color", GroupName = "5. Level 1", Order = 5)]
        public Color L1_LineColor { get; set; }

        [Browsable(false)]
        public string L1_LineColorS
        {
            get { return L1_LineColor.ToString(); }
            set { try { L1_LineColor = (Color)ColorConverter.ConvertFromString(value); } catch { L1_LineColor = Colors.LightGray; } }
        }

        [XmlIgnore]
        [Display(Name = "Zone Color", GroupName = "5. Level 1", Order = 6)]
        public Color L1_ZoneColor { get; set; }

        [Browsable(false)]
        public string L1_ZoneColorS
        {
            get { return L1_ZoneColor.ToString(); }
            set { try { L1_ZoneColor = (Color)ColorConverter.ConvertFromString(value); } catch { L1_ZoneColor = Colors.Transparent; } }
        }

        // ── Level 2 ──────────────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Active", GroupName = "6. Level 2", Order = 1)]
        public bool L2_Active { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Value", GroupName = "6. Level 2", Order = 2)]
        public double L2_Value { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Line Style", GroupName = "6. Level 2", Order = 3)]
        public DashStyleHelper L2_LineStyle { get; set; }

        [NinjaScriptProperty]
        [Range(1, 10)]
        [Display(Name = "Line Width", GroupName = "6. Level 2", Order = 4)]
        public int L2_LineWidth { get; set; }

        [XmlIgnore]
        [Display(Name = "Line Color", GroupName = "6. Level 2", Order = 5)]
        public Color L2_LineColor { get; set; }

        [Browsable(false)]
        public string L2_LineColorS
        {
            get { return L2_LineColor.ToString(); }
            set { try { L2_LineColor = (Color)ColorConverter.ConvertFromString(value); } catch { L2_LineColor = Colors.LightGray; } }
        }

        [XmlIgnore]
        [Display(Name = "Zone Color", GroupName = "6. Level 2", Order = 6)]
        public Color L2_ZoneColor { get; set; }

        [Browsable(false)]
        public string L2_ZoneColorS
        {
            get { return L2_ZoneColor.ToString(); }
            set { try { L2_ZoneColor = (Color)ColorConverter.ConvertFromString(value); } catch { L2_ZoneColor = Colors.Transparent; } }
        }

        // ── Level 3 ──────────────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Active", GroupName = "7. Level 3", Order = 1)]
        public bool L3_Active { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Value", GroupName = "7. Level 3", Order = 2)]
        public double L3_Value { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Line Style", GroupName = "7. Level 3", Order = 3)]
        public DashStyleHelper L3_LineStyle { get; set; }

        [NinjaScriptProperty]
        [Range(1, 10)]
        [Display(Name = "Line Width", GroupName = "7. Level 3", Order = 4)]
        public int L3_LineWidth { get; set; }

        [XmlIgnore]
        [Display(Name = "Line Color", GroupName = "7. Level 3", Order = 5)]
        public Color L3_LineColor { get; set; }

        [Browsable(false)]
        public string L3_LineColorS
        {
            get { return L3_LineColor.ToString(); }
            set { try { L3_LineColor = (Color)ColorConverter.ConvertFromString(value); } catch { L3_LineColor = Colors.LightGray; } }
        }

        [XmlIgnore]
        [Display(Name = "Zone Color", GroupName = "7. Level 3", Order = 6)]
        public Color L3_ZoneColor { get; set; }

        [Browsable(false)]
        public string L3_ZoneColorS
        {
            get { return L3_ZoneColor.ToString(); }
            set { try { L3_ZoneColor = (Color)ColorConverter.ConvertFromString(value); } catch { L3_ZoneColor = Colors.Transparent; } }
        }

        // ── Level 4 ──────────────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Active", GroupName = "8. Level 4", Order = 1)]
        public bool L4_Active { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Value", GroupName = "8. Level 4", Order = 2)]
        public double L4_Value { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Line Style", GroupName = "8. Level 4", Order = 3)]
        public DashStyleHelper L4_LineStyle { get; set; }

        [NinjaScriptProperty]
        [Range(1, 10)]
        [Display(Name = "Line Width", GroupName = "8. Level 4", Order = 4)]
        public int L4_LineWidth { get; set; }

        [XmlIgnore]
        [Display(Name = "Line Color", GroupName = "8. Level 4", Order = 5)]
        public Color L4_LineColor { get; set; }

        [Browsable(false)]
        public string L4_LineColorS
        {
            get { return L4_LineColor.ToString(); }
            set { try { L4_LineColor = (Color)ColorConverter.ConvertFromString(value); } catch { L4_LineColor = Colors.LightGray; } }
        }

        [XmlIgnore]
        [Display(Name = "Zone Color", GroupName = "8. Level 4", Order = 6)]
        public Color L4_ZoneColor { get; set; }

        [Browsable(false)]
        public string L4_ZoneColorS
        {
            get { return L4_ZoneColor.ToString(); }
            set { try { L4_ZoneColor = (Color)ColorConverter.ConvertFromString(value); } catch { L4_ZoneColor = Colors.Transparent; } }
        }

        // ── Level 5 (Equilibrium) ────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Active", GroupName = "9. Level 5 (Equilibrium)", Order = 1)]
        public bool L5_Active { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Value", GroupName = "9. Level 5 (Equilibrium)", Order = 2)]
        public double L5_Value { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Line Style", GroupName = "9. Level 5 (Equilibrium)", Order = 3)]
        public DashStyleHelper L5_LineStyle { get; set; }

        [NinjaScriptProperty]
        [Range(1, 10)]
        [Display(Name = "Line Width", GroupName = "9. Level 5 (Equilibrium)", Order = 4)]
        public int L5_LineWidth { get; set; }

        [XmlIgnore]
        [Display(Name = "Line Color", GroupName = "9. Level 5 (Equilibrium)", Order = 5)]
        public Color L5_LineColor { get; set; }

        [Browsable(false)]
        public string L5_LineColorS
        {
            get { return L5_LineColor.ToString(); }
            set { try { L5_LineColor = (Color)ColorConverter.ConvertFromString(value); } catch { L5_LineColor = Colors.LightGray; } }
        }

        [XmlIgnore]
        [Display(Name = "Zone Color", GroupName = "9. Level 5 (Equilibrium)", Order = 6)]
        public Color L5_ZoneColor { get; set; }

        [Browsable(false)]
        public string L5_ZoneColorS
        {
            get { return L5_ZoneColor.ToString(); }
            set { try { L5_ZoneColor = (Color)ColorConverter.ConvertFromString(value); } catch { L5_ZoneColor = Colors.Transparent; } }
        }

        // ── Level 6 ──────────────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Active", GroupName = "10. Level 6", Order = 1)]
        public bool L6_Active { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Value", GroupName = "10. Level 6", Order = 2)]
        public double L6_Value { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Line Style", GroupName = "10. Level 6", Order = 3)]
        public DashStyleHelper L6_LineStyle { get; set; }

        [NinjaScriptProperty]
        [Range(1, 10)]
        [Display(Name = "Line Width", GroupName = "10. Level 6", Order = 4)]
        public int L6_LineWidth { get; set; }

        [XmlIgnore]
        [Display(Name = "Line Color", GroupName = "10. Level 6", Order = 5)]
        public Color L6_LineColor { get; set; }

        [Browsable(false)]
        public string L6_LineColorS
        {
            get { return L6_LineColor.ToString(); }
            set { try { L6_LineColor = (Color)ColorConverter.ConvertFromString(value); } catch { L6_LineColor = Colors.LightGray; } }
        }

        [XmlIgnore]
        [Display(Name = "Zone Color", GroupName = "10. Level 6", Order = 6)]
        public Color L6_ZoneColor { get; set; }

        [Browsable(false)]
        public string L6_ZoneColorS
        {
            get { return L6_ZoneColor.ToString(); }
            set { try { L6_ZoneColor = (Color)ColorConverter.ConvertFromString(value); } catch { L6_ZoneColor = Colors.Transparent; } }
        }

        // ── Level 7 ──────────────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Active", GroupName = "11. Level 7", Order = 1)]
        public bool L7_Active { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Value", GroupName = "11. Level 7", Order = 2)]
        public double L7_Value { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Line Style", GroupName = "11. Level 7", Order = 3)]
        public DashStyleHelper L7_LineStyle { get; set; }

        [NinjaScriptProperty]
        [Range(1, 10)]
        [Display(Name = "Line Width", GroupName = "11. Level 7", Order = 4)]
        public int L7_LineWidth { get; set; }

        [XmlIgnore]
        [Display(Name = "Line Color", GroupName = "11. Level 7", Order = 5)]
        public Color L7_LineColor { get; set; }

        [Browsable(false)]
        public string L7_LineColorS
        {
            get { return L7_LineColor.ToString(); }
            set { try { L7_LineColor = (Color)ColorConverter.ConvertFromString(value); } catch { L7_LineColor = Colors.LightGray; } }
        }

        [XmlIgnore]
        [Display(Name = "Zone Color", GroupName = "11. Level 7", Order = 6)]
        public Color L7_ZoneColor { get; set; }

        [Browsable(false)]
        public string L7_ZoneColorS
        {
            get { return L7_ZoneColor.ToString(); }
            set { try { L7_ZoneColor = (Color)ColorConverter.ConvertFromString(value); } catch { L7_ZoneColor = Colors.Transparent; } }
        }

        // ── Level 8 ──────────────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Active", GroupName = "12. Level 8", Order = 1)]
        public bool L8_Active { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Value", GroupName = "12. Level 8", Order = 2)]
        public double L8_Value { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Line Style", GroupName = "12. Level 8", Order = 3)]
        public DashStyleHelper L8_LineStyle { get; set; }

        [NinjaScriptProperty]
        [Range(1, 10)]
        [Display(Name = "Line Width", GroupName = "12. Level 8", Order = 4)]
        public int L8_LineWidth { get; set; }

        [XmlIgnore]
        [Display(Name = "Line Color", GroupName = "12. Level 8", Order = 5)]
        public Color L8_LineColor { get; set; }

        [Browsable(false)]
        public string L8_LineColorS
        {
            get { return L8_LineColor.ToString(); }
            set { try { L8_LineColor = (Color)ColorConverter.ConvertFromString(value); } catch { L8_LineColor = Colors.LightGray; } }
        }

        [XmlIgnore]
        [Display(Name = "Zone Color", GroupName = "12. Level 8", Order = 6)]
        public Color L8_ZoneColor { get; set; }

        [Browsable(false)]
        public string L8_ZoneColorS
        {
            get { return L8_ZoneColor.ToString(); }
            set { try { L8_ZoneColor = (Color)ColorConverter.ConvertFromString(value); } catch { L8_ZoneColor = Colors.Transparent; } }
        }

        // ── Level 9 ──────────────────────────────────────────────────────────

        [NinjaScriptProperty]
        [Display(Name = "Active", GroupName = "13. Level 9", Order = 1)]
        public bool L9_Active { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Value", GroupName = "13. Level 9", Order = 2)]
        public double L9_Value { get; set; }

        [NinjaScriptProperty]
        [Display(Name = "Line Style", GroupName = "13. Level 9", Order = 3)]
        public DashStyleHelper L9_LineStyle { get; set; }

        [NinjaScriptProperty]
        [Range(1, 10)]
        [Display(Name = "Line Width", GroupName = "13. Level 9", Order = 4)]
        public int L9_LineWidth { get; set; }

        [XmlIgnore]
        [Display(Name = "Line Color", GroupName = "13. Level 9", Order = 5)]
        public Color L9_LineColor { get; set; }

        [Browsable(false)]
        public string L9_LineColorS
        {
            get { return L9_LineColor.ToString(); }
            set { try { L9_LineColor = (Color)ColorConverter.ConvertFromString(value); } catch { L9_LineColor = Colors.LightGray; } }
        }

        [XmlIgnore]
        [Display(Name = "Zone Color", GroupName = "13. Level 9", Order = 6)]
        public Color L9_ZoneColor { get; set; }

        [Browsable(false)]
        public string L9_ZoneColorS
        {
            get { return L9_ZoneColor.ToString(); }
            set { try { L9_ZoneColor = (Color)ColorConverter.ConvertFromString(value); } catch { L9_ZoneColor = Colors.Transparent; } }
        }

        // ── Plot Series Accessors (for use by other NinjaScript components) ──

        [Browsable(false)]
        [XmlIgnore]
        public Series<double> RSI1 { get { return Values[0]; } }

        [Browsable(false)]
        [XmlIgnore]
        public Series<double> RSI2 { get { return Values[1]; } }

        [Browsable(false)]
        [XmlIgnore]
        public Series<double> RSI3 { get { return Values[2]; } }

        #endregion
    }
}
