import SCLAlertViewObjC

// Touches the public API so a broken module map or header fails the build
func makeAlert() -> SCLAlertView {
    let alert = SCLAlertView(newWindow: ())
    alert.addButton("OK") {}
    return alert
}
