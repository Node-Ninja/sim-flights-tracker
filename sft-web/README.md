# sft-web

The landing site for www.simflightstracker.com: the home page, privacy policy, terms and
`app-ads.txt`. Plain HTML in `site/`, served by nginx on port 8080.

Today the same pages are still served by the API (`sft-api/src/main/resources/static`),
because www and the API share one host. Once the API moves to api.simflightstracker.com,
deploy this image on www and remove the landing files from the API's `static/` folder
(keep `airlines/`; the app doesn't use those logos, so check nothing else does before removing them too).

```sh
docker build -f sft-web/Dockerfile -t sft-web .   # from the monorepo root
docker run --rm -p 8080:8080 sft-web              # http://localhost:8080
```
