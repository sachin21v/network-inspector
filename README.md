# NetworkInspector
Network Inspector Can be used to inspect all api calls, copy and share api call details.

Use NetworkInspector in Your App

In AppDelegate.swift or SceneDelegate.swift: (Only Enable in Debug Builds)

    NetworkInspector.shared.startIntercepting()
    
To view network logs:

    let networkInspectorVC = NetworkInspectorViewController()
    let nav = UINavigationController(rootViewController: networkInspectorVC)
    nav.modalPresentationStyle = .fullScreen
    present(nav, animated: true)

