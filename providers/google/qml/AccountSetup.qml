/*
 * Copyright (C) 2023-2025 Chupligin Sergey (NeoChapay) <neochapay@gmail.com>
 *
 * You may use this file under the terms of the BSD license as follows:
 *
 * "Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are
 * met:
 *   * Redistributions of source code must retain the above copyright
 *     notice, this list of conditions and the following disclaimer.
 *   * Redistributions in binary form must reproduce the above copyright
 *     notice, this list of conditions and the following disclaimer in
 *     the documentation and/or other materials provided with the
 *     distribution.
 *   * Neither the name of Nemo Mobile nor the names of its contributors
 *     may be used to endorse or promote products derived from this
 *     software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
 * A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
 * OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
 * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
 * LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE."
 */

import QtQuick
import Nemo.Controls
import QtWebEngine

Item {
    id: root

    signal authCodeReceived(string code)
    signal authFailed(string error)

    property string redirectUri: "http://127.0.0.1:8080/"

    function openUrl(url) {
        webView.visible = true
        webView.url = url
    }

    WebEngineView {
        id: webView
        anchors.fill: parent

        onUrlChanged: {
            var urlString = url.toString()
            var isRedirect = urlString.indexOf(root.redirectUri) === 0
                    || urlString.indexOf("http://127.0.0.1") === 0
                    || urlString.indexOf("http://localhost") === 0
            if (!isRedirect)
                return

            var codeMatch = urlString.match(/[?&]code=([^&]+)/)
            if (codeMatch && codeMatch.length > 1) {
                webView.stop()
                webView.visible = false
                root.authCodeReceived(decodeURIComponent(codeMatch[1]))
                return
            }

            var errorMatch = urlString.match(/[?&]error=([^&]+)/)
            if (errorMatch && errorMatch.length > 1) {
                webView.stop()
                webView.visible = false
                root.authFailed(decodeURIComponent(errorMatch[1]))
            }
        }
    }
}
