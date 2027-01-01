# The development deployment's front gate: a WAF web ACL that the
# cluster configuration repository attaches to the application's ALB
# via the alb.ingress.kubernetes.io/wafv2-acl-arn Ingress annotation.
# ALB target-group health checks do not traverse WAF, so they are
# unaffected.
#
# Rules, in evaluation order:
#   1. Block addresses on Amazon's threat-intelligence lists.
#   2. Block anonymizing sources (VPNs, Tor, hosting providers).  The
#      hosting-provider list covers the major clouds, so a tester
#      working from an EC2 instance will be blocked.
#   3. Block any address exceeding the request-rate ceiling, which caps
#      what a scripted client can do with a harvested CAPTCHA token
#      during its immunity window.
#   4. Require every remaining request to carry a valid CAPTCHA token
#      before it reaches the application.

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
    name     = "ip-reputation"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAmazonIpReputationList"
        vendor_name = "AWS"

        # AWSManagedIPDDoSList is the one rule in this group whose
        # default action is Count rather than Block; override it so the
        # group blocks everything it matches.
        rule_action_override {
          action_to_use {
            block {}
          }

          name = "AWSManagedIPDDoSList"
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.eks_cluster_name}-dev-gate-ip-reputation"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "anonymous-ip"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAnonymousIpList"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.eks_cluster_name}-dev-gate-anonymous-ip"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "rate-limit"
    priority = 3

    action {
      block {}
    }

    statement {
      rate_based_statement {
        aggregate_key_type = "IP"
        limit              = var.waf_rate_limit
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.eks_cluster_name}-dev-gate-rate-limit"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "captcha-everything"
    priority = 4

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
