## Golden Image | Packer | Image as Code
Customized AMI by removing something from AWS provided AMI.
The amazon-ebs Packer builder is able to create Amazon AMIs backed by EBS volumes for use in EC2.

### AMI Creation Flow

1. User / Packer CLI (packer build) → reads .pkr.hcl and authenticates to AWS

2. AWS (Temporary Build Resources): Creates temporary key pair + temporary security group → launches Temporary EC2 Instance from base Ubuntu AMI

3. Provisioning: Connects over SSH → runs shell provisioner (apt-get, fake-service, systemd unit)

4. Image Creation: Stops/snapshots root EBS volume → Registers Custom AMI (ami-...)

5. Cleanup: Terminates temporary EC2 instance and deletes temporary key pair & security group (leaving the AMI and EBS snapshot).

![alt text](image-1.png)

##  Packer plugin
https://developer.hashicorp.com/packer/integrations/hashicorp/amazon

### Run below command to Install packer plugin
```packer plugins install github.com/hashicorp/amazon```
```
Installed plugin github.com/hashicorp/amazon v1.8.4 in "/home/mk-ubuntu/.config/packer/plugins/github.com/hashicorp/amazon/packer-plugin-amazon_v1.8.4_x5.0_linux_amd64"
```

### Run below command to verify
```packer plugins installed```

### Expected Output
```
/home/mk-ubuntu/.config/packer/plugins/github.com/hashicorp/amazon/packer-plugin-amazon_v1.8.4_x5.0_linux_amd64
```

### Build Packer Image
```
packer build -var-file="variables.pkrvars.hcl" .
```

### Cleanup AMI

```
# 1. Query built AMI
aws ec2 describe-images --owners self --query 'Images[*].[ImageId,Name,BlockDeviceMappings[*].Ebs.SnapshotId]' --output table

# 2. Delete AMI & Snapshot
aws ec2 deregister-image --image-id ami-xxxxxxxx && \
aws ec2 delete-snapshot --snapshot-id snap-yyyyyyyy 
```


### Records

![alt text](image.png)

### References

- https://gitlab.com/sailinnthu/packer-demo
- https://developer.hashicorp.com/packer/integrations/hashicorp/amazon/latest/components/builder/ebs