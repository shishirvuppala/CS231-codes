/*

This file contains implementationss for:
1. Outer product of 2 matrices
2. Convolution of 2 matrices
3. Wierd multiplication of a matrix

*/

#include "../common/matrix.hpp"
#include <cmath>
#include <immintrin.h>

matrix* outer(matrix *a, matrix *b) {
    auto [r1, c1] = a->size();
    auto [r2, c2] = b->size();
    matrix *res = new matrix(r1 * r2, c1 * c2);
    // compute res
    
    for (uint64_t i = 0; i < r1; i++) {
        for (uint64_t j = 0; j < c1; j++) {
            double el = *(a->element(i, j));
            __m256d elar = _mm256_set1_pd(el);
            for (uint64_t p = 0; p < r2; p++) {
                uint64_t firstpart = i * r2 + p;
                uint64_t secondpart = j * c2;
                for (uint64_t q = 0; q < c2; q+=4) {
                    __m256d inputs = _mm256_loadu_pd(b->element(p, q));
                    inputs = _mm256_mul_pd(elar,inputs);
                    _mm256_storeu_pd(res->element(firstpart, secondpart + q),inputs);
                }
                for(uint64_t q = (c2/4)*4;q<c2 ;q++){
                    *(res->element(firstpart, secondpart + q)) = el * *(b->element(p,q));
                }
            }
        }
    }


    return res;
}

matrix* convolve(matrix* a, matrix* b) {
    // output matrix dim must be same as a-> dim
    // and a->dim must be greater than b->dim
    auto [r1, c1] = a->size();
    auto [r2, c2] = b->size();
    if (r1 < r2 || c1 < c2) {
        return nullptr; // Dimension mismatch   
    }
    if (r2 % 2 == 0 || c2 % 2 == 0) {
        return nullptr; // Kernel dimensions must be odd
    }
    matrix* res = new matrix(r1, c1);

    int c2con = (c2 - 1)/2;
    int r2con = (r2 - 1)/2;
    // for tile (i,j) its k = -(r2 - 1)/2 to (r2 - 1)/2 and l = -(c2 - 1)/2 to (c2 - 1)/2
    // res(i,j) = sum(a(i+k, j+l) * b(k,l))
    for (int i = r2con; i < r1 - r2con; i++) {
        for (int j = c2con; j < c1 - c2con; j++) {
            double sum = 0.0;
            __m256d tot = _mm256_setzero_pd();
            for (int k = -r2con; k <= r2con; k++) {
                int afirin = i + k;
                int bfirin = k + (r2 - 1)/2;
                int l;
                for (l = -c2con; l <= c2con - 3 ; l+= 4) {
                    __m256d bpart = _mm256_loadu_pd(b->element(bfirin, l + c2con));
                    __m256d apart = _mm256_loadu_pd(a->element(afirin, l + j));
                    tot = _mm256_fmadd_pd(apart,bpart,tot);
                }
                for (;l <= c2con; l++ ) {
                    sum += (*(a->element(afirin, j + l))) * (*(b->element(bfirin, l + c2con)));
                }
            }
            double tmp[4];
            _mm256_storeu_pd(tmp,tot);
            *(res->element(i, j)) = tmp[0]+tmp[1]+tmp[2]+tmp[3]+sum;
        }
    }

    // compute res
    return res;
}

matrix* weirdMul(matrix* a, matrix* b) {
    auto [r1, c1] = a->size();
    auto [r2, c2] = b->size();
    if (c1 != r2) {
        return nullptr; // Dimension mismatch
    }
    matrix* res = new matrix(r1, c2);

    matrix* tb = new matrix(c2,r2);
    for (uint64_t i = 0; i < r2; i++){
        for (uint64_t j = 0; j < c2; j++){
            *(tb->element(j, i)) = *(b->element(i, j));
        }
    }

    __m256d half = _mm256_set1_pd(0.5);
    __m256d ones = _mm256_set1_pd(1.0);

    for (uint64_t i = 0; i < r1; i++) {
        for (uint64_t j = 0; j < c2; j++) {
            double sum = 0.0;
            uint64_t k;
            __m256d tot = _mm256_setzero_pd();
            for (k = 0; k < c1-3; k+=4) {
                __m256d x = _mm256_loadu_pd(a->element(i, k));
                __m256d y = _mm256_loadu_pd(tb->element(j, k));

                __m256d mask = _mm256_cmp_pd(x,half,_CMP_LE_OQ);
                mask = _mm256_and_pd(mask,ones);

                x = _mm256_sub_pd(x,mask);
                tot = _mm256_fmadd_pd(x,y,tot);
            }
            double tmp[4];
            _mm256_storeu_pd(tmp,tot);

            for (; k < c1; k++) {
                double x = *(a->element(i,k));
                double y = *(tb->element(j, k));
                sum += (x - (double)(x <= 0.5) ) * y;
            }
            *(res->element(i, j)) = tmp[0]+tmp[1]+tmp[2]+tmp[3]+sum;
        }
    }
    return res;
}