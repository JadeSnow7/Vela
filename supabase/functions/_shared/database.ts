import { HttpError } from "../journal-feedback/backend.ts";
import type { Key } from "../journal-feedback/providers.ts";
export class Database {
  readonly key: Key;
  readonly owner: string;
  readonly token: string;
  constructor(key: Key, owner: string, token: string) {
    this.key = key;
    this.owner = owner;
    this.token = token;
  }
  async db(path: string, method = "GET", body?: unknown, admin = false) {
    const apiKey = this.key(
      admin ? "SUPABASE_SERVICE_ROLE_KEY" : "SUPABASE_ANON_KEY",
    );
    const res = await fetch(this.key("SUPABASE_URL") + "/rest/v1/" + path, {
      method,
      headers: {
        apikey: apiKey,
        Authorization: admin ? "Bearer " + apiKey : this.token,
        "content-type": "application/json",
      },
      body: JSON.stringify(body),
    });
    if (!res.ok) {
      throw new HttpError(
        500,
        "Storage HTTP " + res.status + " (" + path.split("?")[0] + ")",
      );
    }
    const raw = await res.text();
    return raw ? JSON.parse(raw) : null;
  }
}
