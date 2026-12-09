//+------------------------------------------------------------------+
//|                                              ID Lite Info MA.mq4 |
//|                                                2015, Dina Paches |
//|                           https://login.mql5.com/ru/users/dipach |
//+------------------------------------------------------------------+
#property copyright "2015, Dina Paches"
#property link      "https://login.mql5.com/ru/users/dipach"
#property version   "1.86"
#property strict
#property indicator_chart_window
#property indicator_buffers 2
//+------------------------------------------------------------------+
/*количество значений МА и дельт, показываемых на чарте в
 ячейках по оси Х (>=2 or <=30):*/
#define ARRAY_SIZE_X     (9)  
#define ARRAY_SIZE_Y     (6) //количество строк  в таблице по оси Y
#define DISTANCE_XY      (1)//дистанция между ячейками таблицы
#define COUNT_BUFFERS    (2)//количество буферов (для Moving Averages)
#define LINE_NUMBER      "Line: ",__LINE__,", "
//+------------------------------------------------------------------+
//| Выбор количества десятичных знаков для значений МА:              |
//+------------------------------------------------------------------+
enum varDigits
  {
   auto=-1,//current chart
   dig0=0,//0
   dig1=1,//1
   dig2=2,//2
   dig3=3,//3
   dig4=4,//4
   dig5=5,//5
   dig6=6,//6
   dig7=7,//7
   dig8=8,//8
  };
//+------------------------------------------------------------------+ 
/*показывать расчётные отрезки линий МА на чарте:*/
input bool showLine=true;//Show lines MA

/*отступ в пунктах для первой МА:*/
input int indent1=0;//Shift in points from MA1 (-/+ Down or Up)

/*отступ в пунктах для второй МА:*/
input int indent2=0;//Shift in points from MA2 (-/+ Down or Up)

/*количество десятичных знаков для отображаемых в таблице значений:*/
input varDigits digCh=auto;//Decimal digits

/*номер начального бара для МА:*/
input int shift=1;//Shift (bar for first value): 

sinput string stripe1="+++++++++++++++++++++";//+++++++++++++++++++++
/*период первой МА:*/
input int ma_period1=1;//Period Moving Averages (1)>= 1 or <= 3000:

/*выбор метода усреднения для первой МА:*/
input ENUM_MA_METHOD ma_method1=MODE_SMA;//MA method (1):

/*выбор типа цены для первой МА:*/
input ENUM_APPLIED_PRICE applied_price1=PRICE_HIGH;//Apply to (1):

sinput string stripe2="+++++++++++++++++++++";//+++++++++++++++++++++
/*период второй МА:*/
input int ma_period2=1;//Period Moving Averages (2)>= 1 or <= 3000:

/*выбор метода усреднения для второй МА:*/
input ENUM_MA_METHOD ma_method2=MODE_SMA;//MA method (2): 

/*выбор типа цены для второй МА:*/
input ENUM_APPLIED_PRICE applied_price2=PRICE_LOW;//Apply to (2):

sinput string stripe3="+++++++++++++++++++++";//+++++++++++++++++++++
/*дистанция таблицы от правого края графика:*/
input int xDistance=3;//X coordinate

/*дистанция таблицы от верхнего края графика:*/
input int yDistance=3;//Y coordinate

/*цвет основного фона и цвет фона ячеек таблицы,
 если значение МА равно предыдущему:*/
input color backClrMain=C'224,224,224';// background color (table and Equal)

/*цвет фона ячейки таблицы, если значение МА выше предыдущего:*/
input color backClrUp=clrCornflowerBlue;//background color (Up)

/*цвет фона ячейки таблицы, если значение МА ниже предыдущего:*/
input color backClrDown=C'255,85,85';//background color (Down)

/*цвет шрифта для значений МА:*/
input color textClrMA=C'48,48,48';//text color for MA

/*цвет шрифта для значений дельты,
если значение МА равно предыдущему:*/
input color textClrDelta=clrDimGray;// color text for delta

/*ширина ячеек таблицы по оси Х:*/
input int widthObj=60;//width

/*высота ячеек для значений МА в таблице по оси Y:*/
input int heightObj=18;//height

/*размер шрифта для значений МА:*/
input int fontSize=9;//font size

/*объекты индикатора на заднем плане чарта*/
input bool backObj=true;//in the background
//+------------------------------------------------------------------+
double priceM1buffer[],priceM2buffer[],indentK1,indentK2,pointK;
int dig,minBars,shiftK,switchButtonClick,chartWidthK,switchMA1,switchMA2,
coordinateY0,coordinateY1,coordinateX0,coordinateX1;
color backClrObjOddY[COUNT_BUFFERS+1][ARRAY_SIZE_X],
textClrObjEvenY[COUNT_BUFFERS][ARRAY_SIZE_X];
string prefixObj,symb,
nameObj[ARRAY_SIZE_Y][ARRAY_SIZE_X],
textObjOddY[COUNT_BUFFERS+1][ARRAY_SIZE_X],
textObjEvenY[COUNT_BUFFERS][ARRAY_SIZE_X],
nameObjBut0,nameObjBut1;
bool changeClr0[ARRAY_SIZE_X],changeClr1[ARRAY_SIZE_X];
ENUM_TIMEFRAMES timeframe1;
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   symb=Symbol();
   prefixObj=StringConcatenate("vMA(",IntegerToString(COUNT_BUFFERS),
                               "):",symb,"_",xDistance,yDistance);
   IndicatorSetString(INDICATOR_SHORTNAME,prefixObj);
//+------------------------------------------------------------------+
   if(!SetOnInitAny())return(INIT_FAILED);
//+------------------------------------------------------------------+
   SetOnInitTable();
//+------------------------------------------------------------------+
/*установка значений буферов индикатора:*/
   SetIndexBuffer(0,priceM1buffer,INDICATOR_DATA);
   SetIndexBuffer(1,priceM2buffer,INDICATOR_DATA);

   if(showLine==true)//если показывать на чарте линиями расчётные участки МА
     {
      for(int i=0;i<COUNT_BUFFERS;i++)
        {SetIndexStyle(i,DRAW_LINE,STYLE_SOLID,1,backClrMain);}
     }
   else//если не показывать на чарте линиями расчётные участки МА
     {
      for(int i=0;i<COUNT_BUFFERS;i++)
        {SetIndexStyle(i,DRAW_NONE);}
     }
/*названия буферов индикатора, отображаемые в "Окне Данных":*/
   string textLabel1=StringConcatenate(COUNT_BUFFERS-1,
                                       " MA(",
                                       IntegerToString(ma_period1),"):");
   string textLabel2=StringConcatenate(COUNT_BUFFERS,
                                       " MA(",
                                       IntegerToString(ma_period2),"):");
   SetIndexLabel(0,textLabel1);
   SetIndexLabel(1,textLabel2);
   IndicatorSetInteger(INDICATOR_DIGITS,dig);

   for(int i=0;i<COUNT_BUFFERS;i++){SetIndexEmptyValue(i,0.0);}
//+------------------------------------------------------------------+
   return(INIT_SUCCEEDED);
  }//int OnInit()
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
/*эта функция, с добавленной в неё возможностью удалять объекты по
 префиксу, с 840-го билда МТ4:*/
   ObjectsDeleteAll(0,prefixObj,0,EMPTY);
//---
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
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
   if(prev_calculated<0) return(0);
   if(rates_total-1<minBars) return(0);
//+------------------------------------------------------------------+
/*определение направления индексации в таймсериях:*/
   bool asSeriesFirst=ArrayGetAsSeries(time);
/*и если оно слева направо, то установка справа налево*/
   if(!asSeriesFirst)
     {ArraySetAsSeries(time,true);}
//+------------------------------------------------------------------+
   static datetime timeNewBar=0;
   static color clrK1=0;//для смены цвета линии первой МА
   static color clrK2=0;//для смены цвета линии второй МА
   int limit=0;
//+------------------------------------------------------------------+
   if(prev_calculated==0)
     {
      for(int i=0;i<COUNT_BUFFERS;i++){SetIndexEmptyValue(i,0.0);}

      limit=ARRAY_SIZE_X+shiftK+1;
      timeNewBar=0;
     }
   else {limit=rates_total-prev_calculated+shiftK;}
//+------------------------------------------------------------------+
   if(timeNewBar!=time[0])
     {
      timeNewBar=time[0];
/*+------------------------------------------------------------------+
определение направления индексации в динамических массивах (в буферах
индикатора):*/
      bool asSeriesBuffer1=ArrayGetAsSeries(priceM1buffer);
      bool asSeriesBuffer2=ArrayGetAsSeries(priceM2buffer);
/*и если оно слева направо, то установка справа налево*/
      if(!asSeriesBuffer1)
        {ArraySetAsSeries(priceM1buffer,true);}
      if(!asSeriesBuffer2)
        {ArraySetAsSeries(priceM2buffer,true);}
/*+------------------------------------------------------------------*/
      for(int i=0;i<COUNT_BUFFERS;i++)
        {SetIndexDrawBegin(i,rates_total-(ARRAY_SIZE_X+shiftK+1));}
      //+------------------------------------------------------------------+
      if(!IsStopped())
        {
         switch(switchMA1)
           {
/*если метод усреднения = MODE_SMA + period Moving Averages = 1 +                                     
applied_price = PRICE_CLOSE/PRICE_OPEN/PRICE_HIGH/PRICE_LOW:*/
            case 0:PriceSwitchForBuffer(priceM1buffer,applied_price1,
                                        indentK1,limit);break;
               /*иначе, получение значений Moving Averages через iMA:*/
            case 1:PriceIMAforBuffer0(priceM1buffer,ma_period1,ma_method1,
                                      applied_price1,indentK1,limit);break;
               default:break;
           }
         //+------------------------------------------------------------------+
         switch(switchMA2)
           {
/*если метод усреднения = MODE_SMA + period Moving Averages = 1 +                                      
applied_price = PRICE_CLOSE/PRICE_OPEN/PRICE_HIGH/PRICE_LOW:*/
            case 0: PriceSwitchForBuffer(priceM2buffer,applied_price2,
                                         indentK2,limit);break;
               /*иначе, получение значений Moving Averages через iMA:*/
            case 1:PriceIMAforBuffer0(priceM2buffer,ma_period2,ma_method2,
                                      applied_price2,indentK2,limit);break;
               default:break;
           }
/*+------------------------------------------------------------------+
расчёт и отображение значений и расцветок для индикатора:*/
         int newValues=MathMin(limit-shiftK,ARRAY_SIZE_X);
         if(newValues>0)
           {
            ChangeValuesTable0(1,priceM1buffer,0,newValues,changeClr0,clrK1);
            ChangeValuesTable0(3,priceM2buffer,1,newValues,changeClr1,clrK2);
            ChangeValuesTable1(5,priceM1buffer,priceM2buffer,2,newValues);
           }
/*+------------------------------------------------------------------+*/
        }
     }//  if(timeNewBar!=time[0])
//+------------------------------------------------------------------+
   return(rates_total);
  }//int OnCalculate
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
  {
//+------------------------------------------------------------------+
//| Событие щелчка мыши на графическом объекте                       |
//+------------------------------------------------------------------+ 
   if(id==CHARTEVENT_OBJECT_CLICK)
     {
/*+------------------------------------------------------------------+ 
если клик мыши произведён в пределах координат имеющейся сейчас на 
чарте кнопки индикатора:*/
      if(lparam>=coordinateX0 && lparam<=coordinateX1 &&
         dparam>=coordinateY0 && dparam<=coordinateY1)
        {
         string clickedChartObject=sparam;
/*и если это клик по кнопке в виде полосы под заголовком таблицы:*/
         if(StringCompare(clickedChartObject,nameObjBut0,true)==0)
           {
            bool stateBut=ObjectGetInteger(0,clickedChartObject,OBJPROP_STATE);
/*и если при этом клике кнопка нажата:*/
            if(stateBut==true)
              {
/*то удаление таблицы для того, чтобы в то время, пока она "свёрнута", не было
случайных удалений с чарта её каких-либо объектов (программно или 
вручную через "Список объектов"):*/
               ObjectsDeleteAll(0,prefixObj,0,EMPTY);
/*значение флага, что если в дальнейшем ширина чарта будет изменяться, то пересчёт
границы кликов по кнопке "свёрнутой" таблицы:*/
               switchButtonClick=3;
/*создание на чарте кнопки "свёрнутой" таблицы:*/
               SetButtonMin(switchButtonClick,nameObjBut1,xDistance+heightObj,
                            yDistance,heightObj,heightObj);

               ChartRedraw();
               return;
              }//if(stateBut==true)
           }//if(StringCompare(clickedChartObject,nameObjBut0,true)==0)
/*+------------------------------------------------------------------+                  
иначе, если это клик по кнопке "свёрнутой" таблицы:*/
         else if(StringCompare(clickedChartObject,nameObjBut1,true)==0)
           {
            bool stateBut=ObjectGetInteger(0,clickedChartObject,OBJPROP_STATE);
            if(stateBut==true)
              {
               ObjDelete(0,nameObjBut1);//удаление кнопки "свёрнутой" таблицы
               TableCreate();//отображение таблицы на чарте

               ChartRedraw();
               return;
              }
           }//if(StringCompare(clickedChartObject,nameObjBut1,true)==0)
         else return;
        }//lparam/dparam
      else return;
     }//  if(id==CHARTEVENT_OBJECT_CLICK)
//+------------------------------------------------------------------+
//| Изменение размеров графика или изменение свойств графика через   |
//| диалог свойств                                                   |
//+------------------------------------------------------------------+ 
   else if(id==CHARTEVENT_CHART_CHANGE)
     {
      int ch=ChartWidthInPixels();
/*если изменилась ширина графика, то пересчёт координат кнопок
 минимизации:*/
      if(chartWidthK!=ch)
        {
         chartWidthK=ch;
         switch(switchButtonClick)
           {
            case 1:GetClickCoordinateObj(nameObjBut0); break;
            case 3:GetClickCoordinateObj(nameObjBut1);break;
            default: break;
           }
         return;
        }
      else return;
     }
   return;
  }
//+------------------------------------------------------------------+
//| Установка и ограничения различных параметров в OnInit:           |
//+------------------------------------------------------------------+
bool SetOnInitAny()
  {
/*+------------------------------------------------------------------+
если число строк по оси X < или > ограничения:*/
   if(ARRAY_SIZE_X<2 || ARRAY_SIZE_X>30)
     {
      Print(LINE_NUMBER,"Error code: ARRAY_SIZE_X.");
      return(false);
     }
/*+------------------------------------------------------------------+
Этот индикатор не будет удалять свои объекты на чарте, если билд 
торгового терминала меньше 840, поскольку в нём есть функция, 
ставшая доступной с 840-го билда. Поэтому при запуске программы - 
проверка на номер билда торгового терминала:*/
   if(TerminalInfoInteger(TERMINAL_BUILD)<840)
     {
      Alert("Indicator removed. The client terminal build number < 840.");
      return(false);
     }
//+------------------------------------------------------------------+
/*проверки на корректность периодов для МА:*/
   if(!CheckInput(ma_period1,"Period Moving Averages (1)"))return(false);
   if(!CheckInput(ma_period2,"Period Moving Averages (2)"))return(false);
/*+------------------------------------------------------------------+
если задан начальный бар <1, то начальный бар = 1:*/
   shiftK=(shift<1)?1:shiftK=shift;
//+------------------------------------------------------------------+
   timeframe1=PERIOD_CURRENT;
/*две строки ниже применимы только для значений МА с текущего таймфрейма
и символа:*/
   int minP1=ma_period1+ARRAY_SIZE_X+shiftK+5;
   int minP2=ma_period2+ARRAY_SIZE_X+shiftK+5;

/*минимальное количество баров на чарте, при котором индикатор будет
работать:*/
   minBars=MathMax(minP1,minP2);
//+------------------------------------------------------------------+
/*установка переключателям значений применять или не применять 
функцию iMA при работе индикатора:*/
   switchMA1=-1;switchMA2=-1;
   SetOnInitSwitchMA(switchMA1,ma_period1,ma_method1,applied_price1);
   SetOnInitSwitchMA(switchMA2,ma_period2,ma_method2,applied_price2);
//+------------------------------------------------------------------+
   dig=(digCh==auto)?Digits():digCh;//количество десятичных знаков
/*+------------------------------------------------------------------+
для преобразования дельты из десятичных знаков в вид целого числа:*/
   pointK=MathPow(10,dig);
/*+------------------------------------------------------------------+
если не задан отступ от МА или он больше/меньше ограничения, то 
отступ равен 0:*/
   SetInputIndent(indent1,indentK1);
   SetInputIndent(indent2,indentK2);
//---
   return(true);
  }
//+------------------------------------------------------------------+
//|Функция установки значений переключателя, для определения         |
//|применять или не применять функцию iMA в основном коде:           |
//+------------------------------------------------------------------+
int SetOnInitSwitchMA(int &switch_MA,
                      const int ma_period,
                      const ENUM_MA_METHOD ma_method,
                      const ENUM_APPLIED_PRICE applied_price)
  {
   if(ma_period==1 && ma_method==MODE_SMA && (applied_price==PRICE_CLOSE || 
      applied_price==PRICE_OPEN ||applied_price==PRICE_HIGH ||
      applied_price==PRICE_LOW))
     {
/*если в свойствах выбрана МА, как простая скользящая средняя с периодом 1
то считать по отметкам баров, не применяя iMA:*/
      switch_MA=0;
     }
   else {switch_MA=1;}//иначе, применять iMA
//---
   return(switch_MA);
  }
//+------------------------------------------------------------------+
//| Функция для формирования значений таблицы в OnInit:              |
//+------------------------------------------------------------------+
void SetOnInitTable()
  {
//+------------------------------------------------------------------+
   switchButtonClick=-1;chartWidthK=-1;
/*+------------------------------------------------------------------+
цвет фона ячеек таблицы со значениями МА и дельт между самими МА при
инициализации индикатора*/
   for(int y=0;y<COUNT_BUFFERS+1;y++)
             for(int x=0;x<ARRAY_SIZE_X;x++){backClrObjOddY[y][x]=backClrMain;}
/*+------------------------------------------------------------------+
имена для объектов таблицы:*/
   NameObjTwoDArray(ARRAY_SIZE_Y,nameObj,"Edit");
   nameObjBut0=StringConcatenate(prefixObj,"B0");
   nameObjBut1=StringConcatenate(prefixObj,"B1");
//+------------------------------------------------------------------+
   TableCreate();//установка таблицы на чарт
//+------------------------------------------------------------------+
   return;
  }
//+------------------------------------------------------------------+
//| Создание кнопок минимизации, в зависимости от условий            |
//+------------------------------------------------------------------+
void SetButtonMin(int flag,string name,int x,int y,int width,int height)
  {
   switch(flag)
     {
      case 1:   if(ObjectFind(0,name)<0)
         ButtonCreate(0,name,0,x,y,width,height,
                      CORNER_RIGHT_UPPER,"","\n",
                      "Arial",0,
                      backClrMain,backClrMain,clrNONE,false);
      break;

      case 3:
         if(ObjectFind(0,name)<0)
         ButtonCreate(0,name,0,x,y,width,height,
                      CORNER_RIGHT_UPPER,CharToString(229),"ID Lite Info MA",
                      "Wingdings",fontSize+1,
                      clrBlack,backClrMain,clrNONE,false);
         break;
      default:break;
     }
/*+------------------------------------------------------------------+
расчёт координат кнопки "минизации" или "разворачивания" таблицы,
при клике мышой на которые, индикатор будет проводить анализ и расчёты 
по "минимизации" или "разворачиванию" таблицы:*/
   ChartWidthInPixels();
   GetClickCoordinateObj(name);
//---
   return;
  }
//+------------------------------------------------------------------+
//| Удаление объекта с определённым именем                           |
//+------------------------------------------------------------------+
bool ObjDelete(long chart_ID,string name)
  {
   if(ObjectFind(chart_ID,name)>-1){ObjectDelete(chart_ID,name);}
//---
   return(true);
  }
//+------------------------------------------------------------------+
//|Функция установки таблицы индикатора:                             |
//|                                                                  |
//|                                                                  |
//+------------------------------------------------------------------+
void TableCreate()
  {
   string toolTipM1=NULL,toolTipM2=NULL,toolTip="Number of bar";

   int xDis=widthObj+DISTANCE_XY,
/*высота ячеек для заголовка таблицы и значений дельт поменьше,
чем для отметок МА:*/
   heightObjMin=(heightObj/3)*2,
/*шрифт для заголовка таблицы и значений дельт между соседними
последовательными значениями каждой из МА, поменьше, чем для
значений МА и дельт между самими МА:*/
   font=fontSize-1;
//+------------------------------------------------------------------+
//|Заголовок таблицы:                                                |
//+------------------------------------------------------------------+
   for(int x=0;x<ARRAY_SIZE_X;x++)
     {
      if(ObjectFind(0,nameObj[0][x])<0)
        {
         EditCreate(0,nameObj[0][x],0,xDistance+xDis*(x+DISTANCE_XY),
                    yDistance,widthObj,heightObjMin,IntegerToString(shiftK+x),
                    toolTip,"Arial",font,ALIGN_CENTER,true,CORNER_RIGHT_UPPER,
                    textClrDelta,backClrMain,clrSnow,backObj);
        }
     }
//+------------------------------------------------------------------+
//| Кнопка минимизации таблицы                                       |
//+------------------------------------------------------------------+
   int xDisBut=(xDis*ARRAY_SIZE_X),
   yDis=yDistance+heightObjMin+DISTANCE_XY,
   widthBut=(widthObj)*(ARRAY_SIZE_X),
   heightBut=(heightObj/3)-1;
/*значение флага, что если в дальнейшем ширина чарта будет изменяться,
то пересчёт границы кликов по кнопке "минимизации" таблицы:*/
   switchButtonClick=1;
/*создание кнопки "минимизации" таблицы:"*/
   SetButtonMin(switchButtonClick,nameObjBut0,xDisBut,yDis,widthBut,heightBut);
//+------------------------------------------------------------------+
//| Ячейки таблицы для значений МА и дельт между самими МА:          |
//+------------------------------------------------------------------+
   int k=COUNT_BUFFERS-1,
   y=COUNT_BUFFERS-1,
   heightObjK=heightObj,
   yDisK=0;
   yDis=coordinateY1+DISTANCE_XY;

/*текст всплывающих подсказок для МА:*/
   toolTipM1=SetToolTipMA(toolTipM1,1,timeframe1,ma_period1,ma_method1,
                          applied_price1);
   toolTipM2=SetToolTipMA(toolTipM2,2,timeframe1,ma_period2,ma_method2,
                          applied_price2);

   do//while(y<ARRAY_SIZE_Y && !IsStopped())
     {
      yDisK=yDis+((heightObjK+heightObjMin)*(y-k))+((DISTANCE_XY*COUNT_BUFFERS)*(y-k));
      switch(y)
        {
         case 1:toolTip=toolTipM1;break;
         case 3:toolTip=toolTipM2;break;
         case 5:toolTip="MA1 - MA2";heightObjK=heightObjMin;break;
        }

      for(int x=0;x<ARRAY_SIZE_X;x++)
        {
         if(ObjectFind(0,nameObj[y][x])<0)
           {
            EditCreate(0,nameObj[y][x],0,xDistance+xDis*(x+DISTANCE_XY),
                       yDisK,widthObj,heightObjK,textObjOddY[y-k][x],toolTip,
                       "Arial",fontSize,ALIGN_RIGHT,true,CORNER_RIGHT_UPPER,
                       textClrMA,backClrObjOddY[y-k][x],clrSnow,backObj);
           }
        }
      y=y+COUNT_BUFFERS;
      k=k+1;
     }
   while(y<ARRAY_SIZE_Y && !IsStopped());
//+------------------------------------------------------------------+
//|Ячейки таблицы для значений дельт между соседними                 |
//|последовательными значениями МА:                                  |
//+------------------------------------------------------------------+
   k=COUNT_BUFFERS;
   y=COUNT_BUFFERS;
   yDis=yDis+(heightObj+DISTANCE_XY);
   int widthObjD=(widthObj/3)*2;

   do//while(y<ARRAY_SIZE_Y && !IsStopped())
     {
      toolTip=(y==COUNT_BUFFERS)?toolTip=toolTipM1:toolTipM2;
      yDisK=yDis+((heightObj+heightObjMin)*(y-k))+((DISTANCE_XY*COUNT_BUFFERS)*(y-k));
      for(int x=0;x<ARRAY_SIZE_X;x++)
        {
         if(ObjectFind(0,nameObj[y][x])<0)
           {
            EditCreate(0,nameObj[y][x],0,xDistance+xDis*(x+DISTANCE_XY),
                       yDisK,widthObjD,heightObjMin,textObjEvenY[y-k][x],toolTip,
                       "Arial",font,ALIGN_CENTER,true,CORNER_RIGHT_UPPER,
                       textClrObjEvenY[y-k][x],backClrMain,clrSnow,backObj);
           }
        }
      y=y+COUNT_BUFFERS;
      k=k+1;
     }
   while(y<ARRAY_SIZE_Y && !IsStopped());
//---
   return;
  }
//+------------------------------------------------------------------+
//| Функция получает значение ширины графика в пикселях.             |
//| Скопирована из:                                                  |
//| Справочник MQL4  / Стандартные константы, перечисления и         |
//| структуры  / Константы графиков / Примеры работы с графиком      |
//| Моё дополнение: добавлена строка LINE_NUMBER                     |
//+------------------------------------------------------------------+
int ChartWidthInPixels(const long chart_ID=0)
  {
//--- подготовим переменную для получения значения свойства
   long result=-1;
//--- сбросим значение ошибки
   ResetLastError();
//--- получим значение свойства
   if(!ChartGetInteger(chart_ID,CHART_WIDTH_IN_PIXELS,0,result))
     {
      //--- выведем сообщение об ошибке в журнал "Эксперты"
      Print(LINE_NUMBER,__FUNCTION__,", Error Code = ",GetLastError());
     }
//--- вернем значение свойства графика
   return((int)result);
  }
//+------------------------------------------------------------------+
//| Функция определяет область объекта для клика                     |
//| (CHARTEVENT_OBJECT_CLICK).                                       |
//| для объектов: OBJ_LABEL (read-only), OBJ_BUTTON, OBJ_BITMAP,     |
//| OBJ_BITMAP_LABEL, OBJ_EDIT, OBJ_RECTANGLE_LABEL.                 |
//+------------------------------------------------------------------+                
//| (при OBJPROP_CORNER: ENUM_BASE_CORNER = CORNER_RIGHT_UPPER)      |
//+------------------------------------------------------------------+
void GetClickCoordinateObj(string name)
  {
   int x1=(int)ObjectGetInteger(0,name,OBJPROP_XDISTANCE);
   int w1=(int)ObjectGetInteger(0,name,OBJPROP_XSIZE);

   coordinateX0=chartWidthK-x1;//>lparam (граница по оси X слева)
   coordinateX1=coordinateX0+w1;//<lparam (граница по оси X справа)

   int h1=(int)ObjectGetInteger(0,name,OBJPROP_YSIZE);
/*dparam (граница по оси Y сверху):*/
   coordinateY0=(int)ObjectGetInteger(0,name,OBJPROP_YDISTANCE);//> dparam
/*dparam (граница по оси Y снизу):*/
   coordinateY1=coordinateY0+h1;//< dparam
//---
   return;
  }
//+------------------------------------------------------------------+
//|Функция-переключатель, если метод усреднения = MODE_SMA +         |
//|Period Moving Averages = 1 +                                      |
//|applied_price = PRICE_CLOSE/PRICE_OPEN/PRICE_HIGH/PRICE_LOW:      |
//+------------------------------------------------------------------+
void PriceSwitchForBuffer(double &buffer[],
                          ENUM_APPLIED_PRICE applied_price,
                          double indent,int limit)
  {
   switch(applied_price)
     {
      case PRICE_CLOSE:CopyCloseBuffer(buffer,indent,limit);
      break;
      case PRICE_OPEN:CopyOpenBuffer(buffer,indent,limit);
      break;
      case PRICE_HIGH:CopyHighBuffer(buffer,indent,limit);
      break;
      case PRICE_LOW:CopyLowBuffer(buffer,indent,limit);
      break;
      default:break;
     }
//---
   return;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int CopyCloseBuffer(double &buffer[],double indent,int limit)
  {
   double dt[];
   ArrayResize(dt,limit,limit+1);
   ArraySetAsSeries(dt,true);

   int copied=CopyClose(symb,timeframe1,0,limit,dt);
   if(copied<limit)
     {
      Print(LINE_NUMBER,"Failed to copy close values. Error code = ",GetLastError());
      return(-1);
     }
   else
     {
      for(int i=limit-1;i>=shiftK;i--)
        {
         buffer[i]=NormalizeDouble(dt[i]+indent,dig);
        }
     }
//---
   return(copied);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int CopyOpenBuffer(double &buffer[],double indent,int limit)
  {
   double dt[];
   ArrayResize(dt,limit,limit+1);
   ArraySetAsSeries(dt,true);

   int copied=CopyOpen(symb,timeframe1,0,limit,dt);
   if(copied<limit)
     {
      Print(LINE_NUMBER,"Failed to copy open values. Error code = ",GetLastError());
      return(-1);
     }
   else
     {
      for(int i=limit-1;i>=shiftK;i--)
        {
         buffer[i]=NormalizeDouble(dt[i]+indent,dig);
        }
     }
//---
   return(copied);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int CopyHighBuffer(double &buffer[],double indent,int limit)
  {
   double dt[];
   ArrayResize(dt,limit,limit+1);
   ArraySetAsSeries(dt,true);

   int copied=CopyHigh(symb,timeframe1,0,limit,dt);
   if(copied<limit)
     {
      Print(LINE_NUMBER,"Failed to copy high values. Error code = ",GetLastError());
      return(-1);
     }
   else
     {
      for(int i=limit-1;i>=shiftK;i--)
        {
         buffer[i]=NormalizeDouble(dt[i]+indent,dig);
        }
     }
//---
   return(copied);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int CopyLowBuffer(double &buffer[],double indent,int limit)
  {
   double dt[];
   ArrayResize(dt,limit,limit+1);
   ArraySetAsSeries(dt,true);

   int copied=CopyLow(symb,timeframe1,0,limit,dt);
   if(copied<limit)
     {
      Print(LINE_NUMBER,"Failed to copy low values. Error code = ",GetLastError());
      return(-1);
     }
   else
     {
      for(int i=limit-1;i>=shiftK;i--)
        {
         buffer[i]=NormalizeDouble(dt[i]+indent,dig);
        }
     }
//---
   return(copied);
  }
//+------------------------------------------------------------------+
//|Получение значений Moving Averages через iMA:                     |
//+------------------------------------------------------------------+
void PriceIMAforBuffer0(double &buffer[],int ma_period,
                        ENUM_MA_METHOD ma_method,
                        ENUM_APPLIED_PRICE applied_price,
                        double indent,int limit)
  {
   for(int i=limit-1;i>=shiftK;i--)
     {
      buffer[i]=NormalizeDouble(iMA(NULL,timeframe1,
                                ma_period,0,ma_method,
                                applied_price,i)+indent,
                                dig);
     }
//---
   return;
  }
//+------------------------------------------------------------------+
//| Функция для изменений текста и расцветок в ячейках таблицы.      |
//| Для новых данных производит полный расчёт, для прежних -         |
//| перемещение в таблице ранее расчитанных значений.                | 
//+------------------------------------------------------------------+
void ChangeValuesTable0(const int y_name,//индекс массива имён объектов по оси Y 
                        const double &buffers[],//буфер с ценами
                        int index,// индекс буфера &buffers[]
                        int newValues,//сколько новых баров для расчёта
                        bool &changeClr[],
                        color &clr,//переменная для цвета 
                        //отрисовки буфера на чарте
                        long chart_ID=0)
  {
   int copyOld=0;
   double deltaK[ARRAY_SIZE_X];
/*+------------------------------------------------------------------+
если количество новых баров меньше ранее уже посчитанных значений для
таблицы, то поместить не требующие перерасчёта данные в конец 
массивов, не проводя по этим данным перерасчётов значений и расцветок:*/
   copyOld=ARRAY_SIZE_X-newValues;

   if(copyOld>0)//если был не полный пересчёт значений
     {
      for(int i=ARRAY_SIZE_X-1;i>=newValues; i--)
        {
         if(StringCompare(textObjOddY[index][i],textObjOddY[index][i-1],true)!=0)
            textObjOddY[index][i]=textObjOddY[index][i-1];
        }
      for(int i=ARRAY_SIZE_X-1;i>=newValues; i--)
        {
         if(backClrObjOddY[index][i]!=backClrObjOddY[index][i-1])
           {
            backClrObjOddY[index][i]=backClrObjOddY[index][i-1];
            textClrObjEvenY[index][i]=textClrObjEvenY[index][i-1];
            changeClr[i]=true;
           }
         else {if(changeClr[i])changeClr[i]=false;}
        }
      for(int i=ARRAY_SIZE_X-1;i>=newValues; i--)
        {
         if(StringCompare(textObjEvenY[index][i],textObjEvenY[index][i-1],true)!=0)
            textObjEvenY[index][i]=textObjEvenY[index][i-1];
        }
     }
/*+------------------------------------------------------------------+
      подготовительные расчёты по ещё непосчитанным барам:*/
   for(int i=newValues-1;i>=0; i--)//текст с новыми значениями цен
     {
      textObjOddY[index][i]=DoubleToString(buffers[i+shiftK],dig);
     }
//+------------------------------------------------------------------+
   for(int i=newValues-1;i>=0;i--)//текст с новыми значениями дельты
     {
      deltaK[i]=NormalizeDouble((buffers[i+shiftK]-buffers[i+shiftK+1])*pointK,0);
      textObjEvenY[index][i]=DoubleToString(deltaK[i],0);
     }
//+------------------------------------------------------------------+
/*цвета в таблице для новых данных:*/
   ChangeColor(index,newValues,deltaK,backClrObjOddY,textClrObjEvenY,
               changeClr,0);
/*+------------------------------------------------------------------+
Теперь, когда данные для изменений в таблице на чарте подготовлены, 
смена, при необходимости,текста и расцветок в строках таблицы со
значениями МА на чарте:*/
   if(switchButtonClick==1)//если таблица по теории сейчас на чарте
     {
      for(int i=ARRAY_SIZE_X-1;i>=0;i--)
        {
/*и если есть этот объект таблицы на чарте:*/
         if(ObjectFind(0,nameObj[y_name][i])>-1)
           {
/*то проводить визуальные изменения в таблице, если прежний текст не равен
новому:*/
            string text=ObjectGetString(chart_ID,nameObj[y_name][i],OBJPROP_TEXT);
            if(StringCompare(text,textObjOddY[index][i],true)!=0)
              {
               ObjSetString(0,nameObj[y_name][i],OBJPROP_TEXT,textObjOddY[index][i]);
              }
/*заодно, если прежнее значение цвета фона этого объекта в таблице не равно новому,
 то перекраска фона в новый цвет:*/
            if(changeClr[i]==true)
              {
               ObjSetIntegerColor(0,nameObj[y_name][i],OBJPROP_BGCOLOR,backClrObjOddY[index][i]);
               changeClr[i]=false;
              }
           }
        }
/*+---------------------------------------------------------------------------+
Смена, при необходимости, текста и расцветок в строках таблицы со значениями
дельты:*/
      for(int i=ARRAY_SIZE_X-1;i>=0;i--)
        {
/*если есть этот объект таблицы на чарте:*/
         if(ObjectFind(0,nameObj[y_name+1][i])>-1)
           {
/*то проводить визуальные изменения в таблице на чарте, если прежний текст
не равен новому:*/
            string text=ObjectGetString(chart_ID,nameObj[y_name+1][i],OBJPROP_TEXT);
            if(StringCompare(text,textObjEvenY[index][i],true)!=0)
              {
               ObjSetString(0,nameObj[y_name+1][i],OBJPROP_TEXT,textObjEvenY[index][i]);
              }
/*заодно, если значение цвета текста объекта на чарте не равно новому,
то перекраска текста в новый цвет:*/
            if(changeClr[i]==true)
              {
               ObjSetIntegerColor(0,nameObj[y_name+1][i],OBJPROP_COLOR,textClrObjEvenY[index][i]);
              }
           }
        }
     }// if(switchButtonClick==1)
/*+------------------------------------------------------------------+
смена цвета линии индикатора, в зависимости от дельты между 
последовательными значениями МА (на основе цвета между первым заданным
в свойствах баром и ему предшествующим):*/
   if(showLine)//если в свойствах выбрано показывать линию на чарте
     {
      if(clr!=textClrObjEvenY[index][0])
        {
         clr=textClrObjEvenY[index][0];
         SetIndexStyle(index,DRAW_LINE,EMPTY,EMPTY,clr);
        }
     }
//+------------------------------------------------------------------+
   return;
  }
//+------------------------------------------------------------------+
//| Функция для расчёта и изменений текста в ячейках таблицы для     |
//| дельт между самими МА (при поступлении новых баров,при           |
//| необходимости).                                                  |
//| Для новых данных производит полный расчёт, для прежних -         |
//| перемещение в таблице ранее расчитанных значений.                | 
//+------------------------------------------------------------------+
void ChangeValuesTable1(const int y_name,//индекс по оси Y массива имён объектов
                        const double &buffers0[],//буфер с ценами первой МА
                        const double &buffers1[],//буфер с ценами второй МА
                        int y_text,// индекс изменяемой строки по оси Y 
                        int newValues,//сколько новых баров для расчёта
                        long chart_ID=0)
  {
   int copyOld=0;
/*+------------------------------------------------------------------+
если количество новых баров меньше ранее уже посчитанных значений для
таблицы, то поместить не требующие перерасчёта данные в конец 
массивов, не проводя по этим данным перерасчётов:*/
   copyOld=ARRAY_SIZE_X-newValues;
   if(copyOld>0)//если был не полный пересчёт значений
     {
      for(int i=ARRAY_SIZE_X-1;i>=newValues; i--)
        {
         if(StringCompare(textObjOddY[y_text][i],textObjOddY[y_text][i-1],true)!=0)
            textObjOddY[y_text][i]=textObjOddY[y_text][i-1];
        }
     }
/*+------------------------------------------------------------------+
      подготовительные расчёты по ещё непосчитанным барам:*/
   for(int i=newValues-1;i>=0; i--)//текст с новыми значениями цен
     {
      double valueDelta=MathAbs((buffers0[i+shiftK]-buffers1[i+shiftK])*pointK);
      textObjOddY[y_text][i]=DoubleToString(valueDelta,0);
     }

/*+------------------------------------------------------------------+
Теперь, когда данные для изменений в таблице подготовлены, смена, при 
необходимости,текста в строках таблицы со значениями дельт между самими МА:*/
   if(switchButtonClick==1)//если таблица по теории сейчас на чарте
     {
      for(int i=ARRAY_SIZE_X-1;i>=0;i--)
        {
/*и если этот объект таблицы есть на чарте:*/
         if(ObjectFind(0,nameObj[y_name][i])>-1)
           {
/*то проводить изменения с текстом этого объекта, если его прежний текст
на чарте не равен новому:*/
            string text=ObjectGetString(chart_ID,nameObj[y_name][i],OBJPROP_TEXT);
            if(StringCompare(text,textObjOddY[y_text][i],true)!=0)
              {
               ObjSetString(0,nameObj[y_name][i],OBJPROP_TEXT,textObjOddY[y_text][i]);
              }
           }
        }
     }
//+------------------------------------------------------------------+
   return;
  }
//+------------------------------------------------------------------+
//| Функция проверки периода во входных параметрах на соответствие   |
//| ограничениям в индикаторе (3000 - это параметр ограничения       |
//| максимального значения периода МА и он задан произвольно):       |
//+------------------------------------------------------------------+
bool CheckInput(int period,string text)
  {
   string t=NULL;
   if(period<1 || period>3000)
     {
      t=StringConcatenate("Indicator removed. ",text,": < 1 or > 3000.");
      Alert(t);
      return(false);
     }
   return(true);
  }
//+------------------------------------------------------------------+
//|Функция преобразует и задаёт отступ из числа int в вид числа      | 
//|double:                                                           |
//+------------------------------------------------------------------+
double SetInputIndent(const int indent,//отступ в пунктах, заданный во внешних параметрах
                      double &indentK)//наименование переменной, применяемой в коде для отступов

  {
   int p=(int)(100*pointK);//максимальное значение отступа в пунктах  
   int ind0=(int)MathAbs(indent);
/*+------------------------------------------------------------------+
если не задан отступ вверх или вниз от МА или он больше/меньше ограничения,
то отступ равен 0:*/
   indentK=(ind0==0 || ind0>=p)?0.0:indent*Point();
//+------------------------------------------------------------------+
   return(indentK);
  }
//+------------------------------------------------------------------+
//| Функция задаёт имена объектам двумерного массива                 |
//+------------------------------------------------------------------+
void NameObjTwoDArray(int countY,//сколько строк по оси Y
                      string &array[][ARRAY_SIZE_X],//массив для имён объектов
                      string dt="_")//мини-префикс)
  {
   string text=NULL;
   for(int y=0;y<countY;y++)
      for(int x=0;x<ARRAY_SIZE_X;x++)
        {
         text=StringConcatenate(prefixObj,dt,IntegerToString(y),
                                IntegerToString(x));
         array[y][x]=text;
        }
//---
   return;
  }
//+------------------------------------------------------------------+
//|Функция создает кнопку.                                           |
//|Составлена на основе взятой из:                                   |
//|Справочник MQL5  / Стандартные константы, перечисления и          |
//|структуры  / Константы объектов  / Типы объектов / OBJ_BUTTON     |
//+------------------------------------------------------------------+
bool ButtonCreate(const long              chart_ID=0,               // ID графика
                  const string            name="Button",            // имя кнопки
                  const int               sub_window=0,             // номер подокна
                  const int               x=0,                      // координата по оси X
                  const int               y=0,                      // координата по оси Y
                  const int               width=50,                 // ширина кнопки
                  const int               height=18,                // высота кнопки
                  const ENUM_BASE_CORNER  corner=CORNER_LEFT_UPPER, // угол графика для привязки
                  const string            text="Button",            // текст
                  const string            toolTip="\n",             // текст всплывающей подсказки
                  const string            font="Arial",             // шрифт
                  const int               font_size=10,             // размер шрифта
                  const color             clr=clrBlack,             // цвет текста
                  const color             back_clr=C'236,233,216',  // цвет фона
                  const color             border_clr=clrNONE,       // цвет границы
                  const bool              state=false,              // нажата/отжата
                  const bool              back=false,               // на заднем плане
                  const bool              selection=false,          // выделить для перемещений
                  const bool              hidden=true,              // скрыт в списке объектов
                  const long              z_order=0,                // приоритет на нажатие мышью
                  const int               timeframes=OBJ_ALL_PERIODS)//отображение объекта на различных периодах
  {
//--- сбросим значение ошибки
   ResetLastError();
//--- создадим кнопку
   if(!ObjectCreate(chart_ID,name,OBJ_BUTTON,sub_window,0,0))
     {
      Print(LINE_NUMBER,__FUNCTION__,
            ": failed to create the button! Error code = ",GetLastError());
      return(false);
     }
   ObjSetIntegerInt(chart_ID,name,OBJPROP_XDISTANCE,x);//Задаёт дистанцию в пикселях по оси X от угла привязки 
   ObjSetIntegerInt(chart_ID,name,OBJPROP_YDISTANCE,y);//Задаёт дистанцию в пикселях по оси Y от угла привязки 
   ObjSetIntegerInt(chart_ID,name,OBJPROP_XSIZE,width);//Задаёт ширину объекта по оси X в пикселях.
   ObjSetIntegerInt(chart_ID,name,OBJPROP_YSIZE,height);//Задаёт ширину объекта по оси Y в пикселях.
   ObjSetIntegerCorner(chart_ID,name,corner);//Задаёт угол графика для привязки графического объекта 
   ObjSetString(chart_ID,name,OBJPROP_TOOLTIP,toolTip);//Задает текст всплывающей подсказки
   ObjSetString(chart_ID,name,OBJPROP_TEXT,text);//Задает описание объекта (текст, содержащийся в объекте) 
   ObjSetString(chart_ID,name,OBJPROP_FONT,font);//Задаёт шрифт
   ObjSetIntegerInt(chart_ID,name,OBJPROP_FONTSIZE,font_size);//Задаёт размер шрифта
   ObjSetIntegerColor(chart_ID,name,OBJPROP_COLOR,clr);//Задает цвет текста или объекта(если линия и т.д.)
   ObjSetIntegerColor(chart_ID,name,OBJPROP_BGCOLOR,back_clr);//Задает фон для OBJ_EDIT, OBJ_BUTTON, OBJ_RECTANGLE_LABEL 
   ObjSetIntegerColor(chart_ID,name,OBJPROP_BORDER_COLOR,border_clr);//Задает цвет рамки для объекта OBJ_EDIT и OBJ_BUTTON
   ObjSetIntegerBool(chart_ID,name,OBJPROP_BACK,back);//Задает объект на заднем плане(true) или на переднем (false)
   ObjSetIntegerBool(chart_ID,name,OBJPROP_STATE,state);//OBJPROP_STATE Задаёт состояние кнопки (нажата = true/отжата = false 
   ObjSetIntegerBool(chart_ID,name,OBJPROP_SELECTABLE,selection);
   ObjSetIntegerBool(chart_ID,name,OBJPROP_SELECTED,selection);//Задает выделенность объекта(true) или не выделенность(false)
   ObjSetIntegerBool(chart_ID,name,OBJPROP_HIDDEN,hidden);//Задает скрытие (true) или отображение (false) имени графического объекта в списке объектов
   ObjSetIntegerLong(chart_ID,name,OBJPROP_ZORDER,z_order);//Задаёт приоритет на нажатие мышью
   ObjSetIntegerInt(chart_ID,name,OBJPROP_TIMEFRAMES,timeframes);//Задает отображение объекта на различных периодах.
//--- успешное выполнение
   return(true);
  }
//+------------------------------------------------------------------+
//|Функция создает объект "Поле ввода".                              |
//|Составлена на основе взятой из:                                   |
//|Справочник MQL5 / Стандартные константы, перечисления и           |
//|структуры / Константы объектов / Типы объектов / OBJ_EDIT         |  
//+------------------------------------------------------------------+
bool EditCreate(const long             chart_ID=0,               // ID графика
                const string           name="Edit",              // имя объекта
                const int              sub_window=0,             // номер подокна
                const int              x=0,                      // координата по оси X
                const int              y=0,                      // координата по оси Y
                const int              width=50,                 // ширина
                const int              height=20,                // высота
                const string           text="Text",              // текст
                const string           toolTip="\n",             // текст всплывающей подсказки
                const string           font="Arial",             // шрифт
                const int              font_size=9,              // размер шрифта
                const ENUM_ALIGN_MODE  align=ALIGN_CENTER,       // способ выравнивания
                const bool             read_only=false,          // возможность редактировать
                const ENUM_BASE_CORNER corner=CORNER_LEFT_UPPER, // угол графика для привязки
                const color            clr=clrBlack,             // цвет текста
                const color            back_clr=clrWhite,        // цвет фона
                const color            border_clr=clrNONE,       // цвет границы
                const bool             back=false,               // на заднем плане
                const bool             selection=false,          // выделить для перемещений
                const bool             hidden=true,              // скрыт в списке объектов
                const long             z_order=0,                // приоритет на нажатие мышью
                const int             timeframes=OBJ_ALL_PERIODS)//отображение объекта на различных периодах
  {
//--- сбросим значение ошибки
   ResetLastError();
//--- создадим поле ввода
   if(!ObjectCreate(chart_ID,name,OBJ_EDIT,sub_window,0,0))
     {
      Print(LINE_NUMBER,__FUNCTION__,
            ": failed to create \"Edit\" object! Error code = ",GetLastError());
      return(false);
     }
   ObjSetIntegerInt(chart_ID,name,OBJPROP_XDISTANCE,x);//Задаёт дистанцию в пикселях по оси X от угла привязки
   ObjSetIntegerInt(chart_ID,name,OBJPROP_YDISTANCE,y);//Задаёт дистанцию в пикселях по оси Y от угла привязки 
   ObjSetIntegerInt(chart_ID,name,OBJPROP_XSIZE,width);//Задаёт ширину объекта по оси X в пикселях.
   ObjSetIntegerInt(chart_ID,name,OBJPROP_YSIZE,height);//Задаёт ширину объекта по оси Y в пикселях.
   ObjSetString(chart_ID,name,OBJPROP_TOOLTIP,toolTip);//Задает текст всплывающей подсказки 
   ObjSetString(chart_ID,name,OBJPROP_TEXT,text);//Задает описание объекта (текст, содержащийся в объекте)
   ObjSetString(chart_ID,name,OBJPROP_FONT,font);//Задаёт шрифт
   ObjSetIntegerInt(chart_ID,name,OBJPROP_FONTSIZE,font_size);//Задаёт размер шрифта
   ObjSetIntegerAlign(chart_ID,name,align);//Задаёт горизонтальное выравнивание текста в объекте "Поле ввода" (OBJ_EDIT)
   ObjSetIntegerBool(chart_ID,name,OBJPROP_READONLY,read_only);//Задает возможность не(true)/редактировать(false) текст в поле ввода
   ObjSetIntegerCorner(chart_ID,name,corner);//Задаёт угол графика для привязки графического объекта 
   ObjSetIntegerColor(chart_ID,name,OBJPROP_COLOR,clr);//Задает цвет текста или объекта(если линия и т.д.)
   ObjSetIntegerColor(chart_ID,name,OBJPROP_BGCOLOR,back_clr);//Задает фон для OBJ_EDIT, OBJ_BUTTON, OBJ_RECTANGLE_LABEL 
   ObjSetIntegerColor(chart_ID,name,OBJPROP_BORDER_COLOR,border_clr);//Задает цвет рамки для объекта OBJ_EDIT и OBJ_BUTTON
   ObjSetIntegerBool(chart_ID,name,OBJPROP_BACK,back);//Задает объект на заднем плане(true) или на переднем (false)
   ObjSetIntegerBool(chart_ID,name,OBJPROP_SELECTABLE,selection);
   ObjSetIntegerBool(chart_ID,name,OBJPROP_SELECTED,selection);//Задает выделенность объекта(true) или не выделенность(false)
   ObjSetIntegerBool(chart_ID,name,OBJPROP_HIDDEN,hidden);//Задает скрытие (true) или отображение (false) имени графического объекта в списке объектов
   ObjSetIntegerLong(chart_ID,name,OBJPROP_ZORDER,z_order);//Задаёт приоритет на нажатие мышью
   ObjSetIntegerInt(chart_ID,name,OBJPROP_TIMEFRAMES,timeframes);//Задает отображение объекта на различных периодах
//--- успешное выполнение
   return(true);
  }
//+------------------------------------------------------------------+
//|Функция задаёт текст всплывающей подсказки с установочными        | 
//|параметрами МА                                                    |
//+------------------------------------------------------------------+
string SetToolTipMA(string &name,int n,ENUM_TIMEFRAMES timeframe,
                    int ma_period,ENUM_MA_METHOD ma_method,
                    ENUM_APPLIED_PRICE applied_price)
  {
   name=StringConcatenate("MA ",n,": ",EnumToString(timeframe),
                          ",\r\nma_period: ",ma_period,",\r\n",EnumToString(ma_method),
                          ",\r\n",EnumToString(applied_price),",\r\nshift: ",shiftK);
//---
   return(name);
  }
//+------------------------------------------------------------------+
//|Функция задаёт цвет в строке массива, в зависимости от условия    |
//|(на основе сравнения значения дельты с нулём):                    |  
//+------------------------------------------------------------------+
void ChangeColor(int y,//строка массива по оси Y
                 int newValues,//среди скольки объектов по оси X определять новые значения
                 double &price[ARRAY_SIZE_X],//массив с новыми значениями дельт 
                 color &back_clr[][ARRAY_SIZE_X],//цвет фона 
                 color &clr[][ARRAY_SIZE_X],//цвет текста
                 bool &changeClr[],
                 const int digits)
  {
   color color1=0,color2=0;

   for(int x=newValues-1;x>=0;x--)//цвета в таблице для новых данных
     {
      if(NormalizeDouble(price[x],digits)>0)
        {color1=color2=backClrUp;} //если price[1]>price[2]
      else if(NormalizeDouble(price[x],digits)<0)
        {color1=color2=backClrDown;} //если price[1]<price[2]
      else if(NormalizeDouble(price[x],digits)==0)
        {color1=backClrMain;color2=textClrDelta;} //price[1]=price[2]      
      //---
      if(back_clr[y][x]!=color1)
        {
         back_clr[y][x]=color1;
         clr[y][x]=color2;
         changeClr[x]=true;
        }
      else{changeClr[x]=false;}
     }
//---
   return;
  }//void ChangeColor
//+------------------------------------------------------------------+
//|ObjectSetString (Установка значения свойства, не имеющего модификатора)
//+------------------------------------------------------------------+
//|ENUM_OBJECT_PROPERTY_STRING:
//+------------------------------------------------------------------+
//|OBJPROP_NAME - Имя объекта - string;
//+------------------------------------------------------------------+
//|OBJPROP_TEXT - Описание объекта (текст, содержащийся в объекте)- string;
//+------------------------------------------------------------------+
//|OBJPROP_TOOLTIP - Текст всплывающей подсказки. Если свойство не задано,
//|то показывается подсказка, автоматически сформированная терминалом.
//|Можно  отключить показ подсказки, установив для нее значение "\n" (перевод строки)- string;
//+------------------------------------------------------------------+
//|OBJPROP_LEVELTEXT - Описание уровня - string    модификатор=номер уровня;
//+------------------------------------------------------------------+
//|OBJPROP_FONT - Шрифт - string;
//+------------------------------------------------------------------+
//|OBJPROP_BMPFILE - Имя BMP-файла для объекта "Графическая метка". См. также Ресурсы - string
//|модификатор: 0-состояние ON, 1-состояние OFF;
//+------------------------------------------------------------------+
//|OBJPROP_SYMBOL Символ для объекта "График" - string.
//+------------------------------------------------------------------+
bool ObjSetString(long chart_ID,string name,ENUM_OBJECT_PROPERTY_STRING pr,string font)
  {
   ResetLastError();
//---
   if(!ObjectSetString(chart_ID,name,pr,font))
     {
      Print(LINE_NUMBER,__FUNCTION__,", Error Code = ",GetLastError());
      return(false);
     }
//---
   return(true);
  }
//+------------------------------------------------------------------+
//|ObjectSetIntegerColor (Установка значения свойства, не имеющего модификатора)
//|ENUM_OBJECT_PROPERTY_INTEGER:
//+------------------------------------------------------------------+
//|OBJPROP_COLOR - Цвет (в зависимости от типа объекта это цвет линии,
//|текста  и т.д.) - color;
//+------------------------------------------------------------------+
//|OBJPROP_LEVELCOLOR - Цвет линии-уровня - color модификатор=номер уровня;
//+------------------------------------------------------------------+
//|OBJPROP_BGCOLOR - Цвет фона для OBJ_EDIT, OBJ_BUTTON, OBJ_RECTANGLE_LABEL - color;
//+------------------------------------------------------------------+
//|OBJPROP_BORDER_COLOR - Цвет рамки для объекта OBJ_EDIT и OBJ_BUTTON - color;
//+------------------------------------------------------------------+
bool ObjSetIntegerColor(long chart_ID,string name,ENUM_OBJECT_PROPERTY_INTEGER pr,color dt)
  {
   ResetLastError();
//---
   if(!ObjectSetInteger(chart_ID,name,pr,dt))
     {
      Print(LINE_NUMBER,__FUNCTION__,", Error Code = ",GetLastError());
      return(false);
     }
//---
   return(true);
  }
//+------------------------------------------------------------------+
//|ObjectSetIntegerInt (Установка значения свойства, не имеющего модификатора)
//|ENUM_OBJECT_PROPERTY_INTEGER:
//+------------------------------------------------------------------+
//|OBJPROP_WIDTH - Толщина линии - int;
//+------------------------------------------------------------------+
//|OBJPROP_LEVELS - Количество уровней - int;
//+------------------------------------------------------------------+
//|OBJPROP_LEVELWIDTH - Толщина линии-уровня - int модификатор=номер уровня;
//+------------------------------------------------------------------+
//|OBJPROP_FONTSIZE - Размер шрифта - int;
//+------------------------------------------------------------------+
//|OBJPROP_TIMEFRAMES - Видимость объекта на таймфреймах - набор флагов flags;int
//+------------------------------------------------------------------+
//|OBJPROP_XDISTANCE - Дистанция в пикселях по оси X от угла 
//|привязки (см. примечание) - int;
//+------------------------------------------------------------------+
//|OBJPROP_YDISTANCE - Дистанция в пикселях по оси Y от угла
//|привязки (см. примечание) - int;
//+------------------------------------------------------------------+
//|OBJPROP_XSIZE - Ширина объекта по оси X в пикселях. Задается для
//|объектов OBJ_LABEL (read only), OBJ_BUTTON, OBJ_CHART, OBJ_BITMAP,
//|OBJ_BITMAP_LABEL, OBJ_EDIT, OBJ_RECTANGLE_LABEL. - int;
//+------------------------------------------------------------------+
//|OBJPROP_YSIZE - Высота объекта по оси Y в пикселях. Задается для 
//|объектов OBJ_LABEL (read only), OBJ_BUTTON, OBJ_CHART, OBJ_BITMAP,
//|OBJ_BITMAP_LABEL, OBJ_EDIT, OBJ_RECTANGLE_LABEL. - int;
//+------------------------------------------------------------------+
//|OBJPROP_XOFFSET - X-координата левого верхнего угла прямоугольной области
//|видимости  в графических объектах "Графическая метка" и
//|"Рисунок" (OBJ_BITMAP_LABEL и OBJ_BITMAP). Значение задается в пикселях
//|относительного верхнего левого угла исходного изображения. - int;
//+------------------------------------------------------------------+
//|OBJPROP_YOFFSET - Y-координата левого верхнего угла прямоугольной области
//|видимости  в графических объектах "Графическая метка" и
//|"Рисунок" (OBJ_BITMAP_LABEL и OBJ_BITMAP). Значение задается в пикселях
//|относительного верхнего левого угла исходного изображения. - int;
//+------------------------------------------------------------------+
//|OBJPROP_CHART_SCALE - Масштаб для объекта "График" - int   значение в диапазоне 0–5
//+------------------------------------------------------------------+
bool ObjSetIntegerInt(long chart_ID,string name,ENUM_OBJECT_PROPERTY_INTEGER pr,int dt)
  {
   ResetLastError();
//---
   if(!ObjectSetInteger(chart_ID,name,pr,dt))
     {
      Print(LINE_NUMBER,__FUNCTION__,", Error Code = ",GetLastError());
      return(false);
     }
//---
   return(true);
  }
//+------------------------------------------------------------------+
//|Задаёт угол графика для привязки графического объекта
//+------------------------------------------------------------------+
//|OBJPROP_CORNER - Угол графика для привязки графического объекта - ENUM_BASE_CORNER;
//+------------------------------------------------------------------+
bool ObjSetIntegerCorner(long chart_ID,string name,ENUM_BASE_CORNER corner)
  {
   ResetLastError();
//---
   if(!ObjectSetInteger(chart_ID,name,OBJPROP_CORNER,corner))
     {
      Print(LINE_NUMBER,__FUNCTION__,", Error Code = ",GetLastError());
      return(false);
     }
//---
   return(true);
  }
//+------------------------------------------------------------------+
//|ObjectSetIntegerBool (Установка значения свойства, не имеющего модификатора)
//|ENUM_OBJECT_PROPERTY_INTEGER:
//+------------------------------------------------------------------+
//|OBJPROP_BACK - Объект на заднем плане - bool;
//+------------------------------------------------------------------+
//|OBJPROP_FILL Заливка объекта цветом (для OBJ_RECTANGLE, OBJ_TRIANGLE,
//|OBJ_ELLIPSE, OBJ_CHANNEL, OBJ_STDDEVCHANNEL, OBJ_REGRESSION) - bool;
//+------------------------------------------------------------------+
//|OBJPROP_HIDDEN - Запрет на показ имени графического объекта в списке
//|объектов из меню терминала "Графики" - "Объекты" - "Список объектов".
//|Значение true позволяет скрыть ненужный для пользователя объект из списка. 
//|По умолчанию true устанавливается для объектов, которые отображают события
//|календаря, историю торговли, а также для созданных из MQL5-программы.
//|Для того чтобы увидеть такие графические объекты и получить доступ к их
//|свойствам, нужно нажать кнопку "Все" в окне "Список объектов". - bool
//+------------------------------------------------------------------+
//|OBJPROP_SELECTED - Выделенность объекта - bool;
//+------------------------------------------------------------------+
//|OBJPROP_READONLY - Возможность редактирования текста в объекте Edit - bool;
//+------------------------------------------------------------------+
//|OBJPROP_SELECTABLE - Доступность объекта - bool;
//+------------------------------------------------------------------+
//|OBJPROP_RAY_LEFT - Луч продолжается влево - bool;
//+------------------------------------------------------------------+
//|OBJPROP_RAY_RIGHT - Луч продолжается вправо - bool;
//+------------------------------------------------------------------+
//|OBJPROP_RAY - Вертикальная линия продолжается на все окна графика - bool;
//+------------------------------------------------------------------+
//|OBJPROP_ELLIPSE - Отображение полного эллипса для объекта 
//|"Дуги Фибоначчи" (OBJ_FIBOARC) - bool;
//+------------------------------------------------------------------+
//|OBJPROP_DRAWLINES - Отображение линий для волновой разметки Эллиота - bool;
//+------------------------------------------------------------------+
//|OBJPROP_STATE - Состояние кнопки (Нажата/Отжата) - bool;
//+------------------------------------------------------------------+
//|OBJPROP_DATE_SCALE - Признак отображения шкалы времени для объекта "График" - bool;
//+------------------------------------------------------------------+
//|OBJPROP_PRICE_SCALE - Признак отображения ценовой шкалы для объекта "График" - bool;
//+------------------------------------------------------------------+
bool ObjSetIntegerBool(long chart_ID,string name,ENUM_OBJECT_PROPERTY_INTEGER pr,bool dt)
  {
   ResetLastError();
//---
   if(!ObjectSetInteger(chart_ID,name,pr,dt))
     {
      Print(LINE_NUMBER,__FUNCTION__,", Error Code = ",GetLastError());
      return(false);
     }
//---
   return(true);
  }
//+------------------------------------------------------------------+
//|ObjectSetIntegerLong (Установка значения свойства, не имеющего модификатора)
//|ENUM_OBJECT_PROPERTY_INTEGER:
//+------------------------------------------------------------------+
//|OBJPROP_ZORDER - Приоритет графического объекта на получение события
//|нажатия мышки на графике (CHARTEVENT_CLICK). По умолчанию при создании
//|значение выставляется равным нулю, но при необходимости можно повысить
//|приоритет. При наложении объектов друг на друга событие CHARTEVENT_CLICK
//|получит только один объект, чей приоритет выше остальных. - long;
//+------------------------------------------------------------------+
//|OBJPROP_CHART_ID - Идентификатор объекта "График" (OBJ_CHART). Позволяет 
//|работать со свойствами этого объекта как с обычным графиком с помощью
//|функций из раздела Операции с графиками, но есть некоторые исключения. - long  r/o;
//+------------------------------------------------------------------+
bool ObjSetIntegerLong(long chart_ID,string name,ENUM_OBJECT_PROPERTY_INTEGER pr,long dt)
  {
   ResetLastError();
//---
   if(!ObjectSetInteger(chart_ID,name,pr,dt))
     {
      Print(LINE_NUMBER,__FUNCTION__,", Error Code = ",GetLastError());
      return(false);
     }
//---
   return(true);
  }
//+------------------------------------------------------------------+
//|Задаёт горизонтальное выравнивание текста в объекте "Поле ввода"  
//|(OBJ_EDIT)
//+------------------------------------------------------------------+
//|OBJPROP_ALIGN - Горизонтальное выравнивание текста в объекте 
//|"Поле ввода" (OBJ_EDIT) = ENUM_ALIGN_MODE;
//+------------------------------------------------------------------+
bool ObjSetIntegerAlign(long chart_ID,string name,ENUM_ALIGN_MODE align)
  {
   ResetLastError();
//---
   if(!ObjectSetInteger(chart_ID,name,OBJPROP_ALIGN,align))
     {
      Print(LINE_NUMBER,__FUNCTION__,", Error Code = ",GetLastError());
      return(false);
     }
//---
   return(true);
  }
//+------------------------------------------------------------------+
