set -u
export HOME=/home/t; mkdir -p $HOME
pip install -q pyyaml 2>&1 | tail -1
cd /w
./gitlab-part2-lab.sh --setup C 2>&1 | tail -6
echo "== list"; ./gitlab-part2-lab.sh --list 2>&1 | tail -13
echo "== check"; ./gitlab-part2-lab.sh --check all 2>&1 | tail -22
echo "== kirill list"; ./gitlab-part2-lab.sh --kirill --list 2>&1 | tail -4
echo "== bad id"; ./gitlab-part2-lab.sh --task C10 2>&1 | tail -2
