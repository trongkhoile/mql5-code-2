//+------------------------------------------------------------------+
//|                                                     check_kc.mq5 |
//|                                  Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"

#include <Trade\Trade.mqh>
CTrade trade;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
input int khoang_cach=40;

double gia_buy=0;
double gia_sell=0;
int checked[10000];
int n=0;
int OnInit()
  {
//---

//---
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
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
   if(CountOrders("OP_BUY",0)==0)
      gia_buy=0;
   if(CountOrders("OP_SELL",0)==0)
      gia_sell=0;
   check();
   update();
   Comment(gia_buy+"   "+gia_sell);
  }
//+-----------------------


//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void check()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      string position_symbol=PositionGetSymbol(i);
      if(PositionGetString(POSITION_SYMBOL) == _Symbol)
        {
         if(PositionGetInteger(POSITION_MAGIC)==0)
           {
            if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_BUY)
              {
               if(gia_buy==0)
                  gia_buy=PositionGetDouble(POSITION_PRICE_OPEN);
               else
                  if(PositionGetDouble(POSITION_PRICE_OPEN)< gia_buy + khoang_cach/10 && !search(PositionGetInteger(POSITION_TICKET)))
                    {
                     trade.PositionClose(PositionGetTicket(i),-1);
                    }
              }
            if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_SELL)
              {
               if(gia_sell==0)
                  gia_sell=PositionGetDouble(POSITION_PRICE_OPEN);
               else
                  if(PositionGetDouble(POSITION_PRICE_OPEN)> gia_sell- khoang_cach/10 && !search(PositionGetInteger(POSITION_TICKET)))
                    {
                     trade.PositionClose(PositionGetTicket(i),-1);
                    }
              }
           }
        }


     }
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void update()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      string position_symbol=PositionGetSymbol(i);
      if(PositionGetString(POSITION_SYMBOL) == _Symbol)
        {
         if(PositionGetInteger(POSITION_MAGIC)==0)
           {
            if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_BUY)
              {
               if(gia_buy < PositionGetDouble(POSITION_PRICE_OPEN))
                  gia_buy=PositionGetDouble(POSITION_PRICE_OPEN);
               if(!search(PositionGetInteger(POSITION_TICKET)))
                 {
                  checked[n]=PositionGetInteger(POSITION_TICKET);
                  n++;
                 }
              }

            if(PositionGetInteger(POSITION_TYPE)==ORDER_TYPE_SELL)
              {
               if(gia_sell > PositionGetDouble(POSITION_PRICE_OPEN))
                  gia_sell=PositionGetDouble(POSITION_PRICE_OPEN);

               if(!search(PositionGetInteger(POSITION_TICKET)))
                 {
                  checked[n]=PositionGetInteger(POSITION_TICKET);
                  n++;
                 }
              }
           }


        }
     }
  }

//+------------------------------------------------------------------+
//|                                                                  |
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
//|                                                                  |
//+------------------------------------------------------------------+
bool search(int ticket)
  {
   for(int i=0;i<=n;i++)
     {
      if(checked[i]==ticket)
         return true;
     }
   return false;
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
