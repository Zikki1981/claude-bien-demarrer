export type Overrun = { lines: number; limit: number } | null

declare module 'claude-code' {
  interface PluginState {
    'reponse-courte': { overrun: Overrun }
  }
}
