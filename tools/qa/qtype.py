import os, sys, subprocess
HERE = os.path.dirname(os.path.abspath(__file__))
m={'\\':'backslash',' ':'spc','-':'minus','/':'slash','.':'dot','_':'shift-minus','~':'shift-grave_accent','=':'equal',"'":'apostrophe',';':'semicolon',':':'shift-semicolon','|':'shift-backslash','>':'shift-dot','<':'shift-comma','&':'shift-7','$':'shift-4','"':'shift-apostrophe','*':'shift-8','+':'shift-equal',',':'comma','@':'shift-2'}
keys=[]
for c in sys.argv[1]:
    if c in m: keys.append(m[c])
    elif c.isupper(): keys.append('shift-'+c.lower())
    else: keys.append(c)
for i in range(0,len(keys),20):
    subprocess.run(['python3',os.path.join(HERE, 'shot.py')]+['sendkey '+k for k in keys[i:i+20]])
