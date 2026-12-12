\name{weisana}
\alias{weisana}
\title{Sensitivity Analysis using Modified Weights in MCDM}
\description{
Performs sensitivity analysis by modifying weights in a multi-criteria decision making (MCDM) problem. Uses a given decision matrix, benefit/cost vector, and initial weights. 
Applies different weight modification strategies and evaluates ranking stability using an MCDM method (e.g., \code{\link{mixtopsis}}).
}
\usage{
weisana(dmatrix, bcvec, weights, 
        weimethod = "gradual", weipars = NULL,
        mcdamethod = mixtopsis, methodpars, 
        sensplot = TRUE)
}
\arguments{
  \item{dmatrix}{A numeric matrix or data frame representing the decision matrix (alternatives x criteria).}
  \item{bcvec}{A vector indicating the type of each criterion: 1 for benefit, -1 for cost.}
  \item{weights}{A numeric vector of initial weights for each criterion.}
  \item{weimethod}{Weight modification method. Use \code{"gradual"} or \code{"random"}.}
  \item{weipars}{A list of parameters for the selected weight modification strategy.
  For \code{"gradual"}: \code{rp} (perturbation range).
  For \code{"random"}: \code{ss} (spread size), \code{niters} (number of iterations).}
  \item{mcdamethod}{An MCDM method function, such as \code{\link{mixtopsis}}.}
  \item{methodpars}{A list of additional parameters passed to \code{mcdamethod}.}
  \item{sensplot}{Logical. If \code{TRUE}, plots sensitivity results as a bar chart.}
}
\value{
A list containing:
  \item{computing_time}{Total computation time (in seconds).}
  \item{weights_matrix}{Matrix of modified weights used in each iteration.}
  \item{ranking_matrix}{Matrix of rankings from each iteration.}
  \item{sensitivity_table}{Data frame showing unique ranking patterns, their counts and percentages.}
}
\examples{
\donttest{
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

print(uav_data)

# Benefit-cost vector (1 = benefit, -1 = cost)
# 
bcvec <- c(1, -1, -1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1, -1,  1, -1,  1,  1,  1)
names(bcvec) <- colnames(uav_data)

# Scale types
S <- list(
  numeric = c("TARE", "MTOW", "PW", "MLS", "MAS", "MDS", "MASS",
              "MSWS", "AUTO", "NBV", "MBC", "BC", "BW"),
  ordinal = c("FES"),
  nominal = c("TYPE", "BT", "G5", "QPCO", "OBC", "CS") # "REG" removed, as it's not in uav_data
)

# Weights (equally distributed)
W <- rep(1/ncol(uav_data), ncol(uav_data))
names(W) <- colnames(uav_data)

# Preferred nominal levels (L)
L <- list(
  TYPE = "HC",
  QPCO = "YES",
  OBC = "YES",
  BT = "6SLi-Ion"
)

# Test MixTOPSIS with gradual weight change
mp <- list(lvec=L, scvec=S)
wp <- list(rp = seq(0.01, 0.8, 0.01))

topsisgrawei <- weisana(dmatrix = uav_data, bcvec = bcvec,
     weights = W, weimethod = "gradual", weipars = wp,
     mcdamethod = mixtopsis, methodpars = mp)
print(topsisgrawei$sensitivity)

# Test MixTOPSIS with random weight change
mp <- list(lvec=L, scvec=S)
wp <- list(ss=0.01, niters=1000)

topsisrandwei <- weisana(dmatrix = uav_data, bcvec = bcvec,
     weights = W, weimethod = "random", weipars = wp,
     mcdamethod = mixtopsis, methodpars = mp)
print(topsisrandwei$sensitivity)
}
}
\author{
Cagatay Cebeci
}
