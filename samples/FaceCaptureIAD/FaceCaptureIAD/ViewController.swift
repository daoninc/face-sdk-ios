//
//  ViewController.swift
//
//  Created by Mortensen, Jonny on 10/23/24.
//

import UIKit
import DaonFaceSDK
import DaonFaceCapture

class ViewController: UIViewController {

    @IBOutlet var captureButton: UIButton!
    @IBOutlet var optionsButton: UIButton!
    @IBOutlet var imageView : UIImageView!
    @IBOutlet var messageLabel : UILabel!

    var controller: DFSCameraController?

    // Options
    var optionMedicalMaskDetection: Bool = false
    var optionHighQuality: Bool = false
    var optionDeviceUprightDetection: Bool = false
    var optionConfirmPhoto: Bool = true
    var optionShowOval: Bool = false
    var optionAutoCapture: Bool = true
    var optionAlwaysFail: Bool = false
    var optionCustomView: Bool = false
    var optionTrueDepthCheck: Bool = true
    var optionTrueDepthMatching: Bool = true

    // Custom view support
    var startButton: UIButton? = nil
    var retryButton: UIButton? = nil
    var confirmButton: UIButton? = nil
    var statusLabel: UILabel? = nil
    var busyIndicator: UIActivityIndicatorView = UIActivityIndicatorView(style: .large)

    var oval = OvalMaskView()

    var image: UIImage?
    var data: Data?
    private var trueDepthProbePayloadSize: Int?

    override func viewDidLoad() {
        super.viewDidLoad()

        NotificationCenter.default.addObserver(self, selector: #selector(willResignActive),
                                               name: UIApplication.willResignActiveNotification, object: nil)
        // Create capture controller
        controller = DFSCameraController()
        controller?.delegate = self
    }

    @objc func willResignActive() {
        controller?.stopCapture()
    }

    @IBAction func optionsButtonTapped(_ sender: Any) {
        let alert = UIAlertController(title: "Options", message: nil, preferredStyle: .actionSheet)

        let on = optionMedicalMaskDetection ? "On" : "Off"
        let maskAction = UIAlertAction(title: "Medical mask: \(on)", style: .default) { _ in
            self.optionMedicalMaskDetection = !self.optionMedicalMaskDetection
        }

        let quality = optionHighQuality ? "High" : "Low"
        let qualityAction = UIAlertAction(title: "Quality: \(quality)", style: .default) { _ in
            self.optionHighQuality = !self.optionHighQuality
        }

        let upright = optionDeviceUprightDetection ? "On" : "Off"
        let uprightAction = UIAlertAction(title: "Upright detection: \(upright)", style: .default) { _ in
            self.optionDeviceUprightDetection = !self.optionDeviceUprightDetection
        }

        let confirm = optionConfirmPhoto ? "Yes" : "No"
        let confirmAction = UIAlertAction(title: "Confirm photo: \(confirm)", style: .default) { _ in
            self.optionConfirmPhoto = !self.optionConfirmPhoto
        }

        let oval = optionShowOval ? "Yes" : "No"
        let showOvalAction = UIAlertAction(title: "Show oval: \(oval)", style: .default) { _ in
            self.optionShowOval = !self.optionShowOval
        }

        let captureMode = optionAutoCapture ? "Auto" : "Manual"
        let captureModeAction = UIAlertAction(title: "Capture mode: \(captureMode)", style: .default) { _ in
            self.optionAutoCapture = !self.optionAutoCapture
        }

        let fail = optionAlwaysFail ? "Yes" : "No"
        let failAction = UIAlertAction(title: "Always fail: \(fail)", style: .default) { _ in
            self.optionAlwaysFail = !self.optionAlwaysFail
        }

        let customView = optionCustomView ? "Yes" : "No"
        let customViewAction = UIAlertAction(title: "Custom view: \(customView)", style: .default) { _ in
            self.optionCustomView = !self.optionCustomView
            self.optionShowOval = false
        }

        let trueDepthCheck = optionTrueDepthCheck ? "On" : "Off"
        let trueDepthCheckAction = UIAlertAction(title: "TrueDepth check: \(trueDepthCheck)", style: .default) { _ in
            self.optionTrueDepthCheck = !self.optionTrueDepthCheck
        }

        let trueDepthMatching = optionTrueDepthMatching ? "On" : "Off"
        let trueDepthMatchingAction = UIAlertAction(title: "Matching: \(trueDepthMatching)", style: .default) { _ in
            self.optionTrueDepthMatching = !self.optionTrueDepthMatching
        }

        alert.addAction(maskAction)
        alert.addAction(qualityAction)
        alert.addAction(uprightAction)
        alert.addAction(confirmAction)
        if !self.optionCustomView {
            alert.addAction(showOvalAction)
        }
        alert.addAction(captureModeAction)
        alert.addAction(failAction)
        alert.addAction(customViewAction)
        alert.addAction(trueDepthCheckAction)
        alert.addAction(trueDepthMatchingAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        self.show(alert, sender: self)
    }

    @IBAction func captureButtonTapped(_ sender: Any) {

        trueDepthProbePayloadSize = nil

        // Set options
        // Payload quality does not select the live frame's analysis resolution.
        controller?.setQuality(optionHighQuality ? DFSCameraController.Quality.high : DFSCameraController.Quality.low)
        controller?.setMedicalMaskDetection(optionMedicalMaskDetection)
        controller?.setDeviceUprightDetection(optionDeviceUprightDetection)
        controller?.setAllowConfirmation(optionConfirmPhoto)
        controller?.showOverlay(optionShowOval)
        controller?.setCaptureMode(optionAutoCapture ? .automatic : .manual)
        controller?.showMessages(!optionCustomView)
        controller?.setPresentationStyle(optionCustomView ? .fullScreen : .automatic)

        controller?.setParameters([kDFSConfigQualityThresholdEyeDistanceKey: 150,
                                //kDFSConfigQualityThresholdEyeDistanceMaxKey: 245])
                          kDFSConfigQualityThresholdEyeDistanceMaxRatioKey: 0.25])

        controller?.settings.assessmentDelay = 0.75
        controller?.settings.enhancedDetection = false

        controller?.settings.trueDepthAssessment = optionTrueDepthCheck
        controller?.settings.trueDepthRequireIdentityMatch = optionTrueDepthCheck && optionTrueDepthMatching
        controller?.settings.trueDepthMinimumIdentityMatchScore = 0.7
        // Enable payload delivery so `cameraControllerDidCompleteTrueDepthProbe(_:)`
        // can include the serialized payload size in the capture result.
        controller?.settings.trueDepthProbePayloadEnabled = optionTrueDepthCheck
        controller?.settings.trueDepthProbePayloadIncludeImages = false
        controller?.settings.trueDepthProbePayloadImageFormat = .jpg
        controller?.settings.trueDepthAssessmentDuration = 2.0 //1.5

        // Start capture
        controller?.startCapture(self, completion: { image, data, error in

            if let error {
                self.messageLabel.text = "Error: \(error.localizedDescription)"
                self.controller?.stopCapture()
            } else {

                if self.optionCustomView {
                    self.image = image
                    self.data = data

                    if self.optionConfirmPhoto {
                        self.retryButton?.isHidden = false
                        self.confirmButton?.isHidden = false
                        self.statusLabel?.isHidden = true
                    } else {
                        self.confirmCapturedPhoto()
                    }

                } else {
                    self.showResult(image: image, data: data)
                }
            }
        })
    }

    func showResult(image: UIImage?, data: Data?) {

        if let img = image, let payload = data {
            showPayloadInfo(image: img, data: payload)
            submit()
        }

        self.imageView.image = image
    }

    private func submit() {
        print("Submit image to server ...")

        DispatchQueue.global(qos: .userInitiated).async {
            sleep(3)

            DispatchQueue.main.async {
                if self.optionAlwaysFail {
                    self.controller?.setCaptureFailed(message: "Failed", allowRetake: true)
                } else {
                    self.controller?.setCaptureCompleted(message: "Success") {
                        print("capture completed")
                    }
                }
            }
        }
    }

    func showPayloadInfo(image: UIImage, data: Data) {
        let iadMegabytes = Double(data.count) / (1000 * 1000)
        let baseFont = UIFont.preferredFont(forTextStyle: .body)
        let titleDescriptor = baseFont.fontDescriptor.withSymbolicTraits(.traitBold)
            ?? baseFont.fontDescriptor
        let valueDescriptor = baseFont.fontDescriptor.withSymbolicTraits(.traitItalic)
            ?? baseFont.fontDescriptor
        let titleFont = UIFont(descriptor: titleDescriptor, size: baseFont.pointSize)
        let valueFont = UIFont(descriptor: valueDescriptor, size: baseFont.pointSize)
        var rows = [
            (
                title: "IAD Payload:",
                value: String(format: "%.2f MB", iadMegabytes)
            )
        ]

        if let trueDepthProbePayloadSize {
            let dfstMegabytes = Double(trueDepthProbePayloadSize) / (1000 * 1000)
            rows.append(
                (
                    title: "DFST Payload:",
                    value: String(format: "%.2f MB", dfstMegabytes)
                )
            )
        }

        rows.append(
            (
                title: "Photo:",
                value: "\(Int(image.size.width)) x \(Int(image.size.height))"
            )
        )

        let columnSpacing: CGFloat = 12
        let titleColumnWidth = rows.map { row in
            (row.title as NSString).size(withAttributes: [.font: titleFont]).width
        }
        .max() ?? 0
        let valueColumnWidth = rows.map { row in
            (row.value as NSString).size(withAttributes: [.font: valueFont]).width
        }
        .max() ?? 0
        let tableWidth = titleColumnWidth + columnSpacing + valueColumnWidth

        view.layoutIfNeeded()
        let leadingInset = max(0, (messageLabel.bounds.width - tableWidth) / 2)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .left
        paragraphStyle.firstLineHeadIndent = leadingInset
        paragraphStyle.headIndent = leadingInset
        paragraphStyle.tabStops = [
            NSTextTab(
                textAlignment: .left,
                location: leadingInset + titleColumnWidth + columnSpacing,
                options: [:]
            )
        ]
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: titleFont,
            .paragraphStyle: paragraphStyle
        ]
        let valueAttributes: [NSAttributedString.Key: Any] = [
            .font: valueFont,
            .paragraphStyle: paragraphStyle
        ]
        let message = NSMutableAttributedString()

        func appendRow(title: String, value: String) {
            if message.length > 0 {
                message.append(NSAttributedString(string: "\n", attributes: valueAttributes))
            }

            message.append(NSAttributedString(string: "\(title)\t", attributes: titleAttributes))
            message.append(NSAttributedString(string: value, attributes: valueAttributes))
        }

        for row in rows {
            appendRow(title: row.title, value: row.value)
        }
        messageLabel.textAlignment = .left
        messageLabel.attributedText = message
    }

    // CUSTOM VIEW
    //
    // Custom view support code.
    //
    // Not used if custom view is not set.
    //
    // - customView()
    // - createButton()
    // - startButtonClicked()
    // - confirmButtonClicked()
    // - retryButtonClicked()
    // - cancelButtonClicked
    //
    // Implements the DFSCameraControllerDelegate

    private func createCustomView(frame: CGRect) -> UIView {
        let customViewContainer = UIView()
        customViewContainer.autoresizingMask = [.flexibleHeight, .flexibleWidth]

        customViewContainer.frame = CGRect(x: 0, y: 0, width: frame.width, height:frame.height)

        oval.frame = CGRect(x: 0, y: 0, width: frame.width, height:frame.height)

        let buttonXOffset = 20
        let buttonYOffset = 40
        let buttonY = Int(frame.height * 3/4) + buttonYOffset

        let buttonHeight = 40
        let buttonWidth = 140

        statusLabel = UILabel()
        statusLabel?.text = "Get ready to capture your face"
        statusLabel?.frame = CGRect(x: 0, y: buttonY, width: Int(view.frame.width) - 100, height: 60)
        statusLabel?.center.x = view.center.x
        statusLabel?.textAlignment = .center
        statusLabel?.numberOfLines = 3
        statusLabel?.lineBreakMode = .byWordWrapping
        statusLabel?.textColor = .white
        statusLabel?.layer.masksToBounds = true
        statusLabel?.layer.cornerRadius = 8
        statusLabel?.backgroundColor = .black.withAlphaComponent(0.5)
        statusLabel?.isHidden = !optionAutoCapture

        startButton = createButton(title: "Start",
                                   color: .systemBlue,
                                   x: 0,
                                   y: buttonY,
                                   width: buttonWidth,
                                   height: buttonHeight)
        startButton?.center.x = view.center.x

        startButton?.addTarget(self, action: #selector(startButtonClicked), for: .touchUpInside)
        startButton?.isHidden = optionAutoCapture

        retryButton = createButton(title: "Retry",
                                   color: .systemBlue,
                                   x: Int(view.frame.minX) + buttonXOffset,
                                   y: buttonY,
                                   width: buttonWidth,
                                   height: buttonHeight)
        retryButton?.addTarget(self, action: #selector(retryButtonClicked), for: .touchUpInside)
        retryButton?.isHidden = true

        confirmButton = createButton(title: "Confirm",
                                     color: .systemGreen,
                                     x: Int(view.frame.maxX) - buttonWidth - buttonXOffset,
                                     y: buttonY,
                                     width: buttonWidth,
                                     height: buttonHeight)
        confirmButton?.addTarget(self, action: #selector(confirmButtonClicked), for: .touchUpInside)
        confirmButton?.isHidden = true

        let cancelButton = createButton(title: "X",
                                     color: .systemGray,
                                     x: Int(view.frame.minX) + buttonXOffset,
                                     y: buttonHeight,
                                     width: buttonWidth / 2,
                                     height: buttonHeight)
        cancelButton.addTarget(self, action: #selector(cancelButtonClicked), for: .touchUpInside)

        busyIndicator.center = view.center
        busyIndicator.frame.origin.y = CGFloat(buttonY)
        busyIndicator.color = .white

        customViewContainer.addSubview(oval)
        customViewContainer.addSubview(busyIndicator)
        customViewContainer.addSubview(statusLabel!)
        customViewContainer.addSubview(startButton!)
        customViewContainer.addSubview(retryButton!)
        customViewContainer.addSubview(confirmButton!)
        customViewContainer.addSubview(cancelButton)

        return customViewContainer
    }

    private func createButton(title: String, color: UIColor, x: Int, y: Int, width: Int, height: Int) -> UIButton {

        let button = UIButton(frame: CGRect(x: x, y: y, width: width, height: height))
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .black.withAlphaComponent(0.5)
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.layer.borderWidth = 1
        button.layer.borderColor = color.cgColor

        return button
    }

    @IBAction func startButtonClicked() {
        debugPrint("Custom start button was clicked.")

        startButton?.isHidden = true
        statusLabel?.isHidden = false

        controller?.reset()
    }

    @IBAction func confirmButtonClicked() {
        debugPrint("Custom confirm button was clicked.")

        confirmCapturedPhoto()
    }

    private func confirmCapturedPhoto() {
        if let img = self.image, let data = self.data {
            showPayloadInfo(image: img, data: data)

            print("Submit image to server ...")

            self.busyIndicator.startAnimating()
            self.retryButton?.isHidden = true
            self.confirmButton?.isHidden = true
            self.statusLabel?.isHidden = true

            DispatchQueue.global(qos: .userInitiated).async {
                DispatchQueue.main.async {
                    self.busyIndicator.stopAnimating()
                    self.controller?.stopCapture()
                }


            }
        }

        self.imageView.image = image
    }

    @IBAction func retryButtonClicked() {
        debugPrint("Custom retry button was clicked.")

        self.retryButton?.isHidden = true
        self.confirmButton?.isHidden = true
        self.statusLabel?.isHidden = false
        self.statusLabel?.text = "Get ready to capture your face again"

        controller?.reset()
    }

    @IBAction func cancelButtonClicked() {
        debugPrint("Custom cancel button was clicked.")

        controller?.stopCapture()
    }
}

extension ViewController : DFSCameraControllerDelegate {
    func cameraControllerDidUpdate(status: DFSCaptureStatus, message: String, image: UIImage?) {
        debugPrint("Capture status: \(status.rawValue)")
    }

    func cameraControllerDidUpdate(message: String, image: UIImage?) {
        // Custom view status messages
        statusLabel?.text = message
    }

    func cameraControllerDidUpdate(result: DaonFaceCapture.Result, image: UIImage) {
        var ok = result.hasAcceptableQuality && result.isFaceCentered
        if self.optionDeviceUprightDetection {
            ok = ok && result.isDeviceUpright
        }

        if ok {
            self.oval.color(.systemGreen)
        } else {
            self.oval.color(.systemRed)
        }
    }

    func cameraControllerShouldUseView(frame: CGRect) -> UIView? {
        if optionCustomView {
            return createCustomView(frame: frame)
        }

        return nil
    }

    func cameraControllerDidCompleteTrueDepthProbe(_ payload: DFSTrueDepthProbePayload) {
        let assessment = payload.assessment
        debugPrint(
            "TrueDepth probe: passed=\(assessment.passed), "
                + "confidence=\(assessment.confidence), "
                + "frames=\(payload.frames.count), "
                + "supported=\(payload.deviceSupportsTrueDepth), "
                + "message=\(assessment.message ?? "")")

        do {
            let data = try payload.serializedData()
            trueDepthProbePayloadSize = data.count
        } catch {
            debugPrint("TrueDepth probe serialization failed: \(error)")
        }
    }
}
