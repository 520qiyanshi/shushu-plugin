import sys, datetime, os
for p in sys.argv[1:]:
    s=open(p,encoding='utf-8').read()
    if '<!-- contrib' in s: continue
    block=("<!-- contrib\n贡献者: [你的ID]\n日期: %s\n来源: 自验 / 书名页码\n验证: 未验证\n-->\n\n") % datetime.date.today()
    lines=s.split("\n")
    if lines and lines[0].startswith("#"):
        out=lines[0]+"\n\n"+block+"\n".join(lines[1:]).lstrip("\n")
    else:
        out=block+s
    open(p,"w",encoding="utf-8").write(out)
print("signed", len(sys.argv)-1)
