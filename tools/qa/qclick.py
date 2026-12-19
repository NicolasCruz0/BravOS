import socket,sys,time,json
x,y=int(sys.argv[1]),int(sys.argv[2]); btn=sys.argv[3] if len(sys.argv)>3 else 'left'
s=socket.socket(socket.AF_UNIX); s.connect('/tmp/qmp.sock'); f=s.makefile('rw')
f.readline(); f.write(json.dumps({"execute":"qmp_capabilities"})+'\n'); f.flush(); f.readline()
def ev(events):
    f.write(json.dumps({"execute":"input-send-event","arguments":{"events":events}})+'\n'); f.flush(); f.readline()
ev([{"type":"abs","data":{"axis":"x","value":x*32767//1280}},{"type":"abs","data":{"axis":"y","value":y*32767//800}}])
time.sleep(0.2)
ev([{"type":"btn","data":{"down":True,"button":btn}}]); time.sleep(0.1)
ev([{"type":"btn","data":{"down":False,"button":btn}}])
