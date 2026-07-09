//+------------------------------------------------------------------+
//|                                     Stealth_Triple_RSI_V9.mq5    |
//|                                      Analista Quant & Algorítmico|
//+------------------------------------------------------------------+
#property copyright "Privado - Algorithmic Trading"
#property link      ""
#property version   "9.00"

#property indicator_separate_window
#property indicator_buffers 28
#property indicator_plots   20

//--- 1. ZONAS (Plots 0 a 7, se dibujan al fondo)
#property indicator_type1   DRAW_FILLING
#property indicator_type2   DRAW_FILLING
#property indicator_type3   DRAW_FILLING
#property indicator_type4   DRAW_FILLING
#property indicator_type5   DRAW_FILLING
#property indicator_type6   DRAW_FILLING
#property indicator_type7   DRAW_FILLING
#property indicator_type8   DRAW_FILLING

//--- 2. ANCLAS DE ESCALA (Plots 8 a 16, invisibles, evitan que el gráfico se encoja)
#property indicator_type9   DRAW_LINE
#property indicator_type10  DRAW_LINE
#property indicator_type11  DRAW_LINE
#property indicator_type12  DRAW_LINE
#property indicator_type13  DRAW_LINE
#property indicator_type14  DRAW_LINE
#property indicator_type15  DRAW_LINE
#property indicator_type16  DRAW_LINE
#property indicator_type17  DRAW_LINE

//--- 3. LÍNEAS DEL RSI (Plots 17 a 19, al frente)
#property indicator_type18  DRAW_LINE
#property indicator_style18 STYLE_SOLID
#property indicator_width18 2

#property indicator_type19  DRAW_LINE
#property indicator_style19 STYLE_SOLID
#property indicator_width19 2

#property indicator_type20  DRAW_LINE
#property indicator_style20 STYLE_SOLID
#property indicator_width20 2

//+------------------------------------------------------------------+
//| ESTRUCTURAS DE DATOS                                             |
//+------------------------------------------------------------------+
struct SLevelInput
  {
   bool              activo;
   double            valor;
   color             cLinea;
   ENUM_LINE_STYLE   eLinea;
   int               wLinea;
   color             cZona;
  };

struct SBuffer
  {
   double            data[];
  };

//+------------------------------------------------------------------+
//| PARÁMETROS DE ENTRADA (INPUTS)                                   |
//+------------------------------------------------------------------+
input group "=== PRIVACIDAD Y CAMUFLAJE ==="
input bool               InpMostrarNombre      = false;      // Mostrar Nombre del Indicador
input bool               InpMostrarCoordenadas = false;      // Mostrar Valores en Vivo (Tickers)
input string             InpNombreFalso        = "CustomOsc";// Nombre Alternativo
input bool               InpEscalaCamuflada    = true;       // Escala Camuflada (Valores de 0 a 8)

input group "=== RSI 1 (RÁPIDO) ==="
input bool               InpRSI1_Visible = true;             // ¿Hacer Visible RSI 1?
input int                InpRSI1_Period  = 14;               // Periodo RSI 1
input ENUM_APPLIED_PRICE InpRSI1_Price   = PRICE_CLOSE;      // Precio Aplicado RSI 1
input color              InpRSI1_Color   = clrDodgerBlue;    // Color RSI 1
input ENUM_LINE_STYLE    InpRSI1_Style   = STYLE_SOLID;      // Estilo RSI 1
input int                InpRSI1_Width   = 2;                // Grosor RSI 1

input group "=== RSI 2 (MEDIO) ==="
input bool               InpRSI2_Visible = true;             // ¿Hacer Visible RSI 2?
input int                InpRSI2_Period  = 21;               // Periodo RSI 2
input ENUM_APPLIED_PRICE InpRSI2_Price   = PRICE_CLOSE;      // Precio Aplicado RSI 2
input color              InpRSI2_Color   = clrOrange;        // Color RSI 2
input ENUM_LINE_STYLE    InpRSI2_Style   = STYLE_SOLID;      // Estilo RSI 2
input int                InpRSI2_Width   = 2;                // Grosor RSI 2

input group "=== RSI 3 (LENTO) ==="
input bool               InpRSI3_Visible = true;             // ¿Hacer Visible RSI 3?
input int                InpRSI3_Period  = 50;               // Periodo RSI 3
input ENUM_APPLIED_PRICE InpRSI3_Price   = PRICE_CLOSE;      // Precio Aplicado RSI 3
input color              InpRSI3_Color   = clrLimeGreen;     // Color RSI 3
input ENUM_LINE_STYLE    InpRSI3_Style   = STYLE_SOLID;      // Estilo RSI 3
input int                InpRSI3_Width   = 2;                // Grosor RSI 3

input group "=== NIVEL 1 ==="
input bool               L1_Activo       = true;
input double             L1_Valor        = 0.0;
input color              L1_ColorLinea   = clrLightGray;
input ENUM_LINE_STYLE    L1_EstiloLinea  = STYLE_DOT;
input int                L1_GrosorLinea  = 1;
input color              L1_ColorZona    = clrNONE;

input group "=== NIVEL 2 ==="
input bool               L2_Activo       = true;
input double             L2_Valor        = 12.5;
input color              L2_ColorLinea   = clrLightGray;
input ENUM_LINE_STYLE    L2_EstiloLinea  = STYLE_DOT;
input int                L2_GrosorLinea  = 1;
input color              L2_ColorZona    = clrNONE;

input group "=== NIVEL 3 ==="
input bool               L3_Activo       = true;
input double             L3_Valor        = 25.0;
input color              L3_ColorLinea   = clrLightGray;
input ENUM_LINE_STYLE    L3_EstiloLinea  = STYLE_DOT;
input int                L3_GrosorLinea  = 1;
input color              L3_ColorZona    = C'30,45,40';      

input group "=== NIVEL 4 ==="
input bool               L4_Activo       = true;
input double             L4_Valor        = 37.5;
input color              L4_ColorLinea   = clrLightGray;
input ENUM_LINE_STYLE    L4_EstiloLinea  = STYLE_DOT;
input int                L4_GrosorLinea  = 1;
input color              L4_ColorZona    = clrNONE;

input group "=== NIVEL 5 (LÍNEA CENTRAL EQUILIBRIO) ==="
input bool               L5_Activo       = true;
input double             L5_Valor        = 50.0;
input color              L5_ColorLinea   = clrLightGray;
input ENUM_LINE_STYLE    L5_EstiloLinea  = STYLE_SOLID;     
input int                L5_GrosorLinea  = 4;               
input color              L5_ColorZona    = clrNONE;

input group "=== NIVEL 6 ==="
input bool               L6_Activo       = true;
input double             L6_Valor        = 62.5;
input color              L6_ColorLinea   = clrLightGray;
input ENUM_LINE_STYLE    L6_EstiloLinea  = STYLE_DOT;
input int                L6_GrosorLinea  = 1;
input color              L6_ColorZona    = clrNONE;

input group "=== NIVEL 7 ==="
input bool               L7_Activo       = true;
input double             L7_Valor        = 75.0;
input color              L7_ColorLinea   = clrLightGray;
input ENUM_LINE_STYLE    L7_EstiloLinea  = STYLE_DOT;
input int                L7_GrosorLinea  = 1;
input color              L7_ColorZona    = C'45,30,30';      

input group "=== NIVEL 8 ==="
input bool               L8_Activo       = true;
input double             L8_Valor        = 87.5;
input color              L8_ColorLinea   = clrLightGray;
input ENUM_LINE_STYLE    L8_EstiloLinea  = STYLE_DOT;
input int                L8_GrosorLinea  = 1;
input color              L8_ColorZona    = clrNONE;

input group "=== NIVEL 9 ==="
input bool               L9_Activo       = true;
input double             L9_Valor        = 100.0;
input color              L9_ColorLinea   = clrLightGray;
input ENUM_LINE_STYLE    L9_EstiloLinea  = STYLE_DOT;
input int                L9_GrosorLinea  = 1;
input color              L9_ColorZona    = clrNONE;

//+------------------------------------------------------------------+
//| VARIABLES GLOBALES                                               |
//+------------------------------------------------------------------+
double         BufferRSI1[];
double         BufferRSI2[];
double         BufferRSI3[];

SBuffer        ZoneBuf[16];  // 16 buffers para las 8 zonas (DRAW_FILLING)
SBuffer        AnchorBuf[9]; // 9 buffers fantasmas para anclar la escala

SLevelInput    Activos[];   
int            TotalActivos = 0;

int            handleRSI1;
int            handleRSI2;
int            handleRSI3;

double         Divisor;
string         ObjPrefix; // Prefijo único para borrar objetos

//+------------------------------------------------------------------+
//| INICIALIZACIÓN                                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   //--- 1. DESTRUCCIÓN DEL SISTEMA NATIVO (Elimina el estorbo punteado)
   IndicatorSetInteger(INDICATOR_LEVELS, 0);

   //--- Mapeo Dinámico de Buffers
   for(int i = 0; i < 16; i++) SetIndexBuffer(i, ZoneBuf[i].data, INDICATOR_DATA);
   for(int i = 0; i < 9; i++)  SetIndexBuffer(16 + i, AnchorBuf[i].data, INDICATOR_DATA);
   
   SetIndexBuffer(25, BufferRSI1, INDICATOR_DATA);
   SetIndexBuffer(26, BufferRSI2, INDICATOR_DATA);
   SetIndexBuffer(27, BufferRSI3, INDICATOR_DATA);

   Divisor = InpEscalaCamuflada ? 12.5 : 1.0;

   //--- Nombramiento
   string short_name = " ";
   if(InpMostrarNombre || InpMostrarCoordenadas)
     {
      short_name = "";
      if(InpMostrarNombre) short_name += InpNombreFalso;
      if(InpMostrarCoordenadas) short_name += (InpMostrarNombre ? " : " : "") + "Valores Activos"; 
     }
   IndicatorSetString(INDICATOR_SHORTNAME, short_name);

   //--- CARGA Y ORDENAMIENTO DE NIVELES
   SLevelInput temp[9];
   temp[0].activo=L1_Activo; temp[0].valor=L1_Valor; temp[0].cLinea=L1_ColorLinea; temp[0].eLinea=L1_EstiloLinea; temp[0].wLinea=L1_GrosorLinea; temp[0].cZona=L1_ColorZona;
   temp[1].activo=L2_Activo; temp[1].valor=L2_Valor; temp[1].cLinea=L2_ColorLinea; temp[1].eLinea=L2_EstiloLinea; temp[1].wLinea=L2_GrosorLinea; temp[1].cZona=L2_ColorZona;
   temp[2].activo=L3_Activo; temp[2].valor=L3_Valor; temp[2].cLinea=L3_ColorLinea; temp[2].eLinea=L3_EstiloLinea; temp[2].wLinea=L3_GrosorLinea; temp[2].cZona=L3_ColorZona;
   temp[3].activo=L4_Activo; temp[4].valor=L4_Valor; temp[3].cLinea=L4_ColorLinea; temp[3].eLinea=L4_EstiloLinea; temp[3].wLinea=L4_GrosorLinea; temp[3].cZona=L4_ColorZona;
   temp[4].activo=L5_Activo; temp[4].valor=L5_Valor; temp[4].cLinea=L5_ColorLinea; temp[4].eLinea=L5_EstiloLinea; temp[4].wLinea=L5_GrosorLinea; temp[4].cZona=L5_ColorZona;
   temp[5].activo=L6_Activo; temp[5].valor=L6_Valor; temp[5].cLinea=L6_ColorLinea; temp[5].eLinea=L6_EstiloLinea; temp[5].wLinea=L6_GrosorLinea; temp[5].cZona=L6_ColorZona;
   temp[6].activo=L7_Activo; temp[6].valor=L7_Valor; temp[6].cLinea=L7_ColorLinea; temp[6].eLinea=L7_EstiloLinea; temp[6].wLinea=L7_GrosorLinea; temp[6].cZona=L7_ColorZona;
   temp[7].activo=L8_Activo; temp[7].valor=L8_Valor; temp[7].cLinea=L8_ColorLinea; temp[7].eLinea=L8_EstiloLinea; temp[7].wLinea=L8_GrosorLinea; temp[7].cZona=L8_ColorZona;
   temp[8].activo=L9_Activo; temp[8].valor=L9_Valor; temp[8].cLinea=L9_ColorLinea; temp[8].eLinea=L9_EstiloLinea; temp[8].wLinea=L9_GrosorLinea; temp[8].cZona=L9_ColorZona;

   TotalActivos = 0;
   for(int i = 0; i < 9; i++)
     {
      if(temp[i].activo)
        {
         TotalActivos++;
         ArrayResize(Activos, TotalActivos);
         Activos[TotalActivos-1] = temp[i];
        }
     }

   for(int i = 0; i < TotalActivos - 1; i++)
     {
      for(int j = 0; j < TotalActivos - i - 1; j++)
        {
         if(Activos[j].valor > Activos[j + 1].valor)
           {
            SLevelInput swap = Activos[j];
            Activos[j] = Activos[j + 1];
            Activos[j + 1] = swap;
           }
        }
     }

   //--- CONFIGURACIÓN DE OBJETOS GRÁFICOS Y ANCLAS
   int subwindow = ChartWindowFind();
   ObjPrefix = "StealthRSI_" + IntegerToString(ChartID()) + "_" + IntegerToString(subwindow) + "_";
   
   int current_zone_plot = 0;   // Plots 0 a 7
   int current_anchor_plot = 8; // Plots 8 a 16

   for(int i = 0; i < TotalActivos; i++)
     {
      double val = Activos[i].valor / Divisor;
      
      // 1. ANCLA FANTASMA (Mantiene la escala derecha viva pero es 100% invisible)
      PlotIndexSetInteger(current_anchor_plot, PLOT_DRAW_TYPE, DRAW_LINE);
      PlotIndexSetInteger(current_anchor_plot, PLOT_LINE_COLOR, clrNONE); 
      PlotIndexSetString(current_anchor_plot, PLOT_LABEL, "");
      PlotIndexSetInteger(current_anchor_plot, PLOT_SHOW_DATA, false);
      PlotIndexSetDouble(current_anchor_plot, PLOT_EMPTY_VALUE, EMPTY_VALUE);
      current_anchor_plot++;

      // 2. VECTOR GRÁFICO (La línea visual real que va al fondo estricto)
      string obj_name = ObjPrefix + "Level_" + IntegerToString(i);
      ObjectDelete(0, obj_name);
      if(ObjectCreate(0, obj_name, OBJ_HLINE, subwindow, 0, val))
        {
         ObjectSetInteger(0, obj_name, OBJPROP_COLOR, Activos[i].cLinea);
         ObjectSetInteger(0, obj_name, OBJPROP_STYLE, Activos[i].eLinea);
         ObjectSetInteger(0, obj_name, OBJPROP_WIDTH, Activos[i].wLinea);
         ObjectSetInteger(0, obj_name, OBJPROP_BACK, true); // ESTO LO FUERZA DETRÁS DEL RSI
         ObjectSetInteger(0, obj_name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, obj_name, OBJPROP_HIDDEN, true);
         ObjectSetString(0, obj_name, OBJPROP_TOOLTIP, "\n");
        }

      // 3. ZONAS DE COLOR
      if(i < TotalActivos - 1 && Activos[i].cZona != clrNONE)
        {
         PlotIndexSetInteger(current_zone_plot, PLOT_DRAW_TYPE, DRAW_FILLING);
         PlotIndexSetInteger(current_zone_plot, PLOT_LINE_COLOR, 0, Activos[i].cZona); 
         PlotIndexSetInteger(current_zone_plot, PLOT_LINE_COLOR, 1, Activos[i].cZona);
         PlotIndexSetString(current_zone_plot, PLOT_LABEL, "");
         PlotIndexSetInteger(current_zone_plot, PLOT_SHOW_DATA, false);
         PlotIndexSetDouble(current_zone_plot, PLOT_EMPTY_VALUE, EMPTY_VALUE);
         current_zone_plot++;
        }
     }

   // Limpieza de Anclas inactivas
   while(current_anchor_plot < 17)
     {
      PlotIndexSetInteger(current_anchor_plot, PLOT_DRAW_TYPE, DRAW_LINE);
      PlotIndexSetInteger(current_anchor_plot, PLOT_LINE_COLOR, clrNONE);
      PlotIndexSetString(current_anchor_plot, PLOT_LABEL, "");
      PlotIndexSetInteger(current_anchor_plot, PLOT_SHOW_DATA, false);
      PlotIndexSetDouble(current_anchor_plot, PLOT_EMPTY_VALUE, EMPTY_VALUE);
      current_anchor_plot++;
     }

   // Limpieza de Zonas inactivas
   while(current_zone_plot < 8)
     {
      PlotIndexSetInteger(current_zone_plot, PLOT_DRAW_TYPE, DRAW_FILLING);
      PlotIndexSetInteger(current_zone_plot, PLOT_LINE_COLOR, 0, clrNONE);
      PlotIndexSetInteger(current_zone_plot, PLOT_LINE_COLOR, 1, clrNONE);
      PlotIndexSetString(current_zone_plot, PLOT_LABEL, "");
      PlotIndexSetInteger(current_zone_plot, PLOT_SHOW_DATA, false);
      PlotIndexSetDouble(current_zone_plot, PLOT_EMPTY_VALUE, EMPTY_VALUE);
      current_zone_plot++;
     }

   //--- GESTIÓN DE VISIBILIDAD DE RSIs (Plots 17, 18, 19)
   // RSI 1
   PlotIndexSetInteger(17, PLOT_DRAW_TYPE, DRAW_LINE);
   PlotIndexSetInteger(17, PLOT_LINE_STYLE, InpRSI1_Style);
   PlotIndexSetInteger(17, PLOT_LINE_WIDTH, InpRSI1_Width);
   PlotIndexSetDouble(17, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   if(InpRSI1_Visible)
     {
      PlotIndexSetInteger(17, PLOT_LINE_COLOR, InpRSI1_Color);
      PlotIndexSetInteger(17, PLOT_SHOW_DATA, InpMostrarCoordenadas);
     }
   else
     {
      PlotIndexSetInteger(17, PLOT_LINE_COLOR, clrNONE);
      PlotIndexSetInteger(17, PLOT_SHOW_DATA, false);
     }

   // RSI 2
   PlotIndexSetInteger(18, PLOT_DRAW_TYPE, DRAW_LINE);
   PlotIndexSetInteger(18, PLOT_LINE_STYLE, InpRSI2_Style);
   PlotIndexSetInteger(18, PLOT_LINE_WIDTH, InpRSI2_Width);
   PlotIndexSetDouble(18, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   if(InpRSI2_Visible)
     {
      PlotIndexSetInteger(18, PLOT_LINE_COLOR, InpRSI2_Color);
      PlotIndexSetInteger(18, PLOT_SHOW_DATA, InpMostrarCoordenadas);
     }
   else
     {
      PlotIndexSetInteger(18, PLOT_LINE_COLOR, clrNONE);
      PlotIndexSetInteger(18, PLOT_SHOW_DATA, false);
     }

   // RSI 3
   PlotIndexSetInteger(19, PLOT_DRAW_TYPE, DRAW_LINE);
   PlotIndexSetInteger(19, PLOT_LINE_STYLE, InpRSI3_Style);
   PlotIndexSetInteger(19, PLOT_LINE_WIDTH, InpRSI3_Width);
   PlotIndexSetDouble(19, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   if(InpRSI3_Visible)
     {
      PlotIndexSetInteger(19, PLOT_LINE_COLOR, InpRSI3_Color); 
      PlotIndexSetInteger(19, PLOT_SHOW_DATA, InpMostrarCoordenadas);
     }
   else
     {
      PlotIndexSetInteger(19, PLOT_LINE_COLOR, clrNONE);
      PlotIndexSetInteger(19, PLOT_SHOW_DATA, false);
     }

   PlotIndexSetString(17, PLOT_LABEL, "");
   PlotIndexSetString(18, PLOT_LABEL, "");
   PlotIndexSetString(19, PLOT_LABEL, "");

   //--- Inicializar Motores
   handleRSI1 = iRSI(_Symbol, _Period, InpRSI1_Period, InpRSI1_Price);
   handleRSI2 = iRSI(_Symbol, _Period, InpRSI2_Period, InpRSI2_Price);
   handleRSI3 = iRSI(_Symbol, _Period, InpRSI3_Period, InpRSI3_Price);
   
   if(handleRSI1 == INVALID_HANDLE || handleRSI2 == INVALID_HANDLE || handleRSI3 == INVALID_HANDLE) 
      return(INIT_FAILED);

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| DE-INICIALIZACIÓN (Limpieza de vectores)                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   // Borrar los objetos visuales para no dejar basura en el gráfico
   for(int i = 0; i < 9; i++)
     {
      string obj_name = ObjPrefix + "Level_" + IntegerToString(i);
      ObjectDelete(0, obj_name);
     }
  }

//+------------------------------------------------------------------+
//| CÁLCULO EN TIEMPO REAL                                           |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   if(BarsCalculated(handleRSI1) < rates_total || 
      BarsCalculated(handleRSI2) < rates_total || 
      BarsCalculated(handleRSI3) < rates_total) return 0;
   
   int to_copy = (prev_calculated == 0) ? rates_total : (rates_total - prev_calculated + 1);
   int start_idx = rates_total - to_copy;
   
   double tmp1[], tmp2[], tmp3[];
   if(CopyBuffer(handleRSI1, 0, 0, to_copy, tmp1) <= 0) return 0;
   if(CopyBuffer(handleRSI2, 0, 0, to_copy, tmp2) <= 0) return 0;
   if(CopyBuffer(handleRSI3, 0, 0, to_copy, tmp3) <= 0) return 0;

   // 1. Rellenar las Anclas Fantasmas para mantener la escala derecha
   int current_anchor = 0;
   for(int i = 0; i < TotalActivos; i++)
     {
      double val_linea = Activos[i].valor / Divisor;
      for(int j = 0; j < to_copy; j++)
        {
         AnchorBuf[current_anchor].data[start_idx + j] = val_linea;
        }
      current_anchor++;
     }
     
   for(int z = current_anchor; z < 9; z++)
     {
      for(int j = 0; j < to_copy; j++) AnchorBuf[z].data[start_idx + j] = EMPTY_VALUE;
     }

   // 2. Rellenar Zonas Activas de Fondo
   int current_zone = 0;
   for(int i = 0; i < TotalActivos - 1; i++)
     {
      if(Activos[i].cZona != clrNONE)
        {
         double val_up = Activos[i+1].valor / Divisor;
         double val_dn = Activos[i].valor / Divisor;
         
         for(int j = 0; j < to_copy; j++)
           {
            ZoneBuf[current_zone * 2].data[start_idx + j] = val_up;
            ZoneBuf[current_zone * 2 + 1].data[start_idx + j] = val_dn;
           }
         current_zone++;
        }
     }

   for(int z = current_zone; z < 8; z++)
     {
      for(int j = 0; j < to_copy; j++)
        {
         ZoneBuf[z * 2].data[start_idx + j] = EMPTY_VALUE;
         ZoneBuf[z * 2 + 1].data[start_idx + j] = EMPTY_VALUE;
        }
     }

   // 3. Asignar Valores a los RSIs Frontales
   for(int i = 0; i < to_copy; i++)
     {
      BufferRSI1[start_idx + i] = InpRSI1_Visible ? (tmp1[i] / Divisor) : EMPTY_VALUE;
      BufferRSI2[start_idx + i] = InpRSI2_Visible ? (tmp2[i] / Divisor) : EMPTY_VALUE;
      BufferRSI3[start_idx + i] = InpRSI3_Visible ? (tmp3[i] / Divisor) : EMPTY_VALUE;
     }

   return(rates_total);
  }
