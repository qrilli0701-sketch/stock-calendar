#!/bin/zsh
# 맥에서 월~토 아침에 GitHub 의 데일리 브리핑을 깨웁니다 (launchd: com.stock.trigger).
# 인증키는 GitHub Secrets 에만 있고, 맥은 gh 로그인으로 '지금 돌려' 신호만 보냅니다.
# 그날 이미 보냈으면 워크플로가 알아서 건너뜁니다 (once=true).
#   trigger.sh        실제 발송
#   trigger.sh test   텔레그램 발송 없이 생성만
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"
REPO="qrilli0701-sketch/stock-calendar"
SEND=true
[ "$1" = "test" ] && SEND=false
[ -t 1 ] || exec >> "$HOME/Library/Logs/stock-trigger.log" 2>&1

# 토요일에 잠들어 있다가 일요일에 깨어난 경우
if [ "$SEND" = true ] && [ "$(TZ=Asia/Seoul date +%u)" = 7 ]; then
  echo "$(date '+%F %T') 일요일이라 건너뜀"
  exit 0
fi

for i in {1..10}; do
  if gh workflow run daily.yml -R "$REPO" --ref main -f send=$SEND -f once=true; then
    echo "$(date '+%F %T') 실행 요청 성공 (send=$SEND)"
    exit 0
  fi
  echo "$(date '+%F %T') 실행 요청 실패 ($i/10), 60초 뒤 재시도"
  sleep 60
done
exit 1
