## Maven Project to Kubernetes Using Jenkins and Ansible | End to End DevOps Project | CI/CD


# Installing Jenkins: 

## Install amazon linux ec2 instance (jenkins-master instance).  Open 8080 jenkins inbound port.

      sudo yum update –y
      sudo yum install java-21-amazon-corretto -y
      java -version

## Install Jenkins: 

      refer- https://www.jenkins.io/doc/tutorials/tutorial-for-installing-jenkins-on-AWS/
      sudo wget -O /etc/yum.repos.d/jenkins.repo \
      https://pkg.jenkins.io/rpm-stable/jenkins.repo

      sudo rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key

      sudo yum upgrade

      sudo yum install jenkins -y

      sudo systemctl enable jenkins

      sudo systemctl start jenkins

# Install Maven

      Refer- https://maven.apache.org/install.html

      cd /opt

      sudo wget https://dlcdn.apache.org/maven/maven-3/3.10.2/binaries/apache-maven-3.10.2-bin.tar.gz

      sudo tar -xzvf apache-maven-3.10.2-bin.tar.gz

      sudo mv apache-maven-3.10.2 maven

      cd maven

      cd bin

      ./mvn -v // only visible inside maven/bin directory. need to add env.

       cd ~
       
       pwd
       
       ll -a      //It will show the hidden files also
       
       vim .bash_profile
       find / -name java-21
       //enter below lines below the 2nd fi
       M2_HOME=/opt/maven
       M2=/opt/maven/bin
       JAVA_HOME=/usr/lib/jvm/java-21-amazon-corretto.x86_64
       PATH=$PATH:$HOME/bin:$JAVA_HOME:$M2_HOME:$M2

       source .bash_profile

       echo $PATH

       mvn -v

       Add java_home and maven path in Jenkins tools.

       Install Maven Integration Plugin in Jenkins.


## Ansible Setup

Install amazon linux ec2 machine.

      sudo yum update
      sudo su
      useradd ansadmin
      passwd ansadmin
      visudo 
      ansadmin ALL=(ALL)       NOPASSWD: ALL      //add this in sudo file.
      cd /etc/ssh
      vi sshd_config    update passwordauthentication yes
      service sshd reload
      sudo su - ansadmin
      ssh-keygen
      sudo dnf install -y ansible-core
      ansible --version

Install publish over ssh plugin in Jenkins portal.

Add SSH server -> Ansible server public ip, username- ansadmin and provide password we set.

      cd /opt
      sudo mkdir docker
      sudo chown ansadmin:ansadmin docker

Create Freestyle Job with providing git repo details, Post-build actions -> select ansible server , files- target/*.war,Dockerfile

<img src="./images/maven.png" alt="maven" width="400">

<img src="./images/CI-Job.png" alt="CI-Job" width="400">

Install docker on Ansible server:

      sudo yum install docker
      sudo usermod -aG docker ansadmin
      id ansadmin
      sudo service docker start
      sudo systemctl start docker

      sudo su - ansadmin
      sudo vi /etc/ansible/hosts

      add below
      [ansible]
      <private-ip-adress of ansible>

       ssh-copy-id <private-ip-adress of ansible> or
       ssh-copy-id ansadmin@172.31.41.25

       vi regapp.yml

      - hosts: ansible

        tasks:
        - name: create docker image
          command: docker build -t regapp:latest .
          args:
           chdir: /opt/docker

        - name: create tag to push image onto dockerhub
          command: docker tag regapp:latest sreenija4363/regapp:latest
      
        - name: push docker image
          command: docker push sreenija4363/regapp:latest

    
      docker login- docker login -u sreenija4363

      ansible-playbook regapp.yml --check
      ansible-playbook regapp.yml

      In Job- add commands:

      docker rmi regapp
      ansible-playbook /opt/docker/regapp.yml


## Setup bootstrap server for eksctl

install new amazon linux ec2 instance.

# Install AWS Cli on the above EC2
      Refer==https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html
      sudo su
      curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
      unzip awscliv2.zip
      ./aws/install

# Installing kubectl
      Refer===https://docs.aws.amazon.com/eks/latest/userguide/install-kubectl.html
      curl -O https://s3.us-west-2.amazonaws.com/amazon-eks/1.27.1/2023-04-19/bin/linux/amd64/kubectl
      chmod +x ./kubectl 
      mv kubectl /bin  OR $ sudo mv kubectl /usr/local/bin
      kubectl version --output=yaml

      #Installing or eksctl
      Refer==https://github.com/eksctl-io/eksctl/blob/main/README.md#installation
      curl --silent --location "https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" | tar xz -C /tmp
      cd /tmp
      sudo mv /tmp/eksctl /bin   OR  $ sudo mv /tmp/eksctl /usr/local/bin
      eksctl version
      
Add IAM role to bootstrap server- ec2 admin access

      # Setup Kubernetes using eksctl
      Refer===https://github.com/aws-samples/eks-workshop/issues/734
      eksctl create cluster --name regapp \
      --region ap-southeast-2 \
      --node-type m7i-flex.large 
      kubectl get nodes

      enable passwordless authentication on bootstrap server

      sudo vi /etc/ssh/sshd_config
      password authentication yes

      ssh-keygen in ansible server
      cat ~/.ssh/id_rsa.pub

      copy this pub id in bootstrap server in /.ssh/authorized_keys file.
      sudo systemctl restart sshd
      sudo systemctl status sshd.service

      in ansible server- 

      In Ansible server add kubernetes host
      sudo vi /etc/ansible/hosts

      [kubernetes]
      <private-ip-of-bootstrap-server>

      
      

# Create deployment Manifest File
      Refer===https://kubernetes.io/docs/concepts/workloads/controllers/deployment/
      sudo vi regapp-deployment.yml
      apiVersion: apps/v1
      kind: Deployment
      metadata:
        name: regapp
        labels:
           app: regapp

      spec:
        replicas: 2
        selector:
          matchLabels:
            app: regapp

        template:
          metadata:
            labels:
              app: regapp
          spec:
            containers:
            - name: regapp
              image: sreenija4363/regapp
              imagePullPolicy: Always
              ports:
              - containerPort: 8080
        strategy:
          type: RollingUpdate
          rollingUpdate:
            maxSurge: 1
            maxUnavailable: 1

# Create Service Manifest File 
      Refer===https://kubernetes.io/docs/tutorials/services/connect-applications-service/
      sudo vi regapp-service.yml

      apiVersion: v1
      kind: Service
      metadata:
        name: service
        labels:
          app: regapp 
      spec:
        selector:
          app: regapp 

        ports:
          - port: 8080
            targetPort: 8080

        type: LoadBalancer

      sudo cat /etc/ansible/hosts
      [ansible]
      172.31.36.222 (ansible-private-ip)

      [kubernetes]
      172.31.42.73 (bootstrap server private-ip)

      [kubernetes:vars]
      ansible_user=ec2-user
      ansible_become=true



      
# Create Ansible Playbook to Run Deployment and Service Manifest files
      mv regapp.yml creat_image_regapp.yml 
      sudo vi kube_deploy.yml
      ---
      - hosts: kubernetes
        user: root

        tasks:
          - name: deploy regapp on kubernetes
            command: kubectl apply -f /opt/regapp-deployment.yml

          - name: create service for regapp
            command: kubectl apply -f /opt/regapp-service.yml

          - name: update deployment with new pods if image updated in docker hub
            command: kubectl rollout restart deployment.apps/regapp

      ansible-playbook kube_deploy.yml
      Exec command:ansible-playbook /opt/docker/kube_deploy.yml

      kubectl get svc


App:

<img src="./images/Job.png" alt="CI-Job" width="400">

<img src="./images/Servers.png" alt="Servers" width="400">

<img src="./images/Stack.png" alt="Stack" width="400">

<img src="./images/cluster.png" alt="cluster" width="400">

<img src="./images/App.png" alt="App" width="400">

## Cleanup

      kubectl delete deployment.apps/regapp
      kubectl delete service/service
      eksctl delete cluster regapp --region ap-southeast-2
      

       

      

      

      
      
