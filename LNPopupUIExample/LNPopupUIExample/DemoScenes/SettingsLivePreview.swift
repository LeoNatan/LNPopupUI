//
//  SettingsLivePreview.swift
//  LNPopupUIExample
//
//  Created by Léo Natan on 2/12/26.
//  Copyright © 2026 Léo Natan. All rights reserved.
//

import SwiftUI
import LNPopupUI
import LNPopupController

struct SettingsLivePreview: View {
	var body: some View {
		SettingsLivePreviewRepresentable()
		//SwiftUI is a buggy mess
			.background {
				Image("background")
					.resizable()
			}
	}
}

fileprivate struct SettingsLivePreviewRepresentable: UIViewControllerRepresentable {
	func makeUIViewController(context: Context) -> UINavigationController {
		let hostingController = UIHostingController(rootView: SettingsLivePreviewContent())
		hostingController.view.backgroundColor = .clear
		
		let containerController = UIViewController()
		containerController.view.backgroundColor = .clear
		containerController.addChild(hostingController)
		hostingController.view.frame = containerController.view.bounds
		hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
		containerController.view.addSubview(hostingController.view)
		hostingController.didMove(toParent: containerController)
		
		let rv = UINavigationController(rootViewController: containerController)
		rv.isNavigationBarHidden = true
		rv.view.backgroundColor = .clear
		return rv
	}

	func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {}

	func sizeThatFits(_ proposal: ProposedViewSize, uiViewController: UINavigationController, context: Context) -> CGSize? {
		proposal.replacingUnspecifiedDimensions()
	}
}

fileprivate struct SettingsLivePreviewContent: View {
	@State var demoContent = DemoContent()
	@State var isBarPresented = true

	let settings = PopupSettings()

	var closeButtonLayoutMargins: NSDirectionalEdgeInsets? {
		LNPopupSettingsHasOS26Glass() ? NSDirectionalEdgeInsets(top: 10, leading: 10, bottom: 0, trailing: 10) : nil
	}

	var cornerValues: LNPopupViewCorners {
		LNPopupViewCorners(radius: LNPopupSettingsHasOS26Glass() ? 26 : 10)
	}

	var popupInteractionStyle: UIViewController.PopupInteractionStyle {
		switch settings.interactionStyle.rawValue {
		case 1:
			return .drag
		case 2:
			return .snap
		case 3:
			return .scroll
		case 0xAAAA:
			return .automatic
		case 0xFFFF:
			return .none
		default:
			return .default
		}
	}

	var body: some View {
		Image("background")
			.resizable()
			.aspectRatio(contentMode: .fill)
			.drawingGroup()
			.ignoresSafeArea()
			.frame(maxWidth: .infinity, maxHeight: .infinity)
			.popup(isBarPresented: $isBarPresented) {
				Image("moof")
					.resizable()
					.aspectRatio(contentMode: .fill)
					.frame(maxWidth: .infinity, maxHeight: .infinity)
					.modifier(CustomTextLabelsModifier(demoContent: demoContent))
					.popupItem {
						PopupItem(id: "moof", title: "Moof!", image: Image("moof_bar"), progress: 0.5) {
							ToolbarItemGroup(placement: .popupBar) {
								Button {
								} label: {
									Image(systemName: "play.fill")
								}
								.modifier(CustomizationsTintModifier(enableCustomizations: settings.enableCustomizations))
								
								Button {
								} label: {
									Image(systemName: "forward.fill")
								}
								.modifier(CustomizationsTintModifier(enableCustomizations: settings.enableCustomizations))
							}
						}
					}
			}
			.popupBarStyle(settings.barStyle)
			.popupBarShineEnabled(settings.shineEnabled)
			.popupInteractionStyle(popupInteractionStyle)
			.popupBarProgressViewStyle(settings.progressViewStyle)
			.popupCloseButtonStyle(settings.closeButtonStyle)
			.popupCloseButtonPositioning(settings.closeButtonPositioning)
			.popupCloseButtonLayoutMargins(closeButtonLayoutMargins)
			.popupContentCornerValues(cornerValues)
			.popupContentViewCustomizer { popupContentView in
				if #available(iOS 26.0, *), LNPopupSettingsHasOS26Glass() {
					popupContentView.backgroundEffect = UIGlassEffect(style: .regular)
				}
			}
			.popupOpensOverSplitView(false)
			.modifier(MarqueeModifier())
			.modifier(HapticFeedbackModifier())
			.modifier(LimitFloatingContentWidthModifier())
			.modifier(FloatingBackgroundEffectModifier(blurEffectStyle: settings.blurEffectStyle, barStyle: settings.barStyle))
			.modifier(BackgroundEffectModifier(blurEffectStyle: settings.blurEffectStyle, barStyle: settings.barStyle))
			.modifier(CustomBarModifier(customPopupBar: settings.customPopupBar))
			.modifier(CustomizationsModifier(enableCustomizations: settings.enableCustomizations))
			.popupBarShouldExtendPopupBarUnderSafeArea(settings.extendBar)
			.modifier(ContextMenuModifier(includeContextMenu: settings.contextMenu))
			.popupBarInheritsBottomBarMetrics(settings.minimizationEnabled)
	}
}
