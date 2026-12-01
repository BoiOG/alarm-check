export const allPuzzles = ['simon', 'binary', 'memory', 'odd'];
export const puzzleNames = { simon: 'Simon Says', binary: 'Binary Decoder', memory: 'Memory Match', odd: 'Odd One Out' };
export const two = n => String(n).padStart(2, '0');
export const dateStr = d => `${d.getFullYear()}-${two(d.getMonth() + 1)}-${two(d.getDate())}`;

export class Alarm {
  constructor({ id, hour, minute, label = '', enabled = true, puzzles = ['binary'], lastRang = null }) {
    Object.assign(this, { id, hour, minute, label, enabled, puzzles: [...puzzles], lastRang });
  }

  timeText() {
    return `${this.hour % 12 || 12}:${two(this.minute)} ${this.hour < 12 ? 'AM' : 'PM'}`;
  }

  shouldRing(now) {
    return this.enabled && now.getHours() === this.hour && now.getMinutes() === this.minute && this.lastRang !== dateStr(now);
  }
}
