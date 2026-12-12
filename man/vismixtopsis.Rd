\name{vismixtopsis}
\alias{vismixtopsis}
\encoding{UTF-8}
\title{Visualization of MixTOPSIS Results}
\description{
Generates various plots (heatmap, radar, bar, dot, pie, PCA) based on the outputs of \code{\link{mixtopsis}}. Allows analysis of closeness coefficients and contribution profiles using customizable color palettes and selected alternatives.
}
\usage{
vismixtopsis(results,
  plotopt = c("heatmap", "pie", "radar", "pca", "dot", "bar"),
  alt = NULL, colpal = NULL, cn=FALSE, hmscale="none", seed=17)
}
\arguments{
  \item{results}{A list returned by \code{\link{mixtopsis}}, containing TOPSIS scores, rankings and contribution matrix.}
  \item{plotopt}{A character string specifying the plot type: \code{"heatmap"}, \code{"pie"}, \code{"radar"}, \code{"pca"}, \code{"dot"}, or \code{"bar"}.}
  \item{alt}{Character vector specifying which alternatives to include in radar plots. Defaults to all rows in \code{contributions}.}
  \item{colpal}{Either a color vector or a palette-generating function to define plot colors. For radar, heatmap or pie plots, a ramp palette will be used.}
  \item{cn}{If TRUE, cell notes in heatmap are displayed. The deafult is FALSE}
  \item{hmscale}{Scaling option for cell values in heatmap.The deafult is "none", The options are "column" and "row"}
  \item{seed}{The seed for creaing color pallettes.}
}
\value{
Invisible return of the original \code{results} object, and a visualization printed to output.
}
\examples{
# UAV performance data
uav_data <- data.frame(
  TYPE = c("HC", "HC", "HYB", "QC"),
  TARE = c(5, 6, 8.5, 5),
  MTOW = c(14, 15.5, 16.5, 18),
  PW = c(6, 3.5, 2, 7),
  MLS = c(100, 80, 120, 80),
  MAS = c(720, 540, 180, 540),
  MDS = c(14.5, 14.5, 10, 14),
  MASS = c(14.5, 14.5, 14.5, 14.5),
  MSWS = c(70, 65, 50, 70),
  AUTO = c(30, 60, 150, 90),
  QPCO = c("NO", "NO", "NO", "YES"),
  OBC = c("YES", "YES", "YES", "YES"),
  BT = c("6SLi-Po", "6SLi-Ion", "12SLi-Ion", "12SLi-Ion"),
  NBV = c(22.2, 22.2, 44.4, 22.2),
  MBC = c(550, 300, 350, 175),
  BC = c(22000, 30000, 17500, 17500),
  BW = c(3, 3, 3, 2.85),
  G5 = c("NO", "YES", "NO", "YES"),
  FES = c(5, 8, 7, 6),
  CS = c("NAT", "NAT", "NAT", "EU")
)
rownames(uav_data) <- c("UAV1", "UAV2", "UAV3", "UAV4")

B <- c(1, -1, -1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, 1, -1, 1, 1, 1)
names(B) <- colnames(uav_data)

S <- list(
  numeric = c("TARE", "MTOW", "PW", "MLS", "MAS", "MDS", "MASS",
              "MSWS", "AUTO", "NBV", "MBC", "BC", "BW"),
  ordinal = c("FES"),
  nominal = c("TYPE", "BT", "G5", "QPCO", "OBC", "CS")
)

W <- rep(1/ncol(uav_data), ncol(uav_data))
names(W) <- colnames(uav_data)

L <- list(
  TYPE = "HC",
  QPCO = "YES",
  OBC = "YES",
  BT = "6SLi-Ion"
)

result <- mixtopsis(dmatrix=uav_data, bcvec=B, weights=W, 
     scvec=S, lvec=L, mode = "mostfreq", rmzc = TRUE)

# Various plots
vismixtopsis(result, plotopt="bar", colpal=c("red","green","blue","pink","cyan"))
vismixtopsis(result, plotopt="dot", colpal=c("blue"))
vismixtopsis(result, plotopt="pie", seed=19)
vismixtopsis(result, plotopt="heatmap", colpal=c("blue","gray","red"))
vismixtopsis(result, plotopt="radar", colpal=c("blue","gray","red"))
}
\seealso{
\code{\link{mixtopsis}}, \code{\link{weisana}}, \code{\link{gengradwei}}
}
\author{
Cagatay Cebeci
}
