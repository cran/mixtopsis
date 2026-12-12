\name{mixtopsis}
\alias{mixtopsis}
\encoding{UTF-8}
\title{Mixed-Type TOPSIS Method for Multi-Criteria Decision Analysis}
\description{
Implements a mixed-data TOPSIS approach that accommodates numeric, ordinal, and nominal criteria. Automatically categorizes scale types or accepts user-defined mappings. Produces closeness coefficients, rankings, and contribution profiles of each criterion to final scores.
}
\usage{
mixtopsis(dmatrix, bcvec, weights,
          scvec = NULL, lvec = NULL,
          mode = c("mostfreq", "leastfreq"),
          rmzc = FALSE, tiesmethod = "average")
}
\arguments{
  \item{dmatrix}{A data frame or matrix containing alternatives and their criteria scores. Each column is a criterion, each row is an alternative.}
  \item{bcvec}{A named vector specifying benefit (+1) or cost (-1) direction for each criterion. Names must match column names of \code{dmatrix}.}
  \item{weights}{A numeric vector with weights assigned to criteria. If unnamed, order must match \code{dmatrix}; otherwise, names must correspond to column names.}
  \item{scvec}{Optional list categorizing the criteria as \code{numeric}, \code{ordinal}, and \code{nominal}. If omitted, types are inferred.}
  \item{lvec}{Optional named list specifying preferred levels for nominal variables, e.g. \code{list(TYPE = "HC")}.}
  \item{mode}{Defines how preferred levels for nominal variables are chosen when \code{lvec} is not provided. \code{"leastfreq"} uses the least observed level; \code{"mostfreq"} uses most frequent level.}
  \item{rmzc}{Logical. If \code{TRUE}, removes criteria with zero variance (i.e. constant values across alternatives).}
  \item{tiesmethod}{Method used for ranking ties. Passed to \code{rank()} function.}
}
\value{
A list with the following components:
  \item{dmatrix}{Input decision matrix after preprocessing.}
  \item{BC}{Benefit-cost vector used.}
  \item{SC}{Scale-type classification list (numeric, ordinal, nominal).}
  \item{topsis}{A data frame showing \eqn{D^+}, \eqn{D^-}, closeness coefficient (CC), and rank for each alternative.}
  \item{contributions}{A transposed matrix indicating each criterion's normalized contribution to \eqn{D^-} across alternatives.}
  \item{rank}{A named vector of ranks (lower rank = better).}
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


print(result$topsis)
print(result$contributions)
print(result$rank)
}
\seealso{
\code{\link{weisana}}, \code{\link{vismixtopsis}}, \code{base::rank}
}
\author{
Cagatay Cebeci
}
