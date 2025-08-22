data "template_file" "userdata" { template = file(var.user_data_file) }

locals { name = lower(join("-", [var.project, var.env, "ec2-backend", var.region])) } # sj-sit-ec2-backend-ap-northeast-1

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical
  filter { name = "name" values = ["ubuntu/images/hvm-ssd/ubuntu-noble-24.04-amd64-server-*"] }
}

resource "aws_instance" "this" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.sg_ids
  key_name               = var.key_name
  iam_instance_profile   = var.iam_instance_profile
  user_data              = data.template_file.userdata.rendered
  tags = merge(var.tags, { Name = local.name })

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
  }

  ebs_block_device {
    device_name = "/dev/sdf"
    volume_size = var.additional_ebs_gb
    volume_type = "gp3"
    encrypted   = true
  }
}

output "instance_id" { value = aws_instance.this.id }
