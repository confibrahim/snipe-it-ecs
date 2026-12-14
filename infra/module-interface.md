### Module Interface 

## Creating this to checklist my module interfaces 

| module | Requirement inputs | Output consumed by other modules 

| ------ | ------------------ | --------------------------------

| vpc    | environment        | vpc_id, vpc_cidr_block, aws_security_groups, public_subnet_ids, private_subnet_ids

| iam    | app_name           | ecs_execution_role_arn, ecs_task_role_arn

| acm    |                    | zone_id, validation_record_name, validation_record_type,   validation_record_value, validation_record_fqdn


| alb    | 
         



        
 volume {
      name = "efs-volume"
      efs_volume_configuration {
        file_system_id = var.efs_file_system_id
        root_directory = "/"
        transit_encryption = "ENABLED"
      }
    }        

