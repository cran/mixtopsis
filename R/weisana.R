weisana <- function(dmatrix, bcvec, weights, 
           weimethod = "gradual", weipars = NULL,
           mcdamethod = mixtopsis, methodpars, sensplot=TRUE) { 
  
  if(is.null(weipars)){
     weipars <- list(
       rp = seq(0.1, 0.5, 0.1),
       ss = 0.01,
       niters = 10
     )
  }

  n <- nrow(dmatrix)
  m <- ncol(dmatrix)
  
  if(missing(weights)){   
       weights <- rep(1/m, m)
  }
  
  if(missing(methodpars)){   
     methodpars <- list()
  }
  
  if (!is.matrix(dmatrix) && !is.data.frame(dmatrix)) {
    stop("Decision matrix (dmatrix) must be a matrix or a data frame.")
  }
  if (!is.numeric(weights) || length(weights) != ncol(dmatrix)) {
    stop("Weights must be a numeric vector with the same length as the number of criteria.")
  }
  if (!all(bcvec %in% c(-1, 1)) || length(bcvec) != ncol(dmatrix)) {
    stop("bcvec (benefit/cost vector) must contain -1 (cost) or 1 (benefit) values and have the same length as the number of criteria.")
  }
 
  if(weimethod %in% c("g","grad", "gradual")){
    weimat <- gengradwei(weights, rp = weipars$rp)
  } else if (weimethod %in% c("r","rand", "random")) {
    weimat <- genrandwei(weights, ss = weipars$ss, niters=weipars$niters)
  } else {
    stop("Invalid weight modification method. Set the weimethod argument to 'gradual' or 'random'.")
  }
    
  rankmat <- matrix(NA, nrow=nrow(weimat), ncol=n, dimnames=list(rownames(weimat), rownames(dmatrix)))
  colnames(rankmat) <- rownames(dmatrix)
  
  starttime <- Sys.time()
  for(i in 1:nrow(rankmat)){
     args <- c(list(dmatrix = dmatrix, bcvec = bcvec, weights = weimat[i,]), methodpars)
     resiter <- do.call(mcdamethod, args)
     rankmat[i,] <- resiter$rank
  }
  endtime <- Sys.time()
  comptime <- round(difftime(endtime, starttime, units = "secs"), 2)
  
  n_rows <- nrow(rankmat)
  uniqueranks <- as.matrix(unique(rankmat))
  resunique <- data.frame(
    Pattern = apply(uniqueranks, 1, paste, collapse = ","), 
    Count = NA, Percent = NA, stringsAsFactors = FALSE)
  rownames(resunique) <- paste0("Ranking_", 1: nrow(resunique))
  for (i in 1:nrow(uniqueranks)) {
    cuniqpat <- uniqueranks[i, ]
    matches <- apply(rankmat, 1, function(x) {
        all(x == cuniqpat) 
    })
    count <- sum(matches)
    resunique$Count[i] <- count
    resunique$Percent[i] <- round((count / n_rows) * 100, 2)
  } 
  
  results <- list(
     computing_time=comptime, 
     weights_matrix=weimat, 
     ranking_matrix=rankmat, 
     sensitivity_table=resunique[order(resunique$Percent, decreasing = TRUE), ]
  )
  sensmat <- results$sensitivity_table
  
  if(sensplot){
      percent_vals <- sensmat[, "Percent"]
      pattern_vals <- sensmat[, "Pattern"]
      
      dynamic_floor <- max(percent_vals) * 0.01 
      plot_heights <- pmax(percent_vals, dynamic_floor)
      
      barp <- barplot(plot_heights,
          horiz = FALSE,
          col = rainbow(8),
          ylim = c(0, 115),
          names.arg = pattern_vals, 
          cex.names = 0.8,
          main = "Sensitivity Plot", 
          xlab = "Rank patterns",
          ylab = "(%)") 
          
      text(x = barp, y = plot_heights + 4, labels = paste0(round(percent_vals, 1), "%"), col = "black", cex = 0.8)
  }
  return(results)
}