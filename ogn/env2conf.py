#!/usr/bin/env python3
import os,re,sys
from ast import literal_eval
import libconf
PREFIXES=("ADSB_","APRS_","Beacon_","DDB_","Demodulator_","HTTP_","Position_","RF_")
def convert(values):
 out={}
 for key,value in values.items():
  parts=key.split("_"); node=out
  for p in parts[:-1]:
   if p not in node: node[p]={}
   if not isinstance(node[p],dict): raise ValueError("conflicting key "+key)
   node=node[p]
  try: v=literal_eval(value)
  except (ValueError,SyntaxError): v=value
  node[parts[-1]]=v
 return out
def main():
 vals={k:v for k,v in os.environ.items() if k.startswith(PREFIXES)}
 call=vals.get("APRS_Call","")
 if not re.fullmatch(r"[A-Za-z][A-Za-z0-9]{2,7}",call): raise ValueError("APRS_Call required (3-8 alphanumeric characters, starting with a letter)")
 for k,lo,hi in (("Position_Latitude",-90,90),("Position_Longitude",-180,180),("Position_Altitude",-500,8848)):
  if not vals.get(k): raise ValueError(k+" is required")
  try: n=float(vals[k])
  except ValueError: raise ValueError(k+" must be numeric")
  if not lo<=n<=hi: raise ValueError(k+" outside permitted range")
 print(libconf.dumps(convert(vals)))
if __name__=="__main__":
 try: main()
 except Exception as e: print("Configuration error: "+str(e),file=sys.stderr); sys.exit(2)
