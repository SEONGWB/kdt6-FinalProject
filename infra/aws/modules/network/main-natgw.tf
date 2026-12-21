#================================================
# aws/modules/network/main-natgw.tf
#================================================

resource "aws_eip" "this" {
  for_each = local.natgw

  domain = "vpc"

  tags = {
    Name = "${local.namespace}-eip-${each.value.name}"
  }
}

resource "aws_nat_gateway" "this" {
  for_each = local.natgw

  allocation_id = aws_eip.this[each.key].id
  subnet_id     = aws_subnet.this[each.value.subnet].id

  tags = {
    Name = "${local.namespace}-natgw-${each.value.name}"
  }

  depends_on = [aws_internet_gateway.this]
}
