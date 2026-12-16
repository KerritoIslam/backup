/* Random Utilities Script
 * A small, dependency-free collection of random generators.
 * Run with Node.js:   node random_script.js
 * Or paste into a browser console.
 */

"use strict";

// --- Seeded PRNG (mulberry32) for reproducible randomness --------------------
function mulberry32(seed) {
  let t = seed >>> 0;
  return function () {
    t += 0x6d2b79f5;
    let r = Math.imul(t ^ (t >>> 15), 1 | t);
    r ^= r + Math.imul(r ^ (r >>> 7), 61 | r);
    return ((r ^ (r >>> 14)) >>> 0) / 4294967296;
  };
}

// --- Random helpers ---------------------------------------------------------
const Random = {
  int(min, max) {
    min = Math.ceil(min);
    max = Math.floor(max);
    return Math.floor(Math.random() * (max - min + 1)) + min;
  },
  float(min = 0, max = 1) {
    return Math.random() * (max - min) + min;
  },
  pick(arr) {
    if (!arr || !arr.length) return undefined;
    return arr[this.int(0, arr.length - 1)];
  },
  shuffle(arr) {
    const a = arr.slice();
    for (let i = a.length - 1; i > 0; i--) {
      const j = this.int(0, i);
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a;
  },
  bool(probability = 0.5) {
    return Math.random() < probability;
  },
  hexColor() {
    return "#" + Math.floor(Math.random() * 0xffffff).toString(16).padStart(6, "0");
  },
  uuid() {
    // RFC4122 v4-ish
    return "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx".replace(/[xy]/g, (c) => {
      const r = (Math.random() * 16) | 0;
      const v = c === "x" ? r : (r & 0x3) | 0x8;
      return v.toString(16);
    });
  },
};

// --- Generators -------------------------------------------------------------
function randomPassword(length = 16) {
  const chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*()-_=+";
  let out = "";
  for (let i = 0; i < length; i++) out += chars[Random.int(0, chars.length - 1)];
  return out;
}

function randomDice(sides = 6, count = 1) {
  const rolls = [];
  for (let i = 0; i < count; i++) rolls.push(Random.int(1, sides));
  return { rolls, total: rolls.reduce((a, b) => a + b, 0) };
}

const QUOTES = [
  "The only way to do great work is to love what you do.",
  "Simplicity is the soul of efficiency.",
  "Talk is cheap. Show me the code.",
  "First, solve the problem. Then, write the code.",
  "Code is like humor. When you have to explain it, it's bad.",
];

function randomQuote() {
  return Random.pick(QUOTES);
}

function randomName() {
  const first = ["Ada", "Grace", "Linus", "Margaret", "Alan", "Dennis", "Barbara", "Tim"];
  const last = ["Lovelace", "Hopper", "Torvalds", "Hamilton", "Turing", "Ritchie", "Liskov", "Berners-Lee"];
  return `${Random.pick(first)} ${Random.pick(last)}`;
}

// --- Demo output ------------------------------------------------------------
function demo() {
  console.log("== Random Utilities Demo ==");
  console.log("Random int (1-100):", Random.int(1, 100));
  console.log("Random float (0-1):", Random.float().toFixed(4));
  console.log("Random bool:", Random.bool());
  console.log("Random hex color:", Random.hexColor());
  console.log("Random UUID:", Random.uuid());
  console.log("Random password:", randomPassword(20));
  console.log("Dice (2d6):", JSON.stringify(randomDice(6, 2)));
  console.log("Shuffled [1..5]:", Random.shuffle([1, 2, 3, 4, 5]));
  console.log("Random quote:", randomQuote());
  console.log("Random name:", randomName());
  console.log("Random pick from array:", Random.pick(["apple", "banana", "cherry"]));

  // Seeded reproducible sequence
  const rng = mulberry32(12345);
  const seq = Array.from({ length: 5 }, () => Math.floor(rng() * 100));
  console.log("Seeded sequence (seed 12345):", seq);
}

// Export for module use, run demo when executed directly.
if (typeof module !== "undefined" && module.exports) {
  module.exports = { Random, randomPassword, randomDice, randomQuote, randomName, mulberry32 };
  if (require.main === module) demo();
} else {
  // Browser / global
  if (typeof window !== "undefined") window.RandomUtils = { Random, randomPassword, randomDice, randomQuote, randomName, mulberry32 };
  demo();
}
