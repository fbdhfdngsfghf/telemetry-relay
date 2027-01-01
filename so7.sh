#!/bin/bash
echo "== .env =="; cat /tmp/ab/web/.env
echo "== .env.dist =="; cat /tmp/ab/web/.env.dist
echo "== keys head =="; head -3 /tmp/ab/web/private.key; head -3 /tmp/ab/web/public.key
echo "== grep resource docs =="; head -80 /tmp/ab/web/docs/silent_authorize_token_exchange.md
echo "== specs list =="; ls -R /tmp/ab/web/.agent-os | head -60
echo "== grep audience in src =="; grep -rn -i 'audience\|resource' /tmp/ab/web/src --include=*.php | head -40
