//+------------------------------------------------------------------+
//|                                               Quan_ly_rui_ro.mq5 |
//|                                  Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
#include <Trade\Trade.mqh>
CTrade trade;
enum option_TP
  {
   chuc_nang_RR,
   chuc_nang_RSI,
   chuc_nang_MA
  };
enum option_trailing
  {
   chuc_nang_so_nen,
   trailing_RR,
   trailing_stop,
   trailing_MA
  };

input long SL=1000;
input int chu_ki_RSI= 14;
input int chu_ki_SMA= 30;
input option_TP che_do_TP=chuc_nang_RR;
input double RR=4;
input double muc_RSI_tren=70;
input double muc_RSI_duoi=30;
input double muc_SMA_tren=70;
input double muc_SMA_duoi=30;

input option_trailing che_do_SL=chuc_nang_so_nen;
input int so_nen=4;
input long step=500;



int get_rsi;
double rsi_arr[];
double rsi1;
int get_ma_in_rsi;
double ma_in_rsi_arr[];
double ma_in_rsi1;

double high_ma=muc_SMA_tren;
double low_ma=muc_SMA_duoi;


//ask,bid
double Ask,Bid;

int closed[1000];
datetime time_closed[1000];
double price_close[1000];
int n=0;

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int OnInit()
  {
//---
   ArraySetAsSeries(rsi_arr,true);
   ArraySetAsSeries(ma_in_rsi_arr,true);



//---
   return(INIT_SUCCEEDED);
  }
//+-------------MT5|Expert!62-----------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//---

  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
//---
//update ask,bid
   Ask = SymbolInfoDouble(Symbol(),SYMBOL_ASK);
   Bid = SymbolInfoDouble(Symbol(),SYMBOL_BID);


   get_rsi=iRSI(Symbol(),PERIOD_CURRENT,chu_ki_RSI,PRICE_CLOSE);
   get_ma_in_rsi=iMA(Symbol(),PERIOD_CURRENT,chu_ki_SMA,0,MODE_SMA,get_rsi);

   CopyBuffer(get_rsi,0,0,4,rsi_arr);
   CopyBuffer(get_ma_in_rsi,0,0,4,ma_in_rsi_arr);
   rsi1=NormalizeDouble(rsi_arr[1],2);

   ma_in_rsi1=NormalizeDouble(ma_in_rsi_arr[1],2);
   Comment(rsi1 + "   " +ma_in_rsi1);

   if(ma_in_rsi1 > muc_SMA_duoi)
      low_ma=muc_SMA_duoi;
   if(ma_in_rsi1 < muc_SMA_tren)
      high_ma=muc_SMA_tren;



   modify_SL();
   if(che_do_TP==chuc_nang_RR)
      check_RR();
   if(che_do_TP==chuc_nang_RSI)
     {
      if(rsi1>=muc_RSI_tren)
         check_RSI_MA(ORDER_TYPE_BUY);
      if(rsi1<=muc_RSI_duoi)
         check_RSI_MA(ORDER_TYPE_SELL);
     }
   if(che_do_TP==chuc_nang_MA)
     {
      if(ma_in_rsi1>=muc_SMA_tren)
         check_RSI_MA(ORDER_TYPE_BUY);
      if(ma_in_rsi1<=muc_SMA_duoi)
         check_RSI_MA(ORDER_TYPE_SELL);
     }

   if(che_do_SL==chuc_nang_so_nen)
     {
      check_nen(so_nen);
     }
   if(che_do_SL==trailing_stop)
     {
      trailing_stopp();
     }
   if(che_do_SL==trailing_MA)
     {
     trailing_MA_func();
     }

// cac lenh chay de test
   if(CountOrders("OP_BUY",0)==0)
     {
      MqlTradeRequest request= {};
      MqlTradeResult result= {};
      request.action=TRADE_ACTION_DEAL;
      request.deviation=20;
      request.magic=0;
      request.type=ORDER_TYPE_BUY;
      request.price=Ask;

      //request.tp=Ask+1000*Point();
      request.symbol=_Symbol;
      request.volume=0.1;
      OrderSend(request,result);
     }

   if(CountOrders("OP_SELL",0)==0)
     {
      MqlTradeRequest request= {};
      MqlTradeResult result= {};
      request.action=TRADE_ACTION_DEAL;
      request.deviation=20;
      request.magic=0;
      request.type=ORDER_TYPE_SELL;
      request.price=Bid;
      request.symbol=_Symbol;
      request.volume=0.1;
      OrderSend(request,result);
     }


  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void check_RR()
  {

   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      string position_symbol=PositionGetSymbol(i);
      if(PositionGetString(POSITION_SYMBOL) == _Symbol)
        {
         if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_BUY)
           {
            if(Bid>=PositionGetDouble(POSITION_PRICE_OPEN)+RR*SL*Point() && !search(PositionGetInteger(POSITION_TICKET)))
              {
               closed[n]=PositionGetInteger(POSITION_TICKET);
               time_closed[n]=iTime(Symbol(),PERIOD_CURRENT,0);
               price_close[n]=Bid;
               n++;
               trade.PositionClosePartial(PositionGetInteger(POSITION_TICKET),NormalizeDouble(PositionGetDouble(POSITION_VOLUME)*0.6,2),-1);
               if(che_do_SL==trailing_RR || che_do_SL==trailing_stop)
                 {
                  trade.PositionModify(PositionGetInteger(POSITION_TICKET),Ask-SL*Point(),Ask+RR*SL*Point());
                 }
              }
           }
         else
            if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_SELL)
              {
               if(Ask<=PositionGetDouble(POSITION_PRICE_OPEN)-RR*SL*Point() && !search(PositionGetInteger(POSITION_TICKET)))
                 {

                  closed[n]=PositionGetInteger(POSITION_TICKET);
                  time_closed[n]=iTime(Symbol(),PERIOD_CURRENT,0);
                  price_close[n]=Ask;
                  n++;
                  trade.PositionClosePartial(PositionGetInteger(POSITION_TICKET),NormalizeDouble(PositionGetDouble(POSITION_VOLUME)*0.6,2),-1);
                  if(che_do_SL==trailing_RR || che_do_SL == trailing_stop)
                    {
                     trade.PositionModify(PositionGetInteger(POSITION_TICKET),Bid+SL*Point(),Bid-RR*SL*Point());
                    }
                 }
              }
        }
     }
  }


//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void check_RSI_MA(int type)
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      string position_symbol=PositionGetSymbol(i);
      if(PositionGetString(POSITION_SYMBOL) == _Symbol)
        {
         if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_BUY && type==ORDER_TYPE_BUY)
           {
            if(!search(PositionGetInteger(POSITION_TICKET)))
              {
               closed[n]=PositionGetInteger(POSITION_TICKET);
               time_closed[n]=iTime(Symbol(),PERIOD_CURRENT,0);
               price_close[n]=Bid;

               n++;
               trade.PositionClosePartial(PositionGetInteger(POSITION_TICKET),NormalizeDouble(PositionGetDouble(POSITION_VOLUME)*0.6,2),-1);
               if(che_do_SL==trailing_RR || che_do_SL == trailing_stop)
                 {
                  trade.PositionModify(PositionGetInteger(POSITION_TICKET),Ask-RR*Point(),Ask+RR*Point());
                 }
              }
           }
         else
            if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_SELL && type==ORDER_TYPE_SELL)
              {
               if(!search(PositionGetInteger(POSITION_TICKET)))
                 {

                  closed[n]=PositionGetInteger(POSITION_TICKET);
                  time_closed[n]=iTime(Symbol(),PERIOD_CURRENT,0);
                  price_close[n]=Ask;
                  n++;
                  trade.PositionClosePartial(PositionGetInteger(POSITION_TICKET),NormalizeDouble(PositionGetDouble(POSITION_VOLUME)*0.6,2),-1);
                  if(che_do_SL==trailing_RR || che_do_SL == trailing_stop)
                    {
                     trade.PositionModify(PositionGetInteger(POSITION_TICKET),Bid+RR*Point(),Bid-RR*Point());
                    }
                 }
              }
        }
     }
  }


//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void check_nen(int so_nen)
  {
   for(int i=0;i<1000;i++)
     {
      if(iTime(Symbol(),PERIOD_CURRENT,so_nen+1) == time_closed[i])
        {
         if(PositionSelectByTicket(closed[i]))
           {
            if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_BUY && iClose(Symbol(),PERIOD_CURRENT,1)>price_close[i] && PositionGetDouble(POSITION_SL)!=price_close[i])
              {
               trade.PositionModify(PositionGetInteger(POSITION_TICKET),price_close[i],PositionGetDouble(POSITION_TP));
              }
            if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_SELL && iClose(Symbol(),PERIOD_CURRENT,1) < price_close[i] && PositionGetDouble(POSITION_SL)!=price_close[i])
              {
               trade.PositionModify(PositionGetInteger(POSITION_TICKET),price_close[i],PositionGetDouble(POSITION_TP));
              }
           }
        }
     }
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+



//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void modify_SL()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      string position_symbol=PositionGetSymbol(i);
      if(PositionGetString(POSITION_SYMBOL) == _Symbol)
        {
         if(PositionGetDouble(POSITION_SL)==0)
           {
            if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_BUY)
              {
               trade.PositionModify(PositionGetInteger(POSITION_TICKET),PositionGetDouble(POSITION_PRICE_OPEN)-SL*Point(),PositionGetDouble(POSITION_TP));
              }
            else
               if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_SELL)
                 {
                  trade.PositionModify(PositionGetInteger(POSITION_TICKET),PositionGetDouble(POSITION_PRICE_OPEN)+SL*Point(),PositionGetDouble(POSITION_TP));
                 }
           }
        }


     }
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void trailing_stopp()
  {
   for(int i=0;i<1000;i++)
     {
      if(PositionSelectByTicket(closed[i]))
        {
         if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_BUY && Bid>PositionGetDouble(POSITION_SL)+SL*Point()+step*Point())
           {
            trade.PositionModify(PositionGetInteger(POSITION_TICKET),Bid-SL*Point(),PositionGetDouble(POSITION_TP));
           }
         if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_SELL && Bid<PositionGetDouble(POSITION_SL)-SL*Point()-step*Point())
           {
            trade.PositionModify(PositionGetInteger(POSITION_TICKET),Bid+SL*Point(),PositionGetDouble(POSITION_TP));
           }
        }
     }

  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void trailing_MA_func()
  {
   double new_high_ma=high_ma;
   double new_low_ma=low_ma;
   for(int i=0;i<1000;i++)
     {
      if(PositionSelectByTicket(closed[i]))
        {
         if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_BUY && ma_in_rsi1 > high_ma + 2)
           {
            trade.PositionModify(PositionGetInteger(POSITION_TICKET),PositionGetDouble(POSITION_SL)+1,PositionGetDouble(POSITION_TP));
            new_high_ma=ma_in_rsi1;
           }
         if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_SELL && ma_in_rsi1 < low_ma - 2)
           {
            trade.PositionModify(PositionGetInteger(POSITION_TICKET),PositionGetDouble(POSITION_SL)-1,PositionGetDouble(POSITION_TP));
            new_low_ma=ma_in_rsi1;
           }
        }
     }

   low_ma=new_low_ma;
   high_ma=new_high_ma;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool search(int ticket)
  {
   for(int i=0;i<1000;i++)
     {
      if(ticket==closed[i])
        {
         return true;
         break;
        }
     }
   return false;
  }


//+------------------------------------------------------------------+

//+------------------------------------------------------------------+

//+------------------------------------------------------------------+TTTT

//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
int CountOrders(string type, int magicc)
  {
   int count = 0;

   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {

      string position_symbol=PositionGetSymbol(i);
      if(PositionGetInteger(POSITION_MAGIC)== magicc && position_symbol == _Symbol)
        {
         if(type=="All")
            count ++;
         if(type=="AllLimitStop" && PositionGetInteger(POSITION_TYPE)>1)
            count ++;
         if(type=="OP_BUY" && PositionGetInteger(POSITION_TYPE)==0)
            count ++;
         if(type=="OP_SELL" && PositionGetInteger(POSITION_TYPE)==1)
            count ++;
         if(type=="OP_BUYLIMIT" && PositionGetInteger(POSITION_TYPE)==2)
            count ++;
         if(type=="OP_SELLLIMIT" && PositionGetInteger(POSITION_TYPE)==3)
            count ++;
         if(type=="OP_BUYSTOP" && PositionGetInteger(POSITION_TYPE)==4)
            count ++;
         if(type=="OP_SELLSTOP" && PositionGetInteger(POSITION_TYPE)==5)
            count ++;
         if(type=="OP_BUYSELL" && PositionGetInteger(POSITION_TYPE)>=0 && PositionGetInteger(POSITION_TYPE)<=1)
            count ++;
        }
     }

   return count;
  }
//+------------------------------------------------------------------+
