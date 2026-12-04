resource "aws_efs_file_system" "snipe-it-efs" {
  creation_token = "snipe-it-efs-token"

  tags = {
    Name = "snipe-it-efs"
  }
}

resource "aws_efs_mount_target" "snipe-it-efs-mount-target" {
  file_system_id = aws_efs_file_system.snipe-it-efs.id
  subnet_id      = var.private_subnet_ids[0]
  security_groups = [ var.security_group_ecs ]
}

resource "aws_efs_mount_target" "snipe-it-efs-mount-target-2" {
  file_system_id = aws_efs_file_system.snipe-it-efs.id
  subnet_id      = var.private_subnet_ids[1]
  security_groups = [ var.security_group_ecs ]
}