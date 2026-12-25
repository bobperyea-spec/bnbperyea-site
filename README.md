# bnbperyea-site

Files for bnbperyea.com. The hosting checks this repository every five minutes.
When something new is pushed to `main`, everything in `public/` is copied to the live site.

- `public/library/` is the old address of Omni Library. It forwards to omnilibrary.world. The library itself lives in the omnilibrary-site project: do not put library updates here.
- `hosting/sites.txt` lists which project goes to which site. `hosting/deploy.sh` is the script the hosting runs.
- https://bnbperyea.com/deploy-status.txt shows what is live.
- Files are added or updated, never deleted from the site.
- Before changing a file that is only on the live site, copy the live version in here first.
- This repository is public. Never put passwords, keys or customer details in it.
