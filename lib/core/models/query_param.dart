class QueryParam {
  String? $select;
  String? $filter;
  String? $orderby;
  int? $top;
  int? $skip;
  bool? $count;

  QueryParam({
    this.$select,
    this.$filter,
    this.$orderby,
    this.$top,
    this.$skip,
    this.$count,
  });

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {};
    if ($select != null) map[r'$select'] = $select;
    if ($filter != null) map[r'$filter'] = $filter;
    if ($orderby != null) map[r'$orderby'] = $orderby;
    if ($top != null) map[r'$top'] = $top;
    if ($skip != null) map[r'$skip'] = $skip;
    if ($count != null) map[r'$count'] = $count;
    return map;
  }
}
