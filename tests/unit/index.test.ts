/**
 * パッケージの入口 (src/index.ts) から、公開する API が出ていることを確かめる
 */

import * as browser from '../../src/index';
import * as clipboard from '../../src/clipboard';
import * as localStorage from '../../src/localStorage';
import * as push from '../../src/push';

describe('@nagiyu/browser', () => {
  describe('入口から出すもの', () => {
    it.each([
      ['readFromClipboard', clipboard.readFromClipboard],
      ['writeToClipboard', clipboard.writeToClipboard],
      ['getItem', localStorage.getItem],
      ['setItem', localStorage.setItem],
      ['removeItem', localStorage.removeItem],
      ['subscribePush', push.subscribePush],
      ['isPushSupported', push.isPushSupported],
      ['registerServiceWorker', push.registerServiceWorker],
      ['getPushSubscription', push.getPushSubscription],
      ['refreshPushSubscription', push.refreshPushSubscription],
      ['unsubscribePush', push.unsubscribePush],
      ['PUSH_ERROR_MESSAGES', push.PUSH_ERROR_MESSAGES],
    ])('%s を元のモジュールのものとして出す', (name, original) => {
      expect(browser[name as keyof typeof browser]).toBe(original);
    });

    it('上に挙げたもの以外を出さない', () => {
      expect(Object.keys(browser).sort()).toEqual(
        [
          'readFromClipboard',
          'writeToClipboard',
          'getItem',
          'setItem',
          'removeItem',
          'subscribePush',
          'isPushSupported',
          'registerServiceWorker',
          'getPushSubscription',
          'refreshPushSubscription',
          'unsubscribePush',
          'PUSH_ERROR_MESSAGES',
        ].sort()
      );
    });
  });
});
