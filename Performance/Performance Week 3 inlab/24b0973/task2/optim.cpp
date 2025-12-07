/*

This code contains implementationss for:
1. Transpose of a matrix
2. Addition of two matrices
3. Subtraction of two matrices
4. Matrix multiplication

*/

#include "../common/matrix.hpp"
#include <immintrin.h>

matrix* transpose(matrix *a) {
    auto [r, c] = a->size();
    matrix *res = new matrix(c, r);
    for (uint64_t i = 0; i < r; i++) {
        for (uint64_t j = 0; j < c; j++) {
            *(res->element(j, i)) = *(a->element(i, j));
        }
    }
    return res;
}
matrix* add(matrix *a, matrix *b) {
    auto [r1, c1] = a->size();
    auto [r2, c2] = b->size();
    if (r1 != r2 || c1 != c2) {
        return nullptr; // Dimension mismatch
    }
    matrix *res = new matrix(r1, c1);
    // compute res

    int dim = r1*c1;
    int tries = (dim)/4;
    for(int j =0;j<tries;j++){
        __m256d va = _mm256_loadu_pd(a->element(0,4*j));
        __m256d vb = _mm256_loadu_pd(b->element(0,4*j));
        __m256d c = _mm256_add_pd(va,vb);
        _mm256_storeu_pd(res->element(0,4*j),c);
    }

    for (uint64_t i = tries*4; i < dim; i++) {
        *(res->element(0,i)) = *(a->element(0,i)) + *(b->element(0,i));
    }

    return res;
}
matrix* sub(matrix *a, matrix *b) {
    auto [r1, c1] = a->size();
    auto [r2, c2] = b->size();
    if (r1 != r2 || c1 != c2) {
        return nullptr; // Dimension mismatch
    }
    matrix *res = new matrix(r1, c1);
    // compute res

    int dim = r1*c1;
    int tries = (dim)/4;
    for(int j =0;j<tries;j++){
        __m256d va = _mm256_loadu_pd(a->element(0,4*j));
        __m256d vb = _mm256_loadu_pd(b->element(0,4*j));
        __m256d c = _mm256_sub_pd(va,vb);
        _mm256_storeu_pd(res->element(0,4*j),c);
    }

    for (uint64_t i = tries*4; i < dim; i++) {
        *(res->element(0,i)) = *(a->element(0,i)) - *(b->element(0,i));
    }

    return res;
}
matrix* matmul(matrix *a, matrix *b) {
    auto [r1, c1] = a->size();
    auto [r2, c2] = b->size();
    if (c1 != r2) {
        return nullptr; // Dimension mismatch
    }
    matrix *res = new matrix(r1, c2); 
    
    matrix *tem = transpose(b);

    for (uint64_t i = 0; i < r1; i++) {
        for (uint64_t j = 0; j < c2; j++) {
            int dim = c1;
            int tries = (dim)/4;
            double result = 0;
            for(int k =0;k<tries;k++){
                __m256d va = _mm256_loadu_pd(a->element(i,4*k));
                __m256d vb = _mm256_loadu_pd(tem->element(j,4*k));
                __m256d c = _mm256_mul_pd(va,vb);
                double temp[4];
                _mm256_storeu_pd(temp,c);
                result = result + temp[0] + temp[1] + temp[2] + temp[3];
            }
            for (uint64_t k = tries*4; k < dim; k++) {
                result += *(a->element(i,k)) * *(tem->element(j,k));
            }
            *(res->element(i,j)) = result;
        }
    }
    // compute res
    return res;
}