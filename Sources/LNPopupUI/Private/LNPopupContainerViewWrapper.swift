//
//  LNPopupContainerViewWrapper.swift
//  LNPopupUI
//
//  Created by Léo Natan on 2020-08-06.
//  Copyright © 2020-2026 Léo Natan. All rights reserved.
//

import SwiftUI
import UIKit
import LNPopupController

internal struct LNPopupContainerViewWrapper<Content, PopupContent>: UIViewControllerRepresentable where Content: View, PopupContent: View {
	private var isBarPresented: Binding<Bool>
	private var isPopupOpen: Binding<Bool>?
	private let passthroughContent: Content
	private let popupContent: PopupContent?
	private let popupContentController: UIViewController?
	private let onOpen: (() -> Void)?
	private let onClose: (() -> Void)?
	
	init(isBarPresented: Binding<Bool>, isOpen: Binding<Bool>?, onOpen: (() -> Void)?, onClose: (() -> Void)?, @ViewBuilder popupContent: () -> PopupContent, popupContentController: UIViewController? = nil, @ViewBuilder content: () -> Content) {
		self.isBarPresented = isBarPresented
		self.isPopupOpen = isOpen
		passthroughContent = content()
		self.popupContent = popupContent()
		self.popupContentController = popupContentController
		self.onOpen = onOpen
		self.onClose = onClose
	}
	
	func state(context: UIViewControllerRepresentableContext<LNPopupContainerViewWrapper>) -> LNPopupState<PopupContent> {
		LNPopupState(isBarPresented: isBarPresented,
					 isPopupOpen: isPopupOpen,
					 environment: context.environment,
					 content: popupContent,
					 contentController: popupContentController,
					 onOpen: onOpen,
					 onClose: onClose)
	}
	
	func makeUIViewController(context: UIViewControllerRepresentableContext<LNPopupContainerViewWrapper>) -> LNPopupProxyViewController<Content, PopupContent> {
		let rv = LNPopupProxyViewController<Content, PopupContent>(rootView: passthroughContent)
		rv.view.backgroundColor = nil
		let state = self.state(context: context)
		rv.handlePopupState(state)
		return rv
	}
	
	func updateUIViewController(_ uiViewController: LNPopupProxyViewController<Content, PopupContent>, context: UIViewControllerRepresentableContext<LNPopupContainerViewWrapper>) {
		uiViewController.rootView = passthroughContent
		let state = self.state(context: context)
		uiViewController.handlePopupState(state)
	}
}

internal extension LNPopupContainerViewWrapper where PopupContent == Never {
	init(isBarPresented: Binding<Bool>, isOpen: Binding<Bool>?, onOpen: (() -> Void)?, onClose: (() -> Void)?, popupContentController: UIViewController? = nil, @ViewBuilder content: () -> Content) {
		self.isBarPresented = isBarPresented
		self.isPopupOpen = isOpen
		passthroughContent = content()
		self.popupContent = nil
		self.popupContentController = popupContentController
		self.onOpen = onOpen
		self.onClose = onClose
	}
}

internal class LNPopupUIInteractionContainerView : UIView {
}

internal struct LNPopupUIInteractionContainerBackgroundView : UIViewRepresentable {
	func makeUIView(context: Context) -> LNPopupUIInteractionContainerView {
		return LNPopupUIInteractionContainerView()
	}
	
	func updateUIView(_ uiView: LNPopupUIInteractionContainerView, context: Context) { }
}
