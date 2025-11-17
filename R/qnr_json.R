#' Filter the questionnaire JSON to the variables of interest
#'
#' @description
#' Reduce the Survey Solutions questionnaire JSON to:
#' 
#' - Variables of interest in `vars`
#' - Full context (e.g., section, sub-section, roster, etc.)
#'
#' @param path Character. Path to the Survey Solutions questionnaire JSON file.
#' @param vars Character vector. Names of target variables,
#' as they appear in Designer
#'
#' @return Character. Questionnaire JSON filtered to the questions of interest,
#' with the full context and ancestry preserved.
#'
#' @importFrom glue glue_collapse double_quote glue
#' @importFrom jqr jq
#'
#' @export
filter_qnr_json <- function(
  path,
  vars
) {

  # transform into a string of quoted variables
  var_expr <- glue::glue_collapse(glue::double_quote(vars), sep = ",")

  # filter the SuSo JSON using the custom expression and interpolated variables
  json_for_vars <- jqr::jq(
    x = file(description = path),
    # pipe variable list into filter_tree function
    glue::glue('
    # filter recursively through the tree
    def filter_tree($keep_vars):
      if (.VariableName? // empty) | IN($keep_vars[]) then
        .
      elif has("Children") then
        . as $grp
        | .Children = [ $grp.Children[] | filter_tree($keep_vars) ]
        | select(.Children | length > 0)
      else
        empty
      end;

    # updated select_keys here
    def select_keys:
      if (.["$type"] | test("Question$")) then
        { "$type": .["$type"], VariableName: .VariableName, QuestionText: .QuestionText, Answers: .Answers, CategoriesId: .CategoriesId }
      elif (.["$type"] == "Variable") then
        { "$type": .["$type"], Label: .Label, Type: .Type, VariableName: .VariableName}
      elif .["$type"] == "Group" and .IsRoster then
        { "$type": .["$type"], IsRoster: .IsRoster, VariableName: .VariableName, RosterSizeQuestionId: .RosterSizeQuestionId, Children: (.Children | map(select_keys)) }
      elif .["$type"] == "Group" and (.IsRoster // false | not) then
        { "$type": .["$type"], IsRoster: .IsRoster, Title: .Title, Children: (.Children | map(select_keys)) }
      else
        .
      end;

    # main program
    { Children: .Children }
    | .Children = [ .Children[] | filter_tree([<<var_expr>>]) | select_keys ]

    ', .open = "<<", .close = ">>")
  )

}
