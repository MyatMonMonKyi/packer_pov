## Golden AMIs Creationg with fake-service via Packer
### Overall

- Build 3 Golden AMIs (customer_profile, account, statement) referring fake-service
- Verification AMIs status
- Clean-up created Golden AMIs

### Keys Takeaway

- Create multiple AMIs using same fake-service repo
- Add user-data
- Update Created AMIs 

### Commands

```
# 1. Retry or Update Specific AMI from code 
packer build -only="amazon-ebs.account" -var-file="variables.pkrvars.hcl" .

# 2. Describe created AMIs
aws ec2 describe-images --owners self --query 'Images[*].[ImageId,Name,BlockDeviceMappings[*].Ebs.SnapshotId]' --output table

# 3. Delete AMIs & snap
aws ec2 deregister-image --image-id ami-002b31f26d90f2602 && aws ec2 delete-snapshot --snapshot-id snap-099eda649afb65d91 
aws ec2 deregister-image --image-id ami-07e0f9d13f915d320 && aws ec2 delete-snapshot --snapshot-id snap-0283b4fea81e3c81c 
```
### Records 

- Verified AMI status through account & statement instances. 

![alt text](image-2.png)

- Checked built AMIs


```
-----------------------------------------------
|               DescribeImages                |
+---------------------------------------------+
|  ami-0bffe786f01326704                      |
|  mk-ubuntu-ami-account-1796135751           |
|  snap-06b268682e17a59be                     |
|  ami-02f240a731dcb6fa3                      |
|  mk-ubuntu-ami-customer_profile-1796134837  |
|  snap-0f7110d4add6e3f2c                     |
|  ami-06505181e2f6ab2ba                      |
|  mk-ubuntu-ami-account-1796138285           |
|  snap-090af5e0e8bf0f19e                     |
|  ami-02dc68a85db759486                      |
|  mk-ubuntu-ami-statement-1796134837         |
|  snap-0cf6788f8ad266e57                     |
```
- Clean Up AMI & Snapshot

![alt text](image-3.png)
### Reference

- https://gitlab.com/sailinnthu/packer-demo
- https://developer.hashicorp.com/packer/integrations/hashicorp/amazon/latest/components/builder/ebs
- https://github.com/nicholasjackson/fake-service/releases