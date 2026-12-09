//+------------------------------------------------------------------+
//|                                           MA-Crossover_Alert.mq4 |
//|         Copyright © 2005, Jason Robinson (jnrtrading)            |
//|                   http://www.jnrtading.co.uk                     |
//| Modified by Robert Hill to add LSMA and alert or send email      |
//| Added Global LastAlert to try to have alert only on new cross    |
//| but does not seem to work. So indicator does alert every bar     |
//+------------------------------------------------------------------+

/*
  +------------------------------------------------------------------+
  | Allows you to enter two ma periods and it will then show you at  |
  | Which point they crossed over. It is more usful on the shorter   |
  | periods that get obscured by the bars / candlesticks and when    |
  | the zoom level is out. Also allows you then to remove the  mas   |
  | from the chart. (emas are initially set at 5 and 6)              |
  +------------------------------------------------------------------+
*/   
#property copyright "Copyright © 2005, Jason Robinson (jnrtrading)"
#property link      "http://www.jnrtrading.co.uk"

#property indicator_chart_window
#property indicator_buffers 2
#property indicator_color1 Blue
#property indicator_color2 FireBrick

extern bool SoundON=true;
extern bool EmailON=false;

extern int FastMA_Mode = 1; //0=sma, 1=ema, 2=smma, 3=lwma, 4=lsma
extern int FastMA_Period =   5;
extern int FastPriceMode = 0;//0=close, 1=open, 2=high, 3=low, 4=median(high+low)/2, 5=typical(high+low+close)/3, 6=weighted(high+low+close+close)/4
extern int SlowMA_Mode = 1; //0=sma, 1=ema, 2=smma, 3=lwma, 4=lsma
extern int SlowMA_Period =   13;
extern int SlowPriceMode = 0;//0=close, 1=open, 2=high, 3=low, 4=median(high+low)/2, 5=typical(high+low+close)/3, 6=weighted(high+low+close+close)/4
double CrossUp[];
double CrossDown[];
int flagval1 = 0;
int flagval2 = 0;
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int init()
  {
//---- indicators
   SetIndexStyle(0, DRAW_ARROW, EMPTY, 1);
   SetIndexArrow(0, 233);
   SetIndexBuffer(0, CrossUp);
   SetIndexStyle(1, DRAW_ARROW, EMPTY, 1);
   SetIndexArrow(1, 234);
   SetIndexBuffer(1, CrossDown);
   GlobalVariableSet("AlertTime"+Symbol()+Period(),CurTime());
   GlobalVariableSet("SignalType"+Symbol()+Period(),OP_SELLSTOP);
//   GlobalVariableSet("LastAlert"+Symbol()+Period(),0);
//----
   return(0);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
int deinit()
  {
//---- 
   GlobalVariableDel("AlertTime"+Symbol()+Period());
   GlobalVariableDel("SignalType"+Symbol()+Period());
//   GlobalVariableDel("LastAlert"+Symbol()+Period());

//----
   return(0);
  }

//+------------------------------------------------------------------+
//| LSMA with PriceMode                                              |
//| PrMode  0=close, 1=open, 2=high, 3=low, 4=median(high+low)/2,    |
//| 5=typical(high+low+close)/3, 6=weighted(high+low+close+close)/4  |
//+------------------------------------------------------------------+

double LSMA(int Rperiod, int prMode, int shift)
{
   int i;
   double sum, pr;
   int length;
   double lengthvar;
   double tmp;
   double wt;

   length = Rperiod;
 
   sum = 0;
   for(i = length; i >= 1  ; i--)
   {
     lengthvar = length + 1;
     lengthvar /= 3;
     tmp = 0;
     switch (prMode)
     {
     case 0: pr = Close[length-i+shift];break;
     case 1: pr = Open[length-i+shift];break;
     case 2: pr = High[length-i+shift];break;
     case 3: pr = Low[length-i+shift];break;
     case 4: pr = (High[length-i+shift] + Low[length-i+shift])/2;break;
     case 5: pr = (High[length-i+shift] + Low[length-i+shift] + Close[length-i+shift])/3;break;
     case 6: pr = (High[length-i+shift] + Low[length-i+shift] + Close[length-i+shift] + Close[length-i+shift])/4;break;
     }
     tmp = ( i - lengthvar)*pr;
     sum+=tmp;
    }
    wt = sum*6/(length*(length+1));
    
    return(wt);
}


//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int start() {
   int limit, i, counter;
   double tmp=0;
   double fastMAnow, slowMAnow, fastMAprevious, slowMAprevious;
   double Range, AvgRange;
   int counted_bars=IndicatorCounted();
//---- check for possible errors
   if(counted_bars<0) return(-1);
//---- last counted bar will be recounted
   if(counted_bars>0) counted_bars--;

   limit=Bars-counted_bars;
   
   for(i = 0; i <= limit; i++) {
   
      counter=i;
      Range=0;
      AvgRange=0;
      for (counter=i ;counter<=i+9;counter++)
      {
         AvgRange=AvgRange+MathAbs(High[counter]-Low[counter]);
      }
      Range=AvgRange/10;
       
      if (FastMA_Mode == 4)
      {
         fastMAnow = LSMA(FastMA_Period, FastPriceMode, i);
         fastMAprevious = LSMA(FastMA_Period, FastPriceMode,  i+1);
         
      }
      else
      {
         fastMAnow = iMA(NULL, 0, FastMA_Period, 0, FastMA_Mode, FastPriceMode, i);
         fastMAprevious = iMA(NULL, 0, FastMA_Period, 0, FastMA_Mode, FastPriceMode, i+1);
      }

      if (SlowMA_Mode == 4)
      {
         slowMAnow = LSMA( SlowMA_Period, SlowPriceMode, i);
         slowMAprevious = LSMA( SlowMA_Period, SlowPriceMode, i+1);
      }
      else
      {
         slowMAnow = iMA(NULL, 0, SlowMA_Period, 0, SlowMA_Mode, SlowPriceMode, i);
         slowMAprevious = iMA(NULL, 0, SlowMA_Period, 0, SlowMA_Mode, SlowPriceMode, i+1);
      }
      
      if ((fastMAnow > slowMAnow) && (fastMAprevious < slowMAprevious))
      {
         if (i == 1 && flagval1==0){  flagval1=1; flagval2=0; }
         CrossUp[i] = Low[i] - Range*0.75;
      }
      else if ((fastMAnow < slowMAnow) && (fastMAprevious > slowMAprevious))
      {
         if (i == 1 && flagval2==0) { flagval2=1; flagval1=0; }
         CrossDown[i] = High[i] + Range*0.75;
      }
   }
   
   if (flagval1==1 && CurTime() > GlobalVariableGet("AlertTime"+Symbol()+Period()) && GlobalVariableGet("SignalType"+Symbol()+Period())!=OP_BUY)
   {
//      if (GlobalVariableGet("LastAlert"+Symbol()+Period()) < 0.5)
//      {
      if (SoundON) Alert("BUY signal at Ask=",Ask,"\n Bid=",Bid,"\n Time=",TimeToStr(CurTime(),TIME_DATE)," ",TimeHour(CurTime()),":",TimeMinute(CurTime()),"\n Symbol=",Symbol()," Period=",Period());
      if (EmailON) SendMail("BUY signal alert","BUY signal at Ask="+DoubleToStr(Ask,4)+", Bid="+DoubleToStr(Bid,4)+", Date="+TimeToStr(CurTime(),TIME_DATE)+" "+TimeHour(CurTime())+":"+TimeMinute(CurTime())+" Symbol="+Symbol()+" Period="+Period());
//      }
      tmp = CurTime() + (Period()-MathMod(Minute(),Period()))*60;
      GlobalVariableSet("AlertTime"+Symbol()+Period(),tmp);
      GlobalVariableSet("SignalType"+Symbol()+Period(),OP_SELL);
//      GlobalVariableSet("LastAlert"+Symbol()+Period(),1);
   }
   
   if (flagval2==1 && CurTime() > GlobalVariableGet("AlertTime"+Symbol()+Period()) && GlobalVariableGet("SignalType"+Symbol()+Period())!=OP_SELL) {
//      if (GlobalVariableGet("LastAlert"+Symbol()+Period()) > -0.5)
//      {
      if (SoundON) Alert("SELL signal at Ask=",Ask,"\n Bid=",Bid,"\n Date=",TimeToStr(CurTime(),TIME_DATE)," ",TimeHour(CurTime()),":",TimeMinute(CurTime()),"\n Symbol=",Symbol()," Period=",Period());
      if (EmailON) SendMail("SELL signal alert","SELL signal at Ask="+DoubleToStr(Ask,4)+", Bid="+DoubleToStr(Bid,4)+", Date="+TimeToStr(CurTime(),TIME_DATE)+" "+TimeHour(CurTime())+":"+TimeMinute(CurTime())+" Symbol="+Symbol()+" Period="+Period());
//      }
      tmp = CurTime() + (Period()-MathMod(Minute(),Period()))*60;
      GlobalVariableSet("AlertTime"+Symbol()+Period(),tmp);
      GlobalVariableSet("SignalType"+Symbol()+Period(),OP_BUY);
//      GlobalVariableSet("LastAlert"+Symbol()+Period(),-1);
   }

   return(0);
}

                                                                                                                                                                                                                                                                                                      âC€    hÎ·xc  os„l˝5P€    Àéa¨h  os„l=èX€    bÏR≥xc  os„l˜≥X€    A'Yë  os„lõ6`€    <Ì0⁄¢  os„lçc€    ∞Ú‰xc  os„l~»v€    *—{ä¢  os„l!€}€    dõ*h  os„lãI~€    #ÅDxc  os„lø±Ä€    µOZNxc  os„lúÖà€    ?Çà◊9ì  os„lMí€    f¢Ø®h  os„lxó€    {⁄G’9ì  os„l“ö€    
Ù¬`  os„lúû€    êﬂg¬h  os„l˝Ö¶€    zü≠4©o  os„l◊ñ´€    ±⁄g!xc  os„l⁄≠€    ƒsn,à  os„ly∞Æ€    ÁÖxxc  os„lv(∫€    Út+∑oï  os„lD]ª€    â ˆrú  os„l&ë¡€    î…9ì  os„l›uƒ€    üõ—©9ì  os„lQn»€    Ÿòh  os„l1N €    √ˇá'¢  os„l]Å“€    ñv:vÄo  os„lGw‘€    k Cxc  os„lïÜ‡€    ÿ"Ø∑h  os„l°‚€    uæàh  os„l~˝„€    =ubI<õ  os„l∫FÈ€    ¸…˝pïD  os„lå€Ù€    ÇU[~xc  os„lõ‹    “ö¬`  os„lµØ‹    »äf'9ì  os„lÕ‹    W1Çxc  os„lEL‹    ò@Gxc  os„l®d‹    f#üj¢  os„lø"‹    Øß"Xxc  os„l7$‹    É[/h  os„l@&#‹    ∫o*Ô¬`  os„lq$‹    KøŒ…9ì  os„l‹ä$‹    x/îh  os„l˘⁄%‹    :®í?¬`  os„l˘⁄%‹    ∂ÎíO¬`  os„lL!*‹    Lü√rú  os„lD†,‹    F`mxc  os„l'6.‹    {ò~7xc  os„l"å3‹    QË≥>rú  os„lÃ<‹    ≥)c0,à  os„lZn>‹    ¶∂Œ:¬`  os„lïZ?‹    ºÂˇ1rú  os„lq_E‹    3◊‚&h  os„lq_E‹    ;ä«h  os„lˆùV‹    Lß/g‹ô  os„l÷X‹    	É˙xc  os„lÃé^‹    C=*˜¢  os„l˝yb‹    EkÈâxc  os„lXc‹    Ba†e]f  os„làıq‹    a§Z…É  os„làıq‹    h–BH…É  os„lqAs‹    õJ"®rú  os„lEs‹    Ç/Uxc  os„lCùs‹    ÷öYxc  os„l…∏É‹    h|ÄÄo  os„lÇòâ‹    √Xxc  os„lqNò‹    0¨4VÕP  os„l“5ú‹    (<´Éo  os„l°Fû‹    §j≤zxc  os„lg§û‹    ÜU™¢  os„lá™£‹    æã*Œxc  os„l«ò¶‹    
•Ω¡Ñ  os„l)#ß‹    õø9ì  os„lA£Æ‹    úCÎÄo  os„l%K±‹    ÑõˇÕò  os„léÁ±‹    
ÏV·¢  os„l`÷∆‹    v^BÄlì  os„l¯˘«‹    P·“Dh  os„l‹…‹    ™5Ë·9ì  os„l•èŒ‹    ˆ[{€h  os„lßïÿ‹    m
UÄo  os„läÙ‚‹    ∏&≥ïh  os„lgÁ‹    àÍ:Ërú  os„l¯îË‹    Bœ ıxc  os„l™Ì‹    !”B⁄xc  os„lÏËÓ‹    Ù…xc  os„lÏËÓ‹    ˘ aÔxc  os„lUÄÔ‹    á«‡xc  os„lhˆ‹    ^˛O&6_  os„lhˆ‹    ØÜ6_  os„lhˆ‹    q‹î6_  os„lhˆ‹    Œí˙π6_  os„l˘≠˘‹    y‘rú  os„l£˙‹    ´§é(xc  os„lH ›    n8∞9ì  os„l\N›    Y´éxc  os„lä∆›    ‰¥ÇÄo  os„l;[	›    Ì∞›≠Äo  os„l∞›    Y˚üMxc  os„lú√›    êo–·û  os„lêﬂ›    ›N¢»h  os„l«›    
z˙xc  os„l⁄v›    BûÄ§rú  os„lh¥ ›    «C|WÄo  os„lfó$›    Ñ[	9ì  os„lY'›    ‰T	¯xc  os„lnÄ(›    ^øΩƒ¬`  os„lß·+›    $Zà8Äo  os„lfe,›    HÕÙuxc  os„l’6›    TØp5¬`  os„lõ@›    }K±Ñxc  os„lË›J›    ¬‘ÂIxc  os„lÂœL›    ∂@mxc  os„l–EN›    
‡J"xc  os„l~äS›    πâw¢  os„lƒ¬W›    cΩxc  os„l‹¢Z›    h‘ïÕÄo  os„lÅê_›    ëúªÖ9ì  os„lEqf›    ﬁ'â∂ÕP  os„l’l›    Û‚¯æá  os„lêön›    ü&Îv+  os„l{Ç›    “6Ù¿xc  os„lîá›    /‰ÊÎ¢  os„lj3á›    !≤P˛h  os„l Ëû›    ®†ßàh  os„lu≤ü›    ssòh  os„lÒ^†›    ª§Bxc  os„lÍú†›    ÊóIrú  os„lÊı¢›    !»æ¢  os„lF"µ›    iDõ–xc  os„lØ¡∑›    2oSåxc  os„l
Ì∑›    «≥F¨h  os„lz8º›    •ÜÀ1xc  os„l«sΩ›    ‡®|¨ë  os„lëˆƒ›    ·2Ä[ë  os„lVy∆›    ;Éùë  os„l
‡»›    l'va¬`  os„l´® ›    aèØÒxc  os„l=Ã›    M⁄onh  os„lóÇﬁ›    ?"‰h  os„lV’ﬁ›    Ó!„2h  os„ld†È›    Fïxc  os„lÎÌ›    À~ÒExc  os„l}Ù˘›    wbdxc  os„l˚	ﬁ    @†í<¢  os„l¯∆ﬁ    ºSHzh  os„l>	ﬁ    È~N‘X  os„l—ﬁ    {c÷T9ì  os„l∞qﬁ    œ/;Ç»h  os„lÁñ ﬁ    çV«ÕP  os„l,Ì#ﬁ    ˜óÕ…É  os„l,)-ﬁ    QÖ™h  os„lÇJ0ﬁ    π4zxc  os„lÖ°8ﬁ    ‚3Tô  os„lÎ;ﬁ    bŸ≈mh  os„lNYAﬁ    ŸoWxc  os„lùRﬁ    „*”ãíK  os„l7∞Rﬁ    f>9ì  os„l0Zﬁ†ñ ,C2Ørú  os„l0Zﬁpó ê—§ﬂrú  os„l	‚eﬁ    8TÁ¨xc  os„ll*lﬁ    ï~]∏h  os„lÜ∞mﬁ    ÛWÅˆ·û  os„luuﬁ    ,€ë  os„lò=wﬁ    ÙÙ}xc  os„lvvÑﬁ    ›pÆöh  os„l˘”àﬁ    8ÅK¬`  os„l’ãﬁ    †Y◊úxc  os„lÅ"åﬁ    n>HÄo  os„l‹ëﬁ    °;AÆ¬`  os„l"òﬁ    ör1’9ì  os„lzö™ﬁ    _&˙€ô  os„l‚Bµﬁ    ï£+¡û  os„l˝∏ﬁ    †8fxc  os„lˇa∫ﬁ    À#∂>¢  os„lw˜æﬁ    où<4h  os„l3≈ﬁ    Ù-Ä·û  os„lÃô“ﬁ  Y_á+»h  os„l@k‘ﬁ    ˜◊EÑ”I  os„lˇF€ﬁ    Dÿãh  os„lè›€ﬁ 