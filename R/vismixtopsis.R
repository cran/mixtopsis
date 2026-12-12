vismixtopsis <- function(results,
  plotopt = c("heatmap", "pie", "radar", "pca", "dot", "bar"),
  alt = NULL, colpal = NULL, cn=FALSE, hmscale="none", seed=17) {

  plotopt <- match.arg(plotopt)

  contribmat <- results$contributions
  cc <- results$topsis[,3] # Closeness Coefficients
  
  alternative_names <- rownames(results$topsis)

  n <- nrow(contribmat)

  if (is.null(contribmat))
    stop("Missing 'contributions' matrix. Make sure to pass the output from mixtopsis().")

  if (is.null(colpal)) {
      if (plotopt %in% c("bar", "dot")) {
          colpal <- "dodgerblue" 
      } else if (plotopt %in% c("heatmap")) {
          colpal <- colorRampPalette(c("red", "gray", "blue"))(n)
      } else {
          set.seed(seed)
          colpal <- sample(colors(), n, replace=FALSE)
      }
  } else {
      if (plotopt %in% c("heatmap")) {
          colpal <- colorRampPalette(colpal)(n)
      } 
   }

   if (plotopt == "heatmap") {
    note_matrix <- round(as.matrix(contribmat), 4) 
    cell_notes <- matrix(sprintf("%.4f", note_matrix), 
       nrow = nrow(note_matrix),
       ncol = ncol(note_matrix),
       dimnames = dimnames(note_matrix))
    heatmap_args <- list(
      x = as.matrix(contribmat),
      Rowv = TRUE,
      Colv = TRUE,
      col = colpal,
      scale = hmscale, 
      margins = c(8, 8),
      main = "Contribution to Ideal Distance",
      trace = "none",
      density.info = "none",
      key = TRUE,
      labRow = rownames(contribmat),
      labCol = colnames(contribmat),
      cexRow = 0.8,
      cexCol = 0.8
    )

    if (cn) {
      heatmap_args$cellnote <- cell_notes
      heatmap_args$notecol <- "white"
      heatmap_args$notecex <- 0.7 
      heatmap_args$key = FALSE
    }

    do.call(gplots::heatmap.2, heatmap_args)
  } else if (plotopt == "radar") {
    if (is.null(alt)){
      alt <- rownames(contribmat)
    }
    alt <- intersect(alt, rownames(contribmat))
    if (length(alt) == 0) {
        stop("No valid alternatives found for radar plot.")
    }

    max_val <- apply(contribmat, 2, max)
    min_val <- apply(contribmat, 2, min) 
    
    radar_data <- rbind(max_val, rep(0, ncol(contribmat)), contribmat[alt, , drop = FALSE])
    colnames(radar_data) <- colnames(contribmat)
    
    radar_col <- if(length(alt) > 0) colpal[seq_along(alt)] else "black" 
    fmsb::radarchart(as.data.frame(radar_data),
        axistype = 1,
        pcol = radar_col,
        plwd = 2, plty = 1,
        cglcol = "grey", cglty = 1, axislabcol = "black",
        title = "Criterion Profile")
    if(length(alt) > 0){
        legend("topright", legend = alt, col = radar_col,
           lty = 1, lwd = 2, cex = 0.8, bty = "n", inset = c(0.3, 0.1))
    }
  } else if (plotopt == "pca") {
        pca <- prcomp(t(contribmat))
        p <- factoextra::fviz_pca_biplot(
            pca, repel = TRUE,
            col.ind = colpal[1], col.var = colpal[2], 
            geom = c("point", "text"), labelsize = 4,
            title = "PCA biplot") +
            ggplot2::scale_x_continuous(labels = function(x) gsub("-", "\u2212", x)) +
            ggplot2::scale_y_continuous(labels = function(x) gsub("-", "\u2212", x))
        print(p)
  } else if(plotopt == "pie"){
        avg_contribs <- rowMeans(contribmat)
        if (sum(avg_contribs) == 0) {
            message("Cannot draw pie chart: All average contributions are zero.")
        } else {
            pie(avg_contribs, col=colpal, main = "Average Criteria Contributions")
        }
  } else if(plotopt == "bar"){
        barplot(cc, main = "Closeness Coefficients", ylim = c(0, 1.1),
                xlab = "Alternatives", ylab = "C",
                col = colpal,
                names.arg = alternative_names,
                cex.names = 0.8) 
  } else if(plotopt == "dot"){
        dotchart(cc, xlim = c(0, 1), main = "Closeness Coefficients",
                 xlab = "CC",
                 pch = 19, cex = 1.2,
                 color = colpal, 
                 labels = alternative_names)
  }
    
  invisible(results) 
}
