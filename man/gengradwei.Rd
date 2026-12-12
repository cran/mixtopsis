\encoding{UTF-8}
\name{gengradwei}
\alias{gengradwei}
\title{Gradual Modification of Initial Weights}
\description{
Generates a series of modified weight scenarios by gradually reducing one criterion's weight while proportionally redistributing the residual across others. Useful for sensitivity analysis in MCDM frameworks.
}
\usage{
gengradwei(initwei, rp = seq(0.1, 0.5, 0.1))
}
\arguments{
  \item{initwei}{A named numeric vector of initial weights for each criterion.}
  \item{rp}{A numeric vector of reduction percentages (between 0 and 1) used to modify individual weights gradually.}
}
\value{
A matrix of modified weight vectors, where each row represents a scenario and each column a criterion. The first row \code{"init"} holds the original weights. Remaining rows correspond to reduction scenarios labeled \code{"C_i-p\%"}.
}
\details{
This function iteratively modifies the weight of each criterion by the specified reduction percentages and scales the remaining weights accordingly to maintain normalization.

If any reduction pushes a weight below zero, the function replaces it with a small positive value (\code{1e-6}) and issues a warning. All rows are normalized to sum to 1.

Scenario names follow the pattern:
\itemize{
  \item \code{"init"} — the original weight vector.
  \item \code{"C_i-p\%"} — weight of criterion \code{C_i} reduced by \code{p\%}.
}
}
\examples{
# Initial weights for three criteria
init_weights <- c(COST = 0.4, QUALITY = 0.3, SPEED = 0.3)

# Gradual weight modification with reductions from 10% to 50%
grad_scenarios <- gengradwei(initwei = init_weights, rp = seq(0.1, 0.5, 0.1))

# View result
print(grad_scenarios)
}
\seealso{
\code{\link{weisana}}, \code{\link{genrandwei}}
}
\author{
Cagatay Cebeci
}
