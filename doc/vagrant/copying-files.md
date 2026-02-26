# Copying files to vagrant VM

When copying a file (e.g. config files) to a agrant vm, you shouldn't use Here Ducuments with an EOF. These can clutter a script and make it harder to edit the files itself.

The whole vagrant directory (`/src/vagrant`) is copied within the vm at `/vagrant`. If you put the files here, you can easily copy them using your provisioning script.

I have created a directory `/src/vagrant/provisioning/files/` where you can put the files needed for each VM.

Below is an example on how to copy (just a simple cp command tbh):

```bash
CONFIG_ORIGIN="/vagrant/provisioning/files/reverse-proxy/nginx-config.conf"
CONFIG_DESTINATION="/etc/nginx/conf.d/reverse_proxy.conf"

cp $CONFIG_ORIGIN $CONFIG_DESTINATION
```

Keep the scripts clean!
