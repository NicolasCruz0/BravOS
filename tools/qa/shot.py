import socket,sys,time
s=socket.socket(socket.AF_UNIX); s.connect('/tmp/qmon.sock'); time.sleep(0.3); s.recv(4096)
for cmd in sys.argv[1:]:
    s.send((cmd+'\n').encode()); time.sleep(0.6)
    try: s.recv(65536)
    except: pass
