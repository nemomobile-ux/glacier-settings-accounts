# Glacier Accounts components

A QML module for accessing accounts and performing single-sign-on with accounts on Glacier/NemoMobile.

This is a Qt6 port of [sailfish-components-accounts](https://github.com/sailfishos/sailfish-components-accounts), adapted for Glacier.

## Build

```sh
cmake -S . -B build -DWITH_BUTEO=OFF
cmake --build build
cmake --install build
```

## QML module

```qml
import Glacier.Accounts 1.0
```

Provides account types (`Account`, `AccountManager`, `AccountModel`, `Provider*`, `Service*`, `SignInParameters`, `AccountAuthenticator`, `AccountValue`) and UI components (`AccountProviderPicker`, `AccountsListView`, `AccountsFlowView`, `AccountIcon`).
