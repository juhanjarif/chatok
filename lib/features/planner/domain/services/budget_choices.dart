import '../entities/planner_option.dart';

typedef BudgetChoices = ({
  PlannerOption lowestCost,
  PlannerOption highestProfit,
});

/// Compares the planner's eligible options without changing their ranking.
/// When two estimates are equal, prefer the option with the higher fit score.
BudgetChoices? compareBudgetOptions(List<PlannerOption> options) {
  if (options.isEmpty) return null;

  var lowestCost = options.first;
  var highestProfit = options.first;
  for (final option in options.skip(1)) {
    if (option.costLikely < lowestCost.costLikely ||
        (option.costLikely == lowestCost.costLikely &&
            option.fitScore > lowestCost.fitScore)) {
      lowestCost = option;
    }
    if (option.likelyProfit > highestProfit.likelyProfit ||
        (option.likelyProfit == highestProfit.likelyProfit &&
            option.fitScore > highestProfit.fitScore)) {
      highestProfit = option;
    }
  }
  return (lowestCost: lowestCost, highestProfit: highestProfit);
}
