# Moving from Kamal to Capistrano

A one-off. Delete this file once it's done.

The Kamal container keeps serving the site until step 5, because the new Puma listens on a different port (3060).

No data needs copying: the app only reads quotes, and `db:prepare` seeds a new database with the same IDs, so permalinks keep working.

## 1. Check Ruby on svr-02

The version in `.ruby-version` must be installed:

    ssh svr-02 'rbenv versions'

## 2. Create the shared directory and copy the master key

From a checkout that has `config/master.key`:

    ssh svr-02 'mkdir -p ~/holy_batman/shared/config ~/.config/systemd/user'
    scp config/master.key svr-02:holy_batman/shared/config/master.key
    ssh svr-02 'chmod 600 ~/holy_batman/shared/config/master.key'

## 3. Install the systemd unit

    scp config/deploy/puma-holy-batman.service svr-02:.config/systemd/user/
    ssh svr-02 'systemctl --user daemon-reload && systemctl --user enable puma-holy-batman'

## 4. Deploy

    cap production deploy

Until this branch is merged to `main`, use `BRANCH=. cap production deploy`.

## 5. Point the tunnel at Puma

On svr-02, in the cloudflared config, change the `holy.matt17r.com` service from `http://localhost` to `http://localhost:3060`, then:

    sudo systemctl restart cloudflared

This briefly drops every tunnel on the box, including SSH through `svr-02.matt17r.com`.

Check https://holy.matt17r.com. To roll back, change the service to `http://localhost` again.

## 6. Remove the Kamal leftovers

Leave `kamal-proxy` running: `advent.matt17r.com` still uses it.

    docker exec kamal-proxy kamal-proxy remove holy_batman-web
    docker ps -aq --filter name=holy_batman-web | xargs docker rm -f
    docker images --format '{{.Repository}}:{{.Tag}}' matt17r/holy_batman | xargs docker rmi
    docker volume rm holy_batman_storage
