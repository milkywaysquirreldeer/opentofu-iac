app 
===

This role deploys our example node.js app to EC2 host(s) as a systemd service.

Requirements
------------

As required by the [community.general.npm](https://docs.ansible.com/projects/ansible/latest/collections/community/general/npm_module.html) module used in this role, any target hosts will require the following:
- npm installed in bin path (recommended /usr/local/bin)

Role Variables
--------------
All required variables for this role have default values assigned in [`defaults/main.yml`](./defaults/main.yml) (see the file for default values).

`app_src_git_url`

Git, SSH, or HTTP(S) protocol address of the git repository containing our app

`app_src_version`

Branch of our repository above to check out and deploy, e.g. "main"

`app_src_checkout_dir`

Temporary directory on remote host(s) to store our checked out node app code during deployment 

`app_install_from_dir`

A subdirectory of the *`app_src_checkout_dir`* above. This should be the directory where the actual package.json, package-lock.json, app.js, etc. will be found

*e.g. "{{ app_src_checkout_dir }}/node-express-service"

`app_install_to_dir`

Target directory where the app will be installed

`app_os_user`

Name of OS user account to provision for running the app as a service

`app_os_group`

Name of primary group to create for / assign to the *`app_os_user`*

### Variables for the systemd unit file template
 The following role variables are used to generate the app's systemd unit file, which is based on the included template file [`/templates/systemd.service.j2`](./templates/systemd.service.j2). Default values can be reviewed in [`defaults/main.yml`](./defaults/main.yml).

    app_service_name
    app_service_description
    app_service_user
    app_service_group
    app_service_after
    app_service_wants
    app_service_type
    app_service_working_dir
    app_service_exec_start
    app_service_exec_args
    app_service_restart_policy
    app_service_restart_sec
    app_service_environment
    app_service_required_by

Example Playbook
----------------
```yml
---
- name: Deploy app to EC2 host(s)
  hosts: ec2_host
  become: true
  roles:
    - role: app
  tags:
    - app
```
