locals {
  base_name     = lower(join("-", [var.project, var.env]))              # e.g., sj-sit
  region_suffix = var.region                                           # e.g., ap-northeast-1

  tags = merge({
    ManagedBy  = "terraform",
    Project    = var.project,
    Env        = var.env,
    Region     = var.region,
    CostCenter = var.cost_center
  }, var.extra_tags)
}
