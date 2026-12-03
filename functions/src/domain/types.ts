export type Phase = 'lobby' | 'countdown' | 'question' | 'reveal' | 'finished';

export interface RoomSettings {
  questionCount: number;
  category: string | null;
  maxPlayers: number;
  questionDurationMs: number;
  revealMs: number;
  countdownMs: number;
}

export interface PublicQuestion {
  id: string;
  prompt: string;
  options: string[];
  category: string;
  difficulty: string;
}

export interface PrivateQuestion extends PublicQuestion {
  correctIndex: number;
  explanation: string;
}

export interface RoundResult {
  optionIndex: number | null;
  correct: boolean;
  points: number;
}

export interface Reveal {
  correctIndex: number;
  explanation: string;
  correctCount: number;
  results: Record<string, RoundResult>;
}

export interface Standing {
  uid: string;
  displayName: string;
  avatarKey: string;
  score: number;
  correctCount: number;
  rank: number;
}

/** rooms/{roomId}. Times are milliseconds since epoch (server clock). */
export interface Room {
  code: string;
  hostUid: string;
  phase: Phase;
  stateVersion: number;
  languageCode: string;
  settings: RoomSettings;
  memberCount: number;
  createdAt: number;
  expiresAt: number;
  round: number;
  roundCount: number;
  question: PublicQuestion | null;
  questionStartedAt: number | null;
  deadline: number | null;
  phaseEndsAt: number | null;
  answeredCount: number;
  reveal: Reveal | null;
  standings: Standing[] | null;
}

/** rooms/{roomId}/members/{uid} */
export interface Member {
  uid: string;
  displayName: string;
  avatarKey: string;
  joinedAt: number;
  ready: boolean;
  score: number;
  correctCount: number;
  totalResponseMs: number;
  answeredRound: number;
}

/** rooms/{roomId}/answers/{round}_{uid} (server only) */
export interface Answer {
  uid: string;
  round: number;
  optionIndex: number;
  correct: boolean;
  points: number;
  responseMs: number;
  clientActionId: string;
  submittedAt: number;
}
