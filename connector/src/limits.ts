export const DAY_MS = 86_400_000;

/** What the app has not collected is deleted after this time */
export const PROPOSAL_TTL_MS = 30 * DAY_MS;
export const CATALOG_TTL_MS = 30 * DAY_MS;
/** A mark without the data stays this long, to answer about the proposal */
export const TOMBSTONE_TTL_MS = 7 * DAY_MS;
/**
 * The same row sent again this soon is taken for a retry of the call. Later it is
 * another movement, like a second coffee: the app marks it if it looks repeated.
 */
export const REPEAT_WINDOW_MS = 10 * 60_000;

export const MAX_ROWS_PER_CALL = 100;
export const MAX_PENDING = 500;

/** Per day, from 00:00 UTC */
export const DAILY_LIMITS = {
  /** Calls to the tools of the AI */
  aiCalls: 300,
  /** Rows sent to proponer_movimientos, valid or not */
  aiRows: 1000,
  /** Requests of the app, except the one that wipes the mailbox */
  app: 2000,
};

export const MAX_MCP_BYTES = 256 * 1024;
export const MAX_APP_BYTES = 128 * 1024;

export const MIN_KEY_LENGTH = 32;

/** Older dates are taken for a typing mistake */
export const MIN_DATE = "2000-01-01";
