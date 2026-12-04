//
//  Utils.swift
//  LNPopupUI
//
//  Created by Léo Natan on 2021-09-20.
//  Copyright © 2020-2026 Léo Natan. All rights reserved.
//

import UIKit
import SwiftUI

@objc(__LNPopupUI) fileprivate class __LNPopupUI: NSObject {}

internal struct PopupBarGeometryChangeModifier<T: Equatable & Sendable>: ViewModifier {
	let transform: @Sendable (PopupBarLayoutProxy) -> T
	let oldNewAction: (T?, T) -> Void
	@State private var identifier = UUID()
	
	init(transform: @escaping @Sendable (PopupBarLayoutProxy) -> T, action: @escaping (T) -> Void) {
		self.transform = transform
		self.oldNewAction = { _, newValue in action(newValue) }
	}
	
	init(transform: @escaping @Sendable (PopupBarLayoutProxy) -> T, action: @escaping (T?, T) -> Void) {
		self.transform = transform
		self.oldNewAction = action
	}
	
	func body(content: Content) -> some View {
		let observer = TypedPopupBarLayoutObserver(identifier: identifier,
												   transformer: transform,
												   oldNewAction: oldNewAction)
		content.environment(\.popupBarLayoutObservers, [observer])
	}
}

internal class LNPopupBarTitleViewAdapter: UIHostingController<TitleContentView> {
	@objc(_ln_popupUIRequiresZeroInsets) var popupUIRequiresZeroInsets: Bool {
		true
	}
}

internal class LNPopupBarItemLegacyAdapter: UIHostingController<AnyView> {
	let updater: ([UIBarButtonItem]?) -> Void
	var doneUpdating = false
	
	@objc(_ln_popupUIRequiresZeroInsets) let popupUIRequiresZeroInsets = true
	
	@objc var overrideSizeClass: UIUserInterfaceSizeClass = .regular {
		didSet {
			self.setValue(UITraitCollection(verticalSizeClass: overrideSizeClass), forKey: "overrideTraitCollection")
		}
	}
	
	required init(rootView: AnyView, updater: @escaping ([UIBarButtonItem]?) -> Void) {
		self.updater = updater
		
		super.init(rootView: rootView)
		
		self.setValue(UITraitCollection(verticalSizeClass: overrideSizeClass), forKey: "overrideTraitCollection")
	}
	
	required dynamic init?(coder aDecoder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
	
	override func addChild(_ childController: UIViewController) {
		super.addChild(childController)
	}
	
	override func viewDidLayoutSubviews() {
		super.viewDidLayoutSubviews()
		
		
		if let nav = self.children.first as? UINavigationController {
			self.updater(nav.topViewController?.toolbarItems)
		}
	}
}

@available(iOS 27.0, *)
fileprivate class LNPopupBarItemHostingController: UIHostingController<AnyView> {
	var toolbarItemsDidChange: (([UIBarButtonItem]?) -> Void)?
	
	@objc(_ln_popupUIRequiresZeroInsets) let popupUIRequiresZeroInsets = true
	
	override func setToolbarItems(_ toolbarItems: [UIBarButtonItem]?, animated: Bool) {
		super.setToolbarItems(toolbarItems, animated: animated)
		
		toolbarItemsDidChange?(toolbarItems)
	}
}

@available(iOS 27.0, *)
internal class LNPopupBarItemAdapter: UINavigationController {
	fileprivate let hostingController: LNPopupBarItemHostingController
	let updater: ([UIBarButtonItem]?) -> Void
	
	@objc(_ln_popupUIRequiresZeroInsets) let popupUIRequiresZeroInsets = true
	
	@objc var overrideSizeClass: UIUserInterfaceSizeClass = .regular {
		didSet {
			traitOverrides.verticalSizeClass = overrideSizeClass
		}
	}
	
	var rootView: AnyView {
		get {
			hostingController.rootView
		}
		set {
			hostingController.rootView = newValue
		}
	}
	
	required init(rootView: AnyView, updater: @escaping ([UIBarButtonItem]?) -> Void) {
		self.hostingController = LNPopupBarItemHostingController(rootView: rootView)
		self.updater = updater
		
		super.init(nibName: nil, bundle: nil)
		
		hostingController.safeAreaRegions = []
		hostingController.toolbarItemsDidChange = { [weak self] toolbarItems in
			self?.updater(toolbarItems)
		}
		
		setNavigationBarHidden(true, animated: false)
		setToolbarHidden(true, animated: false)
		setViewControllers([hostingController], animated: false)
		
		traitOverrides.verticalSizeClass = overrideSizeClass
	}
	
	required init?(coder aDecoder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
}

internal struct TitleContentView : View {
	@Environment(\.font) var font
	@Environment(\.sizeCategory) var sizeCategory
	@Environment(\.colorScheme) var colorScheme
	
	let titleView: AnyView
	let subtitleView: AnyView?
	weak let popupBar: LNPopupBar?
	
	init(titleView: AnyView, subtitleView: AnyView?, popupBar: LNPopupBar) {
		self.titleView = titleView
		self.subtitleView = subtitleView
		self.popupBar = popupBar
	}
	
	var body: some View {
		if let popupBar {
			let titleFont = popupBar.value(forKey: "_titleFont") as! CTFont
			let subtitleFont = popupBar.value(forKey: "_subtitleFont") as! CTFont
			let titleColor = popupBar.value(forKey: "_titleColor") as! UIColor
			let subtitleColor = popupBar.value(forKey: "_subtitleColor") as! UIColor
			
			VStack(spacing: 2) {
				titleView.font(font ?? Font(titleFont)).foregroundColor(Color(titleColor))
				subtitleView?.font(font ?? Font(subtitleFont)).foregroundColor(Color(subtitleColor))
			}.lineLimit(1)
		}
	}
}

internal
extension View {
	@ViewBuilder func accentTintIfNeeded(_ uiColor: UIColor?) -> some View {
		if #available(iOS 26.0, *) {
			self.tint(Color(uiColor: uiColor ?? .tintColor))
		} else {
			self
		}
	}
}

func barItemContainer<Content: View>(@ViewBuilder _ content: () -> Content) -> AnyView {
	let content = {
		Color.clear.toolbar {
			ToolbarItemGroup(placement: .popupBar) {
				content().font(.body)
			}
		}
	}
	
	return barItemNavigationContainer(content)
}

func barItemContainer<Content: ToolbarContent>(@ToolbarContentBuilder _ content: () -> Content) -> AnyView {
	return barItemContainer(content())
}

func barItemContainer<Content: ToolbarContent>(_ content: Content) -> AnyView {
	let content = {
		Color.clear.toolbar {
			content
		}.font(.body)
	}
	
	return barItemNavigationContainer(content)
}

fileprivate
func barItemNavigationContainer<Content: View>(_ content: () -> Content) -> AnyView {
	if #available(iOS 27.0, *) {
		return AnyView(content())
	}
	
	return AnyView(NavigationView(content: content).navigationViewStyle(.stack))
}

internal
func createOrUpdateBarItemAdapter(in popupItem: LNPopupItem, key: String, buttonKeyPath: ReferenceWritableKeyPath<LNPopupItem, [UIBarButtonItem]?>, userNavigationViewWrapper anyView: AnyView?, for popupBar: LNPopupBar) {
	if let anyView {
		let anyView = AnyView(anyView.accentTintIfNeeded(popupBar.tintColor))
		let updater: ([UIBarButtonItem]?) -> Void = { [weak popupItem] buttonItems in
			guard let popupItem, popupItem[keyPath: buttonKeyPath] != buttonItems else { return }
			popupItem[keyPath: buttonKeyPath] = buttonItems
		}
		if #available(iOS 27.0, *) {
			if let adapter = popupItem.value(forKey: key) as? LNPopupBarItemAdapter {
				adapter.rootView = anyView
			} else {
				popupItem.setValue(LNPopupBarItemAdapter(rootView: anyView, updater: updater), forKey: key)
			}
		} else if let adapter = popupItem.value(forKey: key) as? LNPopupBarItemLegacyAdapter {
			adapter.rootView = anyView
		} else {
			let adapter = LNPopupBarItemLegacyAdapter(rootView: anyView, updater: updater)
			if #available(iOS 16.4, *) {
				adapter.safeAreaRegions = []
			}
			popupItem.setValue(adapter, forKey: key)
		}
	} else {
		popupItem.setValue(nil, forKey: key)
		popupItem[keyPath: buttonKeyPath] = []
	}
}

fileprivate
func titleContentView(fromTitleView titleView: AnyView?, subtitleView: AnyView?, popupBar: LNPopupBar) -> TitleContentView? {
	if let titleView {
		return TitleContentView(titleView: titleView, subtitleView: subtitleView, popupBar: popupBar)
	} else {
		return nil
	}
}

internal
func createOrUpdateTitleAdapter(in popupItem: LNPopupItem, for titleData: ViewTitleContainer?, popupBar: LNPopupBar) {
	let view = titleContentView(fromTitleView: titleData?.titleView, subtitleView: titleData?.subtitleView, popupBar: popupBar)
	createOrUpdateTitleAdapter(in: popupItem, for: view)
}

internal
func createOrUpdateTitleAdapter(in popupItem: LNPopupItem, for view: TitleContentView?) {
	if let view {
		if let adapter = popupItem.value(forKey: "swiftuiTitleContentViewController") as? LNPopupBarTitleViewAdapter {
			adapter.rootView = view
		} else {
			let adapter = LNPopupBarTitleViewAdapter(rootView: view)
			if #available(iOS 16.4, *) {
				adapter.safeAreaRegions = []
			}
			popupItem.setValue(adapter, forKey: "swiftuiTitleContentViewController")
		}
	} else {
		popupItem.setValue(nil, forKey: "swiftuiTitleContentViewController")
	}
}

internal
func createOrUpdateImageAdapter(in popupItem: LNPopupItem, for imageData: PopupItemImage?) {
	if let imageData {
		let contentMode = imageData.contentMode
		var image = imageData.image
		if imageData.resizable {
			image = image.resizable()
		}
		let view = AnyView(image.aspectRatio(imageData.aspectRatio, contentMode: contentMode))
		
		if let adapter = popupItem.value(forKey: "swiftuiImageController") as? LNPopupBarImageAdapter {
			adapter.rootView = view
			adapter.contentMode = contentMode
			adapter.aspectRatio = imageData.aspectRatio
		} else {
			let adapter = LNPopupBarImageAdapter(rootView: view)
			adapter.contentMode = contentMode
			adapter.aspectRatio = imageData.aspectRatio
			if #available(iOS 16.4, *) {
				adapter.safeAreaRegions = []
			}
			popupItem.setValue(adapter, forKey: "swiftuiImageController")
		}
	} else {
		popupItem.setValue(nil, forKey: "swiftuiImageController")
	}
}

@usableFromInline internal
struct EquatableEmptyView: View, Equatable {
	@usableFromInline
	init() {}
	
	@usableFromInline
	var body: some View {
		EmptyView()
	}
}
