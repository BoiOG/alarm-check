import { dateStr } from './models.js';

export const achievementList = [
  ['early_bird', 'Early Bird', 'Finish an alarm within 5 minutes of it going off', '🐦'],
  ['first_mistake', 'First Mistake', 'Get a puzzle wrong for the first time', '🙈'],
  ['perfect_run', 'Perfect Run', 'Finish an alarm without any mistakes', '💯'],
  ['brain_power', 'Brain Power', 'Solve a Binary Decoder', '🧠'],
  ['memory_master', 'Memory Master', 'Finish a Memory Match', '🃏'],
  ['sharp_eyes', 'Sharp Eyes', 'Solve an Odd One Out', '👀'],
  ['simon_champion', 'Simon Champion', 'Beat Simon Says', '🎵'],
  ['consistency', 'Consistency', 'Finish alarms 3 days in a row', '📅'],
  ['puzzle_veteran', 'Puzzle Veteran', 'Solve 25 puzzles', '🏅'],
  ['wake_up_warrior', 'Wake-Up Warrior', 'Finish 10 alarms', '⚔️'],
].map(([id, name, desc, icon]) => ({ id, name, desc, icon }));
export const findAchievement = id => achievementList.find(a => a.id === id);
const puzzleAchievement = { binary: 'brain_power', memory: 'memory_master', odd: 'sharp_eyes', simon: 'simon_champion' };

export class Tracker {
  constructor({ puzzlesDone = 0, alarmsDone = 0, mistakes = 0, streak = 0, lastDay = null, unlocked = {} } = {}) {
    Object.assign(this, { puzzlesDone, alarmsDone, mistakes, streak, lastDay, unlocked: { ...unlocked } });
  }

  unlock(id, now) {
    if (Object.hasOwn(this.unlocked, id)) return [];
    this.unlocked[id] = dateStr(now);
    return [id];
  }

  puzzleSolved(type, now) {
    this.puzzlesDone++;
    const got = puzzleAchievement[type] ? this.unlock(puzzleAchievement[type], now) : [];
    if (this.puzzlesDone >= 25) got.push(...this.unlock('puzzle_veteran', now));
    return got;
  }

  mistakeMade(now) {
    this.mistakes++;
    return this.unlock('first_mistake', now);
  }

  // took is elapsed time in milliseconds.
  alarmFinished({ mistakesThisAlarm, took, now }) {
    this.alarmsDone++;
    const yesterday = new Date(now);
    yesterday.setDate(yesterday.getDate() - 1);
    const today = dateStr(now);
    if (this.lastDay === dateStr(yesterday)) this.streak++;
    else if (this.lastDay !== today) this.streak = 1;
    this.lastDay = today;
    const got = [];
    if (took < 300000) got.push(...this.unlock('early_bird', now));
    if (mistakesThisAlarm === 0) got.push(...this.unlock('perfect_run', now));
    if (this.streak >= 3) got.push(...this.unlock('consistency', now));
    if (this.alarmsDone >= 10) got.push(...this.unlock('wake_up_warrior', now));
    return got;
  }
}
