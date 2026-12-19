import json,socket,time,sys
s=socket.socket(socket.AF_UNIX); s.connect('/tmp/qmp.sock'); f=s.makefile('rw')
f.readline(); f.write(json.dumps({'execute':'qmp_capabilities'})+'\n'); f.flush(); f.readline()
def ev(events):
    f.write(json.dumps({'execute':'input-send-event','arguments':{'events':events}})+'\n'); f.flush(); f.readline()
def mv(x,y): ev([{'type':'abs','data':{'axis':'x','value':x*32767//1280}},{'type':'abs','data':{'axis':'y','value':y*32767//800}}])
x0,y0,x1,y1=map(int,sys.argv[1:5])
mv(x0,y0); time.sleep(0.3)
ev([{'type':'btn','data':{'down':True,'button':'left'}}]); time.sleep(0.2)
for i in range(1,21):
    mv(x0+(x1-x0)*i//20, y0+(y1-y0)*i//20); time.sleep(0.05)
time.sleep(0.2); ev([{'type':'btn','data':{'down':False,'button':'left'}}])
