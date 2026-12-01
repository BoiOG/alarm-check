import { Alarm } from './models.js';
import { Tracker } from './achievements.js';

export const loadAlarms = storage => JSON.parse(storage.getItem('alarms') ?? '[]').map(a => new Alarm(a));
export const saveAlarms = (storage, alarms) => storage.setItem('alarms', JSON.stringify(alarms));
export const loadTracker = storage => new Tracker(JSON.parse(storage.getItem('tracker') ?? '{}'));
export const saveTracker = (storage, tracker) => storage.setItem('tracker', JSON.stringify(tracker));
