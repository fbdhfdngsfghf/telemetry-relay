B=http://10.17.0.13
p(){ echo "--- $1"; shift; curl -s -m 10 -w "\n[%{http_code}]\n" "$@" | head -c 500; echo; }
p "users/features" "$B/api/v1/users/features"
p "users/super POST" -X POST -H "Content-Type: application/json" -d '{"email":"roomydrepeatebeac7@icloud.com","name":"x","password":"Artex#Signup2027!x","source":"FORM"}' "$B/api/v1/users/super"
p "users/forgotPassword POST" -X POST -H "Content-Type: application/json" -d '{"email":"admin@appsmith.com"}' "$B/api/v1/users/forgotPassword"
p "applications/home" "$B/api/v1/applications/home"
p "applications/releaseItems" "$B/api/v1/applications/releaseItems"
p "applications/view/0" "$B/api/v1/applications/view/000000000000000000000000"
p "pages/view/application/0" "$B/api/v1/pages/view/application/000000000000000000000000"
p "actions/view" "$B/api/v1/actions/view?applicationId=000000000000000000000000"
p "usage-pulse" -X POST -H "Content-Type: application/json" -d '{}' "$B/api/v1/usage-pulse"
