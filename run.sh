(
set -e
if [ "$(basename -- "$0")" = "run.sh" ] && [ -f "$0" ]; then
  cd "$(dirname -- "$0")"
elif [ "$(basename "$PWD")" != "devops-pg4" ]; then
  [ -d devops-pg4 ] || git clone https://github.com/Pranav-Hathwar/devops-pg4.git
  cd devops-pg4
fi
docker build -t devops-pg4 .
docker rm -f devops-pg4 >/dev/null 2>&1 || true
port=3000
while ss -ltn | grep -q ":$port "; do port=$((port+1)); done
docker run -d --name devops-pg4 -p "$port:3000" devops-pg4
docker ps --filter name=devops-pg4
echo
curl -sS --retry 20 --retry-delay 1 --retry-all-errors "http://localhost:$port" 2>/dev/null
echo
echo "Program 4 is running at http://localhost:$port"
echo "Stop it with: docker rm -f devops-pg4"
)
