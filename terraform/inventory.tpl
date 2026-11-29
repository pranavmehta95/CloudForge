[monitor]
monitor01 ansible_host=${monitor_public_ip} private_ip=${monitor_private_ip}

[web]
web01 ansible_host=${web_public_ip} private_ip=${web_private_ip}

[all:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=${private_key_path}
ansible_python_interpreter=/usr/bin/python3