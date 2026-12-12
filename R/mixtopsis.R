mixtopsis <- function(dmatrix, bcvec, weights, scvec = NULL, lvec = NULL,
                      mode = c("mostfreq", "leastfreq"), rmzc = FALSE, tiesmethod = "average") {

  mode <- match.arg(mode)

  # Check 'lvec' argument: it must be a named list containing preferred levels for nominal criteria only.
  if (!is.null(lvec) && !is.list(lvec)) {
    stop("Error: 'lvec' must be a named list containing preferred levels for nominal criteria only.\nFor example: list(TYPE = 'QC', CS = 'EU')")
  }

  # Manage 'scvec' parameter
  # If 'scvec' is NULL, auto-detect data types.
  if (is.null(scvec)) {
    scvec_list <- list(numeric = character(), ordinal = character(), nominal = character())
    for (col in names(dmatrix)) {
      x <- dmatrix[[col]]
      if (is.numeric(x)) {
        scvec_list$numeric <- c(scvec_list$numeric, col)
      } else if (is.ordered(x)) {
        scvec_list$ordinal <- c(scvec_list$ordinal, col)
      } else { # Factors or characters default to nominal
        scvec_list$nominal <- c(scvec_list$nominal, col)
      }
    }
    scvec <- scvec_list # Detected list is used
  } else if (is.list(scvec)) {
    # If scvec is already a list, validate its structure (optional, but good practice)
    if (!all(c("numeric", "ordinal", "nominal") %in% names(scvec))) {
      stop("Error: If 'scvec' is a list, it must contain elements named 'numeric', 'ordinal', and 'nominal'.")
    }
    # Ensure all columns in dmatrix are categorized
    all_categorized_cols <- unlist(scvec)
    if (!all(names(dmatrix) %in% all_categorized_cols)) {
        missing_from_scvec <- setdiff(names(dmatrix), all_categorized_cols)
        stop(paste0("Error: 'scvec' list does not categorize the following columns: ", paste(missing_from_scvec, collapse = ", ")))
    }
    # Remove any columns from scvec that are not in dmatrix
    for (type in names(scvec)) {
        scvec[[type]] <- intersect(scvec[[type]], names(dmatrix))
    }

  } else {
    stop("Error: 'scvec' must be NULL or a named list containing the relevant data types.")
  }

  # Data type conversions
  for (col in names(dmatrix)) {
    if (col %in% scvec$numeric) {
      dmatrix[[col]] <- as.numeric(dmatrix[[col]])
    } else if (col %in% scvec$ordinal) {
      # Ordinal columns should be ordered factors for proper ranking
      if (!is.factor(dmatrix[[col]]) || !is.ordered(dmatrix[[col]])) {
        # Attempt to order based on unique values, assuming inherent order (e.g., numeric-like ordinals)
        # Use suppressWarnings for factor conversion of numeric-like ordinals if levels are not explicit
        suppressWarnings({
          dmatrix[[col]] <- factor(dmatrix[[col]], levels = unique(dmatrix[[col]][order(unique(as.numeric(as.character(dmatrix[[col]]))))]), ordered = TRUE)
        })
      }
    } else if (col %in% scvec$nominal) {
      dmatrix[[col]] <- as.character(dmatrix[[col]])
    }
  }

  # Benefit-cost vector control
  if (is.null(bcvec)) stop("`bcvec` is required.")
  if (is.null(names(bcvec)) || length(names(bcvec)) == 0) {
    if (length(bcvec) != ncol(dmatrix)) {
      stop("`bcvec` length must match `dmatrix` column count if unnamed.")
    }
    names(bcvec) <- names(dmatrix)
  } else {
    # Check if all dmatrix columns have a corresponding bcvec entry
    if (!all(names(dmatrix) %in% names(bcvec))) {
      missing_cols <- setdiff(names(dmatrix), names(bcvec))
      stop(paste0("`bcvec` does not contain directions for the following columns: ", paste(missing_cols, collapse = ", "), "."))
    }
    # Keep only relevant bcvec entries
    bcvec <- bcvec[names(dmatrix)]
  }
  if (!all(bcvec %in% c(-1, 1))) stop("`bcvec` must contain only -1 or 1.")


  # Weight setting
  if (missing(weights)) {
    weights <- rep(1 / ncol(dmatrix), ncol(dmatrix))
  }
  # Ensure weights are named and ordered correctly
  if (is.null(names(weights))) {
      if (length(weights) != ncol(dmatrix)) {
          stop("If weights are unnamed, their length must be the same as the number of columns in dmatrix.")
      }
      names(weights) <- names(dmatrix)
  } else {
      # Align weights to dmatrix columns
      if (!all(names(dmatrix) %in% names(weights))) {
          missing_weights <- setdiff(names(dmatrix), names(weights))
          stop(paste0("Weights are missing for the following criteria: ", paste(missing_weights, collapse = ", ")))
      }
      weights <- weights[names(dmatrix)]
  }
  weights <- weights / sum(weights) # Normalize weights

  # Remove zero-contribution criteria
  if (rmzc) {
    same_vals <- sapply(dmatrix, function(x) length(unique(x)) == 1)
    if (any(same_vals)) {
      message("The following criteria were removed because all their values are the same: ", paste(names(dmatrix)[same_vals], collapse = ", "))
      dmatrix <- dmatrix[, !same_vals, drop = FALSE]
      bcvec <- bcvec[!same_vals]
      weights <- weights[!same_vals]

      # Update scvec list and lvec
      for (type in names(scvec)) {
        scvec[[type]] <- setdiff(scvec[[type]], names(same_vals[same_vals]))
      }
      if (!is.null(lvec)) {
        lvec <- lvec[names(lvec) %in% names(dmatrix)]
      }
      weights <- weights / sum(weights) # Re-normalize weights
    }
  }

  m <- nrow(dmatrix)
  n <- ncol(dmatrix)
  D_plus <- D_minus <- rep(0, m)
  contributions <- matrix(0, nrow = m, ncol = n)
  colnames(contributions) <- colnames(dmatrix)
  rownames(contributions) <- rownames(dmatrix)

  # Determine PIS (Positive Ideal Solution) and NIS (Negative Ideal Solution)
  PIS <- NIS <- vector("list", n)
  names(PIS) <- names(NIS) <- colnames(dmatrix) # Naming

  for (j in seq_len(n)) {
    colname <- colnames(dmatrix)[j]
    if (colname %in% scvec$numeric) {
      PIS[[colname]] <- if (bcvec[colname] == 1) max(dmatrix[[colname]]) else min(dmatrix[[colname]])
      NIS[[colname]] <- if (bcvec[colname] == 1) min(dmatrix[[colname]]) else max(dmatrix[[colname]])
    } else if (colname %in% scvec$ordinal) {
      # Ranks are based on the internal numeric representation of ordered factors
      ranks <- rank(as.numeric(dmatrix[[colname]]), ties.method = "average")
      PIS[[colname]] <- if (bcvec[colname] == 1) max(ranks) else min(ranks)
      NIS[[colname]] <- if (bcvec[colname] == 1) min(ranks) else max(ranks)
    } else if (colname %in% scvec$nominal) {
      if (!is.null(lvec[[colname]])) {
        PIS[[colname]] <- lvec[[colname]]
        NIS[[colname]] <- lvec[[colname]] # For nominal, the preferred level can be both ideal and anti-ideal.
      } else {
        freq <- sort(table(dmatrix[[colname]]), decreasing = TRUE)
        levs <- names(freq)
        PIS[[colname]] <- if (mode == "mostfreq") levs[1] else levs[length(levs)]
        NIS[[colname]] <- if (mode == "mostfreq") levs[length(levs)] else levs[1]
      }
    }
  }

  # Distances and contributions
  for (i in 1:m) {
    for (j in 1:n) {
      colname <- colnames(dmatrix)[j]
      current_val <- dmatrix[i, j]

      d_plus <- 0
      d_minus <- 0

      if (colname %in% scvec$numeric) {
        rng <- max(dmatrix[[colname]]) - min(dmatrix[[colname]])
        d_plus <- if (rng == 0) 0 else abs(current_val - PIS[[colname]]) / rng
        d_minus <- if (rng == 0) 0 else abs(current_val - NIS[[colname]]) / rng
      } else if (colname %in% scvec$ordinal) {
        r_vals <- as.numeric(dmatrix[[colname]]) # Use numeric representation of ordered factor
        r <- rank(r_vals, ties.method = "average")
        K <- length(unique(r_vals)) # Number of unique numeric values for range
        
        # Check if K-1 is zero to prevent division by zero
        denom_ordinal <- if (K - 1 == 0) 1 else (K - 1) # If only one unique ordinal value, range is 0. Avoid division by zero.
        
        d_plus <- abs(r[i] - PIS[[colname]]) / denom_ordinal
        d_minus <- abs(r[i] - NIS[[colname]]) / denom_ordinal
      } else { # nominal
        d_plus <- ifelse(current_val == PIS[[colname]], 0, 1)
        d_minus <- ifelse(current_val == NIS[[colname]], 0, 1)
      }
      
      D_plus[i] <- D_plus[i] + weights[colname] * d_plus
      D_minus[i] <- D_minus[i] + weights[colname] * d_minus

      # Contribution calculation
      total_distances_for_alternative_i <- D_plus[i] + D_minus[i]
      contributions[i, j] <- if (total_distances_for_alternative_i == 0) {
        0
      } else {
        weights[colname] * d_minus / total_distances_for_alternative_i
      }
    }
  }

  CC <- D_minus / (D_plus + D_minus)
  # Handle NaN (0/0) cases, for example, if both D_plus and D_minus are 0
  CC[is.nan(CC)] <- 0

  ranking <- rank(-CC, ties.method = tiesmethod)
  names(ranking) <- rownames(dmatrix)
  result_df <- data.frame(Dplus = round(D_plus, 4),
                          Dminus = round(D_minus, 4),
                          CC = round(CC, 4),
                          Rank = ranking)
  rownames(result_df) <- rownames(dmatrix)

  results <- list( dmatrix=dmatrix, # dmatrix, BC, and SC are added to the function's return
                   BC = bcvec,
                   SC = scvec,
                   topsis = result_df,
                   contributions = t(round(contributions, 4)),
                   rank = ranking)
  return(results)
}

