package com.godot.game;

import android.app.Activity;

import androidx.annotation.NonNull;

import com.android.billingclient.api.AcknowledgePurchaseParams;
import com.android.billingclient.api.BillingClient;
import com.android.billingclient.api.BillingClient.BillingResponseCode;
import com.android.billingclient.api.BillingClient.ProductType;
import com.android.billingclient.api.BillingClientStateListener;
import com.android.billingclient.api.BillingFlowParams;
import com.android.billingclient.api.BillingResult;
import com.android.billingclient.api.PendingPurchasesParams;
import com.android.billingclient.api.ProductDetails;
import com.android.billingclient.api.Purchase;
import com.android.billingclient.api.QueryProductDetailsParams;
import com.android.billingclient.api.QueryPurchasesParams;
import com.google.android.ump.ConsentInformation;
import com.google.android.ump.ConsentRequestParameters;
import com.google.android.ump.UserMessagingPlatform;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.Arrays;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Google Play billing for the one product the game sells, and the ad consent form.
 * scripts/core/Shop.gd is the only caller. What it is told:
 *   offer_changed(state, price)      state: open, owned, waiting, no_play, not_on_sale, no_answer
 *   consent_done(can_ask_ads, can_change)
 *
 * There is no server, so a purchase is acknowledged here: Play refunds one that is not
 * acknowledged within three days.
 */
public class StorePlugin extends GodotPlugin {
	private static final String PRODUCT = "remove_ads";

	private BillingClient client;
	private ProductDetails details;
	private boolean connecting;

	public StorePlugin(Godot godot) {
		super(godot);
	}

	@NonNull
	@Override
	public String getPluginName() {
		return "NightseedStore";
	}

	@NonNull
	@Override
	public Set<SignalInfo> getPluginSignals() {
		return new HashSet<>(Arrays.asList(
				new SignalInfo("offer_changed", String.class, String.class),
				new SignalInfo("consent_done", Boolean.class, Boolean.class)));
	}

	// ------------------------------------------------------------------ billing

	/** Asks Play what is owned and what is for sale. */
	@UsedByGodot
	public void ask() {
		onUi(activity -> {
			if (client == null) {
				client = BillingClient.newBuilder(activity.getApplicationContext())
						.setListener((result, purchases) -> onUi(a -> bought(result, purchases)))
						.enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
						.enableAutoServiceReconnection()
						.build();
			}
			if (client.isReady()) {
				queryOwned();
			} else {
				connect();
			}
		});
	}

	@UsedByGodot
	public void buy() {
		onUi(activity -> {
			if (client == null || details == null) {
				return;
			}
			BillingFlowParams.ProductDetailsParams.Builder what = BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(details);
			ProductDetails.OneTimePurchaseOfferDetails offer = offerOf(details);
			if (offer != null && offer.getOfferToken() != null) {
				what.setOfferToken(offer.getOfferToken());
			}
			client.launchBillingFlow(activity, BillingFlowParams.newBuilder().setProductDetailsParamsList(Collections.singletonList(what.build())).build());
		});
	}

	private void connect() {
		if (connecting) {
			return;
		}
		connecting = true;
		client.startConnection(new BillingClientStateListener() {
			@Override
			public void onBillingSetupFinished(@NonNull BillingResult result) {
				onUi(activity -> {
					connecting = false;
					if (result.getResponseCode() == BillingResponseCode.OK) {
						queryOwned();
					} else {
						refused(result);
					}
				});
			}

			@Override
			public void onBillingServiceDisconnected() {
				onUi(activity -> connecting = false);
			}
		});
	}

	private void queryOwned() {
		client.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(ProductType.INAPP).build(), (result, purchases) -> onUi(activity -> {
			if (result.getResponseCode() != BillingResponseCode.OK) {
				refused(result);
			} else if (!holds(purchases)) {
				queryPrice();
			}
		}));
	}

	private void queryPrice() {
		QueryProductDetailsParams.Product product = QueryProductDetailsParams.Product.newBuilder().setProductId(PRODUCT).setProductType(ProductType.INAPP).build();
		client.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(Collections.singletonList(product)).build(), (result, found) -> onUi(activity -> {
			if (result.getResponseCode() != BillingResponseCode.OK) {
				refused(result);
				return;
			}
			details = null;
			for (ProductDetails d : found.getProductDetailsList()) {
				if (PRODUCT.equals(d.getProductId())) {
					details = d;
				}
			}
			ProductDetails.OneTimePurchaseOfferDetails offer = details == null ? null : offerOf(details);
			if (offer == null) {
				tell("not_on_sale", "");
			} else {
				tell("open", offer.getFormattedPrice());
			}
		}));
	}

	private static ProductDetails.OneTimePurchaseOfferDetails offerOf(ProductDetails d) {
		List<ProductDetails.OneTimePurchaseOfferDetails> offers = d.getOneTimePurchaseOfferDetailsList();
		return offers == null || offers.isEmpty() ? null : offers.get(0);
	}

	/** Whether the product is among these purchases, paid for or still to be paid. */
	private boolean holds(List<Purchase> purchases) {
		for (Purchase p : purchases) {
			if (!p.getProducts().contains(PRODUCT)) {
				continue;
			}
			if (p.getPurchaseState() != Purchase.PurchaseState.PURCHASED) {
				tell("waiting", "");
				return true;
			}
			tell("owned", "");
			if (!p.isAcknowledged()) {
				client.acknowledgePurchase(AcknowledgePurchaseParams.newBuilder().setPurchaseToken(p.getPurchaseToken()).build(), result -> {
					if (result.getResponseCode() != BillingResponseCode.OK) {
						android.util.Log.w("NightseedStore", "not acknowledged, asked again at the next start: " + result.getDebugMessage());
					}
				});
			}
			return true;
		}
		return false;
	}

	private void bought(BillingResult result, List<Purchase> purchases) {
		if (result.getResponseCode() == BillingResponseCode.OK && purchases != null) {
			holds(purchases);
		} else if (result.getResponseCode() == BillingResponseCode.ITEM_ALREADY_OWNED) {
			queryOwned();
		}
	}

	private void refused(BillingResult result) {
		int code = result.getResponseCode();
		boolean never = code == BillingResponseCode.BILLING_UNAVAILABLE || code == BillingResponseCode.FEATURE_NOT_SUPPORTED;
		tell(never ? "no_play" : "no_answer", "");
	}

	private void tell(String state, String price) {
		emitSignal("offer_changed", state, price);
	}

	// ------------------------------------------------------------------ ad consent

	/** Asks for the consent Europe requires, where it is required. */
	@UsedByGodot
	public void askConsent() {
		onUi(activity -> {
			ConsentInformation info = UserMessagingPlatform.getConsentInformation(activity);
			info.requestConsentInfoUpdate(activity, new ConsentRequestParameters.Builder().build(),
					() -> UserMessagingPlatform.loadAndShowConsentFormIfRequired(activity, error -> consentDone(info)),
					error -> consentDone(info));
		});
	}

	@UsedByGodot
	public void changeConsent() {
		onUi(activity -> UserMessagingPlatform.showPrivacyOptionsForm(activity, error -> consentDone(UserMessagingPlatform.getConsentInformation(activity))));
	}

	private void consentDone(ConsentInformation info) {
		emitSignal("consent_done", info.canRequestAds(),
				info.getPrivacyOptionsRequirementStatus() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED);
	}

	// ------------------------------------------------------------------

	private interface OnUi {
		void run(Activity activity);
	}

	private void onUi(OnUi what) {
		Activity activity = getActivity();
		if (activity != null) {
			activity.runOnUiThread(() -> what.run(activity));
		}
	}
}
