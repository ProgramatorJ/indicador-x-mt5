//+------------------------------------------------------------------+
//|                                     Stealth_Triple_RSI_V6.mq5    |
//|                                      Analista Quant & Algorítmico|
//+------------------------------------------------------------------+
#property copyright "Privado - Algorithmic Trading"
#property link      ""
#property version   "6.10"

#property indicator_separate_window
#property indicator_buffers 19
#property indicator_plots   11

//--- RSI 1 (Rápido)
#property indicator_type1   DRAW_LINE
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
//--- RSI 2 (Medio)
#property indicator_type2   DRAW_LINE
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2
//--- RSI 3 (Lento)
#property indicator_type3   DRAW_LINE
#property indicator_style3  STYLE_SOLID
#property indicator_width3  2

//--- Zonas de Fondo (Máximo 8 zonas posibles entre 9 niveles)
#property indicator_type4   DRAW_FILLING
#property indicator_type5   DRAW_FILLING
#property indicator_type6   DRAW_FILLING
#property indicator_type7   DRAW_FILLING
#property indicator_type8   DRAW_FILLING
#property indicator_type9   DRAW_FILLING
#property indicator_type10  DRAW_FILLING
#property indicator_type11  DRAW_FILLING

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

SBuffer        ZoneBuf[16]; 
SLevelInput    Activos[];   
int            TotalActivos = 0;

int            handleRSI1;
int            handleRSI2;
int            handleRSI3;

double         Divisor;

//+------------------------------------------------------------------+
//| INICIALIZACIÓN                                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   //--- Mapeo de Buffers Principales
   SetIndexBuffer(0, BufferRSI1, INDICATOR_DATA);
   SetIndexBuffer(1, BufferRSI2, INDICATOR_DATA);
   SetIndexBuffer(2, BufferRSI3, INDICATOR_DATA);

   //--- Mapeo Dinámico de Buffers de Zonas (DRAW_FILLING requiere 2 buffers por zona)
   for(int i = 0; i < 16; i++)
     {
      SetIndexBuffer(3 + i, ZoneBuf[i].data, INDICATOR_DATA);
     }

   //--- Factor de escala camuflada (0-8 en vez de 0-100)
   Divisor = InpEscalaCamuflada ? 12.5 : 1.0;

   //--- GESTIÓN DE VISIBILIDAD DE RSI
   if(InpRSI1_Visible)
     {
      PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_LINE);
      PlotIndexSetInteger(0, PLOT_LINE_COLOR, InpRSI1_Color);
      PlotIndexSetInteger(0, PLOT_LINE_STYLE, InpRSI1_Style);
      PlotIndexSetInteger(0, PLOT_LINE_WIDTH, InpRSI1_Width);
     }
   else PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_NONE);
   
   if(InpRSI2_Visible)
     {
      PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_LINE);
      PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpRSI2_Color);
      PlotIndexSetInteger(1, PLOT_LINE_STYLE, InpRSI2_Style);
      PlotIndexSetInteger(1, PLOT_LINE_WIDTH, InpRSI2_Width);
     }
   else PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_NONE);
   
   if(InpRSI3_Visible)
     {
      PlotIndexSetInteger(2, PLOT_DRAW_TYPE, DRAW_LINE);
      PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpRSI3_Color); 
      PlotIndexSetInteger(2, PLOT_LINE_STYLE, InpRSI3_Style);
      PlotIndexSetInteger(2, PLOT_LINE_WIDTH, InpRSI3_Width);
     }
   else PlotIndexSetInteger(2, PLOT_DRAW_TYPE, DRAW_NONE);

   //--- Ocultamiento de Tickers
   PlotIndexSetString(0, PLOT_LABEL, "");
   PlotIndexSetString(1, PLOT_LABEL, "");
   PlotIndexSetString(2, PLOT_LABEL, "");
   PlotIndexSetInteger(0, PLOT_SHOW_DATA, InpMostrarCoordenadas);
   PlotIndexSetInteger(1, PLOT_SHOW_DATA, InpMostrarCoordenadas);
   PlotIndexSetInteger(2, PLOT_SHOW_DATA, InpMostrarCoordenadas);

   //--- El control de escala Y (mínimo/máximo) se deja 100% libre para que el usuario
   //--- lo configure a su gusto desde la pestaña "Escala" en las propiedades del indicador.

   //--- Nombramiento Camuflado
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
   temp[3].activo=L4_Activo; temp[3].valor=L4_Valor; temp[3].cLinea=L4_ColorLinea; temp[3].eLinea=L4_EstiloLinea; temp[3].wLinea=L4_GrosorLinea; temp[3].cZona=L4_ColorZona;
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

   // Ordenar Ascendente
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

   //--- CONFIGURACIÓN DE LÍNEAS NATIVAS Y DRAW_FILLING 
   IndicatorSetInteger(INDICATOR_LEVELS, TotalActivos);
   int current_plot = 3; // Empezamos en el Plot Índice 3 (Los primeros 3 son de RSIs)

   for(int i = 0; i < TotalActivos; i++)
     {
      // 1. Dibuja la Línea Nativa del Nivel
      IndicatorSetDouble(INDICATOR_LEVELVALUE, i, Activos[i].valor / Divisor);
      IndicatorSetInteger(INDICATOR_LEVELCOLOR, i, Activos[i].cLinea);
      IndicatorSetInteger(INDICATOR_LEVELSTYLE, i, Activos[i].eLinea);
      IndicatorSetInteger(INDICATOR_LEVELWIDTH, i, Activos[i].wLinea);
      
      // 2. Si este nivel tiene zona de color hacia arriba (y no es el último), activamos DRAW_FILLING
      if(i < TotalActivos - 1 && Activos[i].cZona != clrNONE)
        {
         PlotIndexSetInteger(current_plot, PLOT_DRAW_TYPE, DRAW_FILLING);
         PlotIndexSetInteger(current_plot, PLOT_LINE_COLOR, 0, Activos[i].cZona); 
         PlotIndexSetInteger(current_plot, PLOT_LINE_COLOR, 1, Activos[i].cZona);
         PlotIndexSetString(current_plot, PLOT_LABEL, "");
         PlotIndexSetInteger(current_plot, PLOT_SHOW_DATA, false); // Ocultar datos de las zonas
         current_plot++;
        }
     }

   // Apagar los plots sobrantes que no se utilicen
   while(current_plot < 11)
     {
      PlotIndexSetInteger(current_plot, PLOT_DRAW_TYPE, DRAW_NONE);
      current_plot++;
     }

   //--- Inicializar Motores de RSI
   handleRSI1 = iRSI(_Symbol, _Period, InpRSI1_Period, InpRSI1_Price);
   handleRSI2 = iRSI(_Symbol, _Period, InpRSI2_Period, InpRSI2_Price);
   handleRSI3 = iRSI(_Symbol, _Period, InpRSI3_Period, InpRSI3_Price);
   
   if(handleRSI1 == INVALID_HANDLE || handleRSI2 == INVALID_HANDLE || handleRSI3 == INVALID_HANDLE) 
      return(INIT_FAILED);

   return(INIT_SUCCEEDED);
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
   
   // Arreglos temporales ultra-ligeros para evitar sobreescribir el historial
   double tmp1[], tmp2[], tmp3[];
   if(CopyBuffer(handleRSI1, 0, 0, to_copy, tmp1) <= 0) return 0;
   if(CopyBuffer(handleRSI2, 0, 0, to_copy, tmp2) <= 0) return 0;
   if(CopyBuffer(handleRSI3, 0, 0, to_copy, tmp3) <= 0) return 0;

   // 1. Asignar los valores del RSI y dividirlos si la Escala Camuflada está activa
   for(int i = 0; i < to_copy; i++)
     {
      BufferRSI1[start_idx + i] = tmp1[i] / Divisor;
      BufferRSI2[start_idx + i] = tmp2[i] / Divisor;
      BufferRSI3[start_idx + i] = tmp3[i] / Divisor;
     }

   // 2. Rellenar Buffers Nativos de las Zonas Activas de Fondo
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

   return(rates_total);
  }
