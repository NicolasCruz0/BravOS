import socket,sys,time
s=socket.socket(socket.AF_UNIX); s.connect('/tmp/ser.sock'); s.settimeout(1)
def rd(t):
    out=b''; end=time.time()+t
    while time.time()<end:
        try:
            d=s.recv(65536)
            if d: out+=d
        except socket.timeout: pass
    return out.decode(errors='replace')
wait=float(sys.argv[1])
for line in sys.argv[2:]:
    s.send((line+'\n').encode()); time.sleep(0.5)
print(rd(wait)[-4000:])
