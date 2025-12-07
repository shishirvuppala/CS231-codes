#include "vector.hpp"
#include <immintrin.h>  // for AVX

vector* vecAdd(vector* v1, vector* v2) {
    if (v1->dimension() != v2->dimension()) {
        return nullptr;
    }
    uint64_t dim = v1->dimension();
    vector* result = new vector(dim);

    int tries = (dim)/4;
    int left = dim%4;
    for(int i =0;i<tries;i++){
        __m256d a = _mm256_loadu_pd(v1->element(4 * i));
        __m256d b = _mm256_loadu_pd(v2->element(4 * i));
        __m256d c = _mm256_add_pd(a,b);
        _mm256_storeu_pd(result->element(4*i),c);
    }


    for (uint64_t i = tries*4; i < v1->dimension(); i++) {
        *(result->element(i)) = *(v1->element(i)) + *(v2->element(i));
    }


    return result;
}

vector* vecSub(vector* v1, vector* v2) {
    if (v1->dimension() != v2->dimension()) {
        return nullptr;
    }
    uint64_t dim = v1->dimension();
    vector* result = new vector(v1->dimension());

    int tries = (dim)/4;
    int left = dim%4;
    for(int i =0;i<tries;i++){
        __m256d a = _mm256_loadu_pd(v1->element(4 * i));
        __m256d b = _mm256_loadu_pd(v2->element(4 * i));
        __m256d c = _mm256_sub_pd(a,b);
        _mm256_storeu_pd(result->element(4*i),c);
    }


    for (uint64_t i = tries*4; i < v1->dimension(); i++) {
        *(result->element(i)) = *(v1->element(i)) - *(v2->element(i));
    }


    return result;
}

vector* vecElementMul(vector* v1, vector* v2) {
    if (v1->dimension() != v2->dimension()) {
        return nullptr;
    }
    uint64_t dim = v1->dimension();
    vector* result = new vector(v1->dimension());

    int tries = (dim)/4;
    for(int i =0;i<tries;i++){
        __m256d a = _mm256_loadu_pd(v1->element(4 * i));
        __m256d b = _mm256_loadu_pd(v2->element(4 * i));
        __m256d c = _mm256_mul_pd(a,b);
        _mm256_storeu_pd(result->element(4*i),c);
    }

    for (uint64_t i = tries*4; i < v1->dimension(); i++) {
        *(result->element(i)) = *(v1->element(i)) * *(v2->element(i));
    }

    return result;
}

vector* vecElementDiv(vector* v1, vector* v2) {
    if (v1->dimension() != v2->dimension()) {
        return nullptr;
    }
    uint64_t dim = v1->dimension();
    vector* result = new vector(v1->dimension());

    int tries = (dim)/4;
    for(int i =0;i<tries;i++){
        __m256d a = _mm256_loadu_pd(v1->element(4 * i));
        __m256d b = _mm256_loadu_pd(v2->element(4 * i));
        __m256d c = _mm256_div_pd(a,b);
        _mm256_storeu_pd(result->element(4*i),c);
    }


    for (uint64_t i = tries*4; i < v1->dimension(); i++) {
        *(result->element(i)) = *(v1->element(i)) / *(v2->element(i));
    }

    
    return result;
}

double dotProduct(vector* v1, vector* v2) {
    if (v1->dimension() != v2->dimension()) {
        return -1.0;
    }
    uint64_t dim = v1->dimension();
    double result = 0.0;

    int tries = (dim)/4;
    for(int i =0;i<tries;i++){
        __m256d a = _mm256_loadu_pd(v1->element(4 * i));
        __m256d b = _mm256_loadu_pd(v2->element(4 * i));
        __m256d c = _mm256_mul_pd(a,b);
        double temp[4];
        _mm256_storeu_pd(temp,c);
        result = result + temp[0] + temp[1] + temp[2] + temp[3];
    }

    for (uint64_t i = tries*4; i < v1->dimension(); i++) {
        result += *(v1->element(i)) * *(v2->element(i));
    }


    // __m256d tem = _mm256_setzero_pd();
    // int tries = (dim+3)/4;
    // for(int i =0;i<tries;i++){
    //     __m256d a = _mm256_loadu_pd(v1->element(4 * i));
    //     __m256d b = _mm256_loadu_pd(v2->element(4 * i));
    //     tem = _mm256_fmadd_pd(a,b,tem);
    // }

    // double temp[4];
    // _mm256_storeu_pd(temp,tem);
    // result = result + temp[0] + temp[1] + temp[2] + temp[3];
    
    return result;
}