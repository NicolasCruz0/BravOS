import json,socket,time,sys
s=socket.socket(socket.AF_UNIX); s.connect('/tmp/qmp.sock'); f=s.makefile('rw')
f.readline(); f.write(json.dumps({'execute':'qmp_capabilities'})+'\n'); f.flush(); f.readline()
x0,y0,x1,y1=map(int,sys.argv[1:5])
for i in range(15):
    x=x0+(x1-x0)*i//14; y=y0+(y1-y0)*i//14
    f.write(json.dumps({'execute':'input-send-event','arguments':{'events':[{'type':'abs','data':{'axis':'x','value':x*32767//1280}},{'type':'abs','data':{'axis':'y','value':y*32767//800}}]}})+'\n'); f.flush(); f.readline(); time.sleep(0.05)
