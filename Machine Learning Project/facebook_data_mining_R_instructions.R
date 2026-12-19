# ================================================================
# FACEBOOK DATA MINING USING R
# Based on the ListenData tutorial:
# https://www.listendata.com/2017/03/facebook-data-mining-using-r.html
#
# IMPORTANT:
# The linked tutorial was written in 2017 and uses Rfacebook/fbOAuth.
# Meta has since changed its Graph API, access-token requirements,
# permissions, and access to Page/group/user data. The old workflow
# may no longer work. This script uses the Graph API directly through
# httr2 rather than relying on the old Rfacebook authentication flow.
#
# You must have legitimate access to the Page or data you query.
# This script is read-only. It does not publish posts or collect private
# user information. Do not paste access tokens into a shared script.
# ================================================================


# 0. READ THIS FIRST: WHAT YOU NEED
# ----------------------------------------------------------------
# 1. A Meta developer account:
#      https://developers.facebook.com/
#
# 2. A Meta app and an access token generated for the task.
#
# 3. The required permissions and access level for the endpoint.
#    Page content and engagement data generally require an eligible
#    Page access token and permissions approved for your app.
#
# 4. A Facebook Page ID (or username, if the endpoint accepts it).
#
# 5. Access to the Page/data. Public visibility alone does not guarantee
#    API access.
#
# Use Meta's current documentation to confirm the required permissions:
# https://developers.facebook.com/docs/graph-api/
# https://developers.facebook.com/docs/permissions/
#
# Never share your App Secret or access token. Treat both as credentials.


# 1. INSTALL AND LOAD PACKAGES
# ----------------------------------------------------------------

packages <- c("httr2", "jsonlite", "dplyr", "stringr",
              "lubridate", "ggplot2", "readr", "tidyr")

for (p in packages) {
  if (!requireNamespace(p, quietly = TRUE)) {
    install.packages(p)
  }
}

library(httr2)
library(jsonlite)
library(dplyr)
library(stringr)
library(lubridate)
library(ggplot2)
library(readr)
library(tidyr)


# 2. ENTER YOUR API SETTINGS
# ----------------------------------------------------------------

# Create an access token through Meta's approved developer tools.
# Prefer an environment variable so the token is not saved in this file.
#
# Windows (R session):
# Sys.setenv(META_ACCESS_TOKEN = "PASTE_TOKEN_HERE")
#
# macOS/Linux (R session):
# Sys.setenv(META_ACCESS_TOKEN = "PASTE_TOKEN_HERE")
#
# For a more persistent setup, store the variable outside this script.
# Do not commit .Renviron or token files to GitHub.

access_token <- Sys.getenv("META_ACCESS_TOKEN")

if (identical(access_token, "")) {
  stop(
    "META_ACCESS_TOKEN is missing. Set it in your R session, ",
    "then rerun this script."
  )
}

# Set the Graph API version supported by your Meta app.
# Check Meta's current Graph API documentation before running.
api_version <- "vXX.X"

# Enter the Facebook Page ID you are authorized to analyze.
page_id <- "ENTER_PAGE_ID"


# 3. CREATE A REUSABLE GRAPH API REQUEST FUNCTION
# ----------------------------------------------------------------

graph_get <- function(endpoint, query = list()) {

  if (grepl("^https://", endpoint)) {
    request_url <- endpoint
  } else {
    request_url <- paste0(
      "https://graph.facebook.com/",
      api_version, "/", endpoint
    )
  }

  query$access_token <- access_token

  response <- request(request_url) |>
    req_url_query(!!!query) |>
    req_timeout(60) |>
    req_perform()

  response_body <- resp_body_json(response, simplifyVector = TRUE)

  if (!is.null(response_body$error)) {
    stop(
      "Meta Graph API error: ",
      response_body$error$message,
      "\nType: ", response_body$error$type,
      "\nCode: ", response_body$error$code
    )
  }

  response_body
}


# 4. CHECK TOKEN AND APP ACCESS
# ----------------------------------------------------------------
# This endpoint checks the identity associated with the token.
# The fields returned depend on the token and permissions.

token_check <- graph_get(
  "me",
  query = list(fields = "id,name")
)

print(token_check)


# 5. RETRIEVE PAGE INFORMATION
# ----------------------------------------------------------------
# The Page fields available depend on the endpoint, permissions,
# Page access, and current Graph API version.

if (identical(page_id, "ENTER_PAGE_ID")) {
  stop("Replace page_id with the ID of a Page you are authorized to access.")
}

page_info <- graph_get(
  page_id,
  query = list(fields = "id,name,about,category,fan_count")
)

print(page_info)


# 6. RETRIEVE PAGE POSTS
# ----------------------------------------------------------------
# The feed endpoint and fields may require Page permissions and
# approved app access. Meta may restrict fields or engagement metrics.
#
# Start with a small limit. Increase only when your access allows it.

posts_response <- graph_get(
  paste0(page_id, "/posts"),
  query = list(
    fields = paste(
      "id,message,created_time,permalink_url,",
      "shares,attachments"
    ),
    limit = 100
  )
)

# Convert the returned post records into a data frame.
if (is.null(posts_response$data) || length(posts_response$data) == 0) {
  stop("No posts were returned. Check Page access, permissions, and API fields.")
}

posts <- as.data.frame(posts_response$data, stringsAsFactors = FALSE)

# Make sure expected columns exist even when Meta omits optional fields.
expected_post_fields <- c(
  "id", "message", "created_time", "permalink_url", "shares"
)

for (field in expected_post_fields) {
  if (!field %in% names(posts)) {
    posts[[field]] <- NA
  }
}

posts <- posts |>
  mutate(
    created_time = as.POSIXct(
      created_time,
      format = "%Y-%m-%dT%H:%M:%S",
      tz = "UTC"
    ),
    message = as.character(message)
  )

head(posts, 10)
str(posts)


# 7. PAGINATION: RETRIEVE ADDITIONAL POSTS
# ----------------------------------------------------------------
# The Graph API returns a paging.next URL when more records are available.
# This loop follows the supplied next URL. API limits and permissions apply.

fetch_all_pages <- function(first_response, max_pages = 10) {

  all_data <- first_response$data
  next_url <- first_response$paging$next
  page_count <- 1

  while (!is.null(next_url) &&
         nzchar(next_url) &&
         page_count < max_pages) {

    next_response <- graph_get(next_url)
    if (is.null(next_response$data) ||
        length(next_response$data) == 0) {
      break
    }

    all_data <- c(all_data, next_response$data)
    next_url <- next_response$paging$next
    page_count <- page_count + 1
  }

  if (length(all_data) == 0) {
    return(data.frame())
  }

  bind_rows(lapply(all_data, as.data.frame))
}

# Retrieve up to 10 pages. Adjust max_pages cautiously.
all_posts <- fetch_all_pages(
  first_response = posts_response,
  max_pages = 10
)

# Parse dates and ensure message is character data.
if (nrow(all_posts) > 0) {
  all_posts <- all_posts |>
    mutate(
      message = as.character(message),
      created_time = as.POSIXct(
        created_time,
        format = "%Y-%m-%dT%H:%M:%S",
        tz = "UTC"
      )
    )
}

head(all_posts)


# 8. BASIC POST ENGAGEMENT ANALYSIS
# ----------------------------------------------------------------
# The legacy tutorial uses likes_count, comments_count, and shares_count.
# These metrics are not guaranteed to be available for every Page/app.
# Do not assume missing engagement fields are zero.

# Example: inspect which columns were actually returned.
names(all_posts)

# If you have separately obtained authorized engagement counts and
# joined them to all_posts, you can analyze them here.
#
# Example expected columns:
# likes_count, comments_count, shares_count
#
# The following code runs only when those columns exist.

engagement_columns <- c(
  "likes_count", "comments_count", "shares_count"
)

available_engagement <- intersect(
  engagement_columns,
  names(all_posts)
)

if (length(available_engagement) > 0) {
  print(summary(all_posts[available_engagement]))
} else {
  message(
    "Engagement count fields were not returned. ",
    "Check current Meta endpoint requirements and permissions."
  )
}


# 9. IDENTIFY POSTS WITH THE MOST ENGAGEMENT
# ----------------------------------------------------------------
# Run this section only if the corresponding fields are present.
# Missing values remain missing rather than being treated as zero.

if ("likes_count" %in% names(all_posts)) {
  most_liked_post <- all_posts |>
    filter(!is.na(likes_count)) |>
    slice_max(likes_count, n = 1, with_ties = TRUE)

  print(most_liked_post)
}

if ("comments_count" %in% names(all_posts)) {
  most_commented_post <- all_posts |>
    filter(!is.na(comments_count)) |>
    slice_max(comments_count, n = 1, with_ties = TRUE)

  print(most_commented_post)
}

if ("shares_count" %in% names(all_posts)) {
  most_shared_post <- all_posts |>
    filter(!is.na(shares_count)) |>
    slice_max(shares_count, n = 1, with_ties = TRUE)

  print(most_shared_post)
}


# 10. FILTER POSTS BY DATE
# ----------------------------------------------------------------

start_date <- as.Date("2026-01-01")
end_date   <- as.Date("2026-12-31")

posts_by_date <- all_posts |>
  filter(
    !is.na(created_time),
    as.Date(created_time, tz = "UTC") >= start_date,
    as.Date(created_time, tz = "UTC") <= end_date
  )

head(posts_by_date)


# 11. POSTING ACTIVITY BY DATE
# ----------------------------------------------------------------

if (nrow(all_posts) > 0 &&
    "created_time" %in% names(all_posts)) {

  posting_activity <- all_posts |>
    filter(!is.na(created_time)) |>
    mutate(post_date = as.Date(created_time, tz = "UTC")) |>
    count(post_date, name = "number_of_posts")

  print(posting_activity)

  ggplot(posting_activity,
         aes(x = post_date, y = number_of_posts)) +
    geom_col() +
    labs(
      title = "Facebook Page Posting Activity",
      x = "Date",
      y = "Number of Posts"
    ) +
    theme_minimal()
}


# 12. TEXT MINING: MOST COMMON WORDS IN POSTS
# ----------------------------------------------------------------
# This is an example of analyzing post text that the API returned.
# It removes common English stop words and short tokens.

if ("message" %in% names(all_posts)) {

  stop_words <- c(
    "the", "and", "for", "that", "with", "this", "you", "your",
    "are", "was", "from", "have", "has", "had", "but", "not",
    "our", "out", "all", "can", "will", "about", "their", "they",
    "them", "his", "her", "she", "him", "its", "who", "what",
    "when", "where", "why", "how", "into", "than", "then",
    "just", "also", "more", "one", "get", "got", "via"
  )

  word_data <- all_posts |>
    filter(!is.na(message), message != "") |>
    transmute(
      words = str_to_lower(message),
      words = str_replace_all(words, "https?://\\S+", " "),
      words = str_replace_all(words, "[^[:alpha:]' ]", " ")
    ) |>
    tidyr::separate_rows(words, sep = "\\s+") |>
    filter(
      nchar(words) > 2,
      !words %in% stop_words
    ) |>
    count(words, sort = TRUE, name = "frequency")

  print(head(word_data, 20))

  if (nrow(word_data) > 0) {
    ggplot(
      head(word_data, 20),
      aes(x = reorder(words, frequency), y = frequency)
    ) +
      geom_col() +
      coord_flip() +
      labs(
        title = "Most Common Words in Facebook Posts",
        x = "Word",
        y = "Frequency"
      ) +
      theme_minimal()
  }
}


# 13. SAVE DATA AND ANALYSIS OUTPUTS
# ----------------------------------------------------------------

# Export the retrieved posts.
write_csv(
  all_posts,
  "facebook_page_posts.csv"
)

# Export word frequency results if they were created.
if (exists("word_data") && nrow(word_data) > 0) {
  write_csv(
    word_data,
    "facebook_post_word_frequency.csv"
  )
}

# Export posting activity if it was created.
if (exists("posting_activity")) {
  write_csv(
    posting_activity,
    "facebook_posting_activity.csv"
  )
}

# Files are saved in the current working directory.
getwd()


# 14. TROUBLESHOOTING
# ----------------------------------------------------------------
# OAuth/token errors:
#   Generate a valid token and confirm it has not expired.
#
# Permission errors:
#   The app/token may not have the permission or access level required
#   for the Page endpoint. Request the appropriate access through Meta.
#
# Unsupported fields:
#   Remove fields that are unavailable to your app or Graph API version.
#
# Empty results:
#   Confirm the Page ID, endpoint, Page access, and permissions.
#
# Rate limits:
#   Reduce request volume and follow Meta's usage guidance.
#
# Rfacebook:
#   The original 2017 article uses Rfacebook and fbOAuth. This script
#   intentionally does not reproduce its legacy authentication function.
#   Do not use the article's old permission list or OAuth redirect setup
#   as if it were current Meta guidance.
#
# Official documentation:
#   https://developers.facebook.com/docs/graph-api/
#   https://developers.facebook.com/docs/graph-api/reference/page/
#   https://developers.facebook.com/docs/permissions/
#
# ================================================================
# END OF SCRIPT
# ================================================================
