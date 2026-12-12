\encoding{UTF-8}
\name{genrandwei}
\alias{genrandwei}
\title{Random Weight Modifications for MCDA Benchmarking}
\description{
Generates multiple randomized weight scenarios for sensitivity analysis or benchmarking in multi-criteria decision analysis (MCDA). Each scenario slightly perturbs the original 
weights while preserving normalization and positivity.
}
\usage{
genrandwei(initwei, ss = NULL, niters = 10)
}
\arguments{
  \item{initwei}{A named numeric vector containing initial criterion weights. Must be positive and sum to 1.}
  \item{ss}{Step size defining the maximum absolute deviation from each initial weight. If \code{NULL}, defaults to 5\% of the smallest weight.}
  \item{niters}{Number of random weight scenarios to generate (excluding the original).}
}
\value{
A numeric matrix where each row represents a weight vector scenario, with the first row named \code{"RW_0"} holding the original weights. All weight vectors are normalized to sum to 1 and contain no negative values.
}
\details{
This function perturbs each weight randomly within \code{±ss} range, followed by renormalization. A correction is applied if the sum deviates slightly from 1 to maintain consistency. It ensures weights remain strictly positive and suitable for subsequent MCDA analysis.

Scenario names follow the pattern:
\itemize{
  \item \code{"RW_0"} is original weight vector.
  \item \code{"RW_1"}, \code{"RW_2"}, ..., \code{"RW_n"} are perturbed variations.
}
}
\examples{
# Initial weights for 3 criteria
init_weights <- c(COST = 0.4, QUALITY = 0.3, SPEED = 0.3)

# Generate 10 random scenarios with default step size
rand_scenarios <- genrandwei(initwei = init_weights, niters = 10)

# View result
print(rand_scenarios)
}
\seealso{
\code{\link{gengradwei}}, \code{\link{weisana}}, \code{\link{mixtopsis}}
}
\author{
Cagatay Cebeci
}
