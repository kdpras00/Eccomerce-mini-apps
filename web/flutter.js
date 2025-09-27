// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

if (!_flutter) {
  var _flutter = {};
}
_flutter.loader = null;

(function () {
  "use strict";

  const baseUri = ensureTrailingSlash(getBaseURI());

  function getBaseURI() {
    const base = document.querySelector("base");
    return (base && base.href) || "";
  }

  function ensureTrailingSlash(uri) {
    if (uri == "") {
      return uri;
    }
    return uri.endsWith("/") ? uri : `${uri}/`;
  }

  /**
   * Wraps `promise` in a timeout of the given `duration` in ms.
   *
   * Resolves/rejects with whatever the original `promises` does, or rejects
   * if `promise` takes longer to complete than `duration`. In that case,
   * `debugName` is used to compose a legible error message.
   *
   * If `duration` is < 0, the original `promise` is returned unchanged.
   * @param {Promise} promise
   * @param {number} duration
   * @param {string} debugName
   * @returns {Promise} a wrapped promise.
   */
  async function timeout(promise, duration, debugName) {
    if (duration < 0) {
      return promise;
    }
    let timeoutId;
    const _clock = new Promise((resolve, reject) => {
      timeoutId = setTimeout(() => {
        reject(
          new Error(
            `${
              debugName ?? "Operation"
            } timed out after ${duration} ms.`
          )
        );
      }, duration);
    });

    await Promise.race([promise, _clock]);
    clearTimeout(timeoutId);
  }

  /**
   * Handles the creation of a TrustedTypes `policy` that validates URLs based
   * on an (optional) incoming array of RegExes.
   */
  class FlutterTrustedTypesPolicy {
    /**
     * Constructs the policy.
     * @param {[RegExp]} validPatterns the patterns to test URLs
     * @param {String} policyName the policy name (optional)
     */
    constructor(validPatterns, policyName = "flutter-js") {
      const patterns = validPatterns || [
        /\.js$/,
      ];
      if (window.trustedTypes) {
        this.policy = trustedTypes.createPolicy(policyName, {
          createScriptURL: function(url) {
            const parsed = new URL(url, window.location);
            const file = parsed.pathname.split("/").pop();
            const matches = patterns.some((pattern) => pattern.test(file));
            if (matches) {
              return parsed.toString();
            }
            console.error(
              "URL rejected by TrustedTypes policy",
              policyName, ":", url, "(download prevented)");
          }
        });
      }
    }

    /**
     * Returns the URL for the script after validating it with TrustedTypes.
     * @param {String} url the script URL
     * @returns {String} the URL (or a TrustedScriptURL object)
     */
    createScriptURL(url) {
      return this.policy ? this.policy.createScriptURL(url) : url;
    }
  }

  /**
   * Handles loading/reloading Flutter's service worker, if configured.
   *
   * @see: https://developers.google.com/web/fundamentals/primers/service-workers
   */
  class FlutterServiceWorkerLoader {
    /**
     * Injects a TrustedTypesPolicy (or undefined if the feature is not supported).
     * @param {TrustedTypesPolicy | undefined} policy
     */
    setTrustedTypesPolicy(policy) {
      this._ttPolicy = policy;
    }

    /**
     * Returns a Promise that resolves when the latest Flutter service worker,
     * configured by `settings` has been loaded and activated.
     *
     * Otherwise, the promise is rejected with an error message.
     * @param {*} settings Service worker settings
     * @returns {Promise} that resolves when the latest serviceWorker is ready.
     */
    loadServiceWorker(settings) {
      if (settings == null) {
        // In the future, settings = null -> uninstall service worker?
        console.debug("Null serviceWorker configuration. Skipping.");
        return Promise.resolve();
      }
      if (!("serviceWorker" in navigator)) {
        let errorMessage = "Service Worker API unavailable.";
        if (!window.isSecureContext) {
          errorMessage += "\nThe current context is NOT secure."
          errorMessage += "\nRead more: https://developer.mozilla.org/en-US/docs/Web/Security/Secure_Contexts";
        }
        return Promise.reject(
          new Error(errorMessage));
      }
      const {
        serviceWorkerVersion,
        serviceWorkerUrl = `${baseUri}flutter_service_worker.js?v=${serviceWorkerVersion}`,
        timeoutMillis = 4000,
      } = settings;

      // Apply the TrustedTypes policy, if present.
      let url = serviceWorkerUrl;
      if (this._ttPolicy != null) {
        url = this._ttPolicy.createScriptURL(url);
      }

      const serviceWorkerActivation = navigator.serviceWorker
        .register(url)
        .then(this._getNewServiceWorker)
        .then(this._waitForServiceWorkerActivation);

      // Timeout race promise
      return timeout(
        serviceWorkerActivation,
        timeoutMillis,
        "prepareServiceWorker"
      );
    }

    /**
     * Returns the latest service worker for the given `serviceWorkerRegistrationPromise`.
     *
     * This might return the current service worker, if there's no new service worker
     * awaiting to be installed/updated.
     *
     * @param {Promise<ServiceWorkerRegistration>} serviceWorkerRegistrationPromise
     * @returns {Promise<ServiceWorker>}
     */
    async _getNewServiceWorker(serviceWorkerRegistrationPromise) {
      const reg = await serviceWorkerRegistrationPromise;

      if (!reg.active && (reg.installing || reg.waiting)) {
        // No active web worker and we have installed or are installing
        // one for the first time. Simply wait for it to activate.
        console.debug("Installing/Activating first service worker.");
        return reg.installing || reg.waiting;
      } else if (!reg.active.scriptURL.endsWith(serviceWorkerVersion)) {
        // When the app updates the serviceWorkerVersion changes, so we
        // need to ask the service worker to update.
        return reg.update().then((newReg) => {
          return newReg.installing || newReg.waiting || newReg.active;
        });
      } else {
        console.debug("Loading from existing service worker.");
        return reg.active;
      }
    }

    /**
     * Returns a Promise that resolves when the `latestServiceWorker` finishes its
     * activation.
     *
     * @param {Promise<ServiceWorker>} latestServiceWorkerPromise
     * @returns {Promise<void>}
     */
    async _waitForServiceWorkerActivation(latestServiceWorkerPromise) {
      const serviceWorker = await latestServiceWorkerPromise;

      if (!serviceWorker || serviceWorker.state == "activated") {
        if (!serviceWorker) {
          return Promise.reject(new Error("Cannot activate a null service worker!"));
        } else {
          console.debug("Service worker already active.");
          return Promise.resolve();
        }
      }
      return new Promise((resolve, _) => {
        serviceWorker.addEventListener("statechange", () => {
          if (serviceWorker.state == "activated") {
            console.debug("Activated new service worker.");
            resolve();
          }
        });
      });
    }
  }

  /**
   * Handles loading/reloading Flutter's entrypoint from a trusted script URL.
   *
   * This object has a similar API to the `FlutterServiceWorkerLoader`, but
   * instead of downloading a service worker, it downloads and executes the
   * Flutter entrypoint.
   */
  class FlutterEntrypointLoader {
    /**
     * Injects a TrustedTypesPolicy (or undefined if the feature is not supported).
     * @param {TrustedTypesPolicy | undefined} policy
     */
    setTrustedTypesPolicy(policy) {
      this._ttPolicy = policy;
    }

    /**
     * Loads flutter main entrypoint JavaScript code from the specified `entrypointUrl`,
     * and calls the `onEntrypointLoaded` callback with an object containing the
     * following methods:
     *
     * - `engineInitializer.initializeEngine(config)`: Initializes the Flutter engine (see
     *   https://github.com/flutter/engine/blob/main/lib/web_ui/lib/src/engine/js_interop/js_loader.dart#L78)
     *   and returns a Promise that resolves with an `appRunner` object.
     * - `appRunner.runApp()`: Runs the Flutter app (see
     *   https://github.com/flutter/engine/blob/main/lib/web_ui/lib/src/engine/js_interop/js_loader.dart#L144)
     *   and returns a Promise that resolves when the app is running.
     *
     * @param {String} entrypointUrl the URL of the script that will initialize
     *                 Flutter.
     * @param {Function} onEntrypointLoaded a callback that will be called with
     *                   an EngineInitializer object once the entrypoint is loaded.
     * @returns {Promise | undefined} a Promise that resolves when the entrypoint is
     *                               loaded, or undefined if `onEntrypointLoaded` is
     *                               called synchronously.
     */
    async loadEntrypoint(entrypointUrl, onEntrypointLoaded) {
      const url = entrypointUrl || `${baseUri}main.dart.js`;
      let scriptTag = document.createElement("script");
      scriptTag.type = "application/javascript";
      // Apply the TrustedTypes policy, if present.
      let trustedUrl = url;
      if (this._ttPolicy != null) {
        trustedUrl = this._ttPolicy.createScriptURL(url);
      }
      scriptTag.src = trustedUrl;

      return new Promise((resolve, reject) => {
        scriptTag.addEventListener("error", (e) => {
          reject(new Error(`Failed to load script at ${scriptTag.src}`));
        });
        scriptTag.addEventListener("load", (e) => {
          resolve();
        });
        document.body.append(scriptTag);
      }).then(() => {
        // Call the onEntrypointLoaded callback.
        onEntrypointLoaded({
          engineInitializer: window._flutterEngineInitializer,
          appRunner: window._flutterAppRunner,
        });
      });
    }
  }

  /**
   * The public interface of _flutter.loader. Used by Flutter to load and
   * initialize the Flutter engine.
   */
  class FlutterLoader {
    /**
     * Initializes the Flutter web app.
     * @param {*} options
     * @returns {Promise} a Promise that resolves when the Flutter app is ready.
     */
    async initialize(options) {
      // Need to wait for all the scripts to be loaded.
      // Wait a few milliseconds for the DOM to be ready.
      await new Promise((resolve) => setTimeout(resolve, 10));

      const {
        entrypointUrl = "main.dart.js",
        onEntrypointLoaded,
        serviceWorker,
      } = options || {};

      const entrypointLoader = new FlutterEntrypointLoader();
      // The trusted types policy for the entrypoint loader is global.
      entrypointLoader.setTrustedTypesPolicy(
        _flutter.loader._ttPolicy
      );
      // The service worker loader will need the trusted types policy.
      const serviceWorkerLoader = new FlutterServiceWorkerLoader();
      serviceWorkerLoader.setTrustedTypesPolicy(
        _flutter.loader._ttPolicy
      );
      // First, load the service worker if configured.
      await serviceWorkerLoader.loadServiceWorker(serviceWorker);

      // Then, load the entrypoint and call the onEntrypointLoaded callback.
      await entrypointLoader.loadEntrypoint(entrypointUrl, onEntrypointLoaded);
    }
  }

  _flutter.loader = new FlutterLoader();
  // Create a default Trusted Types policy for flutter.js
  _flutter.loader._ttPolicy = new FlutterTrustedTypesPolicy(undefined, "flutter-js");
})();