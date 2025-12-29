'use strict';

function countPrimes(max) {
  if (max <= 2) return 0;
  if (max <= 3) return 1;

  var count = 2;
  var n = 5;
  var nstep = 2;

  while (n < max) {
    var i = 5;
    while (i * i <= n && n % i !== 0 && n % (i + 2) !== 0) {
      i = i + 6;
    }
    if (i * i > n) count = count + 1;

    n = n + nstep;
    nstep = 6 - nstep;
  }
  return count;
}

var globalSum = 0;

function bench(max, iterations) {
  for (var w = 0; w < 10; w++) globalSum += countPrimes(max);
  var start = Date.now();
  for (var j = 0; j < iterations; j++) globalSum += countPrimes(max);
  return Date.now() - start;
}

console.log('=== Node.js V8 - countPrimes ===\n');

var t1 = bench(10000, 100);
console.log('countPrimes(10000) x100: ' + t1 + 'ms');

var t2 = bench(100000, 20);
console.log('countPrimes(100000) x20: ' + t2 + 'ms');

var t3 = bench(1000000, 2);
console.log('countPrimes(1000000) x2: ' + t3 + 'ms');

console.log('\nglobalSum=' + globalSum);
