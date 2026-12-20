# The development deployment's front gate: a WAF web ACL that requires
# every request to carry a valid CAPTCHA token before it reaches the
# application.  The cluster configuration repository attaches it to the
# application's ALB via the alb.ingress.kubernetes.io/wafv2-acl-arn
# Ingress annotation.  ALB target-group health checks do not traverse
# WAF, so they are unaffected.

resource "aws_wafv2_web_acl" "dev_gate" {
  provider = aws.provisionaccount

  description = "Requires a CAPTCHA solution before serving the development deployment."
  name        = "${var.eks_cluster_name}-dev-gate"
  scope       = "REGIONAL"

  captcha_config {
    immunity_time_property {
      immunity_time = var.waf_captcha_immunity_time
    }
  }

  default_action {
    allow {}
  }

  rule {
    name     = "captcha-everything"
    priority = 1

    action {
      captcha {}
    }

    statement {
      # Matches every request: a URI path is always at least zero bytes
      # long.  WAFv2 has no match-all statement type, so this is the
      # conventional always-true predicate.
      size_constraint_statement {
        comparison_operator = "GE"
        size                = 0

        field_to_match {
          uri_path {}
        }

        text_transformation {
          priority = 0
          type     = "NONE"
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.eks_cluster_name}-dev-gate-captcha"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.eks_cluster_name}-dev-gate"
    sampled_requests_enabled   = true
  }
}
