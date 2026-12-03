import { initializeApp } from 'firebase-admin/app';
import { setGlobalOptions } from 'firebase-functions/v2';
import { HttpsError, onCall, type CallableRequest } from 'firebase-functions/v2/https';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { REGION } from './config';
import * as rooms from './rooms';

initializeApp();
setGlobalOptions({ region: REGION, maxInstances: 20 });

type Handler = (uid: string, data: Record<string, unknown>) => Promise<unknown>;

/**
 * Callable wrapper: requires sign-in, passes a plain data object. minInstances
 * keeps latency-critical functions warm in production (BRD 10.5).
 */
function callable(handler: Handler, opts: { warm?: boolean } = {}) {
  return onCall(
    { minInstances: opts.warm && !process.env.FUNCTIONS_EMULATOR ? 1 : 0 },
    async (req: CallableRequest<unknown>) => {
      const uid = req.auth?.uid;
      if (!uid) throw new HttpsError('unauthenticated', 'sign-in-required', { reason: 'sign-in-required' });
      const data = req.data && typeof req.data === 'object' ? (req.data as Record<string, unknown>) : {};
      return handler(uid, data);
    },
  );
}

export const createRoom = callable(rooms.createRoom);
export const joinRoom = callable(rooms.joinRoom);
export const leaveRoom = callable(rooms.leaveRoom);
export const setReady = callable(rooms.setReady);
export const startMatch = callable(rooms.startMatch);
export const submitAnswer = callable(rooms.submitAnswer, { warm: true });
export const advanceRound = callable(rooms.advanceRound, { warm: true });
export const rematch = callable(rooms.rematch);

export const cleanupRooms = onSchedule('every 60 minutes', async () => {
  await rooms.cleanupExpiredRooms();
});
