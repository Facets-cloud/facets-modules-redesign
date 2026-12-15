# host is the RDS `address` (hostname only). `endpoint` is "address:port", which made
# host unusable as a hostname and produced "host:port:port" in connection_string.
# database is part of @facets/postgres; the password is URL-encoded in the URI.
locals {
  output_attributes = {}
  output_interfaces = {
    reader = {
      host     = length(aws_db_instance.read_replicas) > 0 ? aws_db_instance.read_replicas[0].address : aws_db_instance.postgres.address
      port     = tostring(aws_db_instance.postgres.port)
      database = aws_db_instance.postgres.db_name
      username = aws_db_instance.postgres.username
      password = local.is_importing ? var.instance.spec.imports.master_password : local.master_password
      connection_string = format(
        "postgres://%s:%s@%s:%d/%s",
        aws_db_instance.postgres.username,
        urlencode(local.is_importing ? var.instance.spec.imports.master_password : local.master_password),
        length(aws_db_instance.read_replicas) > 0 ? aws_db_instance.read_replicas[0].address : aws_db_instance.postgres.address,
        aws_db_instance.postgres.port,
        aws_db_instance.postgres.db_name
      )
      secrets = ["password", "connection_string"]
    }
    writer = {
      host     = aws_db_instance.postgres.address
      port     = tostring(aws_db_instance.postgres.port)
      database = aws_db_instance.postgres.db_name
      username = aws_db_instance.postgres.username
      password = local.is_importing ? var.instance.spec.imports.master_password : local.master_password
      connection_string = format(
        "postgres://%s:%s@%s:%d/%s",
        aws_db_instance.postgres.username,
        urlencode(local.is_importing ? var.instance.spec.imports.master_password : local.master_password),
        aws_db_instance.postgres.address,
        aws_db_instance.postgres.port,
        aws_db_instance.postgres.db_name
      )
      secrets = ["password", "connection_string"]
    }
  }
}