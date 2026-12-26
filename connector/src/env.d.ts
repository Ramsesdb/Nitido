// The two keys are secrets typed in the Cloudflare dashboard, never in the repo
declare namespace Cloudflare {
  interface GlobalProps {
    mainModule: typeof import("./index");
    durableNamespaces: "Mailbox";
  }
  interface Env {
    CLAVE_IA?: string;
    CLAVE_APP?: string;
    BUZON: DurableObjectNamespace<import("./mailbox").Mailbox>;
  }
}
interface Env extends Cloudflare.Env {}
