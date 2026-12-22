(
set -e
if [ "$(basename -- "$0")" = "run.sh" ] && [ -f "$0" ]; then
  cd "$(dirname -- "$0")"
elif [ "$(basename "$PWD")" != "devops-pg4" ]; then
  [ -d devops-pg4 ] || git clone https://github.com/Pranav-Hathwar/devops-pg4.git
  cd devops-pg4
fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp app.py requirements.txt "$work"
cd "$work"
printf '%s\n' 'FROM python:3.9-slim' 'WORKDIR /app' 'COPY requirements.txt .' 'RUN pip install --no-cache-dir -r requirements.txt' 'COPY app.py .' 'EXPOSE 5000' 'CMD ["python", "app.py"]' > Dockerfile
git init -q
git config user.name >/dev/null || git config user.name "devops"
git config user.email >/dev/null || git config user.email "devops@example.com"
git add .
git status
git commit -m "Initial Commit of Flask App"
docker build -t p4 .
docker images p4
docker rm -f p4-container p4-container2 >/dev/null 2>&1 || true
port=5000
while ss -ltn | grep -q ":$port "; do port=$((port+1)); done
docker run -d -p "$port:5000" --name p4-container p4
docker ps --filter name=p4-container
echo
curl -sS --retry 20 --retry-delay 1 --retry-all-errors "http://localhost:$port" 2>/dev/null
echo
echo
sed -i 's/Hello from Git and Docker!/Updated with Docker!/' app.py
git status
git --no-pager diff
git add app.py
git commit -m "Update flask app message"
git --no-pager log --oneline
docker build -t p4-v2 .
docker stop p4-container
docker run -d -p "$port:5000" --name p4-container2 p4-v2
docker ps --filter name=p4-container
echo
curl -sS --retry 20 --retry-delay 1 --retry-all-errors "http://localhost:$port" 2>/dev/null
echo
echo "Program 4 is running at http://localhost:$port"
echo "Stop it with: docker rm -f p4-container p4-container2"
)
