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

Create Freestyle Job with providing git repo details, Post-build actions -> select ansible server , files- webapp/target/*.war,Dockerfile
      

       

      

      

      
      
