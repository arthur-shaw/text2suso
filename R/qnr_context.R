#' Remove the last level column from questionnaire metadata
#'
#' @description
#' In the questionnaire data frame produced by `susometa`, the last `l_*`
#' variable for each entity seems to be a sequential count within the parent
#' entity. Until this is cleaned up in `susometa`, this function removes that
#' problematic column so that child entities can be joined by `l_*` with parent
#' entities.
#'
#' @param df Data frame. Questionnaire data frame or derivatives thereof that
#' keep intact the `l_*` columns
#'
#' @return Data frame. Questionnaire entity data frame with last `l_*` column
#' for each entity.
#'
#' @importFrom dplyr rowwise mutate pick starts_with across if_else cur_column
#' ungroup select
#'
#' @noRd
remove_last_lvl_col <- function(df) {

  df_wo_last_col <- df |>
    # remove last `l_*` column
    dplyr::rowwise() |>
    dplyr::mutate(
      # count the number of columns with non-NA values
      n_non_na = rowSums(!is.na(dplyr::pick(dplyr::starts_with("l_")))),
      # get the name of the last one
      last_var = grep(
        x = names(df),
        pattern = "^l_",
        value = TRUE
      )[.data$n_non_na],
      # iterating through columns, set the last one to NA
      dplyr::across(
        .cols = dplyr::starts_with("l_"),
        .fns = ~ dplyr::if_else(
          condition = dplyr::cur_column() == .data$last_var,
          true = NA_integer_,
          false = .x
        )
      )
    ) |>
    dplyr::ungroup() |>
    # remove temporary columns
    dplyr::select(-c(.data$n_non_na, .data$last_var))

  return(df_wo_last_col)

}

#' Prepare questions for RAG DB storage
#'
#' @description
#' After extracting questions from SuSo metadata, performs a few operations:
#'
#' - Removes last object index column
#' - Keeps only those columns relevant for DB retrieval
#' - Collapses answer columns into a single semi-colon delimited character column
#'
#' @param qnr_df Data frame of questionnaire metadata.
#' 
#' @return Data frame.
#'
#' @importFrom susometa get_questions
#' @importFrom dplyr select starts_with group_by summarise ungroup
#' @importFrom tidyr pivot_longer
#' @importFrom glue glue_collapse
#'
#' @noRd
prepare_questions <- function(qnr_df) {

  questions_df <- susometa::get_questions(qnr_df = qnr_df) |>
    # remove the last level index, since this is a sequential count where the
    # question in the level
    remove_last_lvl_col() |>
    # keep columns relevant for retrieval
    dplyr::select(
      .data$varname, .data$type, .data$question_text, .data$variable_label,
      dplyr::starts_with("answer_text_"),
      # dplyr::starts_with("answer_value"),
      .data$categories_id,
      dplyr::starts_with("l_")
    ) |>	
    # pack answers into delimited "list"
    tidyr::pivot_longer(
      cols = dplyr::starts_with("answer_text_"),
      names_to = "name",
      values_to = "answers"
      # ,
      # values_drop_na = TRUE
    ) |>
    dplyr::select(-.data$name) |>
    # select grouping variables indirectly: everyting; not `answers`
    dplyr::group_by(dplyr::pick(-.data$answers)) |>
    # make a semi-colon-delimited string, since answers text may contain commas
    dplyr::summarise(
      answers = glue::glue_collapse(.data$answers, sep = "; ")
    ) |>
    dplyr::ungroup()

  return(questions_df)

}

#' Prepare variables for RAG DB storage
#'
#' @description
#'
#' After extracting variables from SuSo metadata, performs a few operations:
#'
#' - Removes last object index column
#' - Keeps only those columns relevant for DB retrieval
#' - Renames variable label column to match that in variables
#'
#' @param qnr_df Data frame of questionnaire metadata.
#'
#' @return Data frame.
#'
#' @importFrom susometa get_variables
#' @importFrom dplyr select starts_with
#'
#' @noRd
prepare_variables <- function(qnr_df) {

  variables_df <- susometa::get_variables(qnr_df = qnr_df) |>
    # remove the last level index, since this is a sequential count where the
    # question in the level
    remove_last_lvl_col() |>
    dplyr::select(
      .data$varname, .data$type,
      # rename label column to match the one for questions
      variable_label = .data$label_variable,
      dplyr::starts_with("l_")
    )

  return(variables_df)

}

#' Prepare reusuable categories to be joined into questionnaire data frame
#'
#' @description
#' After extracting categories from SuSo metadata, collapses answer options
#' to match the semi-colon delimited format prepared for variables.
#'
#' @param qnr_df Data frame of questionnaire metadata.
#'
#' @return Data frame.
#'
#' @importFrom susometa parse_categories
#' @importFrom dplyr group_by ungroup
#'
#' @noRd
prepare_categories <- function(categories_dir) {

  reusable_categories <- fs::path(categories_dir) |>
    susometa::parse_categories() |>
    dplyr::group_by(.data$categories_id) |>
    dplyr::summarise(
      reusable_answers = glue::glue_collapse(.data$text, sep = "; ")
    ) |>
    dplyr::ungroup()

  return(reusable_categories)

}

#' Combine data from questions, variables, and reusable categories
#'
#' @param questions_df Data frame of metadata for questions returned by
#' `prepare_questions()`.
#' @param variables_df Data frame of metadata for variable returned by
#' `prepare_variables()`.
#' @param reusable_categories_df Data frame of metadata for reusable
#' categories.
#'
#' @return Data frame.
#'
#' @importFrom dplyr mutate left_join if_else
#'
#' @noRd
combine_questions_variables_categories <- function(
  questions_df,
  variables_df,
  reusable_categories_df
) {

  questions_variables_df <- dplyr::bind_rows(questions_df, variables_df) |>
    # remove hyphens from the reusable categories IDs for purposes of joining
    dplyr::mutate(
      categories_id = gsub(
        x = .data$categories_id,
        pattern = "-",
        replacement = ""
      )
    ) |>
    # add in resuable categories
    dplyr::left_join(
      y = reusable_categories_df,
      by = "categories_id"
    ) |>
    # "merge" answers and reusable answers
    dplyr::mutate(
      answers = dplyr::if_else(
        condition = !is.na(.data$reusable_answers),
        true = .data$reusable_answers,
        false = .data$answers
      )
    ) |>
    dplyr::select(-.data$reusable_answers)

  return(questions_variables_df)

}

#' Add questionnaire context to questions and variables
#'
#' @description
#' Add information about the sections, sub-sections, and rosters where
#' questions and variables are located in the questionnaire.
#'
#' @param questions_variables_df Data frame of metadata for questions and
#' and variables combined.
#' @param level_join_vars Character vector. Names of JSON level variables
#' to use for joining metadata data frames.
#'
#' @return Data frame.
#'
#' @importFrom dplyr left_join select starts_with across if_else where
#'
#' @noRd
add_qnr_context_to_questions_variables <- function(
  questions_variables_df,
  sections_df,
  rosters_df,
  sub_sections_df,
  level_join_vars
) {

  questions_variables_w_context <- questions_variables_df |>
    # sections
    dplyr::left_join(
      y = dplyr::select(sections_df, .data$l_0, section_title = .data$title),
      by = "l_0"
    ) |>
    # rosters
    dplyr::left_join(
      y = dplyr::select(
        rosters_df,
        roster_title = .data$title, .data$roster_variable_name,
        dplyr::starts_with("l_")
      ),
      by = level_join_vars
    ) |>
    # sub-sections
    dplyr::left_join(
      y = dplyr::select(
        sub_sections_df,
        sub_section_title = .data$title,
        dplyr::starts_with("l_")
      ),
      by = level_join_vars
    ) |>
    # replace all NAs with an empty string
    dplyr::mutate(
      dplyr::across(
        .cols = dplyr::where(is.character),
        .fns = ~ dplyr::if_else(
          condition = is.na(.x),
          true = "",
          false = .x
        )
      )
    )

  return(questions_variables_w_context)

}

#' Compose entries for RAG database
#'
#' @description
#' Pipeline function that:
#' 
#' - Constructs a templated character to describe each question
#' - Converts to MarkdownDocumentChunk object for the ragnar DB
#'
#' @return Data frame.
#'
#' @importFrom dplyr if_else mutate select
#' @importFrom glue glue
#' @importFrom purrr map
#' @importFrom ragnar markdown_chunk
#'
#' @noRd
compose_db_entries <- function(
  questions_variables_w_context
) {

  questionnaire_for_vector_db <- questions_variables_w_context |>
    dplyr::mutate(
      question_desc = dplyr::if_else(
        condition = .data$type == "Variable",
        # template for computed variables
        true = glue::glue(
          "## Variable",
          "- Label: {variable_label}",
          "- Type: {type}",
          "## Context in questionnaire",
          "- Section: {section_title}",
          "- Sub-section: {sub_section_title}",
          "- Roster:",
          "  - Title: {roster_title}",
          "  - Variable: {roster_variable_name}",
          .sep = "\n"
        ),
        # template for questions
        false = glue::glue(
          "## Question",
          "- Text: {question_text}",
          "- Type: {type}",
          "- Answers: {answers}",
          "- Label: {variable_label}",
          "## Context in questionnaire",
          "- Section: {section_title}",
          "- Sub-section: {sub_section_title}",
          "- Roster:",
          "  - Title: {roster_title}",
          "  - Variable: {roster_variable_name}",
          .sep = "\n"
        )
      )
    ) |>
    dplyr::mutate(
      # remove the `glue` class
      question_desc = as.character(.data$question_desc),
      # make each description into a MarkdownDocumentChunk
      chunk = purrr::map(
        .x = .data$question_desc,
        .f = ragnar::markdown_chunk
      )
    ) |>
    dplyr::select(.data$varname, .data$chunk)

  return(questionnaire_for_vector_db)

}

#' Get sub-section questionnaire entities
#'
#' @description
#' TODO: add this to `susometa`
#' Extract entities that are sub-sections and their attributes
#'
#' @return Data frame. Data frame of sub-section entities and their attributes
#'
#' @importFrom dplyr filter select starts_with
#'
#' @noRd
get_sub_sections <- function(
  qnr_df
) {

  sub_sections_df <- qnr_df |>
    # sub-section = group that is not a section and not a roster
    dplyr::filter(
      .data$type == "Group" &
      !is.na(.data$l_1) &
      .data$is_roster == FALSE
    ) |>
    # select sub-section attributes
    dplyr::select(
      .data$title, dplyr::starts_with("l_"),
      .data$hide_if_disabled, .data$condition_expression,
      .data$public_key
    )

  return(sub_sections_df)

}

#' Create a data frame of RAG DB entries for questions and variables
#'
#' @description
#' Create a data frame consisting of:
#'
#' - `varname`, for indexing
#' - `chunk`, for variable context as `MarkdownDocumentChunk` object
#'
#' @param qnr_json_path Character. Path to `document.json`.
#' @param categories_dir Character. Directory where reusable categories
#' info can be found.
#'
#' @return Data frame.
#'
#' @importFrom susometa parse_questionnaire get_sections get_rosters
#'
#' @export
create_question_db_entries <- function(
  qnr_json_path,
  categories_dir
) {

  # ingest the questionnaire
  qnr_df <- susometa::parse_questionnaire(path = qnr_json_path)

  # extract objects of interest
  questions_df <- prepare_questions(qnr_df = qnr_df)
  variables_df <- prepare_variables(qnr_df = qnr_df)
  reusable_categories_df <- prepare_categories(categories_dir = categories_dir)

  # combine questions, variables, and reusable categories
  questions_variables_df <- combine_questions_variables_categories(
    questions_df = questions_df,
    variables_df = variables_df,
    reusable_categories_df = reusable_categories_df
  )

  # extract questionnaire groups for context
  sections_df <- susometa::get_sections(qnr_df = qnr_df)
  sub_sections_df <- get_sub_sections(qnr_df = qnr_df)
  rosters_df <- susometa::get_rosters(qnr_df = qnr_df)

  # determine the JSON level variables for joining
  # questions/variables with groups
  level_join_vars <- base::names(questions_variables_df) |>
    base::grep(pattern = "l_", value = TRUE)

  # add questionanire groups for context
  questions_variables_w_context <- add_qnr_context_to_questions_variables(
    questions_variables_df = questions_variables_df,
    sections_df = sections_df,
    rosters_df = rosters_df,
    sub_sections_df = sub_sections_df,
    level_join_vars = level_join_vars
  )

  # convert question/variable data into data ready for insertion into DB
  # - variable for indexing
  # - question info as MarkdownDocumentChunk
  questionnaire_for_vector_db <- compose_db_entries(
    questions_variables_w_context = questions_variables_w_context
  )

  return(questionnaire_for_vector_db)

}
