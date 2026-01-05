# Experiment Changes for Future Work

Based on reviewer feedback from the workshop submission, these are experimental improvements to address before the next submission.

## 1. Scale to Larger Models (Review 3)
> "The empirical validation is confined to a single, small model (Pythia-70m)"

**Tasks:**
- [ ] Run on Pythia-160M, Pythia-410M
- [ ] Test on different model families (GPT-2, Llama small variants)
- [ ] Compare scalability of our method vs SAEs

## 2. Broader Evaluation Metrics (Review 3)
> "adapting broader evaluation metrics for feature discovery"

**Tasks:**
- [ ] Run on MIB (Mechanistic Interpretability Benchmark)
- [ ] Implement additional faithfulness metrics from the SAE literature
- [ ] Compare against more SAE variants (TopK, Gated)

## 3. Empirical Evidence for Cosine vs Inner Product (Review 2)
> "Developing this with empirical evidence of if this kind of quirk actually occurs"

**Tasks:**
- [ ] Find concrete examples where cosine similarity gives different results than inner products
- [ ] Measure how much layer normalization affects feature scores in practice
- [ ] Quantify the difference between cosine and inner product feature weights

## 4. Investigate Negative Features (Review 2)
> "Gain a better understanding of the negative feature problem"

**Tasks:**
- [ ] Analyze what fraction of discovered features are "negative" (removal directions)
- [ ] Investigate if this correlates with feature frequency in training data
- [ ] Experiment with asymmetric objectives to break the symmetry
- [ ] Compare interpretability of positive vs negative features systematically

## 5. Improve Discovered Features (Review 2)
> "The features identified... do not seem exceptionally meaningful"

**Tasks:**
- [ ] Hyperparameter sweep for better features
- [ ] Increase number of features discovered per configuration (>10)
- [ ] Improve feature selection criteria beyond sensitivity score
- [ ] Human evaluation study comparing our features to SAE features

## 6. Address Dataset Curation Issue (Review 2)
> "Tension between 'global features' claim and curated dataset dependency"

**Tasks:**
- [ ] Test on multiple different datasets (not just Pile subsets)
- [ ] Analyze sensitivity to dataset choice
- [ ] Document dataset requirements more clearly

## Priority Order
1. **Negative features investigation** - Most critical for method credibility
2. **Larger models** - Demonstrates scalability
3. **Broader evaluation** - MIB benchmark for comparability
4. **Cosine vs inner product evidence** - Strengthens theoretical claims
5. **Feature quality improvement** - Better demo results
6. **Dataset sensitivity** - Robustness check
