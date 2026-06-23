# Olist Customer Segmentation — Insights & Findings

## Executive Summary

I analyzed 99,441 orders from Olist (Brazilian e-commerce, 2016–2018) to segment customers and find where the business should focus.

The headline: two segments generate 55% of revenue, and 47% of revenue sits in customers at risk of leaving. But the deeper finding matters more 97% of Olist customers buy exactly once. This is not a segmentation problem; it is a structural problem. No amount of segment-tuning fixes a business where almost no one comes back.

This document explains what I found for each business question, what it means, and what I would recommend.

---

## Key Findings

### Q1 : Where Does Revenue Come From?
I grouped 94,989 customers into 8 RFM segments and ranked them by revenue.

Promising New Customers (R$4.7M) and Lost High-Value (R$3.9M) together produce 55% of all revenue.
The "best" segments by RFM definition Champions and Loyal Customers  are tiny (124 and 1,735 customers).

What it means: Revenue depends on new buyers and on win-back attempts from past spenders. The business is not retaining its best customers; it is constantly re-acquiring.

### Q2 : Which Customers Are At Risk?

I classified each segment into a churn-risk tier based on recency and historical value: HIGH risk (At Risk Loyal, Lost High-Value), MEDIUM risk (Need Attention), already churned (Lost), and protected (Champions, Loyal Customers).

- 47% of revenue (R$7.42M) sits in at-risk segments: Lost High-Value (R$4.3M), Need Attention (R$2.8M), and At Risk Loyal (R$0.3M). Already-churned "Lost" customers are counted separately, since they represent past revenue, not revenue still at risk.
- The churn problem is not confined to one segment. 97% of all customers buy exactly once, across every segment.
- It is not confined to one product category either. Even the strongest category, home_appliances, reaches only a 10.7% repeat-buyer rate.

What it means: Churn is platform-wide, not segment-specific. The one-time-buyer rate is the single biggest threat to the business, and no amount of segment-level targeting fixes a base where almost no one returns.

### Q3 : Where Should Marketing Spend?

- The top 3 ranked segments justify 80%+ of marketing budget.
- Promising New Customers has the largest estimated revenue impact: R$888K (20% conversion on R$4.4M segment revenue), warmer audience, higher success rate.
- Lost High-Value win-back: R$346.3K estimated impact (8% conversion, harder to recover).

What it means: Budget should be concentrated on the two highest-impact segments (Promising New, then Lost High-Value) rather than spread evenly. Exact allocation depends on campaign costs and conversion rates not available in this dataset.

### Q4 : Which States Are Most At Risk?

- At-risk customer share ranges from ~32% in São Paulo to ~44% in the smaller northern states.
- São Paulo and Rio de Janeiro hold the largest absolute at-risk revenue.

What it means: Mature markets are saturated with at-risk customers. Lower-risk states are potential expansion targets  if paired with better retention.

### Q5 : Which Categories Attract High-Value Customers?

- Office Furniture (43.6%), Furniture, and Home Comfort lead in high-value customer concentration.
- Even the best category has under 50% high-value customers.

What it means: Product category does not strongly predict customer value. You cannot fix churn by changing inventory  the problem sits above the category level.

**Note:** this analysis includes only categories with 200 or more customers. Smaller categories were excluded because repeat-buyer rates calculated on a handful of customers are statistically meaningless.

---

## Strategic Recommendations

1. **Immediate:** Launch a repeat-purchase campaign for Promising New Customers  largest estimated revenue impact (R$887.6K) and the warmer audience. Run the Lost High-Value win-back (R$346.3K) in parallel as a secondary play.
2. **Short-term:** Run repeat-purchase campaigns for Promising New Customers; measure conversion into the Loyal segment.
3. **Medium-term:** Treat the 97% one-time-buyer rate as the central problem. Test loyalty incentives, post-purchase experience, and pricing.
4. **Long-term:** Expand into low-at-risk states using proven retention playbooks.

---

## Analyst's Reflection

The most useful outcome of this project was not the segmentation itself  it was discovering what the segmentation could *not* explain.

RFM tells me *who* is leaving and *how much* revenue is exposed. It cannot tell me *why* 97% of customers never return. That requires data I did not have: satisfaction scores, delivery performance, product reviews.

A good analysis is honest about its limits. For Olist, the next step is not better segmentation  it is understanding the root cause of one-time buying and fixing it.

---

*See [README.md](README.md) for project setup, methodology, and structure.*