#' Transform a code context document into a data frame row
#'
#' @description
#' Ingest code context documents and prepare them for insertion into the context
#' RAG DB.
#'
#' @param path Character. Path to the target document
#'
#' @return Data frame. Context data frame consisting of:
#'
#' - `question_type_1`. Character. First varible type involved in validation.
#' - `question_type_2`. Character. Second varible type involved in validation.
#' - `content`. List. MarkdownDocumentChunk object
#'
#' @importFrom rmarkdown yaml_front_matter
#' @importFrom ragnar markdown_chunk
#' @importFrom tibble tibble
create_row_for_code_context_df <- function(path) {

  # extract YAML front matter so as to index content by these keys
  # using rmarkdown since lower level functions from {yaml} seemed to require
  # extracting the front matter from the file before parsing
  # better to use a reliable high-level helper
  file_yaml <- rmarkdown::yaml_front_matter(input = path)

  # parse key-value pairs in YAML
  # extract question type(s)
  question_types <- file_yaml$question_type
  question_type_1 <- question_types[1]
  question_type_2 <- question_types[2]

  context <- ifelse(
    test = !is.null(file_yaml$context),
    yes = file_yaml$context,
    no = NA_character_
  )

  issue <- ifelse(
    test = !is.null(file_yaml$issue),
    yes = file_yaml$issue,
    no = NA_character_
  )

  # ingest the document as character vector of lines
  context_doc_raw <- readLines(
    con = path,
    warn = FALSE
  )

  # determine the line on which the "closing" YAML boundary lies
  yaml_boundary <- which(context_doc_raw == "---")[2]

  # compute the last line of the document
  doc_last_line <- length(context_doc_raw)

  # compose a new document
  # with context and issue values in a first section
  # and with the example in a second section
  context_doc_revised <- c(
    "## Overview",
    "",
    paste0("- Context: ", file_yaml$context),
    paste0("- Issue: ", file_yaml$issue),
    "## Example",
    "",
    context_doc_raw[(yaml_boundary+1):doc_last_line]
  )

  # parse document content into the MarkdownDocumentChunks object for storage
  file_content <- context_doc_revised |>
    ragnar::markdown_chunk()

  # construct a data frame
  context_df <- tibble::tibble(
    question_type_1 = question_type_1,
    question_type_2 = question_type_2,
    content = list(file_content)
  )

  return(context_df)

}

#' Create context DB from context docs
#'
#' @param paths Character vector. Paths to target context docs.
#'
#' @inherit create_row_for_code_context_df description return
#' @importFrom purrr map list_rbind
#'
#' @export
create_code_context_df <- function(paths) {

  paths |>
    purrr::map(.f = ~ create_row_for_code_context_df(path = .x)) |>
    purrr::list_rbind()

}
