locals { base = lower(join("-", [var.project, var.env, var.region])) } # sj-sit-ap-northeast-1

data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals { type = "Service" identifiers = ["ec2.amazonaws.com"] }
  }
}

resource "aws_iam_role" "ec2_ssm_role" {
  name               = "${local.base}-ec2-ssm-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2_ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_ssm_profile" {
  name = "${local.base}-ec2-ssm-profile"
  role = aws_iam_role.ec2_ssm_role.name
}

resource "aws_security_group" "backend" {
  name        = "${var.project}-${var.env}-sg-backend-${var.region}"
  description = "Backend SG"
  vpc_id      = var.vpc_id
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = var.egress_cidrs
  }
  tags = var.tags
}

resource "aws_security_group" "rds" {
  name        = "${var.project}-${var.env}-sg-rds-${var.region}"
  description = "Allow Postgres from backend"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Postgres from backend"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.backend.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = var.tags
}

output "backend_sg_id"            { value = aws_security_group.backend.id }
output "rds_sg_id"                { value = aws_security_group.rds.id }
output "ec2_ssm_instance_profile" { value = aws_iam_instance_profile.ec2_ssm_profile.name }
