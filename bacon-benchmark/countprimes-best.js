/**
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 *
 * @flow
 */

'use strict';

// Best version - V11 with 6k±1 wheel
function countPrimes(max: number): number {
  if (max <= 2) return 0;
  if (max <= 3) return 1;

  var count: number = 2;  // 2 and 3 are prime
  var n: number = 5;
  var nstep: number = 2;  // alternates 2,4 to skip multiples of 2 and 3

  while (n < max) {
    // Trial division using 6k±1 pattern
    var i: number = 5;
    while (i * i <= n && n % i !== 0 && n % (i + 2) !== 0) {
      i = i + 6;
    }
    if (i * i > n) count = count + 1;

    n = n + nstep;
    nstep = 6 - nstep;
  }
  return count;
}

// Larger benchmark
var globalSum: number = 0;

function bench(max: number, iterations: number): number {
  var w: number = 0;
  while (w < 10) {
    globalSum = globalSum + countPrimes(max);
    w = w + 1;
  }

  var start: number = Date.now();
  var j: number = 0;
  while (j < iterations) {
    globalSum = globalSum + countPrimes(max);
    j = j + 1;
  }
  return Date.now() - start;
}

print('=== Static Hermes Typed - countPrimes ===');
print('');

var t1: number = bench(10000, 100);
print('countPrimes(10000) x100: ' + String(t1) + 'ms');

var t2: number = bench(100000, 20);
print('countPrimes(100000) x20: ' + String(t2) + 'ms');

var t3: number = bench(1000000, 2);
print('countPrimes(1000000) x2: ' + String(t3) + 'ms');

print('');
print('globalSum=' + String(globalSum));
