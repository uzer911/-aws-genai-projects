#!/bin/bash
# Full-proof Hadoop 3.4.2 installer for RHEL 9.7 - Single Node

set -e

# -----------------------------
# Variables
# -----------------------------
HADOOP_VERSION=3.4.2
HADOOP_TAR=hadoop-${HADOOP_VERSION}.tar.gz
HADOOP_URL=https://downloads.apache.org/hadoop/common/hadoop-${HADOOP_VERSION}/${HADOOP_TAR}
HADOOP_HOME=/opt/hadoop
HADOOP_DATA=/var/hadoop
JAVA_HOME=/usr/lib/jvm/java-11-openjdk

# -----------------------------
# Update system and install prerequisites
# -----------------------------
echo "Updating system..."
dnf -y update
echo "Installing prerequisites..."
dnf -y install java-11-openjdk-devel nano rsync wget tar which perl

# -----------------------------
# Create hadoop user
# -----------------------------
echo "Creating hadoop user..."
id hadoop &>/dev/null || useradd -m -s /bin/bash hadoop
passwd -l hadoop || true

# Add hadoop to wheel for sudo
usermod -aG wheel hadoop
echo "hadoop ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/hadoop
chmod 440 /etc/sudoers.d/hadoop

# -----------------------------
# Configure passwordless SSH
# -----------------------------
echo "Configuring passwordless SSH..."
sudo -u hadoop ssh-keygen -t rsa -N "" -f /home/hadoop/.ssh/id_rsa || true
sudo -u hadoop bash -c "cat /home/hadoop/.ssh/id_rsa.pub >> /home/hadoop/.ssh/authorized_keys"
chmod 700 /home/hadoop/.ssh
chmod 600 /home/hadoop/.ssh/authorized_keys
chown -R hadoop:hadoop /home/hadoop/.ssh

# -----------------------------
# Download and extract Hadoop
# -----------------------------
echo "Downloading Hadoop ${HADOOP_VERSION}..."
cd /opt
[ -f ${HADOOP_TAR} ] || wget ${HADOOP_URL}
tar -xzf ${HADOOP_TAR}
ln -sfn /opt/hadoop-${HADOOP_VERSION} ${HADOOP_HOME}
chown -R hadoop:hadoop /opt/hadoop-${HADOOP_VERSION}

# -----------------------------
# Environment variables
# -----------------------------
echo "Setting environment variables..."
cat >/etc/profile.d/hadoop.sh <<EOF
export JAVA_HOME=${JAVA_HOME}
export HADOOP_HOME=${HADOOP_HOME}
export HADOOP_CONF_DIR=\$HADOOP_HOME/etc/hadoop
export PATH=\$JAVA_HOME/bin:\$HADOOP_HOME/bin:\$HADOOP_HOME/sbin:\$PATH
EOF
chmod +x /etc/profile.d/hadoop.sh
source /etc/profile.d/hadoop.sh

# Ensure JAVA_HOME in hadoop-env.sh
sed -i "s|^#*export JAVA_HOME=.*|export JAVA_HOME=${JAVA_HOME}|" ${HADOOP_HOME}/etc/hadoop/hadoop-env.sh

# -----------------------------
# Configure Hadoop XML files
# -----------------------------
echo "Configuring Hadoop..."

# core-site.xml
cat >${HADOOP_HOME}/etc/hadoop/core-site.xml <<EOF
<configuration>
  <property>
    <name>fs.defaultFS</name>
    <value>hdfs://localhost:9000</value>
  </property>
  <property>
    <name>hadoop.tmp.dir</name>
    <value>${HADOOP_DATA}/tmp</value>
  </property>
</configuration>
EOF

# hdfs-site.xml
cat >${HADOOP_HOME}/etc/hadoop/hdfs-site.xml <<EOF
<configuration>
  <property>
    <name>dfs.replication</name>
    <value>1</value>
  </property>
  <property>
    <name>dfs.namenode.name.dir</name>
    <value>file://${HADOOP_DATA}/dfs/namenode</value>
  </property>
  <property>
    <name>dfs.datanode.data.dir</name>
    <value>file://${HADOOP_DATA}/dfs/datanode</value>
  </property>
</configuration>
EOF

# mapred-site.xml
cat >${HADOOP_HOME}/etc/hadoop/mapred-site.xml <<EOF
<configuration>
  <property>
    <name>mapreduce.framework.name</name>
    <value>yarn</value>
  </property>

  <property>
    <name>yarn.app.mapreduce.am.env</name>
    <value>HADOOP_MAPRED_HOME=${HADOOP_HOME}</value>
  </property>
  <property>
    <name>mapreduce.map.env</name>
    <value>HADOOP_MAPRED_HOME=${HADOOP_HOME}</value>
  </property>
  <property>
    <name>mapreduce.reduce.env</name>
    <value>HADOOP_MAPRED_HOME=${HADOOP_HOME}</value>
  </property>
</configuration>
EOF

# yarn-site.xml (tuned for single-node)
cat >${HADOOP_HOME}/etc/hadoop/yarn-site.xml <<EOF
<configuration>
  <property>
    <name>yarn.nodemanager.aux-services</name>
    <value>mapreduce_shuffle</value>
  </property>
  <property>
    <name>yarn.resourcemanager.hostname</name>
    <value>localhost</value>
  </property>
  <property>
    <name>yarn.nodemanager.resource.memory-mb</name>
    <value>2048</value>
  </property>
  <property>
    <name>yarn.scheduler.maximum-allocation-mb</name>
    <value>2048</value>
  </property>
</configuration>
EOF

chown -R hadoop:hadoop ${HADOOP_HOME}/etc/hadoop

# -----------------------------
# Create HDFS directories
# -----------------------------
echo "Creating HDFS directories..."
mkdir -p ${HADOOP_DATA}/dfs/namenode ${HADOOP_DATA}/dfs/datanode ${HADOOP_DATA}/tmp
chown -R hadoop:hadoop ${HADOOP_DATA}
chmod -R 755 ${HADOOP_DATA}

# -----------------------------
# Format NameNode
# -----------------------------
echo "Formatting NameNode..."
sudo -u hadoop bash -c "export JAVA_HOME=${JAVA_HOME} && ${HADOOP_HOME}/bin/hdfs namenode -format -force -nonInteractive"

# -----------------------------
# Start HDFS and YARN
# -----------------------------
echo "Starting HDFS and YARN..."
sudo -u hadoop bash -c "export JAVA_HOME=${JAVA_HOME} && ${HADOOP_HOME}/sbin/start-dfs.sh"
sudo -u hadoop bash -c "export JAVA_HOME=${JAVA_HOME} && ${HADOOP_HOME}/sbin/start-yarn.sh"

# -----------------------------
# Verify daemons
# -----------------------------
echo "Hadoop installation completed. Running jps to verify daemons..."
sudo -u hadoop bash -c "export JAVA_HOME=${JAVA_HOME} && jps"

echo "Test a small MapReduce job to confirm setup:"
hadoop jar ${HADOOP_HOME}/share/hadoop/mapreduce/hadoop-mapreduce-examples-3.4.2.jar pi 2 5
